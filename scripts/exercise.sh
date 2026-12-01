#!/usr/bin/env bash
# 課題の受け入れテストを実行する(ADR-0005)。
#
#   scripts/exercise.sh status              # 進捗の一覧(starter)
#   scripts/exercise.sh run 03              # 課題03(starter)。詳しい結果を出す
#   scripts/exercise.sh run 03 --reference  # 課題03を完成形で実行する(テストが正しいかの確認)
#   scripts/exercise.sh verify              # 完成形で、すべての課題が合格する(CI)
#   scripts/exercise.sh check-starter       # starter では、すべての課題が不合格になる(CI。答えが漏れていない)
#
# 受け入れテストは exercises/exNN/ にある。opa test に渡すディレクトリを starter/ か reference/ にするだけで、
# 同じテストを両方に当てられる(テストは data.exNN... というパッケージ名でポリシーを参照するため)。
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export PATH="$root/.tools/bin:$PATH"
cd "$root"

ALL=(00 01 02 03 04 05 06 07 08 09 10 11 12 13)
VERBOSE=1

if ! command -v opa >/dev/null 2>&1; then
  echo "opa が見つかりません。先に make tools を実行する(docs/exercises/00-tools.md)" >&2
  exit 1
fi

say() { if [ "$VERBOSE" -eq 1 ]; then printf '%s\n' "$*"; fi; }
ok() { say "  ✅ $*"; }
ng() { say "  ❌ $*"; }

# 課題ごとに opa に読み込ませるディレクトリ。課題09は課題06のポリシーを使う。
dirs_for() {
  local nn="$1" target="$2"
  case "$nn" in
    09) echo "$target/ex06 $target/ex09/policy" ;;
    *) echo "$target/ex$nn" ;;
  esac
}

# opa test を JSON で実行して「合格数 不合格数」を返す。テストが1つもなければ「0 0」。
# 引数: 正規表現 opa test の引数...
count_tests() {
  local regex="$1"
  shift
  local json
  json="$(opa test "$@" --run "$regex" --format json 2>/dev/null || true)"
  if ! printf '%s' "$json" | jq -e 'type == "array"' >/dev/null 2>&1; then
    echo "error"
    return
  fi
  printf '%s' "$json" | jq -r '[map(select(.skip != true)) | (map(select((.fail // false) == false and .error == null)) | length), (map(select(.fail == true or .error != null)) | length)] | @tsv'
}

# 受け入れテスト(opa test)
acceptance() {
  local nn="$1" target="$2" timeout="${3:-5s}"
  local regex="^data\\.exercises\\.ex${nn}[._]"
  # shellcheck disable=SC2046
  local result
  result="$(count_tests "$regex" $(dirs_for "$nn" "$target") "exercises/ex$nn" --timeout "$timeout")"
  if [ "$result" = "error" ]; then
    ng "受け入れテスト: コンパイルできない(構文や名前の誤り)"
    if [ "$VERBOSE" -eq 1 ]; then
      # shellcheck disable=SC2046
      opa test $(dirs_for "$nn" "$target") "exercises/ex$nn" --run "$regex" 2>&1 | sed 's/^/     /' | head -30 || true
    fi
    return 1
  fi
  local pass fail
  read -r pass fail <<<"$result"
  if [ "$fail" -eq 0 ] && [ "$pass" -gt 0 ]; then
    ok "受け入れテスト: $pass 件すべて合格"
    return 0
  fi
  ng "受け入れテスト: 合格 $pass 件 / 不合格 $fail 件"
  if [ "$VERBOSE" -eq 1 ]; then
    say "     不合格のテスト(名前の上のコメントが受け入れ条件。詳しくは -v で実行する):"
    # shellcheck disable=SC2046
    opa test $(dirs_for "$nn" "$target") "exercises/ex$nn" --run "$regex" --timeout "$timeout" --format json 2>/dev/null |
      jq -r 'sort_by(.location.file, .location.row) | .[] | select(.fail == true or .error != null) | "       - \(.name)  (\(.location.file):\(.location.row))" + (if .error then "\n         エラー: \(.error.message // .error | tostring)" else "" end)' || true
    say "     例: opa test $(dirs_for "$nn" "$target") exercises/ex$nn --run '$regex' -v"
  fi
  return 1
}

