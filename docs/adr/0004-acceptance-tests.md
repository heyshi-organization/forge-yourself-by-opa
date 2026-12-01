# ADR-0004: starter の生成と受け入れテストの仕組み

- 状態: 採用
- 日付: 2026-12-01

## 背景

TS版・Go版と同じく、完成形(reference)と学習者のコード(starter)を分け、同じ受け入れテストを両方に当てたい。

## 決定

**受け入れテスト**: `exercises/exNN/` に置き、パッケージを `exercises.exNN_test` などにする。テストは `data.exNN...` でポリシーを参照する。

```bash
opa test starter/ex03   exercises/ex03 --run '^data\.exercises\.ex03[._]'   # 学習者
opa test reference/ex03 exercises/ex03 --run '^data\.exercises\.ex03[._]'   # 完成形
```

`opa test` に渡すディレクトリを変えるだけで、同じテストを両方に当てられる(Go版の `go test -overlay` のような仕掛けは要らない)。
課題ごとに読み込むディレクトリは、その課題のものだけにする(ほかの課題のコンパイルエラーに巻き込まれないため)。課題09だけは課題06のポリシーも読み込む。

- 学習者のテストは `--run '^data\.exNN[._]'` で別に数え、1つ以上あってすべて通ることを求める
- 10〜12章は `gator verify`。スイートの中のパスはスイートからの相対パスしか書けないので、`@TARGET@`・`@ROOT@` を置き換えたスイートを `.out/` に作ってから実行する
- 課題05はミューテーション検査。学習者のテストを、正本のポリシー(`exercises/ex05/policy.rego`)と9個のミュータントに当てる

**starter の生成**: reference に印(`# @starter-begin exNN` … `# @starter-else` … `#| starter の行` … `# @starter-end`)を書き、`scripts/genstarter.sh` で starter を作る。
Rego・YAML・シェルのどれでも `#` のコメントなので、同じ印が使える。1行目が `# @starter-omit` のファイルは starter に入れない。

**関数のスタブ**: テストが呼ぶ関数が starter にないと、コンパイルエラーで課題全体のテストが動かない。starter には `f(x) := x if false` の形のスタブ(常に未定義)を置く。
返す値を `{}` などにすると、型の検査でフィールドの参照がエラーになるため、引数をそのまま返す。

## 結果

- CI で `make verify`(完成形で全部合格)・`make check-starter`(starter のままでは全部不合格)・`make genstarter-check`(starter が最新)を確かめる
- `check-starter`・`genstarter-check` は、テンプレートから払い出したリポジトリでは学習者のコードで失敗するので、このリポジトリでだけ実行する
- すり抜け演習のコードも同じ仕組みに乗せる(脆弱な版は starter、直した版は reference)。`bypass-labs/` には説明だけを置く
