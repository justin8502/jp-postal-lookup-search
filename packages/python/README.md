# JP Postal Lookup Search
[![PyPI version](https://img.shields.io/pypi/v/jp-postal-lookup-search)](https://pypi.org/project/jp-postal-lookup-search/)
![CI/CD](https://github.com/justin8502/jp-postal-lookup-search/actions/workflows/ci-python.yml/badge.svg)

※日本語版が続きます

A project that allows lookups/searches based on japanese addresses and postal codes. 
Functionality and dataset is built around the official Japan Post ken_all dataset. 

Supports partial/incomplete matching, local overrides (see usage). 

Example:
```py
from jp_postal_lookup_search import (
  lookup_address_by_postal_code,
  search_postal_code_by_address,
)

...

lookup_address_by_postal_code("6500021")
# "兵庫県神戸市中央区三宮町"
search_postal_code_by_address("兵庫県神戸市中央区三宮町")
# "6500021"

lookup_address_by_postal_code("0600001")
# "北海道札幌市中央区北一条西（１～１９丁目）"
search_postal_code_by_address("北海道札幌市中央区北一条西９丁目")
# "0600001"
```

---

このプロジェクトでは、郵便番号から住所を検索したり、住所から郵便番号を検索したりできます。
日本郵便の公式サイトで公開されている郵便番号データ（KEN_ALL）を使用しています。

部分一致・不完全な住所での検索や、ローカルでの上書き設定にも対応しています（Usageを参照）。

例：
```py
from jp_postal_lookup_search import (
  lookup_address_by_postal_code,
  search_postal_code_by_address,
)

...

lookup_address_by_postal_code("6500021")
# "兵庫県神戸市中央区三宮町"
search_postal_code_by_address("兵庫県神戸市中央区三宮町")
# "6500021"

lookup_address_by_postal_code("0600001")
# "北海道札幌市中央区北一条西（１～１９丁目）"
search_postal_code_by_address("北海道札幌市中央区北一条西９丁目")
# "0600001"
```

## Methods

| Method / 関数 | Description / 説明 | Example / 例 | Avg calls per sec / 平均（回/秒） | Avg µs per call / 平均（µs/回） |
|---|---|---|---:|---:|
| `lookup_address_by_postal_code(postal_code)` | Looks up address associated with postal code / 郵便番号から住所を検索します。 | `lookup_address_by_postal_code("6500021")` | ~560,000 | ~1.863 |
| `lookup_address_parts_by_postal_code(postal_code)` | Looks up address associated with postal code and returns object with properties / 郵便番号から住所を検索します。 | `lookup_address_parts_by_postal_code("6500021")` | ~500,000 | ~2.014 |
| `lookup_address_kana_by_postal_code(postal_code)` | Looks up address (in kana) associated with postal code / 郵便番号から住所のカナ表記を検索します。 | `lookup_address_kana_by_postal_code("6500021")` | ~560,000 | ~1.788 |
| `search_postal_code_by_address(address)` cached | Matches address to a postal code, with caching / 住所から郵便番号を検索します。（キャッシュ有効） | `search_postal_code_by_address("兵庫県神戸市中央区三宮町")` | ~18,000,000 | ~0.054 |
| `search_postal_code_by_address(address)` | Matches address to a postal code / 住所から郵便番号を検索します。 | `search_postal_code_by_address("兵庫県神戸市中央区三宮町")` | ~3,100 | ~349.097 |

## Usage

Installation
```
pip install jp-postal-lookup-search
```
Importing methods & PostalAddress class
```py
from jp_postal_lookup_search import (
  lookup_address_by_postal_code,
  lookup_address_parts_by_postal_code,
  lookup_address_kana_by_postal_code,
  search_postal_code_by_address,
  normalize_address,
  normalize_postal_code,
  PostalAddress,
)
```

Use the following methods to normalize postal codes and addresses.
```py
normalize_postal_code("〒150-0001")
# 1500001
normalize_address("東京都港区赤坂1丁目10-5")
# 東京都港区赤坂1丁目10ー5
```

In addition to the packaged methods, this package also exposes a PostalAddress class 
that can be used to manage prefecture/city/town information. 

```py
sample_location = PostalAddress("6008001")
# 京都府京都市下京区真町
sample_location.update_custom(
  {
    "pref": "東京都",
    "pref_kana": "ﾄｳｷｮｳﾄ",
  }
)
sample_location.address
# 東京都京都市下京区真町
```

Initialization takes in both postal code and address, and you can pass custom attributes directly during initialization.

```py
sample_location = PostalAddress("6008001")
sample_location = PostalAddress("埼玉県さいたま市大宮区宮町")
# custom
sample_location = PostalAddress("1020075",
  {
    "street": "6-16",
    "building": "二松学舎大学 九段1・2号館",
    "street_kana": "6-16ﾆｼｮｳｶﾞｸｼｬﾀﾞｲｶﾞｸ",
    "building_kana": "ｸﾀﾞﾝ1･2ｺﾞｳｶﾝ"
  }
)
```

You could even overwrite the kana fields with english:

```py
location_en_kana = PostalAddress("1110032", 
  {
    "pref_kana": "Tokyo-To ",
    "city_kana": "Taito-Ku ",
    "town_kana": "Asakusa ",
    "street_kana": "2 Chome-3-1"
  }
)
location_en_kana.kana
# Tokyo-To Taito-Ku Asakusa 2 Chome-3-1
```

---

インストール
```
pip install jp-postal-lookup-search
```
関数および PostalAddress クラスのインポート
```py
from jp_postal_lookup_search import (
  lookup_address_by_postal_code,
  lookup_address_parts_by_postal_code,
  lookup_address_kana_by_postal_code,
  search_postal_code_by_address,
  PostalAddress,
)
```

郵便番号と住所の正規化には、以下のメソッドを使用できます。
```py
normalize_postal_code("〒150-0001")
# 1500001
normalize_address("東京都港区赤坂1丁目10-5")
# 東京都港区赤坂1丁目10ー5
```

メソッドに加えて、PostalAddressで都道府県・市区町村・町域など情報を取得・調整できます。

```py
sample_location = PostalAddress("6008001")
# 京都府京都市下京区真町
sample_location.update_custom(
  {
    "pref": "東京都",
    "pref_kana": "ﾄｳｷｮｳﾄ",
  }
)
sample_location.address
# 東京都京都市下京区真町
```

郵便番号および住所から初期化できます。また、カスタム項目（都道府県・市区町村・町域など）を指定して初期化することも可能です。

```py
sample_location = PostalAddress("6008001")
sample_location = PostalAddress("埼玉県さいたま市大宮区宮町")
# カスタム
sample_location = PostalAddress("1020075",
  {
    "street": "6-16",
    "building": "二松学舎大学 九段1・2号館",
    "street_kana": "6-16ﾆｼｮｳｶﾞｸｼｬﾀﾞｲｶﾞｸ",
    "building_kana": "ｸﾀﾞﾝ1･2ｺﾞｳｶﾝ"
  }
)
```

カナのプロパティを英語で上書きしてしまってもいいですよ。

```py
location_en_kana = PostalAddress("1110032", 
  {
    "pref_kana": "Tokyo-To ",
    "city_kana": "Taito-Ku ",
    "town_kana": "Asakusa ",
    "street_kana": "2 Chome-3-1"
  }
)
location_en_kana.kana
# Tokyo-To Taito-Ku Asakusa 2 Chome-3-1
```

## Caching

Caching is enabled by default to speed up search. (functools lru_cache)

---

キャッシュはデフォルトで有効です（functoolsのlru_cache）。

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

EN Translations