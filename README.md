# JP Postal Lookup Search
[![PyPI version](https://img.shields.io/pypi/v/jp-postal-lookup-search)](https://pypi.org/project/jp-postal-lookup-search/)
[![npm version](https://img.shields.io/npm/v/jp-postal-lookup-search?style=flat-square&logo=npm)](https://www.npmjs.com/package/jp-postal-lookup-search)
[![gem Version](https://badge.fury.io/rb/jp-postal-lookup-search.svg)](https://rubygems.org/gems/jp-postal-lookup-search)

※日本語版が続きます

A project that allows lookups/searches based on japanese addresses and postal codes. 
Functionality and dataset is built around the official Japan Post ken_all dataset. 

Supports partial/incomplete matching, english translations and local overrides. 

Current package support: Python, Typescript, Ruby

## CI Status

| Package | Workflow |
|---|---|
| Python | ![Python CI](https://github.com/justin8502/jp-postal-lookup-search/actions/workflows/ci-python.yml/badge.svg) |
| TypeScript | ![TypeScript CI](https://github.com/justin8502/jp-postal-lookup-search/actions/workflows/ci-typescript.yml/badge.svg) |
| Ruby | ![TypeScript CI](https://github.com/justin8502/jp-postal-lookup-search/actions/workflows/ci-ruby.yml/badge.svg) |

---

このプロジェクトでは、郵便番号から住所を検索したり、住所から郵便番号を検索したりできます。
日本郵便の公式サイトで公開されている郵便番号データ（KEN_ALL）を使用しています。

部分一致・不完全な住所での検索や英語翻訳、ローカルでの上書き設定にも対応しています。

対応環境: Python, Typescript, Ruby