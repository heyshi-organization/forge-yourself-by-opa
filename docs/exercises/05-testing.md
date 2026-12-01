# 課題05: Rego のテスト

**週5** / 実装場所: `starter/ex05/ex05_test.rego`(テストだけを書く)

## 1. 課題の目的

用意されたポリシー(`starter/ex05/policy.rego`)の**テストを自分で書き**、用意されたバグ入りのポリシー(**ミュータント**)をすべて検出する。
「テストが通る」だけでなく、「バグがあれば失敗する」テストを書けるようになる。

## 2. 学習する概念

テストの設計(通るべきもの・拒否されるべきもの・境界値)/ `with` による `input`・`data`・組み込み関数のモック / パラメータ化テスト / カバレッジ(`--coverage`)とその限界 / ミューテーション検査 / `data` 全体を参照すると再帰になる

## 3. 背景知識

**対象のポリシー**: Deployment のコンテナ(`containers`・`initContainers`)の limits を検査する。

- `limits.memory` がなければ違反。`limits.memory` と `limits.cpu` が上限を超えたら違反
- 上限は `data.ex05_params` で変えられる。なければ既定値(memory 1Gi・cpu 1)。一部だけ指定したら、残りは既定値
- アノテーション `policy.example.com/exempt-until` に未来の日時(RFC 3339)があれば、期限まで検査しない(一時的な例外)。形式が正しくなければ、それ自体を違反として報告する

**with でモックする**: テストの中で、`input`・`data` の一部・組み込み関数を差し替えられる。

```rego
test_params_can_be_overridden if {
	count(ex05.deny) == 0 with input as d with data.ex05_params as {"max_memory": "2Gi", "max_cpu": "2"}
}

test_exempt_before_deadline if {
	count(ex05.deny) == 0 with input as d with time.now_ns as time.parse_rfc3339_ns("2026-12-01T00:00:00Z")
}
```

`time.now_ns()` のように**実行するたびに結果が変わる関数**は、モックしないとテストの結果が日によって変わる。

**data 全体を参照しない**: ポリシーの中で `object.get(data, "ex05_params", {})` と書くと、`data` 全体(ポリシー自身やテストも含む)を参照することになり、**再帰のエラー**になる。
`data.ex05_params` のように、必要な場所だけを参照する(対象のポリシーの `params` の書き方を見る)。

**カバレッジ**: `opa test --coverage` で、テストで評価された行の割合が分かる。ただし「評価された」だけで「結果を確かめた」とは限らない。
カバレッジが 100% でも、境界値(上限ちょうど)を確かめていなければ、`>` と `>=` の取り違えは見逃す。

**ミューテーション検査**: ポリシーにわざと小さなバグを入れたもの(ミュータント)に対して、テストを実行する。テストが**失敗すれば検出**、通ってしまえば見逃し。
`exercises/ex05/mutants/` に9個ある。**課題が終わるまで中身は読まない**(`make test EX=05` が、見逃したものの説明を出してくれる)。

## 4. 実装する機能

`starter/ex05/ex05_test.rego` にテストを書く。まず「何を確かめるべきか」を箇条書きにしてから書くとよい。

## 5. 実装対象ファイル

`starter/ex05/ex05_test.rego`。**`policy.rego` は変更しない**(合格の判定には、`exercises/ex05/policy.rego` の正本を使う)。

## 6. 受け入れ条件

1. 自分のテストが、正しいポリシーですべて通る
2. `policy.rego` のカバレッジが 90% 以上
3. 9個のミュータントをすべて検出する

## 7. テスト方法

```bash
make test EX=05
opa test starter/ex05 -v
opa test starter/ex05 --coverage --format json | jq '.files["starter/ex05/policy.rego"]'   # 通っていない行(not_covered)
```

## 8. 段階的なヒント

<details><summary>ヒント1(考え方)</summary>

ポリシーの条件ごとに「成り立つ場合」と「成り立たない場合」を書く。数値の比較には「ちょうど」「少し超える」の2つを書く。
例外の期限には「前」「後」「形式が正しくない」の3つを書く。
</details>

<details><summary>ヒント2(Rego の書き方)</summary>

- テスト用のマニフェストを作る関数(`deployment(containers, annotations)` など)を作ると、テストが短くなる
- 違反の内容まで確かめる: `ex05.deny == {"コンテナ app: limits.memory がありません"}`。`count(ex05.deny) > 0` だけだと、別の理由の違反でも通ってしまう
- 「Deployment 以外は検査しない」も確かめる
</details>

<details><summary>ヒント3(見逃しやすいもの)</summary>

- 上限ちょうど(`1Gi`)は許可
- `limits` に `cpu` だけがある(memory がない)
- `initContainers` の違反
- パラメータを一部だけ指定したとき
</details>

## 9. 発展課題

- 自分でミュータントを1つ考え、`exercises/ex05/mutants/` の形で作って、テストが検出するか試す(教材の作者は `scripts/genmutants.py` で作っている)
- パラメータ化テスト(ルールの頭にテストケースの名前を変数として書く書き方)で、境界値のテストをまとめる。[Policy Testing](https://www.openpolicyagent.org/docs/policy-testing) の「Parameterized Tests」を参照

## 10. 完了後に理解しておくべきこと

1. カバレッジ 100% でもバグを見逃すのはなぜか
2. `time.now_ns()` を使うポリシーのテストで、モックしないと何が起きるか
3. `count(deny) > 0` で確かめるテストの弱点は
4. ポリシーの中で `data` 全体を参照すると、なぜ再帰になるのか
