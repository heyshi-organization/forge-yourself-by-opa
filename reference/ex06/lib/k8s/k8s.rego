# 課題06: K8s のマニフェストを扱うライブラリ
#
# 課題02・03では input を直接見ていたが、ライブラリの関数はマニフェストを引数で受け取る。
# こうしておくと、課題10で Gatekeeper(input.review.object)に移すときに、関数を書き換えずに済む。
package ex06.lib.k8s

# Pod を作るリソースの種類と、Pod の仕様の場所
# @starter-begin ex06
pod_spec(obj) := obj.spec if obj.kind == "Pod"

pod_spec(obj) := obj.spec.template.spec if obj.kind in {"Deployment", "StatefulSet", "DaemonSet", "ReplicaSet", "Job"}

pod_spec(obj) := obj.spec.jobTemplate.spec.template.spec if obj.kind == "CronJob"

# @starter-else
#| # TODO(ex06): 課題02の pod_spec を、マニフェスト obj を受け取る関数にする。ReplicaSet も加える
#| pod_spec(obj) := obj if false
#|
# @starter-end
# Pod を作るリソースか
# @starter-begin ex06
is_workload(obj) if pod_spec(obj)

# @starter-else
#| # TODO(ex06): pod_spec が定義されていれば true になる is_workload(obj)
#| is_workload(obj) if {
#| 	obj
#| 	false
#| }
#|
# @starter-end
# すべてのコンテナ(各要素に "field" を足す)。課題03の all_containers と同じ。
# @starter-begin ex06
containers(obj) := [object.union(c, {"field": field}) |
	spec := pod_spec(obj)
	some field in ["containers", "initContainers", "ephemeralContainers"]
	some c in object.get(spec, field, [])
]

# @starter-else
#| # TODO(ex06): 課題03の all_containers を、obj を受け取る関数にする
#| containers(obj) := obj if false
#|
# @starter-end
# リソースを指定できるコンテナ(ephemeralContainers 以外)
# @starter-begin ex06
resource_containers(obj) := [c | some c in containers(obj); c.field != "ephemeralContainers"]

# @starter-else
#| # TODO(ex06): containers(obj) から ephemeralContainers を除いた配列
#| resource_containers(obj) := obj if false
#|
# @starter-end
# メッセージに使う「種類/名前」
# @starter-begin ex06
display_name(obj) := sprintf("%s/%s", [obj.kind, object.get(obj, ["metadata", "name"], "(名前なし)")])

# @starter-else
#| # TODO(ex06): "Deployment/web" のような文字列を返す display_name(obj)。名前がなければ "(名前なし)"
#| display_name(obj) := obj if false
# @starter-end
