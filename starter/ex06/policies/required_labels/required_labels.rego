# METADATA
# title: 必須ラベル
# description: |
#   指定した種類のリソースに、必須のラベルがあり、値が決められた形式になっていることを求める。
#   コストの配分と、問い合わせ先の特定に使う。
# custom:
#   severity: medium
package ex06.policies.required_labels

# TODO(ex06): 課題文の「パラメータ」と「違反」の表のとおりに書く。
#   - 既定のパラメータ default_params と、data.params.required_labels で上書きした params
#   - violation contains {"msg": ..., "details": {...}} の形で返す
