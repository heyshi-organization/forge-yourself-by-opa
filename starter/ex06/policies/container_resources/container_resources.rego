# METADATA
# title: コンテナのリソース指定
# description: |
#   コンテナに requests と limits(cpu・memory)を必ず指定させ、limits の上限を決める。
#   1つのテナントがノードの資源を使い切らないようにする。
# custom:
#   severity: medium
package ex06.policies.container_resources

import data.ex06.lib.k8s
import data.ex06.lib.quantity

# TODO(ex06): 課題文の表のとおりに書く(lib/k8s と lib/quantity を使う)
