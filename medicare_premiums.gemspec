# frozen_string_literal: true

Gem::Specification.new do |s|
  s.name = "medicare_premiums"
  s.version = "0.1.0"
  s.summary = "Medicare Part B premiums, income surcharges and late penalties for 2026 and 2027"
  s.authors = ["Maru Insurance"]
  s.homepage = "https://www.maruinsurance.com/medicare/"
  s.license = "MIT"
  s.required_ruby_version = ">= 3.0"
  s.files = Dir["lib/**/*.rb"] + ["README.md", "LICENSE.txt"]
end