# 自分で書いたテスト(starter/exNN の中の、パッケージ名が exNN... で _test のもの)
mine() {
  local nn="$1" target="$2"
  local regex="^data\\.ex${nn}[._]"
  local result
  # shellcheck disable=SC2046
  result="$(count_tests "$regex" $(dirs_for "$nn" "$target"))"
  if [ "$result" = "error" ]; then
    ng "自分のテスト: コンパイルできない"
    return 1
  fi
  local pass fail
  read -r pass fail <<<"$result"
  if [ "$pass" -eq 0 ] && [ "$fail" -eq 0 ]; then
    ng "自分のテスト: まだない($target/ex$nn に test_ で始まるルールを1つ以上書く)"
    return 1
  fi
  if [ "$fail" -gt 0 ]; then
    ng "自分のテスト: 合格 $pass 件 / 不合格 $fail 件(opa test $target/ex$nn -v)"
    return 1
  fi
  ok "自分のテスト: $pass 件すべて合格"
}

# 課題05: 自分のテストで、ミュータントをすべて検出する
mutation() {
  local target="$1"
  local work
  work="$(mktemp -d)"
  # shellcheck disable=SC2064
  trap "rm -rf '$work'" RETURN
  cp "$target"/ex05/*_test.rego "$work/" 2>/dev/null || true
  if ! ls "$work"/*_test.rego >/dev/null 2>&1; then
    ng "自分のテスト: まだない($target/ex05/ex05_test.rego)"
    return 1
  fi
  cp exercises/ex05/policy.rego "$work/policy.rego"

  local result pass fail
  result="$(count_tests '^data\.ex05_test\.' "$work")"
  if [ "$result" = "error" ]; then
    ng "自分のテスト: コンパイルできない"
    return 1
  fi
  read -r pass fail <<<"$result"
  if [ "$pass" -eq 0 ] && [ "$fail" -eq 0 ]; then
    ng "自分のテスト: まだない($target/ex05/ex05_test.rego に test_ で始まるルールを書く)"
    return 1
  fi
  if [ "$fail" -gt 0 ]; then
    ng "自分のテスト: 合格 $pass 件 / 不合格 $fail 件(正しいポリシーで、すべて通る必要がある。opa test $target/ex05 -v)"
    return 1
  fi
  ok "自分のテスト: $pass 件すべて合格"

  local cov
  cov="$(opa test "$work" --coverage --format json 2>/dev/null | jq -r --arg f "$work/policy.rego" '.files[$f].coverage // 0')"
  if awk -v c="$cov" 'BEGIN{exit !(c >= 90)}'; then
    ok "カバレッジ: policy.rego の ${cov}%(90% 以上)"
  else
    ng "カバレッジ: policy.rego の ${cov}%(90% 以上にする。opa test $target/ex05 --coverage で、通っていない行を探す)"
    return 1
  fi

  local m killed=0 total=0 survived=()
  for m in exercises/ex05/mutants/m*.rego; do
    total=$((total + 1))
    cp "$m" "$work/policy.rego"
    if opa test "$work" >/dev/null 2>&1; then
      survived+=("$(basename "$m" .rego): $(sed -n '1s/^# ミュータント [^:]*: //p' "$m")")
    else
      killed=$((killed + 1))
    fi
  done
  if [ "$killed" -eq "$total" ]; then
    ok "ミュータント: $total 個すべて検出した"
    return 0
  fi
  ng "ミュータント: $total 個のうち $killed 個を検出した。検出できなかったもの(このバグがあってもテストが通ってしまう):"
  local s
  for s in "${survived[@]}"; do say "       - $s"; done
  return 1
}

# 課題07: フォーマット・lint・厳格なコンパイル
quality() {
  local target="$1" status=0
  local unformatted
  unformatted="$(opa fmt --list "$target/ex07" 2>&1 || true)"
  if [ -z "$unformatted" ]; then ok "opa fmt: 整っている"; else
    ng "opa fmt: 整っていないファイルがある(opa fmt -w $target/ex07)"
    status=1
  fi
  if opa check --strict "$target/ex07" >/dev/null 2>&1; then ok "opa check --strict: 問題なし"; else
    ng "opa check --strict: エラーがある(opa check --strict $target/ex07)"
    status=1
  fi
  if regal lint "$target/ex07" >/dev/null 2>&1; then ok "regal lint: 指摘なし"; else
    ng "regal lint: 指摘がある(regal lint $target/ex07)"
    status=1
  fi
  return $status
}

# 課題09: Conftest
conftest_checks() {
  local target="$1" status=0
  local policy="$target/ex09/policy"
  local data="$target/ex09/data"
  if [ ! -d "$policy" ]; then
    ng "Conftest: $policy がない"
    return 1
  fi
  # 通るべきマニフェストは、すべて通る
  local f failed=()
  for f in scenarios/allowed/*.yaml; do
    if ! conftest test --no-color -p "$target/ex06" -p "$policy" -d "$data" "$f" >/dev/null 2>&1; then failed+=("$f"); fi
  done
  if [ ${#failed[@]} -eq 0 ]; then ok "Conftest: scenarios/allowed/ はすべて通る"; else
    ng "Conftest: 通るべきなのに失敗したもの: ${failed[*]}"
    status=1
  fi
  # 拒否されるべきマニフェスト(Rego で扱うルールのもの)は、すべて失敗する
  failed=()
  for f in scenarios/denied/*.yaml; do
    case "$(basename "$f")" in
      required-labels--* | allowed-images--* | container-resources--* | pod-security--* | service-type--*) ;;
      *) continue ;;
    esac
    if conftest test --no-color -p "$target/ex06" -p "$policy" -d "$data" "$f" >/dev/null 2>&1; then failed+=("$f"); fi
  done
  if [ ${#failed[@]} -eq 0 ]; then ok "Conftest: scenarios/denied/ の対象はすべて拒否される"; else
    ng "Conftest: 拒否されるべきなのに通ったもの: ${failed[*]}"
    status=1
  fi
  # Helm チャートの出力を検査する
  if helm template sample scenarios/charts/sample-app --namespace team-a 2>/dev/null |
    conftest test --no-color -p "$target/ex06" -p "$policy" -d "$data" - >/dev/null 2>&1; then
    ok "Conftest: helm template の出力が通る"
  else
    ng "Conftest: helm template scenarios/charts/sample-app の出力が通らない"
    status=1
  fi
  # 自分のテスト(conftest verify)
  local out
  if out="$(conftest verify --no-color -p "$target/ex06" -p "$policy" -d "$data" 2>&1)" && printf '%s' "$out" | grep -qE '[1-9][0-9]* tests?, [1-9][0-9]* passed'; then
    ok "conftest verify: $(printf '%s' "$out" | grep -oE '[0-9]+ tests?, [0-9]+ passed' | tail -1)"
  else
    ng "conftest verify: テストがない・または失敗した(conftest verify -p $target/ex06 -p $policy -d $data)"
    status=1
  fi
  # 自分の CI ワークフロー
  local wf="$target/ex09/workflow.yml"
  if [ ! -f "$wf" ]; then
    ng "ワークフロー: $wf がない"
    status=1
  elif scripts/check-workflow.sh "$wf" --require-conftest >/dev/null 2>&1; then
    ok "ワークフロー: 権限・SHA 固定・conftest の実行がある"
  else
    ng "ワークフロー: 問題がある(scripts/check-workflow.sh $wf --require-conftest)"
    status=1
  fi
  return $status
}

# 課題10〜12: gator verify(用意したスイートと、自分のスイート)
gator_checks() {
  local nn="$1" target="$2" status=0
  local out_dir="$root/.out/ex$nn-$(basename "$target")"
  rm -rf "$out_dir"
  mkdir -p "$out_dir"
  # スイートの中のパスは、スイートからの相対パスでしか書けないので、.out/ の下に作り直す
  sed -e "s#@TARGET@#../../$(basename "$target")/ex$nn#g" -e "s#@ROOT@#../..#g" "exercises/ex$nn/suite.yaml" >"$out_dir/suite.yaml"
  local out
  if out="$(gator verify "$out_dir/suite.yaml" 2>&1)"; then
    ok "gator verify(受け入れ): すべて合格"
  else
    ng "gator verify(受け入れ): 不合格"
    if [ "$VERBOSE" -eq 1 ]; then printf '%s\n' "$out" | grep -E 'FAIL|Error|error|ok' | head -40 | sed 's/^/     /'; fi
    status=1
  fi
  if ! find "$target/ex$nn" -name 'suite.yaml' | grep -q .; then
    ng "自分のスイート: まだない($target/ex$nn/suite.yaml)"
    status=1
  elif out="$(gator verify "$target/ex$nn/..." 2>&1)"; then
    ok "自分のスイート(gator verify $target/ex$nn/...): すべて合格"
  else
    ng "自分のスイート: 不合格(gator verify -v $target/ex$nn/...)"
    status=1
  fi
  return $status
}

# 課題を1つ実行する。合格なら 0
run_one() {
  local nn="$1" target="$2"
  local status=0
  case "$nn" in
    00)
      if scripts/check-tools.sh >/dev/null 2>&1; then ok "ツール: すべて tools.lock のバージョン"; else
        ng "ツール: 足りない・バージョンが違う(make tools-check)"
        status=1
      fi
      ;;
    01 | 02 | 03 | 04 | 06 | 08)
      acceptance "$nn" "$target" || status=1
      mine "$nn" "$target" || status=1
      if [ "$nn" = "06" ]; then metadata_check "$target" || status=1; fi
      ;;
    05)
      mutation "$target" || status=1
      ;;
    07)
      acceptance "$nn" "$target" 10s || status=1
      mine "$nn" "$target" || status=1
      quality "$target" || status=1
      ;;
    09)
      acceptance "$nn" "$target" || status=1
      conftest_checks "$target" || status=1
      ;;
    10 | 11 | 12)
      gator_checks "$nn" "$target" || status=1
      say "  ℹ️  クラスタでの確認: make e2e EX=$nn(kind と Gatekeeper が必要)"
      ;;
    13)
      say "  ℹ️  課題13はチェックリストで確認する(docs/exercises/13-final-project.md)"
      return 2
      ;;
    *)
      echo "課題 $nn はない(00〜13)" >&2
      return 1
      ;;
  esac
  return $status
}

# 課題06: ポリシーごとに METADATA(title と custom.severity)がある
metadata_check() {
  local target="$1"
  local missing
  missing="$(opa inspect -a --format json "$target/ex06" 2>/dev/null | jq -r '
    [.annotations // [] | .[] | select(.annotations.scope == "package") | (.path | map(.value) | join("."))] as $annotated
    | ["data.ex06.policies.required_labels", "data.ex06.policies.allowed_images", "data.ex06.policies.container_resources", "data.ex06.policies.pod_security", "data.ex06.policies.service_type"]
    | map(select(. as $p | $annotated | index($p) | not)) | join(" ")' || echo "error")"
  if [ -z "$missing" ]; then
    local bad
    bad="$(opa inspect -a --format json "$target/ex06" | jq -r '.annotations[] | select(.annotations.scope == "package") | select((.annotations.title // "") == "" or (.annotations.custom.severity // "") == "") | (.path | map(.value) | join("."))')"
    if [ -z "$bad" ]; then ok "METADATA: 5つのポリシーに title と custom.severity がある"; return 0; fi
    ng "METADATA: title か custom.severity がない: $bad"
    return 1
  fi
  ng "METADATA: パッケージの注釈がない: $missing"
  return 1
}

cmd="${1:-status}"
case "$cmd" in
  run)
    nn="${2:?課題の番号を指定する(例: run 03)}"
    nn="$(printf '%02d' "$((10#$nn))")"
    target="starter"
    [ "${3:-}" = "--reference" ] && target="reference"
    echo "課題$nn($target)"
    set +e
    run_one "$nn" "$target"
    rc=$?
    set -e
    if [ $rc -eq 0 ]; then echo "→ 課題$nn: 合格 🎉"; elif [ $rc -eq 2 ]; then exit 0; else
      echo "→ 課題$nn: 不合格(課題文: docs/exercises/)"
      exit 1
    fi
    ;;
  status)
    VERBOSE=0
    printf '%-6s %s\n' "課題" "結果(starter)"
    for nn in "${ALL[@]}"; do
      set +e
      run_one "$nn" starter
      rc=$?
      set -e
      case $rc in
        0) mark="✅ 合格" ;;
        2) mark="➖ チェックリストで確認" ;;
        *) mark="⬜ まだ" ;;
      esac
      printf '%-6s %s\n' "$nn" "$mark"
    done
    echo "詳しく見る: make test EX=03"
    ;;
  verify)
    failed=()
    for nn in "${ALL[@]}"; do
      [ "$nn" = "13" ] && continue
      [ "$nn" = "00" ] && continue
      echo "課題$nn(reference)"
      set +e
      run_one "$nn" reference
      rc=$?
      set -e
      [ $rc -eq 0 ] || failed+=("$nn")
    done
    if [ ${#failed[@]} -gt 0 ]; then
      echo "完成形で不合格の課題: ${failed[*]}" >&2
      exit 1
    fi
    echo "完成形で、すべての課題が合格した"
    ;;
  check-starter)
    VERBOSE=0
    leaked=()
    for nn in "${ALL[@]}"; do
      case "$nn" in 00 | 13) continue ;; esac
      set +e
      run_one "$nn" starter
      rc=$?
      set -e
      if [ $rc -eq 0 ]; then leaked+=("$nn"); fi
    done
    if [ ${#leaked[@]} -gt 0 ]; then
      echo "starter のままで合格してしまう課題がある(答えが漏れている): ${leaked[*]}" >&2
      exit 1
    fi
    echo "starter では、すべての課題が不合格(答えは漏れていない)"
    ;;
  *)
    echo "使い方: scripts/exercise.sh [status | run NN [--reference] | verify | check-starter]" >&2
    exit 2
    ;;
esac
