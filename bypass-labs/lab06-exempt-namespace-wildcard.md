# lab06: 適用除外のワイルドカード

**直す場所**: `starter/ex11/lab06/pod-security.yaml` / **受け入れテスト**: `exercises/ex11/lab06-suite.yaml`(`gator verify`)

## 状況

Pod のセキュリティの Constraint が、システムの Namespace を `excludedNamespaces: ["kube-*", ...]` で外している。

## すり抜け方

テナントが `kube-tenant` のような、`kube-` で始まる Namespace を作り、そこで特権の Pod を動かす。Namespace を作る権限があれば、すべてのポリシーをすり抜けられる。

## 直し方の方向

適用除外は、Namespace の名前を1つずつ書く(`kube-system`・`kube-public`・`kube-node-lease`・`local-path-storage`・`gatekeeper-system`)。

## 考えること

- Config の `excludedNamespaces` でも同じ穴ができる(ドキュメントの例は `kube-*` を使っている)
- 「Namespace を作れる人」を RBAC で限ることと、どう組み合わせるか
- `admission.gatekeeper.sh/ignore` ラベルによる適用除外で、`--exempt-namespace` フラグが必要なのはなぜか(ラベルを付けられる人が、すべてを適用除外にできてしまうため)
