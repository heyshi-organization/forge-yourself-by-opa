# 課題03の受け入れテスト
package exercises.ex03_test

import data.ex03

deployment(spec) := {"kind": "Deployment", "metadata": {"name": "web"}, "spec": {"template": {"spec": spec}}}

limits := {"limits": {"cpu": "500m", "memory": "256Mi"}}

full_spec := {
	"initContainers": [{"name": "init", "image": "registry.example.com/init:1.0.0", "resources": limits}],
	"containers": [
		{"name": "app", "image": "registry.example.com/app:1.2.3", "resources": limits},
		{"name": "proxy", "image": "ghcr.io/example-org/proxy:2.0.0", "resources": limits},
	],
	"ephemeralContainers": [{"name": "debug", "image": "registry.example.com/debug:1.0.0"}],
}

# all_containers: 3種類のフィールドのコンテナをすべて集め、field を付ける
test_all_containers_collects_every_kind if {
	cs := ex03.all_containers with input as deployment(full_spec)
	count(cs) == 4
	{c.name: c.field | some c in cs} == {
		"init": "initContainers",
		"app": "containers",
		"proxy": "containers",
		"debug": "ephemeralContainers",
	}
}

# all_containers: フィールドがなくてもエラーにならない
test_all_containers_with_missing_fields if {
	ex03.all_containers == [{"name": "a", "image": "x", "field": "containers"}] with input as deployment({"containers": [{"name": "a", "image": "x"}]})
}

# images: 重複を除いた集合
test_images_is_a_set if {
	spec := {"containers": [{"name": "a", "image": "x:1"}, {"name": "b", "image": "x:1"}]}
	ex03.images == {"x:1"} with input as deployment(spec)
}

# limits_by_container: limits があるコンテナだけ
test_limits_by_container if {
	spec := {"containers": [{"name": "a", "image": "x", "resources": limits}, {"name": "b", "image": "y"}]}
	ex03.limits_by_container == {"a": limits.limits} with input as deployment(spec)
}

# containers_without_limits: cpu か memory が欠けていれば対象。ephemeralContainers は対象外
test_containers_without_limits if {
	spec := {
		"initContainers": [{"name": "init", "image": "x", "resources": {"limits": {"cpu": "1"}}}],
		"containers": [{"name": "ok", "image": "x", "resources": limits}, {"name": "none", "image": "x"}],
		"ephemeralContainers": [{"name": "debug", "image": "x"}],
	}
	ex03.containers_without_limits == {"init", "none"} with input as deployment(spec)
}

# latest_images: initContainers も含めて検出する
test_latest_images if {
	spec := {
		"initContainers": [{"name": "init", "image": "registry.example.com/init:latest"}],
		"containers": [{"name": "app", "image": "registry.example.com/app:1.0.0"}],
	}
	ex03.latest_images == {"registry.example.com/init:latest"} with input as deployment(spec)
}

# all_images_allowed: すべて許可されたレジストリなら true
test_all_images_allowed_true if {
	ex03.all_images_allowed with input as deployment(full_spec)
}

# all_images_allowed: 1つでも外れていれば未定義
test_all_images_allowed_undefined if {
	spec := {"containers": [{"name": "a", "image": "registry.example.com/a:1"}, {"name": "b", "image": "docker.io/library/nginx:1.27"}]}
	not ex03.all_images_allowed with input as deployment(spec)
}

# host_path_volumes: hostPath のボリューム名だけ
test_host_path_volumes if {
	spec := {"containers": [], "volumes": [{"name": "data", "emptyDir": {}}, {"name": "host", "hostPath": {"path": "/var/run"}}]}
	ex03.host_path_volumes == {"host"} with input as deployment(spec)
}

# deny: 問題のないワークロードは違反なし
test_deny_empty_for_good_workload if {
	count(ex03.deny) == 0 with input as deployment(full_spec)
}

# deny: 課題文のメッセージで、違反ごとに1つずつ報告する
test_deny_messages if {
	spec := {
		"containers": [{"name": "app", "image": "docker.io/library/nginx:latest"}],
		"volumes": [{"name": "host", "hostPath": {"path": "/"}}],
	}
	ex03.deny == {
		"コンテナ app に limits.cpu と limits.memory を指定してください",
		"イメージ docker.io/library/nginx:latest: latest タグは使えません",
		"許可されていないレジストリのイメージがあります(許可: [\"ghcr.io/example-org/\", \"registry.example.com/\"])",
		"ボリューム host: hostPath は使えません",
	}
		with input as deployment(spec)
}
