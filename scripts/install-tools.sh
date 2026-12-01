#!/usr/bin/env bash
# 学習で使うツールを、固定したバージョンで .tools/bin に入れる。
# ダウンロードしたファイルは、scripts/tools.lock の sha256 と一致しなければ使わない。
#
#   scripts/install-tools.sh          # 全部入れる(入っているものは飛ばす)
#   scripts/install-tools.sh opa kind # 指定したものだけ
#   FORCE=1 scripts/install-tools.sh  # 入れ直す
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
lock="$root/scripts/tools.lock"
bin="$root/.tools/bin"
mkdir -p "$bin"

case "$(uname -s)" in
  Darwin) os=darwin ;;
  Linux) os=linux ;;
  *) echo "未対応の OS です: $(uname -s)(macOS か Linux を使う。Windows は WSL2)" >&2; exit 1 ;;
esac
case "$(uname -m)" in
  arm64 | aarch64) arch=arm64 ;;
  x86_64 | amd64) arch=amd64 ;;
  *) echo "未対応のアーキテクチャです: $(uname -m)" >&2; exit 1 ;;
esac

sha256() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | awk '{print $1}'; else shasum -a 256 "$1" | awk '{print $1}'; fi
}

want=("$@")
selected() {
  [ ${#want[@]} -eq 0 ] && return 0
  local w
  for w in "${want[@]}"; do [ "$w" = "$1" ] && return 0; done
  return 1
}

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

found=0
while IFS=$'\t' read -r name version los larch url sum member; do
  case "$name" in '' | '#'*) continue ;; esac
  [ "$los" = "$os" ] && [ "$larch" = "$arch" ] || continue
  selected "$name" || continue
  found=$((found + 1))

  stamp="$bin/.$name.version"
  if [ -z "${FORCE:-}" ] && [ -x "$bin/$name" ] && [ "$(cat "$stamp" 2>/dev/null)" = "$version" ]; then
    echo "skip   $name $version(入っている)"
    continue
  fi

  echo "fetch  $name $version"
  file="$tmp/$name.download"
  curl -fsSL --retry 3 -o "$file" "$url"
  got="$(sha256 "$file")"
  if [ "$got" != "$sum" ]; then
    echo "sha256 が一致しません: $name" >&2
    echo "  期待: $sum" >&2
    echo "  実際: $got" >&2
    exit 1
  fi

  if [ "$member" = "-" ]; then
    install -m 0755 "$file" "$bin/$name"
  else
    mkdir -p "$tmp/$name"
    tar -xzf "$file" -C "$tmp/$name" "$member"
    install -m 0755 "$tmp/$name/$member" "$bin/$name"
  fi
  echo "$version" >"$stamp"
  echo "ok     $name $version(sha256 を検証した)"
done <"$lock"

if [ "$found" -eq 0 ]; then
  echo "インストールするツールがありません(引数の名前か、$os/$arch の行を確認する)" >&2
  exit 1
fi

echo
echo "インストール先: $bin"
echo "make を使わずに直接コマンドを打つときは、PATH に追加する:  export PATH=\"$bin:\$PATH\""
