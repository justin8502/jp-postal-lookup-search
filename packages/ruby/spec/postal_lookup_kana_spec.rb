# frozen_string_literal: true

require "jp_postal_lookup_search"

RSpec.describe "postal_lookup_kana" do
  let(:postal_codes) do
    %w[
      1500001 3300802 2730005
    ]
  end
  let(:lookup_kana) do
    %w[
      ﾄｳｷｮｳﾄｼﾌﾞﾔｸｼﾞﾝｸﾞｳﾏｴ
      ｻｲﾀﾏｹﾝｻｲﾀﾏｼｵｵﾐﾔｸﾐﾔﾁｮｳ
      ﾁﾊﾞｹﾝﾌﾅﾊﾞｼｼﾎﾝﾁｮｳ
    ]
  end

  context "with defined postal codes" do
    it "checks that lookup_address_kana_by_postal_code generates correct kana string" do
      postal_codes.each_with_index do |postal_code, idx|
        address_lookup_kana = JpPostalLookupSearch.lookup_address_kana_by_postal_code(postal_code: postal_code)

        expect(address_lookup_kana).to eq(lookup_kana[idx])
      end
    end
  end
end
