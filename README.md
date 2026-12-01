# forge-yourself-by-opa

**OPA(Open Policy Agent)の Rego を書けるようになり、Kubernetes のリソースのガバナンスを管理できるようになるための、13週間の学習プロジェクト。**
[forge-yourself-by-typescript](https://github.com/heyshi-organization/forge-yourself-by-typescript)(TS版)・[forge-yourself-by-golang](https://github.com/heyshi-organization/forge-yourself-by-golang)(Go版)と同じ考え方で作った OPA 版。

> Rego v1 / 評価モデル(AND・OR・未定義・not・else)/ opa test・モック・ミューテーション検査 / Regal / すり抜け演習 / Conftest / kind + OPA Gatekeeper(ConstraintTemplate・Constraint・audit・Config・ExpansionTemplate・SyncSet)/ gator verify / CI

目的は、完成したポリシーを手に入れることではない。**あなた自身**が、Rego でルールを書き、テストし、すり抜けを防ぎ、クラスタに安全に入れられるようになること。

---

## ⚠️ 最初に: 完成形(`reference/`)は見ない

| 場所 | 役割 | 学習中の扱い |
|---|---|---|
| [`docs/`](docs/) | 課題文・設計書・ADR | **読む**(ここから始める) |
| [`starter/`](starter/) | 未完成のポリシー | **ここに書く**(テストも自分で書く) |
| [`exercises/`](exercises/) | 受け入れテスト | 実行して合否を確認(中身は仕様書として読んでよい) |
| [`scenarios/`](scenarios/) | 通るべき・拒否されるべきマニフェスト | 入力として使う |
| [`bypass-labs/`](bypass-labs/) | すり抜け演習の説明 | 08・11章で使う |
| [`scripts/`](scripts/)・`Makefile` | ツール・課題の実行・kind・E2E | 使う |
| `reference/` | 完成形 | **最後の手段**。見たら、閉じて自分で書き直す |

## 学習を始める(5分)

このリポジトリはテンプレート。**払い出した自分のリポジトリ**で進める: [テンプレートの使い方](docs/using-this-template.md)

```bash
gh repo create <owner>/<repo> --public --template heyshi-organization/forge-yourself-by-opa
git clone https://github.com/<owner>/<repo>.git && cd <repo>

make tools          # ツールを固定したバージョンで .tools/bin に入れる(sha256 を検証する)
make verify         # 完成形で、すべての課題が合格することを確かめる(教材が壊れていないことの確認)
make status         # 進捗 → 課題00・01から始める
```

**読む順番**: [プロジェクト概要](docs/project-overview.md) → [学習ロードマップ](docs/learning-roadmap.md) → [課題00](docs/exercises/00-tools.md) → [課題01](docs/exercises/01-opa-and-rego-basics.md)

AI(Claude など)を使うときは、**自分の案を先に書いて**レビューしてもらう/エラーの原因を調べる/選択肢を比べる。「全部書いて」は頼まない。

## 課題(13個 + 最終課題)

| 週 | 課題 | 主題 |
|---|---|---|
| 1 | [00 ツールの準備](docs/exercises/00-tools.md)・[01 OPA と Rego の基本](docs/exercises/01-opa-and-rego-basics.md) | input・ルール・未定義・default・opa eval/test |
| 2 | [02 Rego の評価モデル](docs/exercises/02-evaluation-model.md) | AND/OR・=/:=/==・not と未定義・else |
| 3 | [03 データの操作](docs/exercises/03-data-operations.md) | some・every・内包表記・部分ルール |
| 4 | [04 関数と組み込み関数](docs/exercises/04-functions-and-builtins.md) | イメージ名の分解・単位・glob・正規表現 |
| 5 | [05 Rego のテスト](docs/exercises/05-testing.md) | with によるモック・カバレッジ・ミューテーション検査 |
| 6 | [06 ポリシーの設計と構造化](docs/exercises/06-policy-design.md) | ライブラリ・パラメータ・violation・METADATA |
| 7 | [07 品質と性能](docs/exercises/07-quality-and-performance.md) | opa fmt・Regal・strict・計算量 |
| 8 | [08 すり抜けに強いポリシー](docs/exercises/08-bypass-hardening.md) | lab01〜05 |
| 9 | [09 シフトレフト](docs/exercises/09-shift-left.md) | Conftest・helm template・GitHub Actions |
| 10 | [10 kind と Gatekeeper](docs/exercises/10-gatekeeper.md) | ConstraintTemplate・Constraint・gator verify |
| 11 | [11 段階的な導入と監査](docs/exercises/11-staged-rollout-and-audit.md) | dryrun/warn/deny・audit・Config・ExpansionTemplate・lab06 |
| 12 | [12 参照ポリシーとオフライン検査](docs/exercises/12-referential-and-gator.md) | data.inventory・SyncSet・gatekeeper-library |
| 13 | [13 最終課題](docs/exercises/13-final-project.md) | 設計から段階的な導入まで |

前半(01〜09)はクラスタを使わない。後半(10〜12)で kind に Gatekeeper を入れる(Docker 互換のランタイムが必要)。
[発展課題](docs/advanced/README.md): Mutation・CEL と ValidatingAdmissionPolicy・OPA サーバー・External Data・Argo CD・Kyverno との比較。

## よく使うコマンド

```bash
make test EX=03              # 課題03の受け入れテスト + 自分のテスト
make lab-status              # すり抜け演習の進捗
make cluster-up && make gatekeeper-install   # 10章から
make e2e EX=10               # kind で確かめる
make help                    # すべてのコマンド
```

詳しくは [開発環境](docs/development-environment.md)。

## ドキュメント

| | |
|---|---|
| 学習 | [ロードマップ](docs/learning-roadmap.md) · [課題一覧](docs/exercises/README.md) · [すり抜け演習](bypass-labs/README.md) · [発展課題](docs/advanced/README.md) · [用語集](docs/glossary.md) |
| 設計 | [要件定義](docs/requirements.md) · [アーキテクチャ](docs/architecture.md) · [テスト戦略](docs/testing-strategy.md) · [ADR](docs/adr/README.md) |
| 運用 | [開発環境](docs/development-environment.md) · [CI/CD](docs/ci-cd.md) · [セキュリティ設計](docs/security-design.md) · [GitHub 側の設定](docs/github-settings.md) · [テンプレートの使い方](docs/using-this-template.md) |

## 公開リポジトリとしての注意

このリポジトリは **public**。秘密情報・個人情報をコミットしない。kubeconfig は `.out/` に置かれ、コミットされない。脆弱性の報告: [SECURITY.md](SECURITY.md)。

## 技術スタック

OPA 1.17.1(Gatekeeper に組み込まれている版に合わせる)· Regal 0.43.0 · Conftest 0.71.1 · OPA Gatekeeper 3.23.1 · gator · kind 0.33.0(Kubernetes 1.37.0)· kubectl 1.37.3 · Helm 4.3.2 · GitHub Actions。
選定理由: [ADR-0001](docs/adr/0001-technology-selection.md)。バージョンの正は [`scripts/tools.lock`](scripts/tools.lock)。
