# 課題01: 自分で書くテスト。
# 受け入れテスト(exercises/ex01/)とは別に、自分で考えたケースを書く。最低1つ。
# 実行: opa test starter/ex01 -v
package ex01_test

import data.ex01

# @starter-begin ex01
ns(labels) := {
	"apiVersion": "v1",
	"kind": "Namespace",
	"metadata": {"name": "team-a", "labels": labels},
}

# ラベルがそろっていれば許可する
test_allow_with_required_labels if {
	ex01.allow with input as ns({"owner": "team-a", "cost-center": "cc-1001"})
}

# owner の値が空文字なら拒否する
test_deny_empty_owner if {
	"owner ラベルがありません" in ex01.deny with input as ns({"owner": "", "cost-center": "cc-1001"})
}

# labels そのものがなくても、2つとも報告する
test_deny_without_labels if {
	count(ex01.deny) == 2 with input as {"apiVersion": "v1", "kind": "Namespace", "metadata": {"name": "x"}}
}

# @starter-else
#| # 例:
#| # # ラベルがそろっていれば許可する(テスト名に日本語は使えないので、説明はコメントに書く)
#| # test_allow_with_required_labels if {
#| # 	ex01.allow with input as {"kind": "Namespace", "metadata": {"labels": {"owner": "team-a", "cost-center": "cc-1001"}}}
#| # }
#|
#| # TODO(ex01): テストを1つ以上書く
# @starter-end
