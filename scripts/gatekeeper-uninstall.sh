#!/usr/bin/env bash
# Gatekeeper を消す。ConstraintTemplate・Constraint もすべて消える。
set -euo pipefail
# shellcheck source=scripts/lib-cluster.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib-cluster.sh"
require_cluster

helm uninstall gatekeeper --kube-context "$CONTEXT" --namespace "$GATEKEEPER_NAMESPACE" --wait || true
# Helm はチャートの CRD を消さないので、Gatekeeper の CRD を消す
k get crd -o name | grep -E 'gatekeeper\.sh' | xargs -r kubectl --context "$CONTEXT" delete --wait=false || true
k delete namespace "$GATEKEEPER_NAMESPACE" --ignore-not-found --wait=false
