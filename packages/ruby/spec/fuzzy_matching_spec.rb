# frozen_string_literal: true

require "jp_postal_lookup_search"

RSpec.describe "fuzzy_matching" do
  # テキスト正規化
  # 東京都港区赤坂（次のビルを除く）
  let(:tokyo_text_variance) do
    %w[
      東京都港区赤坂1丁目10
      東京都港区赤坂１丁目ー１０-５
      東京都港区赤坂1丁目10-5藤田ビル
    ]
  end
  let(:tokyo_text_variance_postal) { "1070052" }
  # 丁目マッチング
  # 宮崎県日南市吾田東（５～１１丁目）
  let(:miyazaki_nichinan_agatahigashi_chome) do
    %w[
      宮崎県日南市吾田東５丁目
      宮崎県日南市吾田東６丁目
      宮崎県日南市吾田東７丁目ー１ー２
    ]
  end
  let(:miyazaki_nichinan_agatahigashi_postal) { "8892541" }
  # 北海道札幌市中央区北一条西（１～１９丁目）
  let(:hokkaido_chome) do
    %w[
      北海道札幌市中央区北一条西９丁目
      北海道札幌市中央区北一条西１4丁目
      北海道札幌市中央区北一条西１９丁目
    ]
  end
  let(:hokkaido_postal) { "0600001" }

  context "with various tokyo address text formats" do
    it "checks consistent search behavior" do
      tokyo_text_variance.each do |tokyo_address|
        postal_lookup = JpPostalLookupSearch.search_postal_code_by_address(address: tokyo_address)

        expect(postal_lookup).to eq(tokyo_text_variance_postal)
      end
    end
  end

  context "with miyazaki nichinan agatahigashi addresses with different chome but same postal code" do
    it "correctly matches to the same address" do
      miyazaki_nichinan_agatahigashi_chome.each do |miyazaki_address|
        postal_lookup = JpPostalLookupSearch.search_postal_code_by_address(address: miyazaki_address)

        expect(postal_lookup).to eq(miyazaki_nichinan_agatahigashi_postal)
      end
    end
  end

  context "with hokkaido addresses with different chome but same postal code" do
    it "correctly matches to the same address" do
      hokkaido_chome.each do |hokkaido_address|
        postal_lookup = JpPostalLookupSearch.search_postal_code_by_address(address: hokkaido_address)

        expect(postal_lookup).to eq(hokkaido_postal)
      end
    end
  end
end
