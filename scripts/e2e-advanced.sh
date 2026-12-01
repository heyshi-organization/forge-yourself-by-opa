#!/usr/bin/env bash
# 発展課題(Mutation と CEL)の完成形を kind で確かめる(教材の作者向け。学習者は自分の答えの確認に使ってよい)。
#   scripts/e2e-advanced.sh [reference|starter]   ※ starter には発展課題のひな形がないので、自分で作った場所を DIR= で渡す
set -euo pipefail
# shellcheck source=scripts/lib-cluster.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib-cluster.sh"
cd "$root"
require_gatekeeper
dir="${DIR:-reference/advanced}"
failures=0
pass() { echo "  ✅ $*"; }
fail() { echo "  ❌ $*"; failures=$((failures + 1)); }

echo "-- 前の実行のポリシーを消す"
k delete constrainttemplates --all --wait=true >/dev/null 2>&1 || true
k delete assign,assignmetadata,modifyset,assignimage --all >/dev/null 2>&1 || true
k delete validatingadmissionpolicybinding service-type-vap --ignore-not-found >/dev/null
k delete validatingadmissionpolicy service-type-vap --ignore-not-found >/dev/null
k delete namespace team-a --ignore-not-found --wait=true >/dev/null
k apply -f scenarios/allowed/namespace-team-a.yaml >/dev/null

echo "== Mutation"
k apply -f "$dir/mutation/" >/dev/null
sleep 8
# Pod を作って、補われた値を見る(実際には作らない)
out="$(cat <<'YAML' | k apply --dry-run=server -o json -f -
apiVersion: v1
kind: Pod
metadata:
  name: mutation-check
  namespace: team-a
spec:
  containers:
    - name: app
      image: registry.example.com/team-a/app:1.0.0
      imagePullPolicy: Always
    - name: explicit
      image: registry.example.com/team-a/app:1.0.0
      securityContext:
        allowPrivilegeEscalation: true
YAML
)"
[ "$(printf '%s' "$out" | jq -r '.spec.containers[0].securityContext.allowPrivilegeEscalation')" = "false" ] && pass "allowPrivilegeEscalation: false が補われる" || fail "allowPrivilegeEscalation が補われない"
[ "$(printf '%s' "$out" | jq -r '.spec.containers[1].securityContext.allowPrivilegeEscalation')" = "true" ] && pass "明示した値は上書きしない(MustNotExist)" || fail "明示した値が上書きされた"
[ "$(printf '%s' "$out" | jq -r '[.spec.containers[].imagePullPolicy] | unique | join(",")')" = "IfNotPresent" ] && pass "imagePullPolicy が IfNotPresent にそろう" || fail "imagePullPolicy がそろわない"
ns="$(printf 'apiVersion: v1\nkind: Namespace\nmetadata:\n  name: team-z\n  labels:\n    owner: team-z\n    cost-center: cc-9999\n' | k apply --dry-run=server -o json -f -)"
[ "$(printf '%s' "$ns" | jq -r '.metadata.labels["tenant-tier"]')" = "small" ] && pass "Namespace に tenant-tier: small が付く" || fail "tenant-tier が付かない"
k delete -f "$dir/mutation/" >/dev/null

echo "== CEL(Gatekeeper の K8sNativeValidation)"
k apply -f "$dir/cel/k8sallowedservicetypescel.yaml" >/dev/null
for i in $(seq 1 30); do k apply -f "$dir/cel/constraint-service-type-cel.yaml" >/dev/null 2>&1 && break; sleep 2; done
sleep 8
if out="$(k apply --dry-run=server -f scenarios/denied/service-type--service-load-balancer.yaml 2>&1)"; then fail "LoadBalancer が通った"; else
  printf '%s' "$out" | grep -q "service-type-cel" && pass "LoadBalancer を [service-type-cel] で拒否" || fail "拒否の理由が違う: $out"
fi
k apply --dry-run=server -f scenarios/allowed/service-web.yaml >/dev/null 2>&1 && pass "ClusterIP は通る" || fail "ClusterIP が拒否された"
k delete constrainttemplate k8sallowedservicetypescel --wait=true >/dev/null

echo "== CEL(K8s の ValidatingAdmissionPolicy。Gatekeeper を使わない)"
k apply -f "$dir/cel/vap-service-type.yaml" >/dev/null
sleep 3
if out="$(k apply --dry-run=server -f scenarios/denied/service-type--service-load-balancer.yaml 2>&1)"; then fail "LoadBalancer が通った"; else
  printf '%s' "$out" | grep -q "service-type-vap" && pass "LoadBalancer を ValidatingAdmissionPolicy で拒否" || fail "拒否の理由が違う: $out"
fi
k delete -f "$dir/cel/vap-service-type.yaml" >/dev/null

echo
if [ "$failures" -eq 0 ]; then echo "→ 発展課題(Mutation・CEL)の E2E: 合格 🎉"; else echo "→ 不合格($failures 件)"; exit 1; fi
