# CI/CD

| ワークフロー | いつ | 内容 |
|---|---|---|
| `.github/workflows/ci.yml` | PR・main への push・手動 | `make lint`・`make verify`・(このリポジトリだけ)`make genstarter-check`・`make check-starter`・`scripts/check-workflow.sh`。払い出したリポジトリでは、進捗(`scripts/exercise.sh status`)をジョブのサマリーに出す |
| `.github/workflows/e2e.yml` | クラスタに関係するファイルの変更・手動 | kind に Gatekeeper を入れ、`make e2e EX=10/11/12 TARGET=reference`・`make e2e-advanced` |
| `.github/dependabot.yml` | 毎週 | GitHub Actions の更新(公開から3日たったもの) |

設計判断: [ADR-0007](adr/0007-conditional-e2e.md)。セキュリティ: [セキュリティ設計](security-design.md#github-actions)。

## 失敗したとき

- `make verify` が失敗: 完成形か受け入れテストが壊れている。`make test-ref EX=NN` で手元で再現する
- `make check-starter` が失敗: starter のままで合格してしまう課題がある(印の付け忘れ)。`scripts/genstarter.sh` の印を確かめる
- `make genstarter-check` が失敗: reference を変えたあとに `make genstarter` をしていない
- E2E が失敗: ジョブの最後の「調査用の情報」に、Pod・ConstraintTemplate・Constraint の状態と Gatekeeper のログが出る

## 学習者の CI(課題09)

`starter/ex09/workflow.yml` を、自分のリポジトリの `.github/workflows/` に置いて使う。
