# frozen_string_literal: true

# This module defines the top-level lookup_address_by_postal_code function.
module JpPostalLookupSearch
  class << self
    def lookup_address_by_postal_code(postal_code:)
      postal_code = Utils.normalize_postal_code(postal_code)
      prefecture_code, city_town_code = Utils.split_postal_address(address: postal_code)
      prefecture_data = Data::POSTAL_CODE_MAP[prefecture_code]

      return Constants::PREFECTURE_NOT_FOUND if prefecture_data.nil?

      raw_pref = prefecture_data["prefecture"]
      raw_city_town = prefecture_data[city_town_code]

      return Constants::CITY_TOWN_NOT_FOUND if raw_pref.nil? || raw_city_town.nil?

      pref, = raw_pref.split("|")
      city, town, = raw_city_town.split("|")

      pref + city + town
    end
  end
end
