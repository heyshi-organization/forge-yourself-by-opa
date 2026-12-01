# ADR-0003: OPA CLI を Gatekeeper に組み込まれている版に合わせる

- 状態: 採用
- 日付: 2026-12-01

## 背景

2026-12-01 時点で、OPA の最新は v1.23.0、Gatekeeper v3.23.1 に組み込まれている OPA は v1.17.1([OPA Versions](https://open-policy-agent.github.io/gatekeeper/website/docs/opa-versions))。

## 決定

OPA CLI は v1.17.1 を使う。前半で書いた Rego を後半で Gatekeeper に移したとき、新しいバージョンで追加された組み込み関数や構文が Gatekeeper で使えない、ということを防ぐ。

## 結果

- Gatekeeper を上げるときは、OPA CLI と gator も一緒に上げる(`scripts/tools.lock`・`scripts/lib-cluster.sh` の `GATEKEEPER_VERSION`)
- Regal と Conftest は、それぞれ独自の OPA を組み込んでいる。Regal が勧める書き方が、Gatekeeper の OPA で使えるとは限らない。文字列の組み立ては gatekeeper-library と同じく `sprintf` にそろえ、`prefer-string-interpolation` は `.regal/config.yaml` で無効にしている
