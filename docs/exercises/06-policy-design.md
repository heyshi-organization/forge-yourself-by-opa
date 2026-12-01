# 課題06: ポリシーの設計と構造化

**週6** / 実装場所: `starter/ex06/lib/k8s/k8s.rego`・`starter/ex06/policies/*/`

## 1. 課題の目的

これまでのポリシーを、**共通のライブラリ**と**ルールごとのパッケージ**に組み直し、パラメータを外から渡せるようにする。
違反の返し方を `violation contains {"msg": ..., "details": {...}}` にそろえる(10章で Gatekeeper に移すときの形)。

## 2. 学習する概念

パッケージの分け方 / `import` / 関数にマニフェストを渡す(`input` に依存しない)/ パラメータ(`data.params`)と既定値 / `object.union` / 違反の形 / メタデータの注釈(`# METADATA`)と `opa inspect` / ディレクトリとパッケージ名の対応

## 3. 背景知識

**構成**:

```
starter/ex06/
├── lib/
│   ├── k8s/k8s.rego            package ex06.lib.k8s       ← 書く(マニフェストを扱う関数)
│   ├── image/image.rego        package ex06.lib.image     ← 用意済み(課題04と同じ)
│   └── quantity/quantity.rego  package ex06.lib.quantity  ← 用意済み(課題04と同じ)
└── policies/
    ├── required_labels/required_labels.rego       package ex06.policies.required_labels
    ├── allowed_images/allowed_images.rego
    ├── container_resources/container_resources.rego
    ├── pod_security/pod_security.rego
    └── service_type/service_type.rego
```

ディレクトリとパッケージ名をそろえる(Regal の `directory-package-mismatch` が検査する)。テストは同じディレクトリに `_test` を付けたパッケージで置く。

**関数にマニフェストを渡す**: ライブラリの関数は `input` を直接見ずに、`pod_spec(obj)` のように引数で受け取る。
10章で Gatekeeper に移すと、マニフェストは `input.review.object` になる。関数が `input` に依存していなければ、書き換えずに使える。

**パラメータと既定値**: 「何を許可するか」(許可するレジストリの一覧など)はポリシーから分け、`data.params.<ポリシー名>` で渡す。
ポリシーを書く人(プラットフォームチーム)と、値を決める人(クラスタの運用者)が違っても、ポリシーを変えずに値を変えられる。

```rego
default_params := {"allowed_types": ["ClusterIP"]}

params := object.union(default_params, data.params.service_type) if {
	data.params.service_type
} else := default_params
```

**違反の形**: `violation` は `{"msg": 文字列, "details": オブジェクト}` の集合。
`msg` は利用者が読む説明(何が・なぜ・どう直すか)、`details` は機械が読む情報(どのコンテナか・どのラベルか)。Gatekeeper と Conftest のどちらでも、この形をそのまま使える。

**メタデータの注釈**: パッケージの先頭に `# METADATA` を書くと、ポリシーの説明を機械が読める形で残せる。`opa inspect -a` で取り出せる。

```rego
# METADATA
# title: Service の種類
# description: |
#   クラスタの外に直接公開する Service(LoadBalancer・NodePort)を禁止する。
# custom:
#   severity: medium
package ex06.policies.service_type
```

## 4. 実装する機能

**lib/k8s**:

| 関数 | 内容 |
|---|---|
| `pod_spec(obj)` | 課題02の `pod_spec` を関数にする。ReplicaSet も加える |
| `is_workload(obj)` | `pod_spec(obj)` が定義されていれば true |
| `containers(obj)` | 課題03の `all_containers` を関数にする(`"field"` を足す) |
| `resource_containers(obj)` | `containers(obj)` から `ephemeralContainers` を除いたもの |
| `display_name(obj)` | `"Deployment/web"` のような文字列。名前がなければ `"(名前なし)"` |

**policies**(すべて `violation contains {"msg": ..., "details": ...}`、パッケージに `title` と `custom.severity` の注釈):

