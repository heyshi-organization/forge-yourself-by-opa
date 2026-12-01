# lab02: ホストのネットワークの禁止(bypass-labs/lab02-workload-kinds.md)
package ex08.lab02

# @starter-begin ex08
pod_spec := input.spec if input.kind == "Pod"

pod_spec := input.spec.template.spec if input.kind in {"Deployment", "StatefulSet", "DaemonSet", "ReplicaSet", "Job"}

pod_spec := input.spec.jobTemplate.spec.template.spec if input.kind == "CronJob"

violation contains {"msg": msg, "details": {"field": field}} if {
	some field in ["hostNetwork", "hostPID", "hostIPC"]
	pod_spec[field] == true
	msg := sprintf("%s は使えません", [field])
}

# @starter-else
#| violation contains {"msg": msg, "details": {"field": field}} if {
#| 	input.kind == "Pod"
#| 	some field in ["hostNetwork", "hostPID", "hostIPC"]
#| 	input.spec[field] == true
#| 	msg := sprintf("%s は使えません", [field])
#| }
# @starter-end
