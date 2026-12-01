# lab05 の受け入れテスト: タグを省略することで、すり抜けられない
package exercises.ex08.lab05_test

import data.ex08.lab05

digest := "sha256:0000000000000000000000000000000000000000000000000000000000000001"

pod(image) := {"kind": "Pod", "spec": {"containers": [{"name": "app", "image": image}]}}

# :latest は、もともと拒否できている
test_explicit_latest_is_denied if {
	count(lab05.violation) == 1 with input as pod("registry.example.com/app:latest")
}

# すり抜け1: タグの省略(latest とみなされる)
test_missing_tag_is_denied if {
	count(lab05.violation) == 1 with input as pod("registry.example.com/app")
}

# すり抜け2: ポート付きのレジストリで、タグの省略(「:」があるがタグではない)
test_registry_port_without_tag_is_denied if {
	count(lab05.violation) == 1 with input as pod("registry.example.com:5000/app")
}

# 固定したタグは通る
test_pinned_tag_is_allowed if {
	count(lab05.violation) == 0 with input as pod("registry.example.com:5000/app:1.2.3")
}

# ダイジェストだけの指定は、タグがなくても通る(中身が固定される)
test_digest_without_tag_is_allowed if {
	count(lab05.violation) == 0 with input as pod(concat("", ["registry.example.com/app@", digest]))
}
