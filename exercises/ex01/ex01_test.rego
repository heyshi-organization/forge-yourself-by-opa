# 課題01の受け入れテスト。テストの名前とコメントが受け入れ条件。
# 実行: make test EX=01
package exercises.ex01_test

import data.ex01

namespace(labels) := {
	"apiVersion": "v1",
	"kind": "Namespace",
	"metadata": {"name": "team-a", "labels": labels},
}

# is_namespace: Namespace なら true
test_is_namespace_true_for_namespace if {
	ex01.is_namespace with input as namespace({})
}

# is_namespace: Namespace 以外では true にならない(未定義)
test_is_namespace_undefined_for_other_kind if {
	not ex01.is_namespace with input as {"kind": "ConfigMap"}
}

# 必須ラベルがそろっていれば deny は空で、allow は true
test_allow_when_required_labels_exist if {
	count(ex01.deny) == 0 with input as namespace({"owner": "team-a", "cost-center": "cc-1001"})
	ex01.allow with input as namespace({"owner": "team-a", "cost-center": "cc-1001"})
}

# owner がないときは「owner ラベルがありません」
test_deny_missing_owner if {
	ex01.deny == {"owner ラベルがありません"} with input as namespace({"cost-center": "cc-1001"})
}

# cost-center がないときは「cost-center ラベルがありません」
test_deny_missing_cost_center if {
	ex01.deny == {"cost-center ラベルがありません"} with input as namespace({"owner": "team-a"})
}

# 値が空文字のラベルは「ない」とみなす
test_deny_empty_label_values if {
	count(ex01.deny) == 2 with input as namespace({"owner": "", "cost-center": ""})
}

# metadata.labels そのものがなくても、2つとも報告する
test_deny_when_labels_field_is_missing if {
	count(ex01.deny) == 2 with input as {"apiVersion": "v1", "kind": "Namespace", "metadata": {"name": "x"}}
}

# 違反があれば allow は false(未定義ではなく false)
test_allow_is_false_when_violations_exist if {
	ex01.allow == false with input as namespace({"owner": "team-a"})
}

# Namespace 以外は検査しない: deny は空で、allow は false
test_other_kind_is_not_checked if {
	count(ex01.deny) == 0 with input as {"kind": "ConfigMap", "metadata": {"name": "x"}}
	ex01.allow == false with input as {"kind": "ConfigMap", "metadata": {"name": "x"}}
}
