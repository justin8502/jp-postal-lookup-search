# frozen_string_literal: true

require "jp_postal_lookup_search"

RSpec.describe "bulk_lookup" do
  let(:postal_codes) do
    %w[
      1000001 1050022 1500001 1600022 1060032
      2200011 2310011 3300802 2730005 6008001
      6048006 5300001 5420081 6500021 4600008
      4500002 8100001 7300031 9800021 0600001
      9000015
    ]
  end

  context "with 21 postal addresses" do
    it "checks consistent lookup + search behavior" do
      postal_codes.each do |postal_code|
        address_lookup = JpPostalLookupSearch.lookup_address_by_postal_code(postal_code: postal_code)
        postal_lookup = JpPostalLookupSearch.search_postal_code_by_address(address: address_lookup)

        expect(postal_code).to eq(postal_lookup)
      end
    end
  end
end
