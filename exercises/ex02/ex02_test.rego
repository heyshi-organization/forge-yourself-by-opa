# 課題02の受け入れテスト。テストの名前とコメントが受け入れ条件。
package exercises.ex02_test

import data.ex02

pod(spec) := {"apiVersion": "v1", "kind": "Pod", "metadata": {"name": "p"}, "spec": spec}

wrap(kind, spec) := {"kind": kind, "spec": {"template": {"spec": spec}}}

cronjob(spec) := {"kind": "CronJob", "spec": {"jobTemplate": {"spec": {"template": {"spec": spec}}}}}

safe_spec := {
	"securityContext": {"runAsNonRoot": true},
	"containers": [{"name": "app", "image": "registry.example.com/app:1.0.0"}],
}

privileged_spec := {
	"securityContext": {"runAsNonRoot": true},
	"containers": [
		{"name": "app"},
		{"name": "debug", "securityContext": {"privileged": true}},
	],
}

# is_workload: 6種類のワークロードで true、それ以外では未定義
test_is_workload if {
	every kind in ["Pod", "Deployment", "StatefulSet", "DaemonSet", "Job", "CronJob"] {
		ex02.is_workload with input as {"kind": kind}
	}
	not ex02.is_workload with input as {"kind": "Service"}
}

# pod_spec: 種類ごとに正しい場所から取り出す
test_pod_spec_by_kind if {
	ex02.pod_spec == safe_spec with input as pod(safe_spec)
	ex02.pod_spec == safe_spec with input as wrap("Deployment", safe_spec)
	ex02.pod_spec == safe_spec with input as wrap("Job", safe_spec)
	ex02.pod_spec == safe_spec with input as cronjob(safe_spec)
}

# pod_spec: ワークロード以外では未定義(エラーにならない)
test_pod_spec_undefined_for_other_kinds if {
	not ex02.pod_spec with input as {"kind": "ConfigMap", "data": {}}
}

# any_privileged: どれか1つでも privileged: true なら true
test_any_privileged if {
	ex02.any_privileged with input as pod(privileged_spec)
	not ex02.any_privileged with input as pod(safe_spec)
}

# any_privileged: privileged が false や文字列 "true" のときは true にならない
test_any_privileged_requires_boolean_true if {
	not ex02.any_privileged with input as pod({"containers": [{"name": "a", "securityContext": {"privileged": false}}]})
	not ex02.any_privileged with input as pod({"containers": [{"name": "a", "securityContext": {"privileged": "true"}}]})
}

# container_runs_as_non_root: コンテナの true は Pod の指定がなくても十分
test_container_true_is_enough if {
	spec := {"containers": [{"name": "a", "securityContext": {"runAsNonRoot": true}}]}
	ex02.all_run_as_non_root with input as pod(spec)
}

# container_runs_as_non_root: コンテナで false と明示したら、Pod 全体が true でも root で動きうる
test_container_false_overrides_pod if {
	spec := {
		"securityContext": {"runAsNonRoot": true},
		"containers": [{"name": "a", "securityContext": {"runAsNonRoot": false}}],
	}
	not ex02.all_run_as_non_root with input as pod(spec)
}

# all_run_as_non_root: securityContext がまったくないときは false 扱い(未定義になって許可、にはしない)
test_missing_security_context_is_not_non_root if {
	not ex02.all_run_as_non_root with input as pod({"containers": [{"name": "a"}]})
}

# all_run_as_non_root: Pod 全体の指定だけで、すべてのコンテナを満たせる
test_pod_level_setting_covers_all_containers if {
	ex02.all_run_as_non_root with input as wrap("Deployment", safe_spec)
}

# risk: else の順番どおりに決まる
test_risk_levels if {
	ex02.risk == "high" with input as pod(privileged_spec)
	ex02.risk == "medium" with input as pod({"containers": [{"name": "a"}]})
	ex02.risk == "low" with input as pod(safe_spec)
}

# deny: 安全なワークロードは違反なし
test_deny_empty_for_safe_workload if {
	count(ex02.deny) == 0 with input as cronjob(safe_spec)
}

# deny: 特権コンテナ
test_deny_privileged if {
	ex02.deny == {"特権コンテナは使えません"} with input as wrap("StatefulSet", privileged_spec)
}

# deny: root で動くかもしれない
test_deny_may_run_as_root if {
	ex02.deny == {"すべてのコンテナを root 以外で動かしてください(runAsNonRoot: true)"} with input as wrap("DaemonSet", {"containers": [{"name": "a"}]})
}

# deny: ワークロード以外は検査しない
test_deny_ignores_other_kinds if {
	count(ex02.deny) == 0 with input as {"kind": "Service", "spec": {}}
}
