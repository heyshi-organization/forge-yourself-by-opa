# プロジェクト概要

## 何を学ぶか

**OPA(Open Policy Agent)の Rego を書けるようになり、それを使って Kubernetes のリソースのガバナンスを管理できるようになる**こと。

- 前半(01〜09): Rego の言語(評価モデル・データの操作・関数)、テスト(`opa test`・モック・ミューテーション検査)、設計(ライブラリ・パラメータ)、品質(Regal)、すり抜けへの対策、CI(Conftest)
- 後半(10〜12): kind に OPA Gatekeeper を入れ、前半の Rego を ConstraintTemplate・Constraint にする。段階的な導入・監査・適用除外・参照ポリシー

## 題材

架空の**プラットフォームチーム**が、複数のアプリチームが使う共有クラスタ(マルチテナント)を運用している。テナントは Namespace で分ける(`team-a`・`team-b`)。

| ルール | 内容 | 章 | Constraint |
|---|---|---|---|
| 必須ラベル | Namespace に `owner`・`cost-center`(`cc-` + 数字4桁) | 01・06・10 | `namespace-required-labels` |
| 許可したイメージ | レジストリを限る。latest(タグの省略を含む)を禁止 | 03・04・06・10 | `allowed-images` |
| リソース | requests・limits を必須にし、limits の上限を決める | 03・05・06・10 | `container-resources` |
| Pod のセキュリティ | 特権・権限昇格・hostNetwork など・hostPath・root を禁止 | 02・06・10 | `pod-security` |
| Service の種類 | LoadBalancer・NodePort を禁止 | 06・10 | `service-type` |
| Ingress のホスト名 | 既存と重なるホスト名を禁止(参照ポリシー) | 07・12 | `unique-ingress-host` |
| テナントの区分 | Namespace の `tenant-tier`(small・large)ごとにレプリカ数の上限 | 12 | `tenant-replicas` |

`scenarios/` に、通るべきマニフェスト(`allowed/`)と、ルールを1つだけ破るマニフェスト(`denied/<ルール>--<内容>.yaml`)がある。前半は Rego・Conftest の入力に、後半は kind での確認に使う。

## 進め方

TS版・Go版と同じく、`docs/`(課題文)→ `starter/`(自分で書く)→ `exercises/`(受け入れテスト)→ `reference/`(完成形・最後の手段)。**毎回、自分のテストも書く**。

## 関連

- [forge-yourself-by-typescript](https://github.com/heyshi-organization/forge-yourself-by-typescript)・[forge-yourself-by-golang](https://github.com/heyshi-organization/forge-yourself-by-golang): 同じ形式の、バックエンドの教材
- [要件定義](requirements.md)・[アーキテクチャ](architecture.md)・[用語集](glossary.md)
