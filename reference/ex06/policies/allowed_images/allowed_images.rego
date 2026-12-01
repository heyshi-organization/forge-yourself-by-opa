# METADATA
# title: 許可したイメージだけを使う
# description: |
#   コンテナのイメージを、許可したレジストリ(glob のパターン)に限る。
#   使えないタグ(既定は latest。タグを省略したものも latest とみなす)を禁止する。
# custom:
#   severity: high
package ex06.policies.allowed_images

import data.ex06.lib.image
import data.ex06.lib.k8s

# @starter-begin ex06
default_params := {
	"patterns": ["registry.example.com/**", "ghcr.io/example-org/**"],
	"disallowed_tags": ["latest"],
}

params := object.union(default_params, data.params.allowed_images) if {
	data.params.allowed_images
} else := default_params

violation contains {"msg": msg, "details": {"container": c.name, "image": c.image}} if {
	some c in k8s.containers(input)
	not image.parse_image(c.image)
	msg := sprintf("コンテナ %s: イメージ名 %q を解釈できません", [c.name, c.image])
}

violation contains {"msg": msg, "details": {"container": c.name, "image": c.image}} if {
	some c in k8s.containers(input)
	image.parse_image(c.image)
	not image.matches_any(c.image, params.patterns)
	msg := sprintf("コンテナ %s: イメージ %s は許可されたレジストリのものではありません", [c.name, c.image])
}

violation contains {"msg": msg, "details": {"container": c.name, "image": c.image}} if {
	some c in k8s.containers(input)
	tag := image.effective_tag(c.image)
	tag in params.disallowed_tags
	msg := sprintf("コンテナ %s: イメージ %s のタグ %s は使えません", [c.name, c.image, tag])
}

# @starter-else
#| # TODO(ex06): 課題文の表のとおりに書く(lib/image と lib/k8s を使う)
# @starter-end
