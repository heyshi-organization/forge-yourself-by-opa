# lab03 の受け入れテスト: 似た名前のレジストリでもすり抜けられない
package exercises.ex08.lab03_test

import data.ex08.lab03

pod(image) := {"kind": "Pod", "spec": {"containers": [{"name": "app", "image": image}]}}

# 許可したレジストリのイメージは通る
test_allowed_registries if {
	count(lab03.violation) == 0 with input as pod("registry.example.com/team-a/app:1.0")
	count(lab03.violation) == 0 with input as pod("ghcr.io/example-org/proxy:2.0")
}

# Docker Hub は、もともと拒否できている
test_docker_hub_is_denied if {
	count(lab03.violation) == 1 with input as pod("docker.io/library/nginx:1.27")
}

# すり抜け1: 許可したレジストリ名で始まる、別のドメイン
test_lookalike_domain_is_denied if {
	count(lab03.violation) == 1 with input as pod("registry.example.com.evil.test/app:1.0")
	count(lab03.violation) == 1 with input as pod("ghcr.io.evil.test/app:1.0")
}

# すり抜け2: 許可したレジストリ名で始まる、Docker Hub のユーザー名(レジストリは docker.io)
test_docker_hub_user_named_like_registry_is_denied if {
	count(lab03.violation) == 1 with input as pod("ghcr.iox/app:1.0")
}

# 短い名前(nginx)は docker.io とみなして拒否する
test_short_name_is_denied if {
	count(lab03.violation) == 1 with input as pod("nginx")
}
