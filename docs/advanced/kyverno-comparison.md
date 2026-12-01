# 発展課題: Kyverno との比較

## 目的

K8s のポリシーエンジンとしてよく比べられる [Kyverno](https://kyverno.io/) で、課題10のルールのいくつか(必須ラベル・許可するイメージ)を書き、Gatekeeper(Rego)と比べる。

## やること

- 同じルールを Kyverno の ClusterPolicy で書き、kind で動かす
- 書きやすさ・テストのしやすさ(Kyverno CLI と `opa test`・`gator verify`)・参照ポリシー・Mutation・画像の検証などの機能を表にまとめる

## 考えること

- K8s 専用で YAML で書ける Kyverno と、汎用の Rego で書く Gatekeeper。組織の状況(K8s 以外にもポリシーを使うか、など)によって、どちらを選ぶか
