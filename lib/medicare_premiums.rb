# frozen_string_literal: true

# What a person pays each month for Medicare Part B, and the income surcharge on Part D.
#
# Figures are the ones CMS published for 2026 and 2027. Income is the modified
# adjusted gross income (MAGI) on the tax return from two years before.
#
# Not connected with or endorsed by the U.S. government or the federal Medicare program.
#
# Background reading:
#
# * {https://www.maruinsurance.com/blog/irmaa-2027/ IRMAA 2027: who pays it and how to ask for a review}
# * {https://medigapassist.com/washington-medigap-facts/ Washington Medigap facts}, for people who add a Medigap plan in Washington State
#
# @see https://www.cms.gov/newsroom/fact-sheets/2027-medicare-parts-b-premiums-deductibles CMS: 2027 premiums and deductibles
# @see https://www.medicare.gov/basics/costs/medicare-costs/avoid-penalties Medicare.gov: late enrollment penalties
#
# @example Married couple, joint return, 2025 income of $300,000
#   MedicarePremiums.part_b(year: 2027, magi: 300_000, filing: :joint)        # => 418.8
#   MedicarePremiums.part_d_surcharge(year: 2027, magi: 300_000, filing: :joint) # => 39.7
module MedicarePremiums
  # Library version.
  VERSION = "0.1.0"

  # Standard Part B premium by year.
  STANDARD = { 2026 => 202.90, 2027 => 209.40 }.freeze

  # Monthly surcharges by bracket: [Part B, Part D].
  SURCHARGES = {
    2026 => [[0.0, 0.0], [81.2, 14.5], [202.9, 37.5], [324.6, 60.4], [446.3, 83.3], [487.0, 91.0]],
    2027 => [[0.0, 0.0], [83.7, 15.4], [209.4, 39.7], [335.0, 64.0], [460.6, 88.3], [502.4, 96.4]]
  }.freeze

  # Top income of the first four brackets, then the income where the last bracket starts.
  LIMITS = {
    2026 => { single: [109_000, 137_000, 171_000, 205_000, 500_000],
              joint: [218_000, 274_000, 342_000, 410_000, 750_000] },
    2027 => { single: [112_000, 141_000, 177_000, 212_000, 500_000],
              joint: [224_000, 282_000, 354_000, 424_000, 750_000] }
  }.freeze

  # Married, filing separately, and lived with the spouse during the year: [first limit, last bracket start].
  SEPARATE_LIMITS = { 2026 => [109_000, 391_000], 2027 => [112_000, 388_000] }.freeze

  module_function

  # Monthly Part B premium with the income surcharge.
  # @param year [Integer] 2026 or 2027
  # @param magi [Numeric] modified adjusted gross income from two years before
  # @param filing [Symbol] :single, :joint or :separate
  # @return [Float]
  def part_b(year:, magi:, filing: :single)
    (standard(year) + surcharge(year, magi, filing)[0]).round(2)
  end

  # Monthly income surcharge paid on top of a Part D plan's own premium.
  # @param (see part_b)
  # @return [Float]
  def part_d_surcharge(year:, magi:, filing: :single)
    surcharge(year, magi, filing)[1]
  end

  # Part B late enrollment penalty as a percentage. It is 10% for each full
  # 12 months without Part B, and usually lasts as long as the person has Part B.
  # @param months_without_part_b [Integer] months that count, after any that don't (such as job coverage)
  # @return [Integer] percent
  def part_b_penalty_percent(months_without_part_b)
    raise ArgumentError, "months must be zero or more" if months_without_part_b.negative?

    months_without_part_b / 12 * 10
  end

  # Standard Part B premium with the late enrollment penalty, rounded to the nearest $0.10.
  # @param year [Integer] 2026 or 2027
  # @param months_without_part_b [Integer]
  # @return [Float]
  def part_b_with_penalty(year:, months_without_part_b:)
    base = standard(year)
    (base + base * part_b_penalty_percent(months_without_part_b) / 100.0).round(1)
  end

  # @api private
  def standard(year)
    STANDARD.fetch(year) { raise ArgumentError, "no figures for #{year}" }
  end

  # @api private
  def surcharge(year, magi, filing)
    standard(year)
    SURCHARGES[year][bracket(year, magi, filing)]
  end

  # @api private
  def bracket(year, magi, filing)
    if filing == :separate
      first, last = SEPARATE_LIMITS[year]
      return 0 if magi <= first

      return magi < last ? 4 : 5
    end
    limits = LIMITS[year].fetch(filing) { raise ArgumentError, "filing must be :single, :joint or :separate" }
    return 5 if magi >= limits.last

    limits.first(4).index { |top| magi <= top } || 4
  end
end
