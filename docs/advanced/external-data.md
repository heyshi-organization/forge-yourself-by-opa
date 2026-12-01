# 発展課題: External Data

## 目的

ポリシーの評価中に、**外部のサービスに問い合わせる**(例: イメージの署名やダイジェストを、レジストリや検証サービスに確かめる)。

## やること

- Gatekeeper の [External Data](https://open-policy-agent.github.io/gatekeeper/website/docs/externaldata) のドキュメントを読み、Provider(CRD)と `external_data` 関数の仕組みをまとめる
- タグをダイジェストに変換する Provider の例を調べる

## 考えること

- 外部のサービスが遅い・落ちているとき、Webhook のタイムアウトと `failurePolicy` はどう効くか
- 外部への問い合わせを使わずに済む方法(CI の段階で署名を確かめる、など)はないか
