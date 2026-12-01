# 課題07: 自分で書くテスト(最低1つ)。直す前に、今の動きを固定するテストを書いておくと安心して直せる。
package ex07_test

import data.ex07

# @starter-begin ex07
inventory(ingresses) := {"namespace": {ns: {"networking.k8s.io/v1": {"Ingress": {ing.metadata.name: ing |
	some ing in ingresses
	ing.metadata.namespace == ns
}}} |
	some ns in {ing.metadata.namespace | some ing in ingresses}
}}

ingress(ns, name, hosts) := {
	"apiVersion": "networking.k8s.io/v1",
	"kind": "Ingress",
	"metadata": {"namespace": ns, "name": name},
	"spec": {"rules": [{"host": h} | some h in hosts]},
}

# 自分自身(更新)とは重複しない
test_update_of_same_ingress_is_allowed if {
	ing := ingress("team-a", "web", ["web.example.com"])
	count(ex07.violation) == 0 with input as ing with data.inventory as inventory([ing])
}

# @starter-else
#| # TODO(ex07): テストを1つ以上書く
# @starter-end
