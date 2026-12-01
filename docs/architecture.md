# アーキテクチャ(教材の構成とポリシーの設計)

## リポジトリの構成

```
.
├── docs/                  課題文・設計書・ADR
├── starter/               学習者が書く場所(reference から scripts/genstarter.sh で作る)
│   └── exNN/
├── reference/             完成形(最後の手段)
│   ├── exNN/
│   └── advanced/          発展課題の完成形(Mutation・CEL)
├── exercises/             受け入れテスト
│   ├── exNN/              opa test(package exercises.exNN_test)・gator verify のスイート
│   └── ex05/mutants/      課題05のミュータント
├── scenarios/             通るべき・拒否されるべきマニフェスト
│   ├── allowed/  denied/  existing/  legacy/  exempt/  charts/sample-app/
├── bypass-labs/           すり抜け演習の説明(コードは starter/ex08・ex11 にある)
├── cluster/               kind の設定・Gatekeeper の Helm の値
├── scripts/               ツール・課題の実行・starter の生成・E2E
├── .regal/config.yaml     Regal の設定
└── Makefile               入口
```

## 章ごとのポリシーの形

| 章 | `input` | パラメータ | 違反の返し方 | パッケージ |
|---|---|---|---|---|
| 01〜05 | マニフェストそのもの | ポリシーに直書き(05 は `data.ex05_params`) | `deny contains "メッセージ"` | `exNN` |
| 06〜09 | マニフェストそのもの | `data.params.<ポリシー名>`(既定値を `object.union` で上書き) | `violation contains {"msg", "details"}` | `ex06.lib.*`・`ex06.policies.*`、Conftest は `main` |
| 10〜12 | `input.review.object` | `input.parameters`(Constraint の `parameters`) | `violation contains {"msg", "details"}` | テンプレートごと(`k8sallowedimages` など)、ライブラリは `lib.*` |

06章でライブラリの関数を「マニフェストを引数で受け取る」形にしておくことで、10章で Gatekeeper に移すときに `input` を `input.review.object` に置き換えるだけで済む。

## 06章のポリシーの構成

```
ex06/
├── lib/k8s        pod_spec(obj)・is_workload(obj)・containers(obj)・resource_containers(obj)・display_name(obj)
├── lib/image      parse_image(ref)・effective_tag(ref)・normalized_image(ref)・matches_any(ref, patterns)
├── lib/quantity   memory_bytes(q)・cpu_millicores(q)・memory_exceeds・cpu_exceeds・valid_label_value
└── policies/      required_labels・allowed_images・container_resources・pod_security・service_type
```

## Gatekeeper のリソース(10〜12章の完成形)

| 章 | リソース |
|---|---|
| 10 | ConstraintTemplate 5つ・Constraint 5つ(ワークロードの種類をすべて対象にする) |
| 11 | Config(システムの Namespace を外す)・ExpansionTemplate 2つ・Constraint 6つ(Pod だけを対象。container-resources は warn、deployment-owner-label は dryrun) |
| 12 | SyncSet(Ingress・Namespace)・ConstraintTemplate 2つ・Constraint 2つ |

## 検査の流れ

[テスト戦略](testing-strategy.md)を参照。
