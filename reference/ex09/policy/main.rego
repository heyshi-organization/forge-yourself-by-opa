# 課題09: Conftest の入口。
# Conftest は既定で package main の deny・violation・warn を見る。
# 課題06のポリシー(data.ex06.policies.*)の違反を集めて、Conftest の形で返す。
#
#   conftest test -p starter/ex06 -p starter/ex09/policy -d starter/ex09/data scenarios/allowed/deployment-web.yaml
#
# regal ignore:directory-package-mismatch
package main

import data.ex06.lib.k8s
import data.ex06.policies

# @starter-begin ex09
# すべてのポリシーの違反を、「[ポリシー名] 種類/名前: メッセージ」の形で deny に入れる
deny contains msg if {
	some name, policy in policies
	some v in policy.violation
	msg := sprintf("[%s] %s: %s", [name, k8s.display_name(input), v.msg])
}

# 警告(失敗にはしない): ワークロードに owner ラベルがない
warn contains msg if {
	k8s.is_workload(input)
	not input.metadata.labels.owner
	msg := sprintf("[recommended_labels] %s: owner ラベルを付けると、問い合わせ先が分かる", [k8s.display_name(input)])
}

# @starter-else
#| # TODO(ex09): data.ex06.policies の下のすべてのポリシーの violation を集めて deny に入れる。
#| #             メッセージは「[ポリシー名] 種類/名前: 違反のメッセージ」
#|
#| # TODO(ex09): ワークロード(k8s.is_workload)に owner ラベルがないときの warn を書く。
#| #             メッセージは「[recommended_labels] 種類/名前: owner ラベルを付けると、問い合わせ先が分かる」
# @starter-end
