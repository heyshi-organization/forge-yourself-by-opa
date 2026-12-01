# 発展課題: OPA サーバー

## 目的

OPA を、REST API で決定を返す**サーバー**として使う。アプリケーションの認可(K8s 以外)に OPA を使う方法を知る。

## やること

1. `opa run --server starter/ex06` で起動し、`curl -X POST localhost:8181/v1/data/ex06/policies/allowed_images/violation -d '{"input": {...}}'` で決定を得る
2. ポリシーを **bundle**(`opa build`)にまとめ、サーバーに配る方法を調べる
3. **decision log**(どの入力にどの決定を返したか)を出力する

## 背景知識

- ドキュメント: [REST API](https://www.openpolicyagent.org/docs/rest-api)・[Bundles](https://www.openpolicyagent.org/docs/management-bundles)・[Decision Logs](https://www.openpolicyagent.org/docs/management-decision-logs)
- Gatekeeper は OPA をライブラリとして組み込んでいるので、これらの仕組みは使わない

## 考えること

- サイドカーとして置くか、中央のサーバーにするか(レイテンシと可用性)
- 部分評価(partial evaluation)で、ポリシーをデータベースの検索条件に変換できる。どんな場面で役に立つか
