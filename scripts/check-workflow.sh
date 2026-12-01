#!/usr/bin/env bash
# GitHub Actions のワークフローを、public リポジトリ向けの最低限のルールで検査する(課題09・CI)。
#   scripts/check-workflow.sh <ワークフローのファイル>... [--require-conftest]
# 検査すること:
#   - トップレベルの permissions がある
#   - uses: がすべてコミットの SHA(40桁の16進数)で固定されている(ローカルの ./ は除く)
#   - actions/checkout に persist-credentials: false がある
#   - pull_request_target を使っていない
#   - run: の中で ${{ github.event.* }} を直接展開していない(スクリプトインジェクション)
set -uo pipefail

status=0
require_conftest=0
files=()
for a in "$@"; do
  case "$a" in
    --require-conftest) require_conftest=1 ;;
    *) files+=("$a") ;;
  esac
done
[ ${#files[@]} -gt 0 ] || { echo "使い方: scripts/check-workflow.sh <file>... [--require-conftest]" >&2; exit 2; }

fail() { echo "  ❌ $1: $2"; status=1; }

for f in "${files[@]}"; do
  if [ ! -f "$f" ]; then fail "$f" "ファイルがない"; continue; fi
  body="$(grep -vE '^[[:space:]]*#' "$f")"
  if ! printf '%s\n' "$body" | grep -qE '^permissions:'; then fail "$f" "トップレベルに permissions: がない"; fi
  while IFS= read -r line; do
    ref="$(printf '%s' "$line" | sed -E 's/^[[:space:]-]*uses:[[:space:]]*//; s/[[:space:]].*$//')"
    case "$ref" in ./*) continue ;; esac
    if ! printf '%s' "$ref" | grep -qE '@[0-9a-f]{40}$'; then fail "$f" "SHA で固定されていない: $ref"; fi
  done < <(printf '%s\n' "$body" | grep -E '^[[:space:]-]*uses:')
  if printf '%s\n' "$body" | grep -qE 'uses:[[:space:]]*actions/checkout@'; then
    n_checkout="$(printf '%s\n' "$body" | grep -cE 'uses:[[:space:]]*actions/checkout@')"
    n_persist="$(printf '%s\n' "$body" | grep -cE 'persist-credentials:[[:space:]]*false')"
    if [ "$n_persist" -lt "$n_checkout" ]; then fail "$f" "actions/checkout に persist-credentials: false がない"; fi
  fi
  if printf '%s\n' "$body" | grep -qE 'pull_request_target'; then fail "$f" "pull_request_target を使っている"; fi
  if printf '%s\n' "$body" | grep -qE 'run:.*\$\{\{[[:space:]]*github\.event\.'; then fail "$f" "run: で github.event.* を直接展開している(env: に入れてから使う)"; fi
  if [ "$require_conftest" -eq 1 ]; then
    printf '%s\n' "$body" | grep -q 'conftest verify' || fail "$f" "conftest verify を実行していない"
    printf '%s\n' "$body" | grep -q 'conftest test' || fail "$f" "conftest test を実行していない"
  fi
  [ $status -eq 0 ] && echo "  ✅ $f"
done
exit $status
