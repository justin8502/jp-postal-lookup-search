# frozen_string_literal: true

# This module defines the top-level normalize_address function.
module JpPostalLookupSearch
  class << self
    def normalize_address(address)
      Utils.normalize_address(address)
    end
  end
end
