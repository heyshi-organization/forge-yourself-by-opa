# 課題01: OPA と Rego の基本

**週1** / 実装場所: `starter/ex01/policy.rego`・`starter/ex01/ex01_test.rego`

## 1. 課題の目的

Namespace のマニフェストを受け取り、必須のラベル(`owner`・`cost-center`)がなければ違反を報告するポリシーを書く。
あわせて、Rego のルールの基本と、`opa eval`・`opa test` の使い方に慣れる。

## 2. 学習する概念

Policy as Code / OPA の役割(決定だけを返す)/ `input` と `data` / パッケージ / ルール(完全ルール・部分ルール)/ `if` と `contains`(Rego v1)/ `default` / 未定義 / `not` / `opa eval`・`opa run`・`opa test`

## 3. 背景知識

**OPA は「決定」だけを返す**: OPA は、受け取ったデータ(`input`)を、ポリシー(Rego)で評価して、結果(JSON)を返すだけのエンジン。
「拒否する」「警告する」などの**実行**は、OPA を呼び出す側(この教材では Conftest や Gatekeeper)がする。
そのため、同じポリシーを、CI(Conftest)にもクラスタ(Gatekeeper)にも使える。

**input と data**: `input` は評価する対象(この章では Namespace のマニフェスト)。`data` は、ポリシーそのもの(パッケージ)と、外から渡す設定(06章で使う)が入る場所。
`package ex01` のルール `deny` は、`data.ex01.deny` で参照できる。

**ルールの書き方(Rego v1)**: OPA 1.0 から、Rego v1 の構文が既定になった([ADR-0002](../adr/0002-rego-v1.md))。ルールの本体の前に `if` を書く。

```rego
package ex01

# 完全ルール: 値を1つ持つ。条件が成り立たなければ「未定義」
is_namespace if input.kind == "Namespace"

# 部分ルール: 集合を作る。条件が成り立つたびに要素が増える
deny contains "owner ラベルがありません" if {
	is_namespace
	not has_owner
}
```

ルールの本体の式は、**すべて成り立ったとき**だけルールが定義される(AND)。1つでも成り立たなければ、ルールは**未定義**になる(`false` ではない)。

**未定義と default**: `allow` のようなルールで「成り立たないときは false」にしたいときは `default allow := false` と書く。
`default` がなければ、成り立たないときの `allow` は未定義で、`opa eval` の結果は `{}`(何もない)になる。

**not**: `not has_owner` は「`has_owner` が未定義(または false)のとき成り立つ」。
`input.metadata.labels.owner` そのものがなければ、`has_owner` は未定義になり、`not has_owner` は成り立つ。

**キーに「-」があるとき**: `input.metadata.labels.cost-center` とは書けない(引き算と解釈される)。`input.metadata.labels["cost-center"]` と書く。

**テスト**: `opa test` は、名前が `test_` で始まるルールを実行し、**定義されれば合格・未定義なら不合格**とする。
`with input as {...}` で、そのテストの中だけ `input` を差し替える。

```rego
test_allow_with_required_labels if {
	ex01.allow with input as {"kind": "Namespace", "metadata": {"labels": {"owner": "team-a", "cost-center": "cc-1001"}}}
}
```

ルールやテストの名前には ASCII の文字しか使えない(日本語は使えない)。説明はコメントに書く。

## 4. 実装する機能

| ルール | 内容 |
|---|---|
| `is_namespace` | `input.kind` が `"Namespace"` なら true |
| `has_owner` | `metadata.labels.owner` があり、空文字でなければ true |
| `has_cost_center` | `metadata.labels["cost-center"]` があり、空文字でなければ true |
| `deny` | Namespace で owner がなければ `"owner ラベルがありません"`、cost-center がなければ `"cost-center ラベルがありません"` を入れる集合 |
| `allow` | Namespace で、`deny` が空なら true。それ以外は false(`default` を使う) |

## 5. 実装対象ファイル

- `starter/ex01/policy.rego` の `TODO(ex01)`
- `starter/ex01/ex01_test.rego`: **自分のテストを1つ以上**書く

## 6. 受け入れ条件

`exercises/ex01/ex01_test.rego` の各テストの上のコメントが受け入れ条件。例:「値が空文字のラベルは『ない』とみなす」「違反があれば allow は false(未定義ではなく false)」

## 7. テスト方法

```bash
make test EX=01                  # 受け入れテスト + 自分のテスト
opa test starter/ex01 -v         # 自分のテストだけ(詳しく)
opa eval -d starter/ex01 -i scenarios/allowed/namespace-team-a.yaml 'data.ex01'                       # 通るべき Namespace
opa eval -d starter/ex01 -i scenarios/denied/required-labels--namespace-missing-owner.yaml 'data.ex01.deny'
opa run starter/ex01             # REPL。data.ex01.deny などを打って試す(終了は Ctrl-D)
```

## 8. 段階的なヒント

<details><summary>ヒント1(考え方)</summary>

「違反を集める `deny`」と「最終的な判断の `allow`」を分ける。`allow` は `count(deny) == 0` を使って書ける。
</details>

<details><summary>ヒント2(Rego の書き方)</summary>

- 値の比較は `==`。`input.metadata.labels.owner != ""` は、owner がないと未定義になる(だから `not has_owner` が成り立つ)
- `deny contains "メッセージ" if { 条件1; 条件2 }` のように、同じ名前の部分ルールを2つ書いてよい
</details>

<details><summary>ヒント3(ほぼ答え)</summary>

```rego
has_owner if input.metadata.labels.owner != ""

default allow := false

allow if {
	is_namespace
	count(deny) == 0
}
```
</details>

## 9. 発展課題

- `opa eval` に `--format pretty` や `--explain full` を付けて、評価の過程を見る
- ラベルの一覧をルールの外に出し(`required := {"owner", "cost-center"}`)、集合の差(`required - provided`)で不足を求める書き方にしてみる(03章で扱う内包表記を先取りする)

## 10. 完了後に理解しておくべきこと

1. OPA が「拒否」まではしないのはなぜか。誰が拒否するのか
2. ルールが「未定義」になるのはどんなときか。`false` との違いは
3. `default allow := false` がないと、`allow` の結果はどうなるか
4. `not has_owner` は、owner ラベルの値が `""` のとき・ラベルがないとき・`labels` そのものがないときに、それぞれどうなるか
