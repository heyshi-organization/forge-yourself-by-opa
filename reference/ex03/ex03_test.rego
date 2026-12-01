# 課題03: 自分で書くテスト(最低1つ)
package ex03_test

import data.ex03

# @starter-begin ex03
# initContainers だけにある latest も見逃さない
test_latest_in_init_container if {
	spec := {"initContainers": [{"name": "init", "image": "registry.example.com/init:latest"}], "containers": []}
	ex03.latest_images == {"registry.example.com/init:latest"} with input as {"kind": "Pod", "spec": spec}
}

# コンテナが1つもないとき、every は true になる(空の集合の「すべて」は真)
test_every_on_empty_set_is_true if {
	ex03.all_images_allowed with input as {"kind": "Pod", "spec": {"containers": []}}
}

# @starter-else
#| # TODO(ex03): テストを1つ以上書く
# @starter-end
