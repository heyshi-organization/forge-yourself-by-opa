# lab05: latest タグの禁止(bypass-labs/lab05-implicit-latest.md)
package ex08.lab05

violation contains {"msg": msg, "details": {"image": c.image}} if {
	some c in input.spec.containers
	endswith(c.image, ":latest")
	msg := sprintf("イメージ %s: latest タグ(タグの省略を含む)は使えません", [c.image])
}
