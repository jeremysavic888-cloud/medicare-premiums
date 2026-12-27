# medicare_premiums

Ruby code for what people pay each month for Medicare Part B in 2026 and 2027:

- the standard premium
- the income surcharge (IRMAA) on Part B and Part D
- the Part B late enrollment penalty

It has no dependencies. The tests check every bracket in the tables CMS published.

## Use

```ruby
require "medicare_premiums"

MedicarePremiums.part_b(year: 2027, magi: 90_000)                             # => 209.4
MedicarePremiums.part_b(year: 2027, magi: 300_000, filing: :joint)            # => 418.8
MedicarePremiums.part_d_surcharge(year: 2027, magi: 300_000, filing: :joint)  # => 39.7
MedicarePremiums.part_b_with_penalty(year: 2026, months_without_part_b: 24)   # => 243.5
```

Income is the modified adjusted gross income from the tax return two years earlier, so 2027 uses the 2025 return.

## Read more

- [IRMAA 2027 explained](https://www.maruinsurance.com/blog/irmaa-2027/) and [the late enrollment penalty](https://www.maruinsurance.com/blog/medicare-late-enrollment-penalty/), from Maru Insurance, an independent agency
- [Washington Medigap facts](https://medigapassist.com/washington-medigap-facts/), for people who add a Medigap plan in Washington State

## Sources

- [CMS: 2027 premiums and deductibles](https://www.cms.gov/newsroom/fact-sheets/2027-medicare-parts-b-premiums-deductibles)
- [CMS: 2026 premiums and deductibles](https://www.cms.gov/newsroom/fact-sheets/2026-medicare-parts-b-premiums-deductibles)
- [Medicare.gov: late enrollment penalties](https://www.medicare.gov/basics/costs/medicare-costs/avoid-penalties)

Not connected with or endorsed by the United States government or the federal Medicare program. MIT license.
