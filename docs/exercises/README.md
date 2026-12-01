# 課題一覧

13の課題 + 最終課題。**番号順**に進める。週との対応は [学習ロードマップ](../learning-roadmap.md)。

| # | 課題 | 週 | 実装する場所 | 確認 |
|---|---|---|---|---|
| [00](00-tools.md) | ツールの準備 | 1 | — | `make tools-check` |
| [01](01-opa-and-rego-basics.md) | OPA と Rego の基本 | 1 | `starter/ex01/` | `make test EX=01` |
| [02](02-evaluation-model.md) | Rego の評価モデル | 2 | `starter/ex02/` | `make test EX=02` |
| [03](03-data-operations.md) | データの操作 | 3 | `starter/ex03/` | `make test EX=03` |
| [04](04-functions-and-builtins.md) | 関数と組み込み関数 | 4 | `starter/ex04/` | `make test EX=04` |
| [05](05-testing.md) | Rego のテスト(**テストを書く**) | 5 | `starter/ex05/ex05_test.rego` | `make test EX=05`(ミューテーション検査) |
| [06](06-policy-design.md) | ポリシーの設計と構造化 | 6 | `starter/ex06/` | `make test EX=06` |
| [07](07-quality-and-performance.md) | 品質と性能 | 7 | `starter/ex07/` | `make test EX=07` |
| [08](08-bypass-hardening.md) | すり抜けに強いポリシー | 8 | `starter/ex08/labNN/` | `make lab-status` |
| [09](09-shift-left.md) | シフトレフト(Conftest と CI) | 9 | `starter/ex09/` | `make test EX=09` |
| [10](10-gatekeeper.md) | kind の構築と Gatekeeper の導入 | 10 | `starter/ex10/` | `make test EX=10`・`make e2e EX=10` |
| [11](11-staged-rollout-and-audit.md) | 段階的な導入と監査 | 11 | `starter/ex11/` | `make test EX=11`・`make e2e EX=11` |
| [12](12-referential-and-gator.md) | 参照ポリシーとオフライン検査 | 12 | `starter/ex12/` | `make test EX=12`・`make e2e EX=12` |
| [13](13-final-project.md) | 最終課題 | 13 | 自由 | チェックリスト |

発展課題: [docs/advanced/](../advanced/README.md)

## 共通のルール

1. **課題文 → 自分で考える → 実装 → テストを書く → 受け入れテスト**の順。ヒントは `ヒント1 → 2 → 3`(だんだん具体的)。詰まったら `reference/`(最後の手段。見たら閉じて自分で書き直す)
2. `TODO(exNN)` の箇所が、その課題で実装する場所。それ以外は**用意された部分**で、変更しない
3. **毎回、自分のテストを書く**(`starter/exNN/*_test.rego`、10〜12章は `suite.yaml`)。受け入れテストに加えて、自分で考えたケースを1つ以上
4. 受け入れテスト(`exercises/`)は**読んでよい**(仕様書として)。ただし、テストの入力を決め打ちして通すような実装はしない
5. 関数のスタブ(`f(x) := x if false`)は消してから実装する。スタブがあるのは、テストが呼ぶ関数がないとコンパイルエラーになり、ほかの課題のテストまで動かなくなるため
6. AI に相談するときは、**自分の案を先に書く**

## 受け入れテストの仕組み

```
exercises/ex03/ex03_test.rego    package exercises.ex03_test。data.ex03 のルールを確かめる
exercises/ex05/mutants/          課題05のミュータント
exercises/ex10/suite.yaml        gator verify のスイート(@TARGET@・@ROOT@ は実行時に置き換える)
```

- `make test EX=03` は `opa test starter/ex03 exercises/ex03 --run '^data\.exercises\.ex03[._]'` を実行する。**渡すディレクトリを `reference/ex03` にするだけで、同じテストを完成形に当てられる**([ADR-0004](../adr/0004-acceptance-tests.md))
- 自分のテストは `--run '^data\.ex03[._]'` で別に数える(1つ以上あり、すべて通ること)
- `make test-ref EX=03`: 完成形で同じテストを実行する(テストが正しいことの確認。通常は不要)
- 教材の検査(CI): `make verify`(完成形で全部通る)・`make check-starter`(starter のままでは全部不合格)
