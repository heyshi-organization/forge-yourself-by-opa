# 課題04の受け入れテスト
package exercises.ex04_test

import data.ex04

digest := "sha256:0000000000000000000000000000000000000000000000000000000000000001"

# parse_image: 公式イメージの短い名前
test_parse_short_official_image if {
	ex04.parse_image("nginx") == {"registry": "docker.io", "repository": "library/nginx", "tag": "", "digest": ""}
}

# parse_image: Docker Hub のユーザーのイメージ
test_parse_docker_hub_user_image if {
	ex04.parse_image("bitnami/redis:7.4") == {"registry": "docker.io", "repository": "bitnami/redis", "tag": "7.4", "digest": ""}
}

# parse_image: レジストリ・深いパス・タグ
test_parse_full_reference if {
	ex04.parse_image("registry.example.com/team-a/web/app:1.2.3") == {
		"registry": "registry.example.com",
		"repository": "team-a/web/app",
		"tag": "1.2.3",
		"digest": "",
	}
}

# parse_image: ポート付きのレジストリとタグ・ダイジェスト
test_parse_registry_with_port_tag_and_digest if {
	ref := concat("", ["registry.example.com:5000/app:1.0@", digest])
	ex04.parse_image(ref) == {"registry": "registry.example.com:5000", "repository": "app", "tag": "1.0", "digest": digest}
}

# parse_image: localhost はレジストリ
test_parse_localhost if {
	ex04.parse_image("localhost/app:dev").registry == "localhost"
}

# parse_image: 正しくないイメージ名は未定義
test_parse_invalid_is_undefined if {
	not ex04.parse_image("app:bad tag")
}

# effective_tag: タグもダイジェストもなければ latest、ダイジェストだけなら ""
test_effective_tag if {
	ex04.effective_tag("nginx") == "latest"
	ex04.effective_tag("nginx:1.27") == "1.27"
	ex04.effective_tag(concat("", ["nginx@", digest])) == ""
}

# normalized_image: レジストリを補い、必要なら :latest を付ける
test_normalized_image if {
	ex04.normalized_image("nginx") == "docker.io/library/nginx:latest"
	ex04.normalized_image("ghcr.io/example-org/proxy:2.0.0") == "ghcr.io/example-org/proxy:2.0.0"
	ex04.normalized_image(concat("", ["app@", digest])) == concat("", ["docker.io/library/app@", digest])
}

# image_matches_any: glob の「*」は「/」をまたがない
test_image_matches_any if {
	ex04.image_matches_any("registry.example.com/app:1.0", ["registry.example.com/*:*"])
	not ex04.image_matches_any("registry.example.com/team/app:1.0", ["registry.example.com/*:*"])
	ex04.image_matches_any("registry.example.com/team/app:1.0", ["registry.example.com/**"])
}

# image_matches_any: 似た名前の別のレジストリには一致しない
test_image_matches_any_rejects_lookalike_registry if {
	not ex04.image_matches_any("registry.example.com.evil.test/app:1.0", ["registry.example.com/**"])
}

# memory_bytes: 2進(Mi・Gi)と10進(M・G)
test_memory_bytes if {
	ex04.memory_bytes("512Mi") == 536870912
	ex04.memory_bytes("1Gi") == 1073741824
	ex04.memory_bytes("1G") == 1000000000
}

# cpu_millicores: m・小数・整数・数値
test_cpu_millicores if {
	ex04.cpu_millicores("500m") == 500
	ex04.cpu_millicores("0.5") == 500
	ex04.cpu_millicores("2") == 2000
	ex04.cpu_millicores(1) == 1000
}

# memory_exceeds / cpu_exceeds: 単位が違っても正しく比べる
test_exceeds if {
	ex04.memory_exceeds("2Gi", "1024Mi")
	not ex04.memory_exceeds("0.5Gi", "512Mi")
	ex04.cpu_exceeds("1500m", "1")
	not ex04.cpu_exceeds("0.5", "500m")
}

# valid_label_value: このクラスタのラベルの値の規則
test_valid_label_value if {
	ex04.valid_label_value("team-a")
	ex04.valid_label_value("cc1001")
	not ex04.valid_label_value("Team-A")
	not ex04.valid_label_value("-team")
	not ex04.valid_label_value("team-")
	not ex04.valid_label_value("")
	not ex04.valid_label_value(1001)
	not ex04.valid_label_value("aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa") # 64文字
}
