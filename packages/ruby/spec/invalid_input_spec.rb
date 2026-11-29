# frozen_string_literal: true

require "jp_postal_lookup_search"

RSpec.describe "invalid_input" do
  let(:invalid_postal1) { "0000000" }
  let(:invalid_postal2) { "0101010" }
  let(:invalid_address1) { "50 Hudson Yards, New York, NY 10001, United States" }
  let(:invalid_address2) { "東京都沖縄" }

  context "when searching an invalid postal code" do
    it "correctly reports lookup failed at prefecture step" do
      postal_lookup = JpPostalLookupSearch.lookup_address_by_postal_code(postal_code: invalid_postal1)

      expect(postal_lookup).to eq(JpPostalLookupSearch::Constants::PREFECTURE_NOT_FOUND)
    end
  end

  context "when searching a partially invalid postal code" do
    it "correctly reports lookup failed at city step" do
      postal_lookup = JpPostalLookupSearch.lookup_address_by_postal_code(postal_code: invalid_postal2)

      expect(postal_lookup).to eq(JpPostalLookupSearch::Constants::CITY_TOWN_NOT_FOUND)
    end
  end

  context "when searching an invalid address" do
    it "correctly reports search failed at prefecture step" do
      address_lookup = JpPostalLookupSearch.search_postal_code_by_address(address: invalid_address1)

      expect(address_lookup).to eq(JpPostalLookupSearch::Constants::SEARCH_FAILED_PREFECTURE)
    end
  end

  context "when searching a partially invalid address" do
    it "correctly reports search failed at city step" do
      address_lookup = JpPostalLookupSearch.search_postal_code_by_address(address: invalid_address2)

      expect(address_lookup).to eq(JpPostalLookupSearch::Constants::SEARCH_FAILED_CITY)
    end
  end
end
