#!/usr/bin/env bash
# kind に Gatekeeper のポリシーを適用して、scenarios/ の結果を確かめる(10〜12章の E2E)。
#   scripts/e2e.sh 10 [starter|reference]
#
# やること:
#   1. 前の実行で入れたポリシー(ConstraintTemplate・Constraint・Config・SyncSet・ExpansionTemplate)と、テスト用の Namespace を消す
#   2. テスト用の Namespace と、先にあるべきリソース(scenarios/existing/)を作る
#   3. 課題のポリシーを適用し、Gatekeeper が使える状態になるまで待つ
#   4. scenarios/ を kubectl apply --dry-run=server で流し、通る・拒否されるを確かめる
set -euo pipefail
# shellcheck source=scripts/lib-cluster.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib-cluster.sh"
cd "$root"

nn="$(printf '%02d' "$((10#${1:?課題の番号を指定する(10・11・12)}))")"
target="${2:-starter}"
case "$nn" in 10 | 11 | 12) ;; *) echo "E2E があるのは課題10〜12" >&2; exit 2 ;; esac
require_gatekeeper

failures=0
pass() { echo "  ✅ $*"; }
fail() { echo "  ❌ $*"; failures=$((failures + 1)); }

# ルール(scenarios/denied のファイル名の先頭)→ Constraint の名前
constraint_for() {
  case "$1" in
    required-labels) echo "namespace-required-labels" ;;
    *) echo "$1" ;;
  esac
}

# 課題ごとに、拒否されるべきルール
rules_for() {
  case "$1" in
    10) echo "required-labels allowed-images container-resources pod-security service-type" ;;
    11) echo "required-labels allowed-images pod-security service-type" ;;
    12) echo "required-labels allowed-images container-resources pod-security service-type unique-ingress-host tenant-replicas" ;;
  esac
}

# 課題ごとに適用するディレクトリ(順番どおり)
policy_dirs() {
  case "$1" in
    10) echo "$target/ex10/templates $target/ex10/constraints" ;;
    11) echo "$target/ex10/templates $target/ex11/expansion.yaml $target/ex11/constraints" ;;
    12) echo "$target/ex12/syncset.yaml $target/ex10/templates $target/ex12/templates $target/ex10/constraints $target/ex12/constraints" ;;
  esac
}

echo "== 課題$nn の E2E($target)"

echo "-- 前の実行のポリシーを消す"
k delete constrainttemplates --all --wait=true >/dev/null 2>&1 || true
k delete expansiontemplates --all >/dev/null 2>&1 || true
k delete syncsets --all >/dev/null 2>&1 || true
k delete config config -n "$GATEKEEPER_NAMESPACE" --ignore-not-found >/dev/null 2>&1 || true
k delete namespace team-a team-b team-legacy --ignore-not-found --wait=true >/dev/null 2>&1 || true

echo "-- テスト用のリソースを作る"
k apply -f scenarios/allowed/namespace-team-a.yaml >/dev/null
if [ "$nn" = "11" ]; then
  # ポリシーを入れる前からある(違反している)リソース
  k apply -f scenarios/legacy/namespace-team-legacy.yaml >/dev/null
  k apply -f scenarios/legacy/deployment-legacy.yaml >/dev/null
fi
if [ "$nn" = "12" ]; then
  k apply -f scenarios/existing/namespace-team-b.yaml >/dev/null
  k apply -f scenarios/existing/ingress-shop.yaml >/dev/null
fi
if [ "$nn" = "11" ] && [ -f "$target/ex11/config.yaml" ]; then
  k apply -f "$target/ex11/config.yaml" >/dev/null
fi

echo "-- ポリシーを適用する"
for d in $(policy_dirs "$nn"); do
  if [ ! -e "$d" ]; then
    fail "$d がない"
    continue
  fi
  # Constraint は、ConstraintTemplate が作る CRD ができるまで適用できないので、何回か試す
  for i in $(seq 1 30); do
    if out="$(k apply -f "$d" 2>&1)"; then break; fi
    if [ "$i" -eq 30 ]; then fail "適用できない: $d"; printf '%s\n' "$out" | sed 's/^/     /'; fi
    sleep 2
  done
done

