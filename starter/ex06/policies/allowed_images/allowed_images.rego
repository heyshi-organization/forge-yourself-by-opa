# METADATA
# title: 許可したイメージだけを使う
# description: |
#   コンテナのイメージを、許可したレジストリ(glob のパターン)に限る。
#   使えないタグ(既定は latest。タグを省略したものも latest とみなす)を禁止する。
# custom:
#   severity: high
package ex06.policies.allowed_images

import data.ex06.lib.image
import data.ex06.lib.k8s

# TODO(ex06): 課題文の表のとおりに書く(lib/image と lib/k8s を使う)
