#!/usr/bin/env bash
# 検証用の kind クラスタを消す。中のリソースもすべて消える。
set -euo pipefail
# shellcheck source=scripts/lib-cluster.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib-cluster.sh"

if kind get clusters 2>/dev/null | grep -qx "$CLUSTER_NAME"; then
  kind delete cluster --name "$CLUSTER_NAME" --kubeconfig "$KUBECONFIG"
else
  echo "kind クラスタ $CLUSTER_NAME はない"
fi
