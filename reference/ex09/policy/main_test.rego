# 課題09: 自分で書くテスト(conftest verify で実行する。最低1つ)
#   conftest verify -p starter/ex06 -p starter/ex09/policy -d starter/ex09/data
#
# regal ignore:directory-package-mismatch
package main_test

import data.main

# @starter-begin ex09
# 許可されていないイメージは deny に出る
test_docker_hub_image_is_denied if {
	pod := {"kind": "Pod", "metadata": {"name": "p"}, "spec": {"securityContext": {"runAsNonRoot": true}, "containers": [{
		"name": "app",
		"image": "nginx:1.27",
		"resources": {"requests": {"cpu": "1", "memory": "1Gi"}, "limits": {"cpu": "1", "memory": "1Gi"}},
		"securityContext": {"allowPrivilegeEscalation": false},
	}]}}
	main.deny == {"[allowed_images] Pod/p: コンテナ app: イメージ nginx:1.27 は許可されたレジストリのものではありません"} with input as pod
}

# @starter-else
#| # TODO(ex09): テストを1つ以上書く
# @starter-end
