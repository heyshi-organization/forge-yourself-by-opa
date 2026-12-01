# 課題04: 自分で書くテスト(最低1つ)。関数はテストから直接呼べる。
package ex04_test

import data.ex04

# @starter-begin ex04
# ポート付きのレジストリと、タグの区別
test_registry_with_port_without_tag if {
	img := ex04.parse_image("localhost:5000/app")
	img.registry == "localhost:5000"
	img.repository == "app"
	img.tag == ""
}

# 数値で書かれた CPU
test_cpu_number if {
	ex04.cpu_millicores(2) == 2000
}

# @starter-else
#| # TODO(ex04): テストを1つ以上書く
# @starter-end
