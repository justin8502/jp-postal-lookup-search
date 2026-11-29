# frozen_string_literal: true

require "jp_postal_lookup_search"

RSpec.describe "postal_lookup_parts" do
  let(:postal_codes) do
    %w[
      1500001 3300802 4500002
    ]
  end

  context "with defined postal codes" do
    it "checks that lookup_address_parts_by_postal_code values are equivalent to regular lookup string" do
      postal_codes.each do |postal_code|
        address_lookup = JpPostalLookupSearch.lookup_address_by_postal_code(postal_code: postal_code)
        address_lookup_parts = JpPostalLookupSearch.lookup_address_parts_by_postal_code(postal_code: postal_code)

        expect(address_lookup).to eq(
          [
            address_lookup_parts[:pref],
            address_lookup_parts[:city],
            address_lookup_parts[:town]
          ].join("")
        )
      end
    end
  end
end
