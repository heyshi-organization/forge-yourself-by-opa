# 課題02: 自分で書くテスト(最低1つ)。
# テストのルールが「未定義」になると失敗する。失敗したら -v と --var-values で原因を見る:
#   opa test starter/ex02 -v --var-values
package ex02_test

import data.ex02

# @starter-begin ex02
deployment(pod_spec) := {"kind": "Deployment", "spec": {"template": {"spec": pod_spec}}}

# コンテナで false と明示したら、Pod 全体の指定より優先する
test_container_false_overrides_pod_setting if {
	spec := {
		"securityContext": {"runAsNonRoot": true},
		"containers": [{"name": "app", "securityContext": {"runAsNonRoot": false}}],
	}
	ex02.risk == "medium" with input as deployment(spec)
}

# securityContext が1つもないときも、root で動くかもしれないとして拒否する
test_missing_security_context_is_denied if {
	count(ex02.deny) == 1 with input as deployment({"containers": [{"name": "app"}]})
}

# @starter-else
#| # TODO(ex02): テストを1つ以上書く。「未定義になるはずのもの」は not で確かめる
# @starter-end
