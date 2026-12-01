#!/usr/bin/env bash
# Gatekeeper を Helm で入れる(10章)。チャートのバージョンは固定する。
set -euo pipefail
# shellcheck source=scripts/lib-cluster.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib-cluster.sh"
require_cluster

helm upgrade --install gatekeeper gatekeeper \
  --repo https://open-policy-agent.github.io/gatekeeper/charts \
  --version "$GATEKEEPER_VERSION" \
  --kube-context "$CONTEXT" \
  --namespace "$GATEKEEPER_NAMESPACE" --create-namespace \
  --values "$root/cluster/gatekeeper-values.yaml" \
  --wait --timeout 5m

k get pods -n "$GATEKEEPER_NAMESPACE"
k get crd | grep -E 'gatekeeper\.sh' | awk '{print $1}'
