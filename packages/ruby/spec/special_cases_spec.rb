# frozen_string_literal: true

require "jp_postal_lookup_search"

RSpec.describe "special_cases" do
  # 一円
  # 長野県北安曇郡松川村松川村一円
  let(:ichien_address) { "長野県北安曇郡松川村松川村一円" }
  let(:ichien_address_short) { "長野県北安曇郡松川村松川村" }
  let(:ichien_postal) { "3998501" }
  # その他
  let(:tokyo_shinjuku_other) { "東京都新宿区戸山公園" }
  let(:tokyo_shinjuku_other_postal) { "1620052" }
  # 以下に掲載がない場合
  let(:fukuoka_koge_other) { "福岡県築上郡上毛町近所医者" }
  let(:fukuoka_koge_other_postal) { "8710900" }

  context "when searching a town that is also a city (一円)" do
    it "correctly resolves the full address and shorthand" do
      postal_lookup = JpPostalLookupSearch.search_postal_code_by_address(address: ichien_address)
      postal_lookup_short = JpPostalLookupSearch.search_postal_code_by_address(address: ichien_address_short)

      expect(postal_lookup).to eq(ichien_postal)
      expect(postal_lookup_short).to eq(ichien_postal)
    end
  end

  context "address that does not match any specific town" do
    it "correctly falls back to その他 (if it exists)" do
      postal_lookup = JpPostalLookupSearch.search_postal_code_by_address(address: tokyo_shinjuku_other)

      expect(postal_lookup).to eq(tokyo_shinjuku_other_postal)
    end
  end

  context "address that does not match any specific town" do
    it "correctly falls back to 以下に掲載がない場合 (if it exists)" do
      postal_lookup = JpPostalLookupSearch.search_postal_code_by_address(address: fukuoka_koge_other)

      expect(postal_lookup).to eq(fukuoka_koge_other_postal)
    end
  end
end
