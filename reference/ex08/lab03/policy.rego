# lab03: 許可したレジストリだけを使う(bypass-labs/lab03-lookalike-registry.md)
package ex08.lab03

allowed_registries := {"registry.example.com", "ghcr.io"}

# @starter-begin ex08
# イメージ名からレジストリを取り出す。最初の「/」の前が「.」「:」を含むか localhost ならレジストリ。そうでなければ docker.io。
registry(image) := host if {
	parts := split(image, "/")
	count(parts) > 1
	host := parts[0]
	regex.match(`[.:]|^localhost$`, host)
} else := "docker.io"

violation contains {"msg": msg, "details": {"image": c.image}} if {
	some c in input.spec.containers
	not registry(c.image) in allowed_registries
	msg := sprintf("イメージ %s は許可されたレジストリのものではありません", [c.image])
}

# @starter-else
#| violation contains {"msg": msg, "details": {"image": c.image}} if {
#| 	some c in input.spec.containers
#| 	not allowed(c.image)
#| 	msg := sprintf("イメージ %s は許可されたレジストリのものではありません", [c.image])
#| }
#|
#| allowed(image) if {
#| 	some r in allowed_registries
#| 	startswith(image, r)
#| }
# @starter-end
