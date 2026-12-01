# 課題05: policy.rego のテストを自分で書く。
#
# 合格の条件(make test EX=05):
#   1. このテストがすべて通る
#   2. policy.rego のカバレッジが 90% 以上
#   3. 用意されたバグ入りのポリシー(ミュータント)を、すべて検出する(どれかのテストが失敗する)
#
# 使える道具: with input as / with data.ex05_params as / with time.now_ns as(組み込み関数のモック)
package ex05_test

import data.ex05

# TODO(ex05): テストを書く。まず「何を確かめるべきか」を箇条書きにしてから書くとよい。
#
# 例:
# deployment(containers) := {
# 	"kind": "Deployment",
# 	"metadata": {"name": "web"},
# 	"spec": {"template": {"spec": {"containers": containers}}},
# }
#
# test_memory_over_max_is_denied if {
# 	d := deployment([{"name": "app", "resources": {"limits": {"cpu": "1", "memory": "2Gi"}}}])
# 	ex05.deny == {"コンテナ app: limits.memory 2Gi は上限 1Gi を超えています"} with input as d
# }
