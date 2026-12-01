# 課題12: 参照ポリシーとオフライン検査

**週12** / 実装場所: `starter/ex12/`

## 1. 課題の目的

**クラスタにある別のリソースを参照する**ポリシーを書く。既存の Ingress とホスト名が重なる Ingress の禁止(課題07のポリシー)と、Namespace のラベル(テナントの区分)ごとのレプリカ数の上限。
`SyncSet` でデータを同期する方法と、その限界を学ぶ。gatekeeper-library の読み方も学ぶ。

## 2. 学習する概念

参照ポリシー / `data.inventory`(`namespace` と `cluster`)/ SyncSet / `metadata.gatekeeper.sh/requires-sync-data` / 結果整合性 / `input.review.namespaceObject` / `gator verify` の `inventory:` / gatekeeper-library

## 3. 背景知識

**data.inventory**: Gatekeeper は、同期したリソースを `data.inventory` に入れる。

```
data.inventory.namespace[<Namespace>][<apiVersion>][<kind>][<名前>]   # Namespace のあるリソース
data.inventory.cluster[<apiVersion>][<kind>][<名前>]                  # クラスタ単位のリソース(Namespace など)
```

課題07のポリシーは、最初からこの形で書いてあるので、ほぼそのまま使える。

**SyncSet**: どのリソースを同期するかを決める(Gatekeeper 3.15 で追加。以前は Config の `sync`)。必要なものだけを同期する(すべてを同期するとメモリを使う)。
ConstraintTemplate に `metadata.gatekeeper.sh/requires-sync-data` の注釈を書くと、そのテンプレートが何の同期を必要とするかを示せる。

**結果整合性**: 同期は非同期。同時に作られた2つの Ingress は、お互いを検出できないことがある。同期が終わる前は、参照先がなく、**違反なし(許可)**になる。
参照ポリシーで「必ず防げる」とは言えない。本当に重複を防ぎたいなら、別の仕組み(Ingress コントローラーの機能など)と組み合わせる。

**namespaceObject**: 検査するリソースの Namespace のオブジェクトは `input.review.namespaceObject` でも受け取れる(同期は不要)。
ただし `gator verify` では空になるため、この教材では Namespace も SyncSet で同期し、`data.inventory.cluster.v1.Namespace[ns]` から読む。

**gator verify の inventory**: ケースに `inventory:` を書くと、そのファイルのオブジェクトが `data.inventory` に入る。

**gatekeeper-library**: Gatekeeper のプロジェクトが公開しているポリシー集([gatekeeper-library](https://open-policy-agent.github.io/gatekeeper-library/website/))。
多くは Rego v0 で書かれている(`violation[{"msg": msg}] {` の形)。v1 との違い: `if`・`contains` がない、`[_]` での反復が多い。読んで仕組みを理解してから使う。

## 4. 実装する機能

| ファイル | 内容 |
|---|---|
| `syncset.yaml` | SyncSet `referential-data`: Ingress(`networking.k8s.io/v1`)と Namespace(`v1`) |
| `templates/k8suniqueingresshost.yaml` | `K8sUniqueIngressHost`。課題07の `violation`(メッセージも同じ: `ホスト <host> は <namespace>/<name> が使っています`) |
| `templates/k8stenantreplicas.yaml` | `K8sTenantReplicas`。パラメータ `max_replicas_by_tier`(区分 → 上限)と `default_tier`。Namespace の `tenant-tier` ラベル(なければ `default_tier`)の上限を `spec.replicas` が超えたら `テナントの区分 <区分> のレプリカ数の上限は <上限> です(指定: <レプリカ数>)`。定義されていない区分なら `テナントの区分 <区分> は定義されていません(Namespace の tenant-tier ラベルを確かめる)` |
| `constraints/unique-ingress-host.yaml` | Ingress が対象 |
| `constraints/tenant-replicas.yaml` | Deployment・StatefulSet・ReplicaSet。small: 3・large: 10・default_tier: small。システムの Namespace を除く |
| `suite.yaml` | 自分のスイート(`inventory:` を使うケースを含める) |

## 5. 実装対象ファイル

上の表のファイル。

## 6. 受け入れ条件

- `exercises/ex12/suite.yaml` の `gator verify` が通る
- 自分のスイートが通る
- クラスタで `make e2e EX=12` が通る(`scenarios/existing/` の Ingress と重なる Ingress、small のテナントの5レプリカが拒否される)

## 7. テスト方法

```bash
make test EX=12
make e2e EX=12
kubectl get syncset referential-data -o yaml
```

## 8. 段階的なヒント

<details><summary>ヒント1</summary>

`k8suniqueingresshost` の Rego は、課題07の `host_owners` と `violation` を移し、`input` を `input.review.object` にするだけでよい。
</details>

<details><summary>ヒント2</summary>

`data.inventory.cluster.v1.Namespace[input.review.object.metadata.namespace]` で Namespace を取り出し、`object.get(ns, ["metadata", "labels", "tenant-tier"], input.parameters.default_tier)` で区分を決める。
</details>

## 9. 発展課題

- `k8stenantreplicas` を `input.review.namespaceObject` で書き直し、クラスタで動くことを確かめる。`gator verify` で何が起きるか
- gatekeeper-library の [uniqueingresshost](https://open-policy-agent.github.io/gatekeeper-library/website/validation/uniqueingresshost) を読み、自分のものと比べる(v0 と v1 の違い、性能の工夫)
- 2つの Ingress を同時に(`kubectl apply -f` で1回に)作り、重複を検出できるかを試す

## 10. 完了後に理解しておくべきこと

1. 参照ポリシーで「必ず防げる」と言えない理由
2. SyncSet で同期するものを絞る理由
3. `namespaceObject` と `data.inventory` の使い分け
4. gatekeeper-library のポリシーを、そのまま入れる前に確かめるべきこと
