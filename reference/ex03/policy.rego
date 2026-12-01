# 課題03: データの操作
#
# Deployment などのワークロードから、すべてのコンテナ(containers・initContainers・ephemeralContainers)を集め、
# イメージ・リソース指定・hostPath を検査する。反復(some・every・in)と内包表記を使う。
package ex03

# ---- 用意済み(課題02の内容) ----

pod_spec := input.spec if input.kind == "Pod"

pod_spec := input.spec.template.spec if input.kind in {"Deployment", "StatefulSet", "DaemonSet", "Job"}

pod_spec := input.spec.jobTemplate.spec.template.spec if input.kind == "CronJob"

# 許可するレジストリ(前方一致)。課題06で外から渡せるようにする。
allowed_prefixes := {"registry.example.com/", "ghcr.io/example-org/"}

# ---- ここから実装 ----

# コンテナの種類(フィールド名)
container_fields := ["containers", "initContainers", "ephemeralContainers"]

# すべてのコンテナを1つの配列にする。フィールドがないときは空として扱う(object.get)。
# 各要素には、どのフィールドにあったかを "field" で付け足す(object.union)。
# @starter-begin ex03
all_containers := [object.union(c, {"field": field}) |
	some field in container_fields
	some c in object.get(pod_spec, field, [])
]

# @starter-else
#| # TODO(ex03): 配列の内包表記で all_containers を書く。
#| #   - container_fields の各フィールドについて、object.get(pod_spec, field, []) の各コンテナを集める
#| #   - 各コンテナに {"field": field} を足す(object.union(c, {"field": field}))
#|
# @starter-end
# すべてのイメージの集合(部分ルール。images := {c.image | some c in all_containers} と同じ意味)
# @starter-begin ex03
images contains c.image if {
	some c in all_containers
}

# @starter-else
#| # TODO(ex03): 集合を作る部分ルール(contains)で images を書く。集合の内包表記でも書けることを確かめてから、ルールの形にする
#|
# @starter-end
# コンテナ名 → リソース制限(limits)のオブジェクト。limits がないコンテナは含めない(頭の c.resources.limits が未定義になるので自然に除かれる)。
# オブジェクトを作る部分ルール(limits_by_container := {c.name: c.resources.limits | ...} と同じ意味)
# @starter-begin ex03
limits_by_container[c.name] := c.resources.limits if {
	some c in all_containers
}

# @starter-else
#| # TODO(ex03): オブジェクトを作る部分ルール(limits_by_container[キー] := 値 if {...})で書く
#|
# @starter-end
# limits.cpu と limits.memory の両方がそろっていないコンテナ名の集合(部分ルール)。
# ephemeralContainers はリソースを指定できないので除く。
# @starter-begin ex03
containers_without_limits contains c.name if {
	some c in all_containers
	c.field != "ephemeralContainers"
	not has_cpu_and_memory_limits(c)
}

has_cpu_and_memory_limits(c) if {
	c.resources.limits.cpu
	c.resources.limits.memory
}

# @starter-else
#| # TODO(ex03): containers_without_limits を部分ルール(contains)で書く。
#| #   ephemeralContainers を除き、limits.cpu と limits.memory のどちらかが欠けているコンテナ名を集める
#|
# @starter-end
# タグが latest のイメージの集合
# @starter-begin ex03
latest_images contains img if {
	some img in images
	endswith(img, ":latest")
}

# @starter-else
#| # TODO(ex03): ":latest" で終わるイメージを集める latest_images
#|
# @starter-end
# すべてのイメージが、許可したレジストリのどれかで始まるか(every)
# @starter-begin ex03
all_images_allowed if {
	every img in images {
		some prefix in allowed_prefixes
		startswith(img, prefix)
	}
}

# @starter-else
#| # TODO(ex03): every を使って all_images_allowed を書く
#|
# @starter-end
# hostPath を使うボリューム名の集合
# @starter-begin ex03
host_path_volumes contains v.name if {
	some v in object.get(pod_spec, "volumes", [])
	v.hostPath
}

# @starter-else
#| # TODO(ex03): pod_spec.volumes のうち hostPath を持つものの名前を集める host_path_volumes
#|
# @starter-end
# 違反メッセージ。sprintf の %s は文字列、%v は任意の値。
# @starter-begin ex03
deny contains msg if {
	some name in containers_without_limits
	msg := sprintf("コンテナ %s に limits.cpu と limits.memory を指定してください", [name])
}

deny contains msg if {
	some img in latest_images
	msg := sprintf("イメージ %s: latest タグは使えません", [img])
}

deny contains msg if {
	not all_images_allowed
	msg := sprintf("許可されていないレジストリのイメージがあります(許可: %v)", [sort(allowed_prefixes)])
}

deny contains msg if {
	some name in host_path_volumes
	msg := sprintf("ボリューム %s: hostPath は使えません", [name])
}

# @starter-else
#| # TODO(ex03): 課題文の表のとおりに、4種類の違反メッセージを deny に入れる
# @starter-end
