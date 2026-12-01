# METADATA
# title: コンテナのリソース指定
# description: |
#   コンテナに requests と limits(cpu・memory)を必ず指定させ、limits の上限を決める。
#   1つのテナントがノードの資源を使い切らないようにする。
# custom:
#   severity: medium
package ex06.policies.container_resources

import data.ex06.lib.k8s
import data.ex06.lib.quantity

# @starter-begin ex06
default_params := {"max_cpu": "2", "max_memory": "2Gi"}

params := object.union(default_params, data.params.container_resources) if {
	data.params.container_resources
} else := default_params

required := [
	["requests", "cpu"],
	["requests", "memory"],
	["limits", "cpu"],
	["limits", "memory"],
]

violation contains {"msg": msg, "details": {"container": c.name, "missing": path}} if {
	some c in k8s.resource_containers(input)
	some p in required
	object.get(c, array.concat(["resources"], p), null) == null
	path := concat(".", p)
	msg := sprintf("コンテナ %s: resources.%s がありません", [c.name, path])
}

violation contains {"msg": msg, "details": {"container": c.name}} if {
	some c in k8s.resource_containers(input)
	quantity.cpu_exceeds(c.resources.limits.cpu, params.max_cpu)
	msg := sprintf("コンテナ %s: limits.cpu %v は上限 %v を超えています", [c.name, c.resources.limits.cpu, params.max_cpu])
}

violation contains {"msg": msg, "details": {"container": c.name}} if {
	some c in k8s.resource_containers(input)
	quantity.memory_exceeds(c.resources.limits.memory, params.max_memory)
	msg := sprintf("コンテナ %s: limits.memory %v は上限 %v を超えています", [c.name, c.resources.limits.memory, params.max_memory])
}

# @starter-else
#| # TODO(ex06): 課題文の表のとおりに書く(lib/k8s と lib/quantity を使う)
# @starter-end
