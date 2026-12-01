# lab02: ホストのネットワークの禁止(bypass-labs/lab02-workload-kinds.md)
package ex08.lab02

violation contains {"msg": msg, "details": {"field": field}} if {
	input.kind == "Pod"
	some field in ["hostNetwork", "hostPID", "hostIPC"]
	input.spec[field] == true
	msg := sprintf("%s は使えません", [field])
}
