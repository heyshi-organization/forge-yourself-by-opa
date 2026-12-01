# ADR-0006: Makefile を入口にし、処理はシェルスクリプトに書く

- 状態: 採用
- 日付: 2026-12-01

## 背景

Go版は `go run ./scripts/exercise` のように Go だけで動かした。この教材の学習者は、Go や Node を使うとは限らない。

## 決定

`make test EX=03` のように Makefile を入口にし、処理は `scripts/*.sh`(bash)に書く。Makefile は薄くし、CI からも同じスクリプトを呼ぶ。
JSON の加工には `jq` を使う(macOS と GitHub Actions の ubuntu に入っている)。

## 結果

- 追加の言語ランタイムが要らない
- `make` は `.tools/bin` を `PATH` の先頭に入れ、`KUBECONFIG` を `.out/kubeconfig` にしてからスクリプトを呼ぶ
