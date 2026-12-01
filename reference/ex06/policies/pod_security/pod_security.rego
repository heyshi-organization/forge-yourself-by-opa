# METADATA
# title: Pod のセキュリティ
# description: |
#   特権コンテナ・権限昇格・ホストの名前空間(hostNetwork・hostPID・hostIPC)・hostPath・root での実行を禁止する。
# custom:
#   severity: high
package ex06.policies.pod_security

import data.ex06.lib.k8s

# @starter-begin ex06
violation contains {"msg": msg, "details": {"container": c.name}} if {
	some c in k8s.containers(input)
	c.securityContext.privileged == true
	msg := sprintf("コンテナ %s: 特権コンテナは使えません", [c.name])
}

violation contains {"msg": msg, "details": {"container": c.name}} if {
	some c in k8s.containers(input)
	not c.securityContext.allowPrivilegeEscalation == false
	msg := sprintf("コンテナ %s: securityContext.allowPrivilegeEscalation: false を指定してください", [c.name])
}

violation contains {"msg": msg, "details": {"field": field}} if {
	spec := k8s.pod_spec(input)
	some field in ["hostNetwork", "hostPID", "hostIPC"]
	spec[field] == true
	msg := sprintf("%s は使えません", [field])
}

violation contains {"msg": msg, "details": {"volume": v.name}} if {
	spec := k8s.pod_spec(input)
	some v in object.get(spec, "volumes", [])
	v.hostPath
	msg := sprintf("ボリューム %s: hostPath は使えません", [v.name])
}

violation contains {"msg": msg, "details": {"container": c.name}} if {
	spec := k8s.pod_spec(input)
	some c in k8s.containers(input)
	not runs_as_non_root(spec, c)
	msg := sprintf("コンテナ %s: root 以外で動かしてください(runAsNonRoot: true)", [c.name])
}

runs_as_non_root(_, c) if c.securityContext.runAsNonRoot == true

runs_as_non_root(spec, c) if {
	not c.securityContext.runAsNonRoot == false
	spec.securityContext.runAsNonRoot == true
}

# @starter-else
#| # TODO(ex06): 課題文の表のとおりに書く。課題02の root の判定は、関数 runs_as_non_root(spec, c) にする
# @starter-end
