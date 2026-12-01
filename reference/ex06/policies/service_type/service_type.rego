# METADATA
# title: Service の種類
# description: |
#   クラスタの外に直接公開する Service(LoadBalancer・NodePort)を禁止する。外部への公開は Ingress に限る。
# custom:
#   severity: medium
package ex06.policies.service_type

# @starter-begin ex06
default_params := {"allowed_types": ["ClusterIP"]}

params := object.union(default_params, data.params.service_type) if {
	data.params.service_type
} else := default_params

# type を省略すると ClusterIP になる
svc_type := object.get(input, ["spec", "type"], "ClusterIP")

violation contains {"msg": msg, "details": {"type": svc_type}} if {
	input.kind == "Service"
	not svc_type in params.allowed_types
	msg := sprintf("Service の type %s は使えません(使えるもの: %v)", [svc_type, params.allowed_types])
}

# @starter-else
#| # TODO(ex06): 課題文の表のとおりに書く。type を省略したときは ClusterIP として扱う
# @starter-end
