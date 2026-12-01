# METADATA
# title: Service の種類
# description: |
#   クラスタの外に直接公開する Service(LoadBalancer・NodePort)を禁止する。外部への公開は Ingress に限る。
# custom:
#   severity: medium
package ex06.policies.service_type

# TODO(ex06): 課題文の表のとおりに書く。type を省略したときは ClusterIP として扱う
