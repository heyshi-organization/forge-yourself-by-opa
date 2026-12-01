# shellcheck shell=bash
# クラスタを操作するスクリプトの共通部分(source して使う)
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export PATH="$root/.tools/bin:$PATH"
export KUBECONFIG="$root/.out/kubeconfig"
CLUSTER_NAME="forge-opa"
CONTEXT="kind-$CLUSTER_NAME"
GATEKEEPER_VERSION="3.23.1"
GATEKEEPER_NAMESPACE="gatekeeper-system"
mkdir -p "$root/.out"

k() { kubectl --context "$CONTEXT" "$@"; }

require_cluster() {
  if ! kind get clusters 2>/dev/null | grep -qx "$CLUSTER_NAME"; then
    echo "kind クラスタ $CLUSTER_NAME がない。先に make cluster-up を実行する" >&2
    exit 1
  fi
  # kubeconfig が消えていたら書き出し直す
  if ! k get --raw /readyz >/dev/null 2>&1; then
    kind export kubeconfig --name "$CLUSTER_NAME" --kubeconfig "$KUBECONFIG" >/dev/null
  fi
}

require_gatekeeper() {
  require_cluster
  if ! k get deployment gatekeeper-controller-manager -n "$GATEKEEPER_NAMESPACE" >/dev/null 2>&1; then
    echo "Gatekeeper が入っていない。先に make gatekeeper-install を実行する" >&2
    exit 1
  fi
}
