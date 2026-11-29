# frozen_string_literal: true

module JpPostalLookupSearch
  # This module defines the PostalAddress class.
  class PostalAddress
    attr_accessor :pref, :city, :town, :street, :building,
                  :pref_kana, :city_kana, :town_kana,
                  :street_kana, :building_kana
    attr_reader :postal_code

    def initialize(value = "", custom = nil)
      set_default_values

      init_from_value(value) unless value.empty?

      # Custom acts as a mask, but does not change the underlying properties.
      # This allows custom to be manipulated independently from the loaded data.
      @custom = custom
    end

    def kana
      return pref_kana + city_kana + town_kana + street_kana + building_kana unless @custom

      (@custom[:pref_kana] || pref_kana) +
        (@custom[:city_kana] || city_kana) +
        (@custom[:town_kana] || town_kana) +
        (@custom[:street_kana] || street_kana) +
        (@custom[:building_kana] || building_kana)
    end

    def address
      return pref + city + town + street + building unless @custom

      (@custom[:pref] || pref) +
        (@custom[:city] || city) +
        (@custom[:town] || town) +
        (@custom[:street] || street) +
        (@custom[:building] || building)
    end

    def update(values)
      self.pref = values[:pref] unless values[:pref].nil? || values[:pref].empty?
      self.city = values[:city] unless values[:city].nil? || values[:city].empty?
      self.town = values[:town] unless values[:town].nil? || values[:town].empty?
      self.street = values[:street] unless values[:street].nil? || values[:street].empty?
      self.building = values[:building] unless values[:building].nil? || values[:building].empty?

      self.pref_kana = values[:pref_kana] unless values[:pref_kana].nil? || values[:pref_kana].empty?
      self.city_kana = values[:city_kana] unless values[:city_kana].nil? || values[:city_kana].empty?
      self.town_kana = values[:town_kana] unless values[:town_kana].nil? || values[:town_kana].empty?
      self.street_kana = values[:street_kana] unless values[:street_kana].nil? || values[:street_kana].empty?
      self.building_kana = values[:building_kana] unless values[:building_kana].nil? || values[:building_kana].empty?
    end

    def update_custom(custom)
      keys = %i[
        pref city town street building
        pref_kana city_kana town_kana street_kana building_kana
      ]

      @custom = custom.each_with_object({}) do |(key, value), result|
        key = key.to_sym
        result[key] = value if keys.include?(key) && value && !value.empty?
      end
    end

    def reload(keep_custom: true)
      normalized_address = Utils.normalize_postal_code(postal_code)

      if normalized_address.match?(Constants::MATCH_7_DIGITS)
        init_from_postal_code(normalized_address)
      else
        init_from_address(pref + city + town)
      end

      update_custom({}) unless keep_custom
    end

    def load_from_address(address, keep_custom: true)
      init_from_address(address)
      update_custom({}) unless keep_custom
    end

    def load_from_postal_code(postal_code, keep_custom: true)
      normalized_address = Utils.normalize_postal_code(postal_code)

      return unless normalized_address.match?(Constants::MATCH_7_DIGITS)

      init_from_postal_code(normalized_address)
      update_custom({}) unless keep_custom
    end

    def strict_equal?(address)
      postal_code == address.postal_code &&
        pref == address.pref &&
        city == address.city &&
        town == address.town &&
        pref_kana == address.pref_kana &&
        city_kana == address.city_kana &&
        town_kana == address.town_kana
    end

    def ==(other)
      return false unless other.is_a?(PostalAddress)

      postal_code == other.postal_code
    end

    private

    def set_default_values
      @postal_code = ""

      self.pref = ""
      self.city = ""
      self.town = ""
      self.street = ""
      self.building = ""

      self.pref_kana = ""
      self.city_kana = ""
      self.town_kana = ""
      self.street_kana = ""
      self.building_kana = ""
    end

    def init_from_value(value)
      normalized_address = Utils.normalize_postal_code(value)

      if normalized_address.match?(Constants::MATCH_7_DIGITS)
        init_from_postal_code(normalized_address)
      else
        init_from_address(value)
      end
    end

    def init_from_postal_code(postal_code)
      set_default_values
      @postal_code = postal_code

      prefecture_code, city_town_code = Utils.split_postal_address(address: postal_code)

      prefecture_data = Data::POSTAL_CODE_MAP[prefecture_code]

      return if prefecture_data.nil?

      raw_pref = prefecture_data["prefecture"] || ""
      self.pref, self.pref_kana = raw_pref.split("|")
      self.pref ||= ""
      self.pref_kana ||= ""

      raw_city_town = prefecture_data[city_town_code] || ""
      self.city, self.town, self.city_kana, self.town_kana =
        raw_city_town.split("|")
      self.city ||= ""
      self.town ||= ""
      self.city_kana ||= ""
      self.town_kana ||= ""
    rescue StandardError => e
      warn "郵便番号の該当住所を検索できません： #{postal_code}: #{e}"
    end

    def init_from_address(address)
      pref_map = Data::ADDRESS_MAP
      idx = 0

      pref_result = Utils.search_prefecture(
        idx: idx,
        pref_map: pref_map,
        address: address
      )
      idx = pref_result[:idx]
      key = pref_result[:key]

      if idx >= address.length || key.nil?
        warn Constants::SEARCH_FAILED_PREFECTURE
        return
      end

      city_map = pref_map[key]

      city_result = Utils.search_city(
        idx: idx,
        city_map: city_map,
        address: address
      )
      idx = city_result[:idx]
      key = city_result[:key]

      if idx >= address.length || key.nil?
        warn Constants::SEARCH_FAILED_CITY
        return
      end

      town_map = city_map[key]

      town_result = Utils.search_town(
        idx: idx,
        town_map: town_map,
        address: address
      )
      key = town_result[:key]
      completed = town_result[:completed]

      if completed && key
        init_from_postal_code(town_map[key])
        return
      end

      warn Constants::SEARCH_FAILED_TOWN
    end
  end
end