echo "-- Gatekeeper が使える状態になるまで待つ"
for i in $(seq 1 60); do
  not_ready="$(k get constrainttemplates -o json | jq -r '[.items[] | select(.status.created != true)] | length')"
  errors="$(k get constrainttemplates -o json | jq -r '[.items[] | .status.byPod[]?.errors[]?.message] | join("; ")')"
  if [ -n "$errors" ]; then
    fail "ConstraintTemplate のエラー: $errors"
    break
  fi
  unenforced="$(k get constraints -o json 2>/dev/null | jq -r '[.items[] | select((.status.byPod // []) | length == 0 or any(.enforced != true))] | length' || echo 1)"
  if [ "$not_ready" = "0" ] && [ "$unenforced" = "0" ]; then break; fi
  if [ "$i" -eq 60 ]; then fail "時間内に使える状態にならなかった(ConstraintTemplate・Constraint の status を見る)"; fi
  sleep 2
done
# Webhook のキャッシュに反映されるまで少し待つ
sleep 5

if [ "$nn" = "12" ]; then
  echo "-- data.inventory への同期を待つ(SyncSet)"
  for i in $(seq 1 30); do
    if k apply --dry-run=server -f scenarios/denied/unique-ingress-host--ingress-duplicate-host.yaml >/dev/null 2>&1; then
      sleep 2
    else
      break
    fi
  done
fi

echo "-- scenarios/allowed は通る"
for f in scenarios/allowed/*.yaml; do
  if out="$(k apply --dry-run=server -f "$f" 2>&1)"; then pass "$(basename "$f")"; else
    fail "$(basename "$f") が拒否された"
    printf '%s\n' "$out" | sed 's/^/     /' | head -5
  fi
done

echo "-- scenarios/denied は、対応する Constraint で拒否される"
active=" $(rules_for "$nn") "
for f in scenarios/denied/*.yaml; do
  name="$(basename "$f" .yaml)"
  rule="${name%%--*}"
  case "$active" in *" $rule "*) ;; *) continue ;; esac
  c="$(constraint_for "$rule")"
  if out="$(k apply --dry-run=server -f "$f" 2>&1)"; then
    fail "$name が通ってしまった(Constraint $c で拒否されるはず)"
  elif printf '%s' "$out" | grep -q "\[$c\]"; then
    pass "$name → [$c] で拒否"
  else
    fail "$name は拒否されたが、Constraint $c によるものではない"
    printf '%s\n' "$out" | sed 's/^/     /' | head -5
  fi
done

if [ "$nn" = "11" ]; then
  echo "-- 段階的な導入: container-resources は warn(警告だけで通る)"
  for f in scenarios/denied/container-resources--*.yaml; do
    if out="$(k apply --dry-run=server -f "$f" 2>&1)"; then
      if printf '%s' "$out" | grep -q "Warning: \[container-resources\]"; then pass "$(basename "$f" .yaml) → 警告つきで通る"; else
        fail "$(basename "$f" .yaml) は通ったが、[container-resources] の警告が出ない"
      fi
    else
      fail "$(basename "$f" .yaml) が拒否された(warn にする)"
      printf '%s\n' "$out" | sed 's/^/     /' | head -3
    fi
  done

  echo "-- Config の適用除外: kube-system の Pod は検査しない"
  if k apply --dry-run=server -f scenarios/exempt/kube-system-privileged-pod.yaml >/dev/null 2>&1; then pass "kube-system の Pod は通る"; else
    fail "kube-system の Pod が拒否された(Config の excludedNamespaces を見る)"
  fi

  echo "-- 監査(audit): すでにある違反を、list-violations.sh で一覧にできる"
  script="$target/ex11/list-violations.sh"
  if [ ! -x "$script" ]; then
    fail "$script がない(または実行権限がない: chmod +x)"
  else
    found=0
    for i in $(seq 1 45); do
      out="$(KUBECONFIG="$KUBECONFIG" "$script" 2>/dev/null || true)"
      if printf '%s\n' "$out" | awk -F'\t' '$1=="deployment-owner-label" && $2=="Deployment" && $3=="team-legacy" && $4=="legacy"{f=1} END{exit !f}'; then
        if printf '%s\n' "$out" | awk -F'\t' '$1=="container-resources" && $3=="team-legacy"{f=1} END{exit !f}'; then found=1; break; fi
      fi
      sleep 2
    done
    if [ "$found" -eq 1 ]; then pass "dryrun の deployment-owner-label と、warn の container-resources の違反が一覧に出る"; else
      fail "監査の結果に、team-legacy の違反が出ない(出力の形: Constraint<TAB>種類<TAB>Namespace<TAB>名前<TAB>メッセージ)"
      printf '%s\n' "$out" | head -10 | sed 's/^/     /'
    fi
  fi
fi

echo
if [ "$failures" -eq 0 ]; then
  echo "→ 課題$nn の E2E: 合格 🎉"
else
  echo "→ 課題$nn の E2E: 不合格($failures 件)"
  exit 1
fi
