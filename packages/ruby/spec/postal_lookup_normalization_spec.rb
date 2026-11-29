# frozen_string_literal: true

require "jp_postal_lookup_search"

RSpec.describe "postal_lookup_normalization" do
  let(:postal_codes) do
    %w[
      1500001 150-0001 １５００００１
      １５０ー０００１ 〒１５００００１
    ]
  end
  let(:base_postal_code) { "1500001" }

  context "with nonstandard postal codes" do
    it "correctly normalizes the postal code after performing a lookup + search" do
      postal_codes.each do |postal_code|
        address_lookup = JpPostalLookupSearch.lookup_address_by_postal_code(postal_code: postal_code)
        postal_lookup = JpPostalLookupSearch.search_postal_code_by_address(address: address_lookup)

        expect(postal_lookup).to eq(base_postal_code)
      end
    end
  end
end
