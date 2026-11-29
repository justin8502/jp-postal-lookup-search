# frozen_string_literal: true

module JpPostalLookupSearch
  # This module provides util functions for other modules.
  module Utils
    class << self
      def extract_query_positional_arguments(address:)
        return [address] if address.include?(Constants::EXCLUSION_TEXT)

        match = Constants::HAS_PAREN_WITH_VALUES_COMMA.match(address)

        if match
          no_match_prefix = address[0...match.begin(0)]
          selection = match[1].split("、")
          suffix_label = extract_suffix_label(address: selection[-1])

          base = selection[0...-1].map do |select|
            no_match_prefix + select + (suffix_label || "")
          end
          base << no_match_prefix + selection[-1]

          res = []

          base.each do |generated_address|
            match = Constants::NUMBER_RANGE_REGEX.match(generated_address)

            unless match
              res << generated_address
              next
            end

            res.concat(
              generate_addresses_range(address: generated_address, match: match)
            )
          end

          return res + [strip_paren(address)]
        end

        match = Constants::NUMBER_RANGE_REGEX.match(address)
        return [strip_paren(address)] unless match

        generate_addresses_range(address: address, match: match) + [strip_paren(address)]
      end

      def extract_suffix_label(address:)
        Constants::SUFFIX_OPTIONS.each do |suffix|
          return suffix if address.include?(suffix)
        end

        nil
      end

      def generate_addresses_range(address:, match:)
        start, finish = match.captures.map(&:to_i)

        range = start..finish
        range.map do |i|
          strip_paren(address[0...match.begin(0)] + i.to_s + address[match.end(0)..])
        end
      end

      def normalize_postal_code(postal_code)
        postal_code = postal_code.unicode_normalize(:nfkc)
        postal_code = postal_code.gsub(Constants::MATCH_DASH_REGEX, "")
        postal_code.gsub(Constants::MATCH_POSTAL_SYMBOL_REGEX, "")
      end

      def normalize(address)
        address = address.unicode_normalize(:nfkc)
        address = address.gsub(Constants::MATCH_COMMA_REGEX, "、")
        address.gsub(Constants::MATCH_DASH_REGEX, "ー")
      end

      def split_postal_address(address:)
        [
          address[0, Constants::PREFECTURE_DIGITS],
          address[Constants::PREFECTURE_DIGITS..]
        ]
      end

      def strip_paren(address)
        address.gsub(Constants::STRIP_PAREN_REGEX, "")
      end

      def ichien?(key)
        key.match?(Constants::MATCH_ICHI_EN)
      end

      def search_special_notes(address:, idx:, special_notes:)
        special_notes.each do |note, query_list|
          query_list.each do |final_key|
            normalized_query = normalize(address[idx, final_key.length - note.length])

            return final_key if normalized_query + note == final_key
          end
        end
        nil
      end

      def search_ichien_other(town_map:)
        # Explicit 一円 match
        if town_map.length == 1
          key = town_map.keys.first

          return key if ichien?(key)
        end

        not_listed_below = Constants::NOT_LISTED_BELOW_TEXT

        return not_listed_below if town_map.key?(not_listed_below)

        nil
      end

      def normalize_strip_fill(address_substr:, key:)
        # Normalize -> Fix -/(/)/[0-9]
        # Strip -> Remove ()
        normalized_query = normalize(address_substr)
        stripped_query = strip_paren(normalized_query)
        normalized_key = normalize(key)
        stripped_key = strip_paren(normalized_key)

        {
          normalized_query: normalized_query,
          stripped_query: stripped_query,
          normalized_key: normalized_key,
          stripped_key: stripped_key
        }
      end

      def search_prefecture(idx:, pref_map:, address:)
        search_simple_map(idx: idx, query_map: pref_map, address: address)
      end

      def search_city(idx:, city_map:, address:)
        search_simple_map(idx: idx, query_map: city_map, address: address)
      end

      def search_town(idx:, town_map:, address:)
        special_notes = Constants::SPECIAL_NOTES.transform_values(&:dup)

        while idx < address.length
          town_map.each_key do |key|
            next if key.empty? || key[0] != address[idx]

            normalized = normalize_strip_fill(
              address_substr: address[idx, key.length],
              key: key
            )
            stripped_query = normalized[:stripped_query]
            normalized_key = normalized[:normalized_key]
            stripped_key = normalized[:stripped_key]
            special_notes = update_special_notes(
              key: key,
              special_notes: special_notes
            )

            if ichien?(stripped_key)
              idx += key.length
              return search_result(idx: idx, key: key, completed: true)
            end
            range_selection_expanded_keys = extract_query_positional_arguments(address: normalized_key)
            range_selection_expanded_keys.each do |expanded_key|
              next unless stripped_query.start_with?(expanded_key) ||
                          expanded_key.start_with?(stripped_query)

              idx += key.length
              return search_result(idx: idx, key: key, completed: true)
            end
          end
          special_note = search_special_notes(
            address: address,
            idx: idx,
            special_notes: special_notes
          )

          unless special_note.nil?
            idx += special_note.length
            return search_result(idx: idx, key: special_note, completed: true)
          end

          idx += 1
        end
        ichien_other = search_ichien_other(town_map: town_map)

        unless ichien_other.nil?
          idx += ichien_other.length
          return search_result(idx: idx, key: ichien_other, completed: true)
        end

        search_result(idx: idx)
      end

      private

      def update_special_notes(key:, special_notes:)
        updated_notes = special_notes.dup

        [Constants::BUILDINGS_AFTER_EXCLUDED, Constants::OTHER].each do |note|
          updated_notes[note] = special_notes[note] + [key] if
            key.include?(note) && !special_notes[note].include?(key)
        end

        updated_notes
      end

      def search_simple_map(idx:, query_map:, address:)
        while idx < address.length
          query_map.each_key do |key|
            next if key.empty? || key[0] != address[idx]

            normalized = normalize_strip_fill(
              address_substr: address[idx, key.length],
              key: key
            )
            stripped_query = normalized[:stripped_query]
            stripped_key = normalized[:stripped_key]

            if stripped_key.start_with?(stripped_query)
              idx += key.length
              return search_result(idx: idx, key: key, completed: false)
            end
          end

          idx += 1
        end

        search_result(idx: idx)
      end

      def search_result(idx:, key: nil, completed: false)
        {
          idx: idx,
          key: key,
          completed: completed
        }
      end
    end
  end
end
