# 課題02: Rego の評価モデル
#
# Pod・Deployment・StatefulSet・DaemonSet・Job・CronJob を受け取り、Pod の仕様(pod_spec)を取り出して、
# 特権コンテナと root での実行を検査する。
# 「式は AND・同じ名前のルールは OR」「未定義と false」「not」「else」を使い分ける。
package ex02

# Pod を作るリソースの種類
# TODO(ex02): Pod・Deployment・StatefulSet・DaemonSet・Job・CronJob のどれかなら true になる is_workload を、
#             「同じ名前のルールを複数書くと OR になる」ことを使って書く(in や集合は使わない)

# Pod の仕様。種類によって場所が違う。
# 同じ名前の完全ルール(:=)を複数書くときは、条件が重ならないようにする(重なって値が違うと実行時エラー)。
# TODO(ex02): pod_spec を3つのルールで書く
#   Pod                                    → input.spec
#   Deployment・StatefulSet・DaemonSet・Job → input.spec.template.spec
#   CronJob                                → input.spec.jobTemplate.spec.template.spec

# 特権コンテナが1つでもあるか。containers[_] は「どれか1つ」(存在)を表す。
# TODO(ex02): pod_spec.containers のどれか1つで securityContext.privileged が true なら true になる any_privileged

# Pod 全体で root 以外での実行が求められているか(spec.securityContext.runAsNonRoot が true)
# TODO(ex02): pod_spec.securityContext.runAsNonRoot が true のとき true になる pod_runs_as_non_root

# コンテナが root 以外で動くことが保証されているか。
# コンテナの指定(true / false)があればそれに従い、なければ Pod 全体の指定に従う。
# TODO(ex02): container_runs_as_non_root(c) を2つのルール(OR)で書く
#   1. c.securityContext.runAsNonRoot が true
#   2. c で false と明示されておらず、かつ pod_runs_as_non_root

# すべてのコンテナが root 以外で動くか。「すべて」は「そうでないものが1つもない」と書く。
# TODO(ex02): 「root で動くかもしれないコンテナが1つでもある」any_may_run_as_root を書き、
#             その否定で all_run_as_non_root を書く(pod_spec がないときは all_run_as_non_root も未定義にする)

# リスクの高さ。else で優先順位をつけ、どれにも当てはまらなければ default の値になる。
# TODO(ex02): default と else を使って risk を書く
#   特権コンテナがある → "high"、root で動くかもしれない → "medium"、それ以外 → "low"(default)

# TODO(ex02): ワークロードで特権コンテナがあれば「特権コンテナは使えません」
# TODO(ex02): ワークロードで all_run_as_non_root でなければ「すべてのコンテナを root 以外で動かしてください(runAsNonRoot: true)」
