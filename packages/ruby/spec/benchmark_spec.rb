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
  # print_benchmark_tests(search_postal_code_by_address, addresses)

  def print_benchmark_tests(name, inputs, runs: 1_000, &block)
    elapsed = Benchmark.realtime do
      runs.times do
        inputs.each do |input|
          block.call(input)
        end
      end
    end

    elapsed_ms_per_call = elapsed * 1_000 / (runs * inputs.length)
    puts format(
      "%<name>s: %<elapsed_ms_per_call>.6f ms/call",
      name: name,
      elapsed_ms_per_call: elapsed_ms_per_call
    )
  end

  context "lookup_address_by_postal_code" do
    it "performs 10000 lookup_address_by_postal_code calls" do
      print_benchmark_tests(
        "lookup_address_by_postal_code",
        postal_codes
      ) do |postal_code|
        JpPostalLookupSearch.lookup_address_by_postal_code(
          postal_code: postal_code
        )
      end
    end
  end

  context "lookup_address_kana_by_postal_code" do
    it "performs 10000 lookup_address_kana_by_postal_code calls" do
      print_benchmark_tests(
        "lookup_address_kana_by_postal_code",
        postal_codes
      ) do |postal_code|
        JpPostalLookupSearch.lookup_address_kana_by_postal_code(
          postal_code: postal_code
        )
      end
    end
  end

  context "lookup_address_parts_by_postal_code" do
    it "performs 10000 lookup_address_parts_by_postal_code calls" do
      print_benchmark_tests(
        "lookup_address_parts_by_postal_code",
        postal_codes
      ) do |postal_code|
        JpPostalLookupSearch.lookup_address_parts_by_postal_code(
          postal_code: postal_code
        )
      end
    end
  end

  context "search_postal_code_by_address" do
    it "performs 10000 search_postal_code_by_address calls" do
      print_benchmark_tests(
        "search_postal_code_by_address",
        addresses
      ) do |address|
        JpPostalLookupSearch.search_postal_code_by_address(
          address: address
        )
      end
    end
  end
end
