# 課題06の受け入れテスト
package exercises.ex06_test

import data.ex06.lib.k8s
import data.ex06.policies.allowed_images
import data.ex06.policies.container_resources
import data.ex06.policies.pod_security
import data.ex06.policies.required_labels
import data.ex06.policies.service_type

msgs(violations) := {v.msg | some v in violations}

resources := {"requests": {"cpu": "100m", "memory": "128Mi"}, "limits": {"cpu": "500m", "memory": "256Mi"}}

good_container := {
	"name": "app",
	"image": "registry.example.com/team-a/app:1.2.3",
	"resources": resources,
	"securityContext": {"allowPrivilegeEscalation": false},
}

good_spec := {"securityContext": {"runAsNonRoot": true}, "containers": [good_container]}

deployment(spec) := {"kind": "Deployment", "metadata": {"name": "web"}, "spec": {"template": {"spec": spec}}}

# ---- lib/k8s ----

# pod_spec / is_workload: マニフェストを引数で受け取る。ReplicaSet も含む
test_lib_pod_spec if {
	k8s.pod_spec(deployment(good_spec)) == good_spec
	k8s.pod_spec({"kind": "ReplicaSet", "spec": {"template": {"spec": good_spec}}}) == good_spec
	k8s.pod_spec({"kind": "CronJob", "spec": {"jobTemplate": {"spec": {"template": {"spec": good_spec}}}}}) == good_spec
	k8s.is_workload({"kind": "Pod", "spec": {}})
	not k8s.is_workload({"kind": "Service", "spec": {}})
}

# containers / resource_containers: field を付け、ephemeralContainers を区別する
test_lib_containers if {
	spec := {"containers": [{"name": "a"}], "ephemeralContainers": [{"name": "e"}]}
	k8s.containers(deployment(spec)) == [{"name": "a", "field": "containers"}, {"name": "e", "field": "ephemeralContainers"}]
	k8s.resource_containers(deployment(spec)) == [{"name": "a", "field": "containers"}]
}

# display_name: 種類/名前
test_lib_display_name if {
	k8s.display_name(deployment(good_spec)) == "Deployment/web"
	k8s.display_name({"kind": "Pod", "metadata": {}}) == "Pod/(名前なし)"
}

# ---- 違反の形 ----

# すべてのポリシーで、違反は {"msg": 文字列, "details": オブジェクト}
test_violation_shape if {
	bad := deployment({"containers": [{"name": "x", "image": "nginx", "securityContext": {"privileged": true}}]})
	vs := (allowed_images.violation | container_resources.violation) | pod_security.violation with input as bad
	count(vs) > 0
	every v in vs {
		is_string(v.msg)
		is_object(v.details)
		object.keys(v) == {"msg", "details"}
	}
}

# ---- required_labels ----

namespace(labels) := {"kind": "Namespace", "metadata": {"name": "team-a", "labels": labels}}

# 既定: Namespace に owner と cost-center(cc- + 数字4桁)
test_required_labels_default if {
	count(required_labels.violation) == 0 with input as namespace({"owner": "team-a", "cost-center": "cc-1001"})
	msgs(required_labels.violation) == {"ラベル owner がありません", "ラベル cost-center がありません"} with input as namespace({})
}

# 値の形式が合わなければ、値と正規表現をメッセージに含める
test_required_labels_invalid_value if {
	msgs(required_labels.violation) == {"ラベル cost-center の値 \"1001\" は形式 ^cc-[0-9]{4}$ に合いません"} with input as namespace({"owner": "team-a", "cost-center": "1001"})
}

# details に、どのラベルかを入れる
test_required_labels_details if {
	vs := required_labels.violation with input as namespace({"cost-center": "cc-1001"})
	vs == {{"msg": "ラベル owner がありません", "details": {"missing_label": "owner"}}}
}

# パラメータで、種類とラベルを変えられる。指定しなかった項目は既定値
test_required_labels_params if {
	p := {"kinds": ["Deployment"], "labels": [{"key": "app", "allowed_regex": "^[a-z]+$"}]}
	msgs(required_labels.violation) == {"ラベル app がありません"} with input as deployment(good_spec) with data.params.required_labels as p
	count(required_labels.violation) == 0 with input as namespace({}) with data.params.required_labels as p
	count(required_labels.violation) == 0 with input as deployment(good_spec) with data.params.required_labels as {"labels": []}
}

# ---- allowed_images ----

pod_with_image(img) := {"kind": "Pod", "metadata": {"name": "p"}, "spec": {"containers": [{"name": "app", "image": img}]}}

# 既定で許可するもの
test_allowed_images_default_allowed if {
	every img in ["registry.example.com/team-a/app:1.2.3", "ghcr.io/example-org/proxy:2.0.0"] {
		count(allowed_images.violation) == 0 with input as pod_with_image(img)
	}
}

