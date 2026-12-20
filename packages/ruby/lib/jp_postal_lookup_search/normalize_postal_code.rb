# frozen_string_literal: true

# This module defines the top-level normalize_postal_code function.
module JpPostalLookupSearch
  class << self
    def normalize_postal_code(postal_code)
      Utils.normalize_postal_code(postal_code)
    end
  end
end
