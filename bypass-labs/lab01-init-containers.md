# lab01: initContainers・ephemeralContainers の見落とし

**直す場所**: `starter/ex08/lab01/policy.rego` / **受け入れテスト**: `exercises/ex08/lab01/lab01_test.rego`

## 状況

特権コンテナを禁止するポリシーが、`spec.containers` だけを見ている。

## すり抜け方

- `spec.initContainers` に特権コンテナを置く。init コンテナは本体のコンテナより先に、同じ Pod の中で動くので、ノードへの影響は同じ
- `kubectl debug` で `spec.ephemeralContainers` に特権コンテナを足す(Pod の作成後に、`pods/ephemeralcontainers` のサブリソースへの更新として追加される)

## 直し方の方向

3種類のコンテナのフィールドをすべて見る(課題03の `all_containers`)。

## 考えること

- `ephemeralContainers` は Pod の作成時ではなく、後からの更新で追加される。Gatekeeper の Constraint でこれを止めるには、何を対象にする必要があるか(調べてみる)
- 課題06の `lib/k8s` の `containers(obj)` は、このすり抜けに強いか
