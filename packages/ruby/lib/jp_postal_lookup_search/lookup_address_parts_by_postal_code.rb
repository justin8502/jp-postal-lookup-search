# frozen_string_literal: true

# This module defines the top-level lookup_address_parts_by_postal_code function.
module JpPostalLookupSearch
  class << self
    def lookup_address_parts_by_postal_code(postal_code:)
      address_parts = {
        pref: "",
        city: "",
        town: "",
        pref_kana: "",
        city_kana: "",
        town_kana: ""
      }
      postal_code = Utils.normalize_postal_code(postal_code)
      prefecture_code, city_town_code = Utils.split_postal_address(address: postal_code)
      prefecture_data = Data::POSTAL_CODE_MAP[prefecture_code]

      return address_parts if prefecture_data.nil?

      raw_pref = prefecture_data["prefecture"]

      return address_parts if raw_pref.nil?

      pref, pref_kana = raw_pref.split("|")
      address_parts[:pref] = pref
      address_parts[:pref_kana] = pref_kana

      raw_city_town = prefecture_data[city_town_code]

      return address_parts if raw_city_town.nil?

      city, town, city_kana, town_kana = raw_city_town.split("|")
      address_parts[:city] = city
      address_parts[:town] = town
      address_parts[:city_kana] = city_kana
      address_parts[:town_kana] = town_kana

      address_parts
    end
  end
end
