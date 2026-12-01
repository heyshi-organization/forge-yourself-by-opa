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
# TODO(ex03): 配列の内包表記で all_containers を書く。
#   - container_fields の各フィールドについて、object.get(pod_spec, field, []) の各コンテナを集める
#   - 各コンテナに {"field": field} を足す(object.union(c, {"field": field}))

# すべてのイメージの集合(部分ルール。images := {c.image | some c in all_containers} と同じ意味)
# TODO(ex03): 集合を作る部分ルール(contains)で images を書く。集合の内包表記でも書けることを確かめてから、ルールの形にする

# コンテナ名 → リソース制限(limits)のオブジェクト。limits がないコンテナは含めない(頭の c.resources.limits が未定義になるので自然に除かれる)。
# オブジェクトを作る部分ルール(limits_by_container := {c.name: c.resources.limits | ...} と同じ意味)
# TODO(ex03): オブジェクトを作る部分ルール(limits_by_container[キー] := 値 if {...})で書く

# limits.cpu と limits.memory の両方がそろっていないコンテナ名の集合(部分ルール)。
# ephemeralContainers はリソースを指定できないので除く。
# TODO(ex03): containers_without_limits を部分ルール(contains)で書く。
#   ephemeralContainers を除き、limits.cpu と limits.memory のどちらかが欠けているコンテナ名を集める

# タグが latest のイメージの集合
# TODO(ex03): ":latest" で終わるイメージを集める latest_images

# すべてのイメージが、許可したレジストリのどれかで始まるか(every)
# TODO(ex03): every を使って all_images_allowed を書く

# hostPath を使うボリューム名の集合
# TODO(ex03): pod_spec.volumes のうち hostPath を持つものの名前を集める host_path_volumes

# 違反メッセージ。sprintf の %s は文字列、%v は任意の値。
# TODO(ex03): 課題文の表のとおりに、4種類の違反メッセージを deny に入れる
