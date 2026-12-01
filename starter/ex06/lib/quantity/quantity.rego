# 課題06: リソースの量とラベルの値のライブラリ(用意済み。課題04で書いたものと同じ)
package ex06.lib.quantity

# メモリの量をバイトに変換する("512Mi" → 536870912、"1G" → 1000000000)
memory_bytes(q) := units.parse_bytes(q)

# CPU の量をミリコアに変換する("500m" → 500、"0.5" → 500、"2" → 2000)
cpu_millicores(q) := units.parse(format_int_or_string(q)) * 1000

# マニフェストでは cpu: 2 のように数値で書かれることもあるので、文字列にそろえる
format_int_or_string(q) := q if is_string(q)

format_int_or_string(q) := format_int(q, 10) if is_number(q)

# 上限を超えているか
memory_exceeds(q, limit) if memory_bytes(q) > memory_bytes(limit)

cpu_exceeds(q, limit) if cpu_millicores(q) > cpu_millicores(limit)

# ---- ラベル ----

# ラベルの値として使えるか(英小文字・数字・「-」、先頭と末尾は英数字、63文字以内)。
# 本来の K8s の規則はもう少し広い(大文字・「_」・「.」も使える)が、このクラスタではこの形にそろえる。
valid_label_value(v) if {
	is_string(v)
	count(v) <= 63
	regex.match(`^[a-z0-9]([-a-z0-9]*[a-z0-9])?$`, v)
}
