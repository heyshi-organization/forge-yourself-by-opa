# lab04: フィールドを書かないと許可される

**直す場所**: `starter/ex08/lab04/policy.rego` / **受け入れテスト**: `exercises/ex08/lab04/lab04_test.rego`

## 状況

root での実行を禁止するポリシーが、`c.securityContext.runAsNonRoot == false` のときに違反を出している。

## すり抜け方

`securityContext` を**書かない**(または `runAsNonRoot` だけを書かない)。`c.securityContext.runAsNonRoot` は未定義になり、式が成り立たないので、違反にならない。
しかし、`runAsNonRoot` を書かなければ、イメージの設定によっては root で動く。

**拒否のルールが未定義になると、許可したことになる**。Rego で一番多い穴。

## 直し方の方向

「false なら違反」ではなく、「true であることを確かめられなければ違反」と書く(課題02の `container_runs_as_non_root`)。Pod 全体の `securityContext` とコンテナの指定の優先順位にも注意する。

## 考えること

- 課題01〜07で書いたポリシーに、同じ穴はないか探す
- テストで、この種の穴を見つけるには、どんなケースを書けばよいか
