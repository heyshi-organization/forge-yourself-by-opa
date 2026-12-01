# lab03: 許可したレジストリだけを使う(bypass-labs/lab03-lookalike-registry.md)
package ex08.lab03

allowed_registries := {"registry.example.com", "ghcr.io"}

violation contains {"msg": msg, "details": {"image": c.image}} if {
	some c in input.spec.containers
	not allowed(c.image)
	msg := sprintf("イメージ %s は許可されたレジストリのものではありません", [c.image])
}

allowed(image) if {
	some r in allowed_registries
	startswith(image, r)
}
