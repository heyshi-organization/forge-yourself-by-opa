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

# @starter-begin ex05
# 2026-12-01T00:00:00Z(テストで使う「今」)
now := time.parse_rfc3339_ns("2026-12-01T00:00:00Z")

deployment(containers, annotations) := {
	"kind": "Deployment",
	"metadata": {"name": "web", "annotations": annotations},
	"spec": {"template": {"spec": {"containers": containers}}},
}

container(limits) := {"name": "app", "resources": {"limits": limits}}

ok_limits := {"cpu": "500m", "memory": "512Mi"}

# 上限ちょうどは許可する(境界値)
test_limits_equal_to_max_are_allowed if {
	count(ex05.deny) == 0 with input as deployment([container({"cpu": "1", "memory": "1Gi"})], {})
}

# 上限を少しでも超えたら拒否する
test_memory_over_max_is_denied if {
	ex05.deny == {"コンテナ app: limits.memory 1025Mi は上限 1Gi を超えています"} with input as deployment([container({"cpu": "1", "memory": "1025Mi"})], {})
}

test_cpu_over_max_is_denied if {
	ex05.deny == {"コンテナ app: limits.cpu 1100m は上限 1 を超えています"} with input as deployment([container({"cpu": "1100m", "memory": "1Gi"})], {})
}

# limits.cpu だけでは足りない(memory がない)
test_missing_memory_limit_is_denied if {
	ex05.deny == {"コンテナ app: limits.memory がありません"} with input as deployment([container({"cpu": "1"})], {})
}

# limits そのものがない
test_missing_limits_is_denied if {
	ex05.deny == {"コンテナ app: limits.memory がありません"} with input as deployment([{"name": "app"}], {})
}

# initContainers も検査する
test_init_containers_are_checked if {
	spec := {
		"containers": [container(ok_limits)],
		"initContainers": [{"name": "init", "resources": {"limits": {"cpu": "2", "memory": "1Gi"}}}],
	}
	d := {"kind": "Deployment", "metadata": {"name": "web"}, "spec": {"template": {"spec": spec}}}
	ex05.deny == {"コンテナ init: limits.cpu 2 は上限 1 を超えています"} with input as d
}

# 上限は data.ex05_params で変えられる(データのモック)
test_params_can_be_overridden if {
	d := deployment([container({"cpu": "2", "memory": "2Gi"})], {})
	count(ex05.deny) == 0 with input as d with data.ex05_params as {"max_memory": "2Gi", "max_cpu": "2"}
}

# 一部だけ変えたときは、残りは既定値
test_partial_params_keep_defaults if {
	d := deployment([container({"cpu": "2", "memory": "512Mi"})], {})
	ex05.deny == {"コンテナ app: limits.cpu 2 は上限 1 を超えています"} with input as d with data.ex05_params as {"max_memory": "2Gi"}
}

# 期限の前なら例外(組み込み関数 time.now_ns のモック)
test_exempt_before_deadline if {
	d := deployment([{"name": "app"}], {"policy.example.com/exempt-until": "2026-12-31T00:00:00Z"})
	count(ex05.deny) == 0 with input as d with time.now_ns as now
}

# 期限を過ぎたら例外ではない
test_not_exempt_after_deadline if {
	d := deployment([{"name": "app"}], {"policy.example.com/exempt-until": "2026-11-30T00:00:00Z"})
	ex05.deny == {"コンテナ app: limits.memory がありません"} with input as d with time.now_ns as now
}

# 期限の形式が正しくなければ、例外にせず、形式の違反も報告する
test_invalid_deadline_is_reported if {
	d := deployment([{"name": "app"}], {"policy.example.com/exempt-until": "2026/12/31"})
	ex05.deny == {
		"policy.example.com/exempt-until の値 2026/12/31 は RFC 3339 の日時ではありません",
		"コンテナ app: limits.memory がありません",
	}
		with input as d with time.now_ns as now
}

# Deployment 以外は検査しない
test_other_kinds_are_ignored if {
	d := object.union(deployment([{"name": "app"}], {}), {"kind": "StatefulSet"})
	count(ex05.deny) == 0 with input as d
}

# @starter-else
#| # TODO(ex05): テストを書く。まず「何を確かめるべきか」を箇条書きにしてから書くとよい。
#| #
#| # 例:
#| # deployment(containers) := {
#| # 	"kind": "Deployment",
#| # 	"metadata": {"name": "web"},
#| # 	"spec": {"template": {"spec": {"containers": containers}}},
#| # }
#| #
#| # test_memory_over_max_is_denied if {
#| # 	d := deployment([{"name": "app", "resources": {"limits": {"cpu": "1", "memory": "2Gi"}}}])
#| # 	ex05.deny == {"コンテナ app: limits.memory 2Gi は上限 1Gi を超えています"} with input as d
#| # }
# @starter-end