# 許可されていないレジストリ・似た名前のレジストリ
test_allowed_images_registry if {
	msgs(allowed_images.violation) == {"コンテナ app: イメージ nginx:1.27 は許可されたレジストリのものではありません"} with input as pod_with_image("nginx:1.27")
	msgs(allowed_images.violation) == {"コンテナ app: イメージ registry.example.com.evil.test/app:1.0 は許可されたレジストリのものではありません"} with input as pod_with_image("registry.example.com.evil.test/app:1.0")
}

# 使えないタグ(省略は latest)
test_allowed_images_tag if {
	msgs(allowed_images.violation) == {"コンテナ app: イメージ registry.example.com/app のタグ latest は使えません"} with input as pod_with_image("registry.example.com/app")
	msgs(allowed_images.violation) == {"コンテナ app: イメージ registry.example.com/app:dev のタグ dev は使えません"} with input as pod_with_image("registry.example.com/app:dev")
		with data.params.allowed_images as {"disallowed_tags": ["latest", "dev"]}
}

# 解釈できないイメージ名
test_allowed_images_unparsable if {
	msgs(allowed_images.violation) == {"コンテナ app: イメージ名 \"app:bad tag\" を解釈できません"} with input as pod_with_image("app:bad tag")
}

# initContainers・ephemeralContainers も検査する
test_allowed_images_all_containers if {
	spec := {
		"containers": [good_container],
		"initContainers": [{"name": "init", "image": "busybox:1.36"}],
		"ephemeralContainers": [{"name": "debug", "image": "busybox:1.36"}],
	}
	count(allowed_images.violation) == 2 with input as deployment(spec)
}

# ---- container_resources ----

# 欠けている requests / limits を1つずつ報告する。ephemeralContainers は対象外
test_container_resources_missing if {
	spec := {
		"containers": [{"name": "app", "resources": {"limits": {"cpu": "1", "memory": "1Gi"}}}],
		"ephemeralContainers": [{"name": "debug"}],
	}
	msgs(container_resources.violation) == {
		"コンテナ app: resources.requests.cpu がありません",
		"コンテナ app: resources.requests.memory がありません",
	}
		with input as deployment(spec)
}

# limits の上限(既定は cpu 2・memory 2Gi)。単位が違っても比べられる
test_container_resources_max if {
	over := {"requests": {"cpu": "1", "memory": "1Gi"}, "limits": {"cpu": "2500m", "memory": "3Gi"}}
	msgs(container_resources.violation) == {
		"コンテナ app: limits.cpu 2500m は上限 2 を超えています",
		"コンテナ app: limits.memory 3Gi は上限 2Gi を超えています",
	}
		with input as deployment({"containers": [{"name": "app", "resources": over}]})
	exact := {"requests": {"cpu": "1", "memory": "1Gi"}, "limits": {"cpu": 2, "memory": "2048Mi"}}
	count(container_resources.violation) == 0 with input as deployment({"containers": [{"name": "app", "resources": exact}]})
}

# 上限はパラメータで変えられる
test_container_resources_params if {
	big := {"requests": {"cpu": "1", "memory": "1Gi"}, "limits": {"cpu": "4", "memory": "8Gi"}}
	count(container_resources.violation) == 0 with input as deployment({"containers": [{"name": "app", "resources": big}]})
		with data.params.container_resources as {"max_cpu": "4", "max_memory": "8Gi"}
}

# ---- pod_security ----

# 安全なワークロードは違反なし
test_pod_security_good if {
	count(pod_security.violation) == 0 with input as deployment(good_spec)
}

# 違反を種類ごとに報告する
test_pod_security_violations if {
	spec := {
		"hostNetwork": true,
		"hostPID": false,
		"volumes": [{"name": "root", "hostPath": {"path": "/"}}],
		"containers": [{"name": "app", "securityContext": {"privileged": true, "runAsNonRoot": true}}],
	}
	msgs(pod_security.violation) == {
		"コンテナ app: 特権コンテナは使えません",
		"コンテナ app: securityContext.allowPrivilegeEscalation: false を指定してください",
		"hostNetwork は使えません",
		"ボリューム root: hostPath は使えません",
	}
		with input as deployment(spec)
}

# root の判定は課題02と同じ(コンテナの false は Pod の true より優先)
test_pod_security_run_as_non_root if {
	c := object.union(good_container, {"securityContext": {"allowPrivilegeEscalation": false, "runAsNonRoot": false}})
	msgs(pod_security.violation) == {"コンテナ app: root 以外で動かしてください(runAsNonRoot: true)"} with input as deployment({"securityContext": {"runAsNonRoot": true}, "containers": [c]})
}

# ---- service_type ----

# type の省略は ClusterIP
test_service_type if {
	count(service_type.violation) == 0 with input as {"kind": "Service", "spec": {"ports": []}}
	msgs(service_type.violation) == {"Service の type LoadBalancer は使えません(使えるもの: [\"ClusterIP\"])"} with input as {"kind": "Service", "spec": {"type": "LoadBalancer"}}
	count(service_type.violation) == 0 with input as {"kind": "Service", "spec": {"type": "NodePort"}}
		with data.params.service_type as {"allowed_types": ["ClusterIP", "NodePort"]}
	count(service_type.violation) == 0 with input as {"kind": "ConfigMap"}
}
