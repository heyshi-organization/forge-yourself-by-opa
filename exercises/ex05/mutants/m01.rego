# ミュータント m01: メモリの上限ちょうどを拒否してしまう(> を >= にした)
# (課題05が終わるまで読まない。make test EX=05 が、このバグを検出できたかを教えてくれる)
# 課題05: テストの対象のポリシー(用意済み。変更しない)
#
# Deployment のコンテナ(containers・initContainers)の limits を検査する。
# - 上限は data.ex05_params で変えられる(なければ既定値)
# - アノテーション policy.example.com/exempt-until に未来の日時(RFC 3339)があれば、期限まで検査しない
#
# このファイルの正本は exercises/ex05/policy.rego。starter/ex05/policy.rego と reference/ex05/policy.rego は同じ内容のコピー。
package ex05

default_params := {"max_memory": "1Gi", "max_cpu": "1"}

# 上限。data.ex05_params があればそちらを使う(テストでは with data.ex05_params as {...} で差し替える)。
# object.get(data, "ex05_params", {}) と書くと、data 全体(このルール自身も含む)を参照するので再帰のエラーになる。
params := object.union(default_params, data.ex05_params) if {
	data.ex05_params
} else := default_params

exempt_annotation := "policy.example.com/exempt-until"

containers := [c |
	some field in ["containers", "initContainers"]
	some c in object.get(input.spec.template.spec, field, [])
]

# 例外の期限
exempt_until := input.metadata.annotations[exempt_annotation]

# 期限が正しい形式か
valid_exempt_until if _ := time.parse_rfc3339_ns(exempt_until)

# 期限の前なら例外
exempt if time.parse_rfc3339_ns(exempt_until) > time.now_ns()

deny contains msg if {
	exempt_until
	not valid_exempt_until
	msg := sprintf("%s の値 %s は RFC 3339 の日時ではありません", [exempt_annotation, exempt_until])
}

deny contains msg if {
	input.kind == "Deployment"
	not exempt
	some c in containers
	not c.resources.limits.memory
	msg := sprintf("コンテナ %s: limits.memory がありません", [c.name])
}

deny contains msg if {
	input.kind == "Deployment"
	not exempt
	some c in containers
	units.parse_bytes(c.resources.limits.memory) >= units.parse_bytes(params.max_memory)
	msg := sprintf("コンテナ %s: limits.memory %s は上限 %s を超えています", [c.name, c.resources.limits.memory, params.max_memory])
}

deny contains msg if {
	input.kind == "Deployment"
	not exempt
	some c in containers
	units.parse(c.resources.limits.cpu) > units.parse(params.max_cpu)
	msg := sprintf("コンテナ %s: limits.cpu %s は上限 %s を超えています", [c.name, c.resources.limits.cpu, params.max_cpu])
}
