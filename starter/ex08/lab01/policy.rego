# lab01: 特権コンテナの禁止(bypass-labs/lab01-init-containers.md)
# 今のポリシーには、すり抜けられる穴がある。exercises/ex08/lab01/ のテストが通るように直す。
package ex08.lab01

pod_spec := input.spec if input.kind == "Pod"

violation contains {"msg": msg, "details": {"container": c.name}} if {
	some c in pod_spec.containers
	c.securityContext.privileged == true
	msg := sprintf("コンテナ %s: 特権コンテナは使えません", [c.name])
}
