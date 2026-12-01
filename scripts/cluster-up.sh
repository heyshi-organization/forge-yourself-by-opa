#!/usr/bin/env bash
# 検証用の kind クラスタを作る(10章)。kubeconfig は .out/kubeconfig に書く。
# DevContainer の中ではなく、ホストで実行する。
set -euo pipefail
# shellcheck source=scripts/lib-cluster.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib-cluster.sh"

if ! docker info >/dev/null 2>&1; then
  echo "Docker(互換のランタイム)が動いていない。Docker Desktop・OrbStack・colima などを起動する" >&2
  exit 1
fi

if kind get clusters 2>/dev/null | grep -qx "$CLUSTER_NAME"; then
  echo "kind クラスタ $CLUSTER_NAME はすでにある(作り直すときは make cluster-down してから)"
  kind export kubeconfig --name "$CLUSTER_NAME" --kubeconfig "$KUBECONFIG" >/dev/null
else
  kind create cluster --config "$root/cluster/kind-config.yaml" --kubeconfig "$KUBECONFIG" --wait 180s
fi

k get nodes -o wide
echo
echo "kubectl を手で使うときは:  source scripts/env.sh(KUBECONFIG=$KUBECONFIG になる)"
