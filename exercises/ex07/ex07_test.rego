# 課題07の受け入れテスト。直したあとも、動きが変わっていないことを確かめる。
# 最後の2つは件数の多いデータで、遅い書き方だと時間切れ(opa test の --timeout)で失敗する。
package exercises.ex07_test

import data.ex07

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

existing := [
	ingress("team-a", "web", ["web.example.com", "api.example.com"]),
	ingress("team-b", "shop", ["shop.example.com"]),
	ingress("team-b", "shop-v2", ["shop.example.com"]),
]

# 新しいホスト名は許可する
test_new_host_is_allowed if {
	count(ex07.violation) == 0 with input as ingress("team-c", "blog", ["blog.example.com"]) with data.inventory as inventory(existing)
}

# 既存と同じホスト名は、使っている Ingress を示して拒否する
test_duplicated_host_is_denied if {
	ex07.violation == {{
		"msg": "ホスト api.example.com は team-a/web が使っています",
		"details": {"host": "api.example.com", "owner": "team-a/web"},
	}}
		with input as ingress("team-c", "api", ["api.example.com"]) with data.inventory as inventory(existing)
}

# 自分自身の更新は重複とみなさない
test_update_is_allowed if {
	count(ex07.violation) == 0 with input as existing[0] with data.inventory as inventory(existing)
}

# host のないルール(すべてのホスト)は対象外
test_rule_without_host_is_ignored if {
	ing := {"kind": "Ingress", "metadata": {"namespace": "team-c", "name": "x"}, "spec": {"rules": [{"http": {}}]}}
	count(ex07.violation) == 0 with input as ing with data.inventory as inventory(existing)
}

# 既存の中で重複しているホスト名の一覧
test_duplicated_hosts if {
	ex07.duplicated_hosts == {"shop.example.com"} with data.inventory as inventory(existing)
}

# Ingress 以外は検査しない
test_other_kinds_are_ignored if {
	count(ex07.violation) == 0 with input as {"kind": "Service", "metadata": {"namespace": "team-a", "name": "web"}} with data.inventory as inventory(existing)
}

# 3000件: 重複の一覧
many := [ingress(sprintf("team-%d", [i % 50]), sprintf("app-%d", [i]), [sprintf("app-%d.example.com", [i % 2990])]) | some i in numbers.range(0, 2999)]

test_duplicated_hosts_with_many_ingresses if {
	count(ex07.duplicated_hosts) == 10 with data.inventory as inventory(many)
}

# 3000件: 入力の検査
test_violation_with_many_ingresses if {
	count(ex07.violation) == 2 with input as ingress("team-x", "new", ["app-1.example.com"]) with data.inventory as inventory(many)
}
