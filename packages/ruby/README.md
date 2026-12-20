# JP Postal Lookup Search
[![gem Version](https://badge.fury.io/rb/jp-postal-lookup-search.svg)](https://rubygems.org/gems/jp-postal-lookup-search)
![CI/CD](https://github.com/justin8502/jp-postal-lookup-search/actions/workflows/ci-ruby.yml/badge.svg)

※日本語版が続きます

A project that allows lookups/searches based on japanese addresses and postal codes. 
Functionality and dataset is built around the official Japan Post ken_all dataset. 

Supports partial/incomplete matching, local overrides (see usage). 

Example:
```rb
require "jp_postal_lookup_search"

...

JpPostalLookupSearch.lookup_address_by_postal_code("6500021")
# "兵庫県神戸市中央区三宮町"
JpPostalLookupSearch.search_postal_code_by_address("兵庫県神戸市中央区三宮町")
# "6500021"

JpPostalLookupSearch.lookup_address_by_postal_code("0600001")
# "北海道札幌市中央区北一条西（１～１９丁目）"
JpPostalLookupSearch.search_postal_code_by_address("北海道札幌市中央区北一条西９丁目")
# "0600001"
```

---

このプロジェクトでは、郵便番号から住所を検索したり、住所から郵便番号を検索したりできます。
日本郵便の公式サイトで公開されている郵便番号データ（KEN_ALL）を使用しています。

部分一致・不完全な住所での検索や、ローカルでの上書き設定にも対応しています（Usageを参照）。

例：
```rb
```

## Methods

| Method / 関数 | Description / 説明 | Example / 例 | Avg calls per sec / 平均（回/秒） | Avg µs per call / 平均（µs/回） |
|---|---|---|---:|---:|
| `lookup_address_by_postal_code(postal_code)` | Looks up address associated with postal code / 郵便番号から住所を検索します。 | `JpPostalLookupSearch.lookup_address_by_postal_code("6500021")` | ~230,000 | ~4.309 |
| `lookup_address_parts_by_postal_code(postal_code)` | Looks up address associated with postal code and returns object with properties / 郵便番号から住所を検索します。 | `JpPostalLookupSearch.lookup_address_parts_by_postal_code("6500021")` | ~230,000 | ~4.388 |
| `lookup_address_kana_by_postal_code(postal_code)` | Looks up address (in kana) associated with postal code / 郵便番号から住所のカナ表記を検索します。 | `JpPostalLookupSearch.lookup_address_kana_by_postal_code("6500021")` | ~220,000 | ~4.480 |
| `search_postal_code_by_address(address)` cached | Matches address to a postal code, with caching / 住所から郵便番号を検索します。（キャッシュ有効） | `JpPostalLookupSearch.search_postal_code_by_address("兵庫県神戸市中央区三宮町")` | ~1,859,800 | ~0.538 |
| `search_postal_code_by_address(address)` | Matches address to a postal code / 住所から郵便番号を検索します。 | `JpPostalLookupSearch.search_postal_code_by_address("兵庫県神戸市中央区三宮町")` | ~1,600 | ~619.101 |

## Usage

Installation
```
gem install jp_postal_lookup_search
```
Importing methods & PostalAddress class
```rb
require "jp_postal_lookup_search"
```

Use the following methods to normalize postal codes and addresses.
```rb
JpPostalLookupSearch.normalize_postal_code("〒150-0001")
# 1500001
JpPostalLookupSearch.normalize_address("東京都港区赤坂1丁目10-5")
# 東京都港区赤坂1丁目10ー5
```
In addition to the packaged methods, this package also exposes a PostalAddress class 
that can be used to manage prefecture/city/town information. 

```rb
sample_location = JpPostalLookupSearch::PostalAddress.new("6008001")
# 京都府京都市下京区真町
sample_location.update_custom(
  {
    pref: "東京都",
    pref_kana: "ﾄｳｷｮｳﾄ",
  }
)
sample_location.address
# 東京都京都市下京区真町
```

Initialization takes in both postal code and address, and you can pass custom attributes directly during initialization.

```rb
sample_location = JpPostalLookupSearch::PostalAddress.new("6008001")
sample_location = JpPostalLookupSearch::PostalAddress.new("埼玉県さいたま市大宮区宮町")
# custom
sample_location = JpPostalLookupSearch::PostalAddress.new("1020075",
  {
    street: "6-16",
    building: "二松学舎大学 九段1・2号館",
    street_kana: "6-16ﾆｼｮｳｶﾞｸｼｬﾀﾞｲｶﾞｸ",
    building_kana: "ｸﾀﾞﾝ1･2ｺﾞｳｶﾝ"
  }
)
```

You could even overwrite the kana fields with english:

```rb
location_en_kana = JpPostalLookupSearch::PostalAddress.new("1110032", 
  {
    pref_kana: "Tokyo-To ",
    city_kana: "Taito-Ku ",
    town_kana: "Asakusa ",
    street_kana: "2 Chome-3-1"
  }
)
location_en_kana.kana
# Tokyo-To Taito-Ku Asakusa 2 Chome-3-1
```

---

インストール
```
gem install jp_postal_lookup_search
```
関数および PostalAddress クラスのインポート
```rb
require "jp_postal_lookup_search"
```

郵便番号と住所の正規化には、以下のメソッドを使用できます。
```rb
JpPostalLookupSearch.normalize_postal_code("〒150-0001")
# 1500001
JpPostalLookupSearch.normalize_address("東京都港区赤坂1丁目10-5")
# 東京都港区赤坂1丁目10ー5
```

メソッドに加えて、PostalAddressで都道府県・市区町村・町域など情報を取得・調整できます。

```rb
sample_location = JpPostalLookupSearch::PostalAddress.new("6008001")
# 京都府京都市下京区真町
sample_location.update_custom(
  {
    pref: "東京都",
    pref_kana: "ﾄｳｷｮｳﾄ",
  }
)
sample_location.address
```

郵便番号および住所から初期化できます。また、カスタム項目（都道府県・市区町村・町域など）を指定して初期化することも可能です。

```rb
sample_location = JpPostalLookupSearch::PostalAddress.new("6008001")
sample_location = JpPostalLookupSearch::PostalAddress.new("埼玉県さいたま市大宮区宮町")
# custom
sample_location = JpPostalLookupSearch::PostalAddress.new("1020075",
  {
    street: "6-16",
    building: "二松学舎大学 九段1・2号館",
    street_kana: "6-16ﾆｼｮｳｶﾞｸｼｬﾀﾞｲｶﾞｸ",
    building_kana: "ｸﾀﾞﾝ1･2ｺﾞｳｶﾝ"
  }
)
```

カナのプロパティを英語で上書きしてしまってもいいですよ。

```rb
location_en_kana = JpPostalLookupSearch::PostalAddress.new("1110032", 
  {
    pref_kana: "Tokyo-To ",
    city_kana: "Taito-Ku ",
    town_kana: "Asakusa ",
    street_kana: "2 Chome-3-1"
  }
)
location_en_kana.kana
# Tokyo-To Taito-Ku Asakusa 2 Chome-3-1
```

## Development

The development of this project is guided by 4 principles:
1. No callbacks. Everything should be synchronous
2. Reduce/Eliminate external dependencies
3. Emphasize usability, performance, extensibility
4. Keep static files small in size

---

このプロジェクトの実装中心点は以下になります：
1. コールバック関数厳禁
2. 依存パッケージなし
3. 使いやすさ・拡張性・処理速度を重視
4. 必要ファイル量減少

## Future Goals

EN Translations, Github Actions Automatic Update/Build