| ポリシー | 既定のパラメータ | 違反(msg) | details |
|---|---|---|---|
| `required_labels` | `kinds: ["Namespace"]`、`labels: [{key: owner, allowed_regex: ^[a-z0-9]([-a-z0-9]*[a-z0-9])?$}, {key: cost-center, allowed_regex: ^cc-[0-9]{4}$}]` | `ラベル <key> がありません` / `ラベル <key> の値 <%q で値> は形式 <regex> に合いません` | `{"missing_label": key}` / `{"invalid_label": key}` |
| `allowed_images` | `patterns: ["registry.example.com/**", "ghcr.io/example-org/**"]`、`disallowed_tags: ["latest"]` | `コンテナ <名前>: イメージ名 <%q で値> を解釈できません` / `コンテナ <名前>: イメージ <イメージ> は許可されたレジストリのものではありません` / `コンテナ <名前>: イメージ <イメージ> のタグ <タグ> は使えません` | `{"container", "image"}` |
| `container_resources` | `max_cpu: "2"`、`max_memory: "2Gi"` | `コンテナ <名前>: resources.<requests.cpu など> がありません` / `コンテナ <名前>: limits.cpu <値> は上限 <上限> を超えています`(memory も同様。値は `%v`) | `{"container", "missing"}` / `{"container"}` |
| `pod_security` | なし | `コンテナ <名前>: 特権コンテナは使えません` / `コンテナ <名前>: securityContext.allowPrivilegeEscalation: false を指定してください` / `<hostNetwork など> は使えません` / `ボリューム <名前>: hostPath は使えません` / `コンテナ <名前>: root 以外で動かしてください(runAsNonRoot: true)` | `{"container"}` / `{"field"}` / `{"volume"}` |
| `service_type` | `allowed_types: ["ClusterIP"]` | `Service の type <type> は使えません(使えるもの: <%v で一覧>)`。type の省略は ClusterIP | `{"type"}` |

細かい文言は `exercises/ex06/ex06_test.rego` を正とする。

## 5. 実装対象ファイル

`starter/ex06/lib/k8s/k8s.rego`、`starter/ex06/policies/*/*.rego`。自分のテストは `policies/` のどれかのディレクトリに1つ以上(例: `policies/allowed_images/allowed_images_test.rego`)。

## 6. 受け入れ条件

- `exercises/ex06/ex06_test.rego` のテストがすべて通る
- 5つのポリシーのパッケージに、`title` と `custom.severity` の注釈がある

## 7. テスト方法

```bash
make test EX=06
opa inspect -a starter/ex06                 # 注釈の一覧
opa eval -d starter/ex06 -i scenarios/denied/pod-security--deployment-host-path.yaml 'data.ex06.policies.pod_security.violation'
```

## 8. 段階的なヒント

<details><summary>ヒント1(考え方)</summary>

先に `lib/k8s` を作ってテストを通し、次にポリシーを1つずつ移す。課題02〜04の実装をそのまま使える部分が多い。
</details>

<details><summary>ヒント2(Rego の書き方)</summary>

- `import data.ex06.lib.k8s` と書くと、`k8s.containers(input)` で呼べる
- 欠けているフィールドを調べる: `object.get(c, ["resources", "requests", "cpu"], null) == null`(`not object.get(...)` は、`null` が「未定義」ではないので成り立たない)
- `sprintf` の `%q` は引用符つきの文字列、`%v` は任意の値
</details>

<details><summary>ヒント3(details の形)</summary>

テストは `object.keys(v) == {"msg", "details"}` を確かめる。`details` には上の表のキーだけを入れる。
</details>

## 9. 発展課題

- スキーマによる型チェック: K8s のマニフェストの JSON Schema を用意し、`# METADATA` の `schemas` で `input` に結びつけ、`opa check --schema` でフィールド名の打ち間違いを検出する([Policy Language の Schema](https://www.openpolicyagent.org/docs/policy-language#schema-annotations))
- `rego.metadata.chain()` を使い、違反の `details` に `severity` を自動で入れる

## 10. 完了後に理解しておくべきこと

1. ライブラリの関数が `input` を直接見ないようにするのはなぜか
2. ポリシーとパラメータを分けると、誰にとって何が楽になるか
3. `msg` と `details` は、それぞれ誰のための情報か
4. `object.get(...) == null` と `not object.get(...)` の違いは
