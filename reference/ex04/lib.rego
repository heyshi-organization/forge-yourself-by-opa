# 課題04: 関数と組み込み関数
#
# ポリシーから使う関数をまとめたライブラリ。イメージ名の分解と、CPU・メモリの単位の比較を書く。
# 関数は「引数を受け取り、値を返すルール」。同じ名前の関数を複数書くと、ルールと同じく OR になる。
package ex04

# ---- イメージ名の分解 ----
#
# イメージ名の形: [レジストリ/]リポジトリ[:タグ][@ダイジェスト]
#   nginx                                → docker.io / library/nginx / タグなし
#   registry.example.com:5000/team/app:1.2.3@sha256:... → レジストリにポートがあってもよい

# 名前・タグ・ダイジェストに分ける正規表現(用意済み)。タグに「/」は入らないので、ポートと区別できる。
image_pattern := `^([A-Za-z0-9][A-Za-z0-9._/:-]*?)(?::([A-Za-z0-9_][A-Za-z0-9_.-]{0,127}))?(?:@(sha256:[a-f0-9]{64}))?$`

# イメージ名を {"registry", "repository", "tag", "digest"} に分ける。ないものは ""。
# イメージ名として正しくなければ未定義。
# @starter-begin ex04
parse_image(ref) := {
	"registry": registry,
	"repository": repository,
	"tag": m[2],
	"digest": m[3],
} if {
	[m] := regex.find_all_string_submatch_n(image_pattern, ref, 1)
	[registry, repository] := split_name(m[1])
}

# @starter-else
#| # TODO(ex04): regex.find_all_string_submatch_n(image_pattern, ref, 1) で [[全体, 名前, タグ, ダイジェスト]] を取り出し、
#| #             名前を split_name で分けて、オブジェクトを返す
#| parse_image(ref) := ref if false
#|
# @starter-end
# 名前を [レジストリ, リポジトリ] に分ける。
#   最初の「/」の前が、「.」か「:」を含むか localhost ならレジストリ。そうでなければ docker.io。
#   docker.io で「/」がない名前(nginx)には library/ を付ける。
# @starter-begin ex04
split_name(name) := [parts[0], concat("/", array.slice(parts, 1, count(parts)))] if {
	parts := split(name, "/")
	count(parts) > 1
	is_registry_host(parts[0])
} else := ["docker.io", concat("/", ["library", name])] if {
	not contains(name, "/")
} else := ["docker.io", name]

# @starter-else
#| # TODO(ex04): else を使って split_name(name) を書く(上のコメントの順番で判定する)
#| split_name(name) := name if false
#|
# @starter-end
# @starter-begin ex04
is_registry_host(host) if contains(host, ".")

is_registry_host(host) if contains(host, ":")

is_registry_host("localhost")

# @starter-else
#| # TODO(ex04): 「.」を含む・「:」を含む・"localhost" のどれかなら true になる is_registry_host(host) を3つのルールで書く
#| is_registry_host(host) if false
#|
# @starter-end
# 実際に使われるタグ。タグもダイジェストもなければ "latest"(コンテナランタイムがそう解釈する)。
# @starter-begin ex04
effective_tag(ref) := "latest" if {
	img := parse_image(ref)
	img.tag == ""
	img.digest == ""
} else := parse_image(ref).tag

# @starter-else
#| # TODO(ex04): effective_tag(ref) を書く
#| effective_tag(ref) := ref if false
#|
# @starter-end
# 正規化したイメージ名。レジストリを補い、タグがなければ :latest を付ける(ダイジェストだけのときは付けない)。
#   nginx → docker.io/library/nginx:latest
# @starter-begin ex04
normalized_image(ref) := concat("", [img.registry, "/", img.repository, tag_part, digest_part]) if {
	img := parse_image(ref)
	tag_part := suffix(":", effective_tag(ref))
	digest_part := suffix("@", img.digest)
}

suffix(_, "") := ""

suffix(sep, s) := concat("", [sep, s]) if s != ""

# @starter-else
#| # TODO(ex04): normalized_image(ref) を書く
#| normalized_image(ref) := ref if false
#|
# @starter-end
# イメージ名(正規化したもの)が、glob のパターンのどれかに一致するか。
# 「*」が「/」をまたがないように、区切り文字に "/" を指定する。
# @starter-begin ex04
image_matches_any(ref, patterns) if {
	some pattern in patterns
	glob.match(pattern, ["/"], normalized_image(ref))
}

# @starter-else
#| # TODO(ex04): glob.match を使って image_matches_any(ref, patterns) を書く
#| image_matches_any(ref, patterns) if {
#| 	[ref, patterns]
#| 	false
#| }
#|
# @starter-end
# ---- リソースの単位 ----

# メモリの量をバイトに変換する("512Mi" → 536870912、"1G" → 1000000000)
# @starter-begin ex04
memory_bytes(q) := units.parse_bytes(q)

# @starter-else
#| # TODO(ex04): units.parse_bytes を使う
#| memory_bytes(q) := q if false
#|
# @starter-end
# CPU の量をミリコアに変換する("500m" → 500、"0.5" → 500、"2" → 2000)
# @starter-begin ex04
cpu_millicores(q) := units.parse(format_int_or_string(q)) * 1000

# マニフェストでは cpu: 2 のように数値で書かれることもあるので、文字列にそろえる
format_int_or_string(q) := q if is_string(q)

format_int_or_string(q) := format_int(q, 10) if is_number(q)

# @starter-else
#| # TODO(ex04): units.parse を使う。cpu: 2 のように数値で書かれることもあるので、文字列にそろえてから変換する
#| cpu_millicores(q) := q if false
#|
# @starter-end
# 上限を超えているか
# @starter-begin ex04
memory_exceeds(q, limit) if memory_bytes(q) > memory_bytes(limit)

cpu_exceeds(q, limit) if cpu_millicores(q) > cpu_millicores(limit)

# @starter-else
#| # TODO(ex04): memory_exceeds(q, limit) と cpu_exceeds(q, limit) を書く(max は組み込み関数の名前なので、引数名に使わない)
#| memory_exceeds(q, limit) if {
#| 	[q, limit]
#| 	false
#| }
#|
#| cpu_exceeds(q, limit) if {
#| 	[q, limit]
#| 	false
#| }
#|
# @starter-end
# ---- ラベル ----

# ラベルの値として使えるか(英小文字・数字・「-」、先頭と末尾は英数字、63文字以内)。
# 本来の K8s の規則はもう少し広い(大文字・「_」・「.」も使える)が、このクラスタではこの形にそろえる。
# @starter-begin ex04
valid_label_value(v) if {
	is_string(v)
	count(v) <= 63
	regex.match(`^[a-z0-9]([-a-z0-9]*[a-z0-9])?$`, v)
}

# @starter-else
#| # TODO(ex04): valid_label_value(v) を書く
#| valid_label_value(v) if {
#| 	v
#| 	false
#| }
# @starter-end
