# 課題01: OPA と Rego の基本
#
# Namespace のマニフェストを input にして、必須ラベル(owner・cost-center)の不足を報告する。
# 実行例: opa eval -d reference/ex01 -i scenarios/allowed/namespace-team-a.yaml 'data.ex01'
package ex01

# input が Namespace かどうか
# TODO(ex01): input.kind が "Namespace" のとき true になるルール is_namespace を書く

# owner ラベルがあるか(値が空文字でないこと)
# TODO(ex01): metadata.labels.owner があり、空文字でないとき true になるルール has_owner を書く

# cost-center ラベルがあるか(値が空文字でないこと)
# TODO(ex01): has_owner と同じように has_cost_center を書く(キーに「-」があるので labels["cost-center"] と書く)

# 違反のメッセージの集合。メッセージの文言は課題文のとおりにする。
# TODO(ex01): Namespace で owner がないとき「owner ラベルがありません」を deny に入れる
# TODO(ex01): Namespace で cost-center がないとき「cost-center ラベルがありません」を deny に入れる

# 許可するかどうか。Namespace で、違反が1つもないときだけ true。
# TODO(ex01): default を使って、条件を満たさないときは false になる allow を書く
