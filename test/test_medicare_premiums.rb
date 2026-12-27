# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/medicare_premiums"

class TestMedicarePremiums < Minitest::Test
  M = MedicarePremiums

  def test_part_b_2027_table
    { 112_000 => 209.4, 112_001 => 293.1, 141_000 => 293.1, 177_000 => 418.8,
      212_000 => 544.4, 499_999 => 670.0, 500_000 => 711.8 }.each do |magi, premium|
      assert_equal premium, M.part_b(year: 2027, magi: magi)
    end
    assert_equal 711.8, M.part_b(year: 2027, magi: 750_000, filing: :joint)
  end

  def test_part_b_2026_table
    { 109_000 => 202.9, 137_000 => 284.1, 171_000 => 405.8, 205_000 => 527.5,
      205_001 => 649.2, 500_000 => 689.9 }.each do |magi, premium|
      assert_equal premium, M.part_b(year: 2026, magi: magi)
    end
  end

  def test_separate_returns
    assert_equal 209.4, M.part_b(year: 2027, magi: 112_000, filing: :separate)
    assert_equal 670.0, M.part_b(year: 2027, magi: 112_001, filing: :separate)
    assert_equal 711.8, M.part_b(year: 2027, magi: 388_000, filing: :separate)
  end

  def test_part_d
    assert_equal 39.7, M.part_d_surcharge(year: 2027, magi: 300_000, filing: :joint)
  end

  def test_late_penalty
    assert_equal 20, M.part_b_penalty_percent(27)                                 # Medicare & You example
    assert_equal 243.5, M.part_b_with_penalty(year: 2026, months_without_part_b: 24) # Medicare.gov example
    assert_equal 0, M.part_b_penalty_percent(11)
  end

  def test_unknown_year
    assert_raises(ArgumentError) { M.part_b(year: 2020, magi: 1) }
  end
end
