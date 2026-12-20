# frozen_string_literal: true

# This module defines the top-level search_postal_code_by_address function.
module JpPostalLookupSearch
  @cache = {}
  @cache_enabled = true

  class << self
    attr_accessor :cache_enabled

    def search_postal_code_by_address(address)
      return perform_search(address) unless cache_enabled

      cache_key = address.strip
      return @cache[cache_key] if @cache.key?(cache_key)

      @cache[cache_key] = perform_search(cache_key)
    end

    def clear_cache!
      @cache.clear
    end

    private

    def perform_search(address)
      pref_map = Data::ADDRESS_MAP
      idx = 0

      pref_result = Utils.search_prefecture(
        idx: idx,
        pref_map: pref_map,
        address: address
      )
      idx = pref_result[:idx]
      key = pref_result[:key]

      return Constants::SEARCH_FAILED_PREFECTURE if idx >= address.length || key.nil?

      city_map = pref_map[key]

      city_result = Utils.search_city(
        idx: idx,
        city_map: city_map,
        address: address
      )
      idx = city_result[:idx]
      key = city_result[:key]

      return Constants::SEARCH_FAILED_CITY if idx >= address.length || key.nil?

      town_map = city_map[key]

      town_result = Utils.search_town(
        idx: idx,
        town_map: town_map,
        address: address
      )
      key = town_result[:key]
      completed = town_result[:completed]

      return town_map[key] if completed && !key.nil?

      Constants::SEARCH_FAILED_TOWN
    end
  end
end
