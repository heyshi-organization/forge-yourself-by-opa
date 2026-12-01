# 課題09の受け入れテスト(Conftest の入口 package main の動き)
package exercises.ex09_test

import data.main

resources := {"requests": {"cpu": "100m", "memory": "128Mi"}, "limits": {"cpu": "500m", "memory": "256Mi"}}

deployment(image, labels) := {
	"kind": "Deployment",
	"metadata": {"name": "web", "labels": labels},
	"spec": {"template": {"spec": {"securityContext": {"runAsNonRoot": true}, "containers": [{
		"name": "app",
		"image": image,
		"resources": resources,
		"securityContext": {"allowPrivilegeEscalation": false},
	}]}}},
}

# 違反がなければ deny は空
test_no_violations if {
	count(main.deny) == 0 with input as deployment("registry.example.com/team-a/web:1.4.2", {"owner": "team-a"})
}

# 課題06の5つのポリシーの違反を、ポリシー名と「種類/名前」を付けて集める
test_deny_collects_all_policies if {
	main.deny == {
		"[allowed_images] Deployment/web: コンテナ app: イメージ nginx:latest は許可されたレジストリのものではありません",
		"[allowed_images] Deployment/web: コンテナ app: イメージ nginx:latest のタグ latest は使えません",
	}
		with input as deployment("nginx:latest", {"owner": "team-a"})
	main.deny == {"[required_labels] Namespace/x: ラベル owner がありません"} with input as {"kind": "Namespace", "metadata": {"name": "x", "labels": {"cost-center": "cc-1001"}}}
	main.deny == {"[service_type] Service/lb: Service の type LoadBalancer は使えません(使えるもの: [\"ClusterIP\"])"} with input as {"kind": "Service", "metadata": {"name": "lb"}, "spec": {"type": "LoadBalancer"}}
}

# data.params でポリシーのパラメータを変えられる
test_deny_uses_params if {
	count(main.deny) == 0 with input as deployment("nginx:1.27", {"owner": "team-a"}) with data.params.allowed_images as {"patterns": ["docker.io/**"]}
}

# owner ラベルのないワークロードは warn(deny ではない)
test_warn_missing_owner if {
	d := deployment("registry.example.com/team-a/web:1.4.2", {})
	main.warn == {"[recommended_labels] Deployment/web: owner ラベルを付けると、問い合わせ先が分かる"} with input as d
	count(main.deny) == 0 with input as d
}

# ワークロード以外には warn を出さない
test_no_warn_for_other_kinds if {
	count(main.warn) == 0 with input as {"kind": "Service", "metadata": {"name": "web"}, "spec": {}}
}
