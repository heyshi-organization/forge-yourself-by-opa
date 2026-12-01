#!/usr/bin/env bash
# すり抜け演習(bypass-labs/)の進捗を、演習ごとに見る。
#   scripts/lab.sh status        # 一覧
#   scripts/lab.sh run 01        # lab01 を詳しく(starter)
#   scripts/lab.sh run 01 --reference
#
# lab01〜05 は Rego 側(課題08。starter/ex08/labNN)、lab06 はクラスタ側(課題11。starter/ex11/lab06)。
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export PATH="$root/.tools/bin:$PATH"
cd "$root"

LABS=(01 02 03 04 05 06)

title() { sed -n '1s/^# lab[0-9]*: //p' "bypass-labs/lab$1-"*.md 2>/dev/null || echo "lab$1"; }

run_lab() {
  local n="$1" target="$2" verbose="$3"
  if [ "$n" = "06" ]; then
    local out_dir="$root/.out/lab06-$target"
    rm -rf "$out_dir"
    mkdir -p "$out_dir"
    sed -e "s#@TARGET@#../../$target/ex11#g" -e "s#@ROOT@#../..#g" exercises/ex11/lab06-suite.yaml >"$out_dir/suite.yaml"
    if [ "$verbose" -eq 1 ]; then gator verify -v "$out_dir/suite.yaml"; else gator verify "$out_dir/suite.yaml" >/dev/null 2>&1; fi
    return
  fi
  if [ "$verbose" -eq 1 ]; then
    opa test "$target/ex08/lab$n" "exercises/ex08/lab$n" -v
  else
    opa test "$target/ex08/lab$n" "exercises/ex08/lab$n" >/dev/null 2>&1
  fi
}

cmd="${1:-status}"
case "$cmd" in
  status)
    for n in "${LABS[@]}"; do
      if run_lab "$n" starter 0; then mark="✅"; else mark="⬜"; fi
      printf '%s lab%s  %s\n' "$mark" "$n" "$(title "$n")"
    done
    echo "詳しく見る: make lab LAB=01(説明: bypass-labs/README.md)"
    ;;
  run)
    n="$(printf '%02d' "$((10#${2:?演習の番号を指定する(例: run 01)}))")"
    target=starter
    [ "${3:-}" = "--reference" ] && target=reference
    echo "lab$n: $(title "$n")($target)"
    run_lab "$n" "$target" 1
    ;;
  *)
    echo "使い方: scripts/lab.sh [status | run NN [--reference]]" >&2
    exit 2
    ;;
esac
