# 学習ロードマップ(13週)

平日1時間 × 週5日。1章を1週で進める。課題ごとの「最低ライン」は、受け入れテスト(`make test EX=NN`)に合格すること。

| 週 | 課題 | 主題 | 最低ライン | 余裕があれば |
|---|---|---|---|---|
| 1 | [00](exercises/00-tools.md)・[01](exercises/01-opa-and-rego-basics.md) | ツール・Rego の基本 | `make tools-check`・課題01 | `opa eval --explain` |
| 2 | [02](exercises/02-evaluation-model.md) | 評価モデル(AND/OR・未定義・not・else) | 課題02 | REPL で `=`・`:=`・`==` |
| 3 | [03](exercises/03-data-operations.md) | 反復・内包表記・部分ルール | 課題03 | `walk` |
| 4 | [04](exercises/04-functions-and-builtins.md) | 関数・組み込み関数 | 課題04 | `--strict-builtin-errors` |
| 5 | [05](exercises/05-testing.md) | テスト・モック・ミューテーション検査 | 9個のミュータントを検出 | 自分でミュータントを作る |
| 6 | [06](exercises/06-policy-design.md) | ライブラリ・パラメータ・違反の形・METADATA | 課題06 | スキーマによる型チェック |
| 7 | [07](exercises/07-quality-and-performance.md) | fmt・Regal・strict・性能 | 課題07 | `--bench`・`--profile` |
| 8 | [08](exercises/08-bypass-hardening.md) | すり抜け(lab01〜05) | 5つ合格 | 6つ目を考える |
| 9 | [09](exercises/09-shift-left.md) | Conftest・CI | 課題09 | 自分のリポジトリで CI を動かす |
| 10 | [10](exercises/10-gatekeeper.md) | kind・Gatekeeper・ConstraintTemplate | `gator verify` | `make e2e EX=10` |
| 11 | [11](exercises/11-staged-rollout-and-audit.md) | 段階的な導入・audit・適用除外・lab06 | `gator verify` | `make e2e EX=11`・`failurePolicy` の実験 |
| 12 | [12](exercises/12-referential-and-gator.md) | 参照ポリシー・SyncSet・gatekeeper-library | `gator verify` | `make e2e EX=12` |
| 13 | [13](exercises/13-final-project.md) | 最終課題 | チェックリスト | [発展課題](advanced/README.md) |

**前半(01〜09)はクラスタを使わない**。Rego と、そのテストに集中する。入力には最初から K8s のマニフェストを使う。
**後半(10〜12)で、前半の Rego を Gatekeeper に移す**。Docker 互換のランタイム(Docker Desktop・OrbStack・colima など)が必要になる。

**短くしたいとき**(11週): 03 と 04、06 と 07 を1週ずつにまとめる。
