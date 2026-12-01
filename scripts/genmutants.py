#!/usr/bin/env python3
"""課題05のミュータントを exercises/ex05/policy.rego から作り直す(教材の作者向け)。

ポリシーを変えたら実行し、scripts/exercise.sh verify で、完成形のテストがすべて検出できることを確かめる。
"""
import pathlib
import subprocess
import sys

root = pathlib.Path(__file__).resolve().parent.parent
src = (root / "exercises/ex05/policy.rego").read_text()

MUTANTS = [
    ("m01", "メモリの上限ちょうどを拒否してしまう(> を >= にした)",
     "units.parse_bytes(c.resources.limits.memory) > units.parse_bytes(params.max_memory)",
     "units.parse_bytes(c.resources.limits.memory) >= units.parse_bytes(params.max_memory)"),
    ("m02", "期限を過ぎた例外を有効と判断してしまう(期限の比較が逆)",
     "exempt if time.parse_rfc3339_ns(exempt_until) > time.now_ns()",
     "exempt if time.parse_rfc3339_ns(exempt_until) < time.now_ns()"),
    ("m03", "initContainers を検査しない",
     'some field in ["containers", "initContainers"]',
     'some field in ["containers"]'),
    ("m04", "data.ex05_params を無視して、いつも既定値を使う",
     "params := object.union(default_params, data.ex05_params) if {",
     "params := default_params if {"),
    ("m05", "limits があれば memory がなくても見逃す",
     "not c.resources.limits.memory\n",
     "not c.resources.limits\n"),
    ("m06", "CPU の上限を requests で比べる",
     "units.parse(c.resources.limits.cpu) > units.parse(params.max_cpu)",
     "units.parse(c.resources.requests.cpu) > units.parse(params.max_cpu)"),
    ("m07", "期限の形式の違反を報告しない",
     "\tnot valid_exempt_until\n",
     "\tnot valid_exempt_until\n\tfalse\n"),
    ("m08", "一部だけ指定したパラメータで、残りの既定値を消してしまう",
     "params := object.union(default_params, data.ex05_params) if {",
     "params := data.ex05_params if {"),
    ("m09", "Deployment 以外も検査してしまう",
     '\tinput.kind == "Deployment"\n\tnot exempt\n\tsome c in containers\n\tnot c.resources.limits.memory',
     "\tnot exempt\n\tsome c in containers\n\tnot c.resources.limits.memory"),
]

out = root / "exercises/ex05/mutants"
out.mkdir(exist_ok=True)
for old in out.glob("m*.rego"):
    old.unlink()
for mid, desc, before, after in MUTANTS:
    if before not in src:
        sys.exit(f"{mid}: 置き換える文字列が policy.rego にない: {before!r}")
    header = (f"# ミュータント {mid}: {desc}\n"
              "# (課題05が終わるまで読まない。make test EX=05 が、このバグを検出できたかを教えてくれる)\n")
    (out / f"{mid}.rego").write_text(header + src.replace(before, after, 1))
subprocess.run(["opa", "fmt", "-w", str(out)], check=True)
print(f"{len(MUTANTS)} 個のミュータントを作った: {out.relative_to(root)}")
