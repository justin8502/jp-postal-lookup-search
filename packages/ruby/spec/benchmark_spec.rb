# frozen_string_literal: true

require "jp_postal_lookup_search"
require "benchmark"

RSpec.describe "benchmark" do
  let(:postal_codes) do
    %w[
      1000001 1050022 1500001 1600022 1060032
      2200011 2310011 3300802 2730005 6008001
    ]
  end

  let(:addresses) do
    [
      "東京都千代田区千代田",
      "東京都港区海岸（１、２丁目）",
      "東京都渋谷区神宮前",
      "東京都新宿区新宿",
      "東京都港区六本木（次のビルを除く）",
      "神奈川県横浜市西区高島",
      "神奈川県横浜市中区太田町",
      "埼玉県さいたま市大宮区宮町",
      "千葉県船橋市本町",
      "京都府京都市下京区真町"
    ]
  end

  def print_benchmark_tests(name, inputs, runs: 1_000, &block)
    results = []

    4.times do
      elapsed = Benchmark.realtime do
        runs.times do
          inputs.each do |input|
            block.call(input)
          end
        end
      end

      results << (runs * inputs.length) / elapsed
    end

    avg = results.sum / results.length

    puts format(
      "%<name>s: avg=%<avg>.0f, min=%<min>.0f, max=%<max>.0f calls/sec, %<avg_per_call>.3f µs/call",
      name: name,
      avg: avg,
      min: results.min,
      max: results.max,
      avg_per_call: 1_000_000 / avg
    )
  end

  context "with lookup_address_by_postal_code" do
    it "performs 10000 lookup_address_by_postal_code calls" do
      print_benchmark_tests(
        "lookup_address_by_postal_code",
        postal_codes
      ) do |postal_code|
        JpPostalLookupSearch.lookup_address_by_postal_code(postal_code)
      end
    end
  end

  context "with lookup_address_kana_by_postal_code" do
    it "performs 10000 lookup_address_kana_by_postal_code calls" do
      print_benchmark_tests(
        "lookup_address_kana_by_postal_code",
        postal_codes
      ) do |postal_code|
        JpPostalLookupSearch.lookup_address_kana_by_postal_code(postal_code)
      end
    end
  end

  context "with lookup_address_parts_by_postal_code" do
    it "performs 10000 lookup_address_parts_by_postal_code calls" do
      print_benchmark_tests(
        "lookup_address_parts_by_postal_code",
        postal_codes
      ) do |postal_code|
        JpPostalLookupSearch.lookup_address_parts_by_postal_code(postal_code)
      end
    end
  end

  context "with search_postal_code_by_address" do
    it "performs 10000 search_postal_code_by_address calls" do
      print_benchmark_tests(
        "search_postal_code_by_address",
        addresses
      ) do |address|
        JpPostalLookupSearch.search_postal_code_by_address(address)
      end
    end
  end

  context "with search_postal_code_by_address" do
    it "performs 10000 search_postal_code_by_address calls without caching" do
      JpPostalLookupSearch.cache_enabled = false
      print_benchmark_tests(
        "search_postal_code_by_address",
        addresses
      ) do |address|
        JpPostalLookupSearch.search_postal_code_by_address(address)
      end
      JpPostalLookupSearch.cache_enabled = true
    end
  end
end
