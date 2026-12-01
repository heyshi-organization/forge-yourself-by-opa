# lab04 の受け入れテスト: フィールドを書かないことで、すり抜けられない
package exercises.ex08.lab04_test

import data.ex08.lab04

pod(pod_sc, container_sc) := {"kind": "Pod", "spec": {
	"securityContext": pod_sc,
	"containers": [{"name": "app", "securityContext": container_sc}],
}}

# false と明示したものは、もともと拒否できている
test_explicit_false_is_denied if {
	count(lab04.violation) == 1 with input as pod({}, {"runAsNonRoot": false})
}

# すり抜け1: securityContext を書かない(既定では root で動きうる)
test_missing_security_context_is_denied if {
	count(lab04.violation) == 1 with input as {"kind": "Pod", "spec": {"containers": [{"name": "app"}]}}
}

# すり抜け2: runAsNonRoot だけを書かない
test_missing_run_as_non_root_is_denied if {
	count(lab04.violation) == 1 with input as pod({}, {"readOnlyRootFilesystem": true})
}

# Pod 全体の true は、すべてのコンテナに効く
test_pod_level_true_is_allowed if {
	count(lab04.violation) == 0 with input as pod({"runAsNonRoot": true}, {})
}

# コンテナの true は通る
test_container_level_true_is_allowed if {
	count(lab04.violation) == 0 with input as pod({}, {"runAsNonRoot": true})
}

# コンテナの false は、Pod 全体の true より優先する
test_container_false_overrides_pod_true if {
	count(lab04.violation) == 1 with input as pod({"runAsNonRoot": true}, {"runAsNonRoot": false})
}
