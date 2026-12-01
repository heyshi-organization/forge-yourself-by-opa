# 課題01: OPA と Rego の基本
#
# Namespace のマニフェストを input にして、必須ラベル(owner・cost-center)の不足を報告する。
# 実行例: opa eval -d reference/ex01 -i scenarios/allowed/namespace-team-a.yaml 'data.ex01'
package ex01

# input が Namespace かどうか
# @starter-begin ex01
is_namespace if input.kind == "Namespace"

# @starter-else
#| # TODO(ex01): input.kind が "Namespace" のとき true になるルール is_namespace を書く
#|
# @starter-end
# owner ラベルがあるか(値が空文字でないこと)
# @starter-begin ex01
has_owner if input.metadata.labels.owner != ""

# @starter-else
#| # TODO(ex01): metadata.labels.owner があり、空文字でないとき true になるルール has_owner を書く
#|
# @starter-end
# cost-center ラベルがあるか(値が空文字でないこと)
# @starter-begin ex01
has_cost_center if input.metadata.labels["cost-center"] != ""

# @starter-else
#| # TODO(ex01): has_owner と同じように has_cost_center を書く(キーに「-」があるので labels["cost-center"] と書く)
#|
# @starter-end
# 違反のメッセージの集合。メッセージの文言は課題文のとおりにする。
# @starter-begin ex01
deny contains "owner ラベルがありません" if {
	is_namespace
	not has_owner
}

deny contains "cost-center ラベルがありません" if {
	is_namespace
	not has_cost_center
}

# @starter-else
#| # TODO(ex01): Namespace で owner がないとき「owner ラベルがありません」を deny に入れる
#| # TODO(ex01): Namespace で cost-center がないとき「cost-center ラベルがありません」を deny に入れる
#|
# @starter-end
# 許可するかどうか。Namespace で、違反が1つもないときだけ true。
# @starter-begin ex01
default allow := false

allow if {
	is_namespace
	count(deny) == 0
}

# @starter-else
#| # TODO(ex01): default を使って、条件を満たさないときは false になる allow を書く
# @starter-end
