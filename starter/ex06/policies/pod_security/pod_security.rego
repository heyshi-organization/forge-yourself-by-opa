# METADATA
# title: Pod のセキュリティ
# description: |
#   特権コンテナ・権限昇格・ホストの名前空間(hostNetwork・hostPID・hostIPC)・hostPath・root での実行を禁止する。
# custom:
#   severity: high
package ex06.policies.pod_security

import data.ex06.lib.k8s

# TODO(ex06): 課題文の表のとおりに書く。課題02の root の判定は、関数 runs_as_non_root(spec, c) にする
