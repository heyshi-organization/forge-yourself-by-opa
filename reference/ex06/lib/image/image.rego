# 課題06: イメージ名のライブラリ(用意済み。課題04で書いたものと同じ)
package ex06.lib.image

# イメージ名の形: [レジストリ/]リポジトリ[:タグ][@ダイジェスト]
#   nginx                                → docker.io / library/nginx / タグなし
#   registry.example.com:5000/team/app:1.2.3@sha256:... → レジストリにポートがあってもよい

# 名前・タグ・ダイジェストに分ける正規表現(用意済み)。タグに「/」は入らないので、ポートと区別できる。
pattern := `^([A-Za-z0-9][A-Za-z0-9._/:-]*?)(?::([A-Za-z0-9_][A-Za-z0-9_.-]{0,127}))?(?:@(sha256:[a-f0-9]{64}))?$`

# イメージ名を {"registry", "repository", "tag", "digest"} に分ける。ないものは ""。
# イメージ名として正しくなければ未定義。
parse_image(ref) := {
	"registry": registry,
	"repository": repository,
	"tag": m[2],
	"digest": m[3],
} if {
	[m] := regex.find_all_string_submatch_n(pattern, ref, 1)
	[registry, repository] := split_name(m[1])
}

# 名前を [レジストリ, リポジトリ] に分ける。
#   最初の「/」の前が、「.」か「:」を含むか localhost ならレジストリ。そうでなければ docker.io。
#   docker.io で「/」がない名前(nginx)には library/ を付ける。
split_name(name) := [parts[0], concat("/", array.slice(parts, 1, count(parts)))] if {
	parts := split(name, "/")
	count(parts) > 1
	is_registry_host(parts[0])
} else := ["docker.io", concat("/", ["library", name])] if {
	not contains(name, "/")
} else := ["docker.io", name]

is_registry_host(host) if contains(host, ".")

is_registry_host(host) if contains(host, ":")

is_registry_host("localhost")

# 実際に使われるタグ。タグもダイジェストもなければ "latest"(コンテナランタイムがそう解釈する)。
effective_tag(ref) := "latest" if {
	img := parse_image(ref)
	img.tag == ""
	img.digest == ""
} else := parse_image(ref).tag

# 正規化したイメージ名。レジストリを補い、タグがなければ :latest を付ける(ダイジェストだけのときは付けない)。
#   nginx → docker.io/library/nginx:latest
normalized_image(ref) := concat("", [img.registry, "/", img.repository, tag_part, digest_part]) if {
	img := parse_image(ref)
	tag_part := suffix(":", effective_tag(ref))
	digest_part := suffix("@", img.digest)
}

suffix(_, "") := ""

suffix(sep, s) := concat("", [sep, s]) if s != ""

# イメージ名(正規化したもの)が、glob のパターンのどれかに一致するか。
# 「*」が「/」をまたがないように、区切り文字に "/" を指定する。
matches_any(ref, patterns) if {
	some pattern in patterns
	glob.match(pattern, ["/"], normalized_image(ref))
}
