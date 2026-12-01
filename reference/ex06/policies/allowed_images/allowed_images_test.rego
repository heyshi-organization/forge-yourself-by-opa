# 課題06: 自分で書くテスト(policies/ のどれかに最低1つ)。ポリシーと同じディレクトリに置く。
package ex06.policies.allowed_images_test

import data.ex06.policies.allowed_images

# @starter-begin ex06
pod(image) := {"kind": "Pod", "metadata": {"name": "p"}, "spec": {"containers": [{"name": "app", "image": image}]}}

# パターンはパラメータで変えられる
test_patterns_can_be_overridden if {
	count(allowed_images.violation) == 0 with input as pod("docker.io/library/nginx:1.27")
		with data.params.allowed_images as {"patterns": ["docker.io/library/*:*"]}
}

# タグを省略したイメージは latest とみなす
test_missing_tag_is_latest if {
	some v in allowed_images.violation with input as pod("registry.example.com/app")
	v.msg == "コンテナ app: イメージ registry.example.com/app のタグ latest は使えません"
}

# @starter-else
#| # TODO(ex06): テストを1つ以上書く(policies/ のどのポリシーでもよい)
# @starter-end
