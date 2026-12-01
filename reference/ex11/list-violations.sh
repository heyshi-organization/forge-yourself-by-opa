#!/usr/bin/env bash
# 課題11: audit が記録した違反(Constraint の status.violations)を、タブ区切りで一覧にする。
# 出力の列: Constraint の名前  種類  Namespace  名前  メッセージ
#   source scripts/env.sh && starter/ex11/list-violations.sh
set -euo pipefail

# @starter-begin ex11
kubectl get constraints -o json |
  jq -r '.items[]
    | .metadata.name as $constraint
    | (.status.violations // [])[]
    | [$constraint, .kind, (.namespace // ""), .name, .message]
    | @tsv'
# @starter-else
#| # TODO(ex11): kubectl get constraints -o json の結果を jq で加工する。
#| #             違反は .items[].status.violations[] にあり、kind・namespace・name・message を持つ
#| echo "TODO(ex11)" >&2
#| exit 1
# @starter-end
