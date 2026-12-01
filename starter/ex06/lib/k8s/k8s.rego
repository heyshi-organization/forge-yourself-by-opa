# 課題06: K8s のマニフェストを扱うライブラリ
#
# 課題02・03では input を直接見ていたが、ライブラリの関数はマニフェストを引数で受け取る。
# こうしておくと、課題10で Gatekeeper(input.review.object)に移すときに、関数を書き換えずに済む。
package ex06.lib.k8s

# Pod を作るリソースの種類と、Pod の仕様の場所
# TODO(ex06): 課題02の pod_spec を、マニフェスト obj を受け取る関数にする。ReplicaSet も加える
pod_spec(obj) := obj if false

# Pod を作るリソースか
# TODO(ex06): pod_spec が定義されていれば true になる is_workload(obj)
is_workload(obj) if {
	obj
	false
}

# すべてのコンテナ(各要素に "field" を足す)。課題03の all_containers と同じ。
# TODO(ex06): 課題03の all_containers を、obj を受け取る関数にする
containers(obj) := obj if false

# リソースを指定できるコンテナ(ephemeralContainers 以外)
# TODO(ex06): containers(obj) から ephemeralContainers を除いた配列
resource_containers(obj) := obj if false

# メッセージに使う「種類/名前」
# TODO(ex06): "Deployment/web" のような文字列を返す display_name(obj)。名前がなければ "(名前なし)"
display_name(obj) := obj if false
