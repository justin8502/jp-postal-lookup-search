# frozen_string_literal: true

require "jp_postal_lookup_search"

PostalAddress = JpPostalLookupSearch::PostalAddress

RSpec.describe JpPostalLookupSearch::PostalAddress do
  describe "#initialize" do
    context "with a postal code" do
      let(:address) { PostalAddress.new("6008001") }

      it "loads internal fields" do
        expect(address.address).to eq("京都府京都市下京区真町")
        expect(address.pref).to eq("京都府")
        expect(address.city).to eq("京都市下京区")
        expect(address.town).to eq("真町")
      end

      it "loads kana" do
        expect(address.kana).to eq("ｷｮｳﾄﾌｷｮｳﾄｼｼﾓｷﾞｮｳｸｼﾝﾁｮｳ")
      end
    end

    context "with an address" do
      let(:address) { PostalAddress.new("埼玉県さいたま市大宮区宮町") }

      it "resolves the postal code from an address" do
        expect(address.postal_code).to eq("3300802")
      end

      it "loads internal fields" do
        expect(address.pref).to eq("埼玉県")
        expect(address.city).to eq("さいたま市大宮区")
        expect(address.town).to eq("宮町")
      end

      it "loads kana" do
        expect(address.kana).to eq("ｻｲﾀﾏｹﾝｻｲﾀﾏｼｵｵﾐﾔｸﾐﾔﾁｮｳ")
      end
    end

    context "with custom fields" do
      let(:address) do
        PostalAddress.new(
          "1020075",
          {
            street: "6-16",
            building: "二松学舎大学 九段1・2号館",
            street_kana: "6-16ﾆｼｮｳｶﾞｸｼｬﾀﾞｲｶﾞｸ",
            building_kana: "ｸﾀﾞﾝ1･2ｺﾞｳｶﾝ"
          }
        )
      end

      it "initializes with custom fields" do
        expect(address.address).to eq(
          "東京都千代田区三番町6-16二松学舎大学 九段1・2号館"
        )
      end

      it "initializes custom kana fields" do
        expect(address.kana).to eq(
          "ﾄｳｷｮｳﾄﾁﾖﾀﾞｸｻﾝﾊﾞﾝﾁｮｳ6-16ﾆｼｮｳｶﾞｸｼｬﾀﾞｲｶﾞｸｸﾀﾞﾝ1･2ｺﾞｳｶﾝ"
        )
      end
    end

    context "with custom kana values" do
      let(:address) do
        PostalAddress.new(
          "1110032",
          {
            pref_kana: "Tokyo-To ",
            city_kana: "Taito-Ku ",
            town_kana: "Asakusa ",
            street_kana: "2 Chome-3-1"
          }
        )
      end

      it "outputs the expected address from postal code" do
        expect(address.address).to eq("東京都台東区浅草")
      end

      it "outputs updated kana address from custom values" do
        expect(address.kana).to eq("Tokyo-To Taito-Ku Asakusa 2 Chome-3-1")
      end
    end

    context "with chome notation" do
      let(:address) do
        PostalAddress.new("北海道札幌市中央区北一条西９丁目")
      end

      it "resolves the address" do
        expect(address.address).to eq("北海道札幌市中央区北一条西（１～１９丁目）")
      end

      it "resolves the kana" do
        expect(address.kana).to eq("ﾎｯｶｲﾄﾞｳｻｯﾎﾟﾛｼﾁｭｳｵｳｸｷﾀ1ｼﾞｮｳﾆｼ(1-19ﾁｮｳﾒ)")
      end
    end
  end

  describe "#address" do
    it "generates address value from pref/city/town fields" do
      address = PostalAddress.new("6008001")

      expect(address.address).to eq("京都府京都市下京区真町")
    end
  end

  describe "#kana" do
    it "generates kana value from pref/city/town fields" do
      address = PostalAddress.new("6008001")

      expect(address.kana).to eq("ｷｮｳﾄﾌｷｮｳﾄｼｼﾓｷﾞｮｳｸｼﾝﾁｮｳ")
    end
  end

  describe "#update" do
    let(:address) { PostalAddress.new("6008001") }

    it "updates town value" do
      address.update({ town: "○○町" })

      expect(address.town).to eq("○○町")
    end

    it "updates kana town value" do
      address.update({ town_kana: "ﾏﾁ" })

      expect(address.town_kana).to eq("ﾏﾁ")
    end

    it "preserves existing values when supplied values are empty" do
      original_pref = address.pref

      address.update({ pref: "" })

      expect(address.pref).to eq(original_pref)
    end
  end

  describe "#update_custom" do
    let(:address) { PostalAddress.new("1050022") }

    it "overrides address and kana components" do
      address.update_custom(
        {
          pref: "京都",
          city: "府八幡市",
          pref_kana: "ｷｮｳﾄ",
          city_kana: "ﾌﾔﾜﾀｼ"
        }
      )

      expect(address.address).to eq("京都府八幡市海岸（１、２丁目）")
      expect(address.kana).to eq("ｷｮｳﾄﾌﾔﾜﾀｼｶｲｶﾞﾝ(1､2ﾁｮｳﾒ)")
    end

    it "clears custom values when called with empty hash" do
      address.update_custom({ pref: "京都" })
      address.update_custom({})

      expect(address.address).to eq("東京都港区海岸（１、２丁目）")
      expect(address.kana).to eq("ﾄｳｷｮｳﾄﾐﾅﾄｸｶｲｶﾞﾝ(1､2ﾁｮｳﾒ)")
    end
  end

  describe "#reload" do
    it "reloads from the postal code" do
      address = PostalAddress.new("6008001")

      address.update({ town: "変更町" })
      address.reload

      expect(address.address).to eq("京都府京都市下京区真町")
    end

    it "preserves custom values by default" do
      address = PostalAddress.new(
        "1110032",
        { pref_kana: "Tokyo-To " }
      )

      address.reload

      expect(address.kana).to start_with("Tokyo-To ")
    end

    it "clears custom values when keep_custom is false" do
      address = PostalAddress.new(
        "1110032",
        { pref_kana: "Tokyo-To " }
      )

      address.reload(keep_custom: false)

      expect(address.kana).to start_with("ﾄｳｷｮｳﾄ")
    end
  end

  describe "#load_from_address" do
    it "loads an address" do
      address = PostalAddress.new
      address.load_from_address("埼玉県さいたま市大宮区宮町")

      expect(address.postal_code).to eq("3300802")
      expect(address.address).to eq("埼玉県さいたま市大宮区宮町")
    end

    it "clears custom values when keep_custom is false" do
      address = PostalAddress.new(
        "1110032",
        { pref_kana: "Tokyo-To " }
      )

      address.load_from_address("埼玉県さいたま市大宮区宮町", keep_custom: false)

      expect(address.kana).to start_with("ｻｲﾀﾏｹﾝ")
    end
  end

  describe "#load_from_postal_code" do
    let(:address) { PostalAddress.new("6008001") }

    it "loads a valid postal code" do
      address.load_from_postal_code("1050022")

      expect(address.address).to eq("東京都港区海岸（１、２丁目）")
    end

    it "does nothing for an invalid postal code" do
      original_address = address.address

      address.load_from_postal_code("invalid")

      expect(address.address).to eq(original_address)
    end
  end

  describe "#strict_equal?" do
    it "returns true when postal code and compared components match" do
      address1 = PostalAddress.new("6008001")
      address2 = PostalAddress.new("6008001")

      expect(address1.strict_equal?(address2)).to be(true)
    end

    it "returns false when a compared component differs" do
      address1 = PostalAddress.new("6008001")
      address2 = PostalAddress.new("6008001")
      address2.update({ town: "別の町" })

      expect(address1.strict_equal?(address2)).to be(false)
    end
  end

  describe "#==" do
    it "compares postal codes" do
      address1 = PostalAddress.new("6008001")
      address2 = PostalAddress.new("6008001")

      expect(address1).to eq(address2)
    end

    it "returns false for different postal codes" do
      address1 = PostalAddress.new("6008001")
      address2 = PostalAddress.new("1050022")

      expect(address1).not_to eq(address2)
    end

    it "returns false when compared with another object type" do
      address = PostalAddress.new("6008001")

      expect(address == "6008001").to be(false)
    end
  end

  describe "partially invalid postal codes" do
    it "preserves street and building when reloading" do
      address = PostalAddress.new(
        "1059999",
        {
          street: "何",
          building: "小島ビル"
        }
      )

      address.load_from_postal_code("9990232")
      address.reload

      expect(address.address).to eq("山形県何小島ビル")
      expect(address.kana).to eq("ﾔﾏｶﾞﾀｹﾝ")
    end
  end
end
