#!/usr/bin/env bash
# reference/(完成形)から starter/(学習者が書く場所)を作る。教材の作者が使う(ADR-0004)。
#
#   scripts/genstarter.sh          # starter/ を作り直す
#   scripts/genstarter.sh --check  # starter/ が最新か確かめる(CI)
#
# reference のファイルに次の印を書くと、starter では置き換わる(Rego・YAML・シェルのどれでも `#` のコメントで書く)。
#
#   # @starter-begin ex03        ← ここから
#   ...完成形のコード...           ← starter では消える
#   # @starter-else               ← (省略できる)
#   #| ...starter に入れる行...    ← 先頭の「#| 」を外して starter に入れる(インデントは保つ)
#   # @starter-end                ← ここまで
#
#   1行目が「# @starter-omit」のファイルは、starter に入れない。
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export PATH="$root/.tools/bin:$PATH"
check=0
[ "${1:-}" = "--check" ] && check=1

out="$(mktemp -d)"
trap 'rm -rf "$out"' EXIT

transform() {
  awk '
    function fail(msg) { printf "%s:%d: %s\n", FILENAME, NR, msg > "/dev/stderr"; bad = 1; exit 1 }
    /^[[:space:]]*# @starter-begin( |$)/ { if (state) fail("@starter-begin が入れ子になっている"); state = "ref"; next }
    /^[[:space:]]*# @starter-else([[:space:]]|$)/ { if (state != "ref") fail("@starter-else の前に @starter-begin がない"); state = "starter"; next }
    /^[[:space:]]*# @starter-end([[:space:]]|$)/ { if (!state) fail("@starter-end の前に @starter-begin がない"); state = ""; next }
    state == "ref" { next }
    state == "starter" {
      if (match($0, /^[[:space:]]*#\|/)) {
        indent = substr($0, 1, RSTART - 1)
        rest = substr($0, RSTART + RLENGTH)
        sub(/^ /, "", rest)
        print (rest == "" ? "" : indent rest)
      } else {
        print
      }
      next
    }
    { print }
    END { if (!bad && state) fail("@starter-end がない") }
  ' "$1"
}

cd "$root/reference"
find . -type f | LC_ALL=C sort | while read -r f; do
  rel="${f#./}"
  if head -n 1 "$f" | grep -q '^# @starter-omit'; then
    continue
  fi
  mkdir -p "$out/$(dirname "$rel")"
  transform "$f" >"$out/$rel"
  if [ -x "$f" ]; then chmod +x "$out/$rel"; fi
done

if [ "$check" -eq 1 ]; then
  if ! diff -r "$out" "$root/starter" >/dev/null 2>&1; then
    echo "starter/ が reference/ から作ったものと一致しない。make genstarter で作り直す:" >&2
    diff -r "$out" "$root/starter" | head -40 >&2 || true
    exit 1
  fi
  echo "starter/ は最新"
  exit 0
fi

rm -rf "$root/starter"
cp -R "$out" "$root/starter"
echo "starter/ を作り直した"
