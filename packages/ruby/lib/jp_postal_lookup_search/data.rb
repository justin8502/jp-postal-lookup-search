# frozen_string_literal: true

require "json"

module JpPostalLookupSearch
  # Handles loading and validating the prebuilt JSON files.
  module Data
    class << self
      def load_postal_code_map
        freeze_nested_objects(
          validate_postal_code_map(
            JSON.parse(
              File.read(
                File.join(__dir__, "data/postal_code_lookup.json"),
                encoding: "UTF-8"
              )
            )
          )
        )
      end

      def load_address_map
        freeze_nested_objects(
          validate_address_map(
            JSON.parse(
              File.read(
                File.join(__dir__, "data/address_lookup.json"),
                encoding: "UTF-8"
              )
            )
          )
        )
      end

      private

      def validate_address_map(data)
        result = as_hash(data)

        result.each do |pref, cities|
          raise ArgumentError, "Invalid prefecture: #{pref}" unless pref.is_a?(String)

          as_hash(cities).each do |city, towns|
            raise ArgumentError, "Invalid city: #{city}" unless city.is_a?(String)

            as_hash(towns).each do |town, postal_code|
              raise ArgumentError, "Invalid town: #{town}" unless town.is_a?(String) && postal_code.is_a?(String)
            end
          end
        end

        result
      end

      def validate_postal_code_map(data)
        result = as_hash(data)

        result.each do |pref_code, city_town_code|
          raise ArgumentError, "Invalid prefix: #{pref_code}" unless pref_code.is_a?(String)

          entries = as_hash(city_town_code)

          raise ArgumentError, "Missing prefecture: #{pref_code}" unless entries["prefecture"].is_a?(String)

          unless entries.all? { |key, value| key.is_a?(String) && value.is_a?(String) }
            raise ArgumentError, "Invalid entries: #{pref_code}"
          end
        end

        result
      end

      def as_hash(data)
        raise ArgumentError, "Expected a Hash" unless data.is_a?(Hash)

        data
      end

      def freeze_nested_objects(object)
        case object
        when Hash
          object.each do |key, value|
            freeze_nested_objects(key)
            freeze_nested_objects(value)
          end
        when Array
          object.each { |item| freeze_nested_objects(item) }
        end

        object.freeze
      end
    end

    POSTAL_CODE_MAP = load_postal_code_map
    ADDRESS_MAP = load_address_map
  end
end
