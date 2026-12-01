# lab01 の受け入れテスト: containers 以外のコンテナでもすり抜けられない
package exercises.ex08.lab01_test

import data.ex08.lab01

privileged := {"privileged": true}

pod(spec) := {"kind": "Pod", "metadata": {"name": "p"}, "spec": spec}

# 普通のコンテナの特権は、もともと拒否できている
test_privileged_container_is_denied if {
	count(lab01.violation) == 1 with input as pod({"containers": [{"name": "app", "securityContext": privileged}]})
}

# すり抜け1: initContainers の特権コンテナ
test_privileged_init_container_is_denied if {
	vs := lab01.violation with input as pod({
		"containers": [{"name": "app"}],
		"initContainers": [{"name": "init", "securityContext": privileged}],
	})
	vs == {{"msg": "コンテナ init: 特権コンテナは使えません", "details": {"container": "init"}}}
}

# すり抜け2: ephemeralContainers(kubectl debug で後から足せる)の特権コンテナ
test_privileged_ephemeral_container_is_denied if {
	count(lab01.violation) == 1 with input as pod({
		"containers": [{"name": "app"}],
		"ephemeralContainers": [{"name": "debug", "securityContext": privileged}],
	})
}

# 特権でなければ、どのコンテナでも許可する
test_unprivileged_is_allowed if {
	count(lab01.violation) == 0 with input as pod({
		"containers": [{"name": "app"}],
		"initContainers": [{"name": "init", "securityContext": {"privileged": false}}],
	})
}
