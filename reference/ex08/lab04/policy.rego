# lab04: root での実行の禁止(bypass-labs/lab04-undefined-means-allow.md)
package ex08.lab04

# @starter-begin ex08
violation contains {"msg": msg, "details": {"container": c.name}} if {
	some c in input.spec.containers
	not runs_as_non_root(c)
	msg := sprintf("コンテナ %s: root 以外で動かしてください(runAsNonRoot: true)", [c.name])
}

runs_as_non_root(c) if c.securityContext.runAsNonRoot == true

runs_as_non_root(c) if {
	not c.securityContext.runAsNonRoot == false
	input.spec.securityContext.runAsNonRoot == true
}

# @starter-else
#| violation contains {"msg": msg, "details": {"container": c.name}} if {
#| 	some c in input.spec.containers
#| 	c.securityContext.runAsNonRoot == false
#| 	msg := sprintf("コンテナ %s: root 以外で動かしてください(runAsNonRoot: true)", [c.name])
#| }
# @starter-end
