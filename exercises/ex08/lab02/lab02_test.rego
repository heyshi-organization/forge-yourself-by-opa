# lab02 の受け入れテスト: Pod 以外のワークロードでもすり抜けられない
package exercises.ex08.lab02_test

import data.ex08.lab02

spec := {"hostNetwork": true, "containers": [{"name": "app"}]}

# Pod は、もともと拒否できている
test_pod_is_denied if {
	count(lab02.violation) == 1 with input as {"kind": "Pod", "spec": spec}
}

# すり抜け1: Deployment(Pod は ReplicaSet のコントローラーが作るので、作成者の操作としては検査されない)
test_deployment_is_denied if {
	count(lab02.violation) == 1 with input as {"kind": "Deployment", "spec": {"template": {"spec": spec}}}
}

# すり抜け2: StatefulSet・DaemonSet・ReplicaSet・Job
test_other_workloads_are_denied if {
	every kind in ["StatefulSet", "DaemonSet", "ReplicaSet", "Job"] {
		count(lab02.violation) == 1 with input as {"kind": kind, "spec": {"template": {"spec": spec}}}
	}
}

# すり抜け3: CronJob(Pod の仕様がさらに深い場所にある)
test_cronjob_is_denied if {
	count(lab02.violation) == 1 with input as {"kind": "CronJob", "spec": {"jobTemplate": {"spec": {"template": {"spec": spec}}}}}
}

# hostPID・hostIPC も同じく拒否する
test_host_pid_and_ipc_are_denied if {
	s := {"hostPID": true, "hostIPC": true, "containers": [{"name": "app"}]}
	count(lab02.violation) == 2 with input as {"kind": "Deployment", "spec": {"template": {"spec": s}}}
}

# 使っていなければ許可する
test_no_host_namespaces_is_allowed if {
	count(lab02.violation) == 0 with input as {"kind": "Deployment", "spec": {"template": {"spec": {"containers": [{"name": "app"}]}}}}
}
