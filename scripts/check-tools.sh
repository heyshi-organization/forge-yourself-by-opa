#!/usr/bin/env bash
# .tools/bin のツールのバージョンを表示し、tools.lock と一致するかを確かめる。
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
bin="$root/.tools/bin"
status=0

while IFS=$'\t' read -r name version _ _ _ _ _; do
  case "$name" in '' | '#'*) continue ;; esac
  printf '%s\t%s\n' "$name" "$version"
done <"$root/scripts/tools.lock" | sort -u | while IFS=$'\t' read -r name version; do
  if [ ! -x "$bin/$name" ]; then
    printf '%-9s %-8s 未インストール(make tools)\n' "$name" "$version"
    exit 1
  fi
  case "$name" in
    opa) actual="$("$bin/opa" version | awk '/^Version:/{print $2}')" ;;
    regal) actual="$("$bin/regal" version | awk '/^Version:/{print $2}')" ;;
    conftest) actual="$("$bin/conftest" --version | awk '/^Conftest:/{print $2}')" ;;
    gator) actual="$("$bin/gator" --version 2>&1 | grep -oE 'v[0-9]+\.[0-9]+\.[0-9]+' | head -1)" ;;
    kind) actual="$("$bin/kind" version | awk '{print $2}')" ;;
    kubectl) actual="$("$bin/kubectl" version --client -o json | grep -oE '"gitVersion": *"[^"]+"' | grep -oE 'v[0-9.]+')" ;;
    helm) actual="$("$bin/helm" version --template '{{.Version}}')" ;;
    *) actual="?" ;;
  esac
  if [ "${actual#v}" = "$version" ]; then
    printf '%-9s %-8s ok\n' "$name" "$version"
  else
    printf '%-9s %-8s 実際は %s(make tools FORCE=1 で入れ直す)\n' "$name" "$version" "$actual"
    exit 1
  fi
done || status=1

exit $status
