# 課題08: 自分で書くテスト(最低1つ)。
# 直す前に「すり抜けを再現するテスト」を書き、失敗することを確かめてから直す。
package ex08_test

import data.ex08.lab01

# @starter-begin ex08
# lab01: initContainers の特権コンテナも拒否する
test_lab01_privileged_init_container_is_denied if {
	pod := {"kind": "Pod", "spec": {
		"containers": [{"name": "app"}],
		"initContainers": [{"name": "init", "securityContext": {"privileged": true}}],
	}}
	count(lab01.violation) == 1 with input as pod
}

# @starter-else
#| # TODO(ex08): すり抜けを再現するテストを1つ以上書く
# @starter-end
