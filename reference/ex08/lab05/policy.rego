# lab05: latest タグの禁止(bypass-labs/lab05-implicit-latest.md)
package ex08.lab05

# @starter-begin ex08
# タグ(最後の「/」より後ろにある「:」の後ろ)。なければ ""。ダイジェスト(@sha256:...)は除いてから見る。
tag(image) := t if {
	name := split(image, "@")[0]
	last := regex.split(`/`, name)
	parts := split(last[count(last) - 1], ":")
	count(parts) == 2
	t := parts[1]
} else := ""

has_digest(image) if contains(image, "@")

# タグもダイジェストもなければ latest とみなす
uses_latest(image) if tag(image) == "latest"

uses_latest(image) if {
	tag(image) == ""
	not has_digest(image)
}

violation contains {"msg": msg, "details": {"image": c.image}} if {
	some c in input.spec.containers
	uses_latest(c.image)
	msg := sprintf("イメージ %s: latest タグ(タグの省略を含む)は使えません", [c.image])
}

# @starter-else
#| violation contains {"msg": msg, "details": {"image": c.image}} if {
#| 	some c in input.spec.containers
#| 	endswith(c.image, ":latest")
#| 	msg := sprintf("イメージ %s: latest タグ(タグの省略を含む)は使えません", [c.image])
#| }
# @starter-end
