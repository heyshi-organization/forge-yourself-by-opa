# METADATA
# title: 必須ラベル
# description: |
#   指定した種類のリソースに、必須のラベルがあり、値が決められた形式になっていることを求める。
#   コストの配分と、問い合わせ先の特定に使う。
# custom:
#   severity: medium
package ex06.policies.required_labels

# @starter-begin ex06
default_params := {
	"kinds": ["Namespace"],
	"labels": [
		{"key": "owner", "allowed_regex": "^[a-z0-9]([-a-z0-9]*[a-z0-9])?$"},
		{"key": "cost-center", "allowed_regex": "^cc-[0-9]{4}$"},
	],
}

params := object.union(default_params, data.params.required_labels) if {
	data.params.required_labels
} else := default_params

violation contains {"msg": msg, "details": {"missing_label": label.key}} if {
	input.kind in params.kinds
	some label in params.labels
	not input.metadata.labels[label.key]
	msg := sprintf("ラベル %s がありません", [label.key])
}

violation contains {"msg": msg, "details": {"invalid_label": label.key}} if {
	input.kind in params.kinds
	some label in params.labels
	value := input.metadata.labels[label.key]
	not regex.match(label.allowed_regex, value)
	msg := sprintf("ラベル %s の値 %q は形式 %s に合いません", [label.key, value, label.allowed_regex])
}

# @starter-else
#| # TODO(ex06): 課題文の「パラメータ」と「違反」の表のとおりに書く。
#| #   - 既定のパラメータ default_params と、data.params.required_labels で上書きした params
#| #   - violation contains {"msg": ..., "details": {...}} の形で返す
# @starter-end
