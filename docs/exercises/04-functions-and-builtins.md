# 課題04: 関数と組み込み関数

**週4** / 実装場所: `starter/ex04/lib.rego`・`starter/ex04/lib_test.rego`

## 1. 課題の目的

ポリシーから使う**関数のライブラリ**を作る。イメージ名の分解(レジストリ・リポジトリ・タグ・ダイジェスト)と、CPU・メモリの単位の比較を書く。
組み込み関数の調べ方と使い方に慣れる。

## 2. 学習する概念

関数の定義 / 関数の複数定義(OR)と引数のパターン / 関数の `else` / 組み込み関数(文字列・正規表現・`glob.match`・`units.parse_bytes`・`units.parse`・`array.slice`・`concat`・`sprintf`・型の判定)/ 組み込み関数のエラーと `--strict-builtin-errors`

## 3. 背景知識

**関数**: 引数を受け取るルール。完全ルールと同じく、成り立たなければ未定義を返す。同じ名前で複数書くと OR になり、引数に定数を書けばパターンマッチになる。

```rego
is_registry_host(host) if contains(host, ".")
is_registry_host(host) if contains(host, ":")
is_registry_host("localhost")              # 引数が "localhost" のときだけ true
```

**組み込み関数の探し方**: [ポリシーリファレンス](https://www.openpolicyagent.org/docs/policy-reference) に一覧がある。REPL(`opa run`)で試しながら使う。
この教材の OPA は 1.17.1 なので、それより新しいバージョンで追加された関数は使えない(Gatekeeper でも使えない)。

**イメージ名の形**: `[レジストリ/]リポジトリ[:タグ][@ダイジェスト]`

| イメージ名 | レジストリ | リポジトリ | タグ |
|---|---|---|---|
| `nginx` | `docker.io` | `library/nginx` | (なし = latest とみなす) |
| `bitnami/redis:7.4` | `docker.io` | `bitnami/redis` | `7.4` |
| `registry.example.com:5000/app` | `registry.example.com:5000` | `app` | (なし) |
| `localhost/app:dev` | `localhost` | `app` | `dev` |

最初の `/` の前が、`.` か `:` を含むか `localhost` ならレジストリ。そうでなければ Docker Hub(`docker.io`)。
レジストリのポートの `:` と、タグの `:` を区別する必要がある(タグには `/` が入らない)。

**単位**: K8s の量は `512Mi`(2進。1Mi = 1024 × 1024 バイト)と `512M`(10進)が違う。CPU は `500m`(ミリコア)・`0.5`・`2`(数値で書かれることもある)。
`units.parse_bytes("512Mi")` はバイト数、`units.parse("500m")` は 0.5 を返す。

**組み込み関数のエラー**: `units.parse_bytes("abc")` のように引数が正しくないと、既定では**その式が未定義**になるだけで、評価は続く。
`opa eval --strict-builtin-errors` を付けるとエラーで止まる。拒否のルールの中でエラーが起きると「未定義 = 許可」になりうることに注意する。

## 4. 実装する機能

| 関数 | 内容 |
|---|---|
| `parse_image(ref)` | `{"registry", "repository", "tag", "digest"}` を返す(ないものは `""`)。イメージ名として正しくなければ未定義。正規表現 `image_pattern` は用意済み |
| `split_name(name)` | 名前を `[レジストリ, リポジトリ]` に分ける。上の規則で、`docker.io` で `/` がなければ `library/` を付ける(`else` を使う) |
| `is_registry_host(host)` | `.` か `:` を含む、または `"localhost"` なら true(3つのルール) |
| `effective_tag(ref)` | タグもダイジェストもなければ `"latest"`、ダイジェストだけなら `""`、それ以外はタグ |
| `normalized_image(ref)` | `docker.io/library/nginx:latest` のような正規化した名前(タグがなければ `:latest`、ダイジェストだけなら付けない) |
| `image_matches_any(ref, patterns)` | 正規化した名前が、glob のパターンのどれかに一致すれば true(区切り文字は `/`) |
| `memory_bytes(q)` / `cpu_millicores(q)` | バイト数 / ミリコア(`cpu_millicores(2) == 2000`) |
| `memory_exceeds(q, limit)` / `cpu_exceeds(q, limit)` | 上限を超えていれば true |
| `valid_label_value(v)` | 文字列で、63文字以内で、`^[a-z0-9]([-a-z0-9]*[a-z0-9])?$` に一致すれば true |

starter の関数は `f(x) := x if false` のような**スタブ**(常に未定義)になっている。スタブの行を消して実装する。
スタブがあるのは、テストが呼び出す関数がないとコンパイルエラーになり、ほかの課題のテストまで動かなくなるため。

## 5. 実装対象ファイル

`starter/ex04/lib.rego` の `TODO(ex04)`、`starter/ex04/lib_test.rego`

## 6. 受け入れ条件

`exercises/ex04/ex04_test.rego` のコメント。例:「image_matches_any: 似た名前の別のレジストリには一致しない」「cpu_millicores: m・小数・整数・数値」

## 7. テスト方法

```bash
make test EX=04
opa run starter/ex04      # > data.ex04.parse_image("nginx")
```

## 8. 段階的なヒント

<details><summary>ヒント1(考え方)</summary>

`parse_image` は「正規表現で名前・タグ・ダイジェストに分ける」→「名前をレジストリとリポジトリに分ける」の2段階にする。
</details>

<details><summary>ヒント2(Rego の書き方)</summary>

- `regex.find_all_string_submatch_n(image_pattern, ref, 1)` は `[[全体, 名前, タグ, ダイジェスト]]` を返す。`[m] := ...` で1つ目を取り出せる(一致しなければ `[]` なので、`[m]` との照合が失敗して未定義になる)
- `array.slice(parts, 1, count(parts))` で2つ目以降、`concat("/", ...)` でつなげる
- 数値と文字列の判定は `is_number`・`is_string`。数値を文字列にするのは `format_int(n, 10)`
</details>

<details><summary>ヒント3(ほぼ答え)</summary>

```rego
split_name(name) := [parts[0], concat("/", array.slice(parts, 1, count(parts)))] if {
	parts := split(name, "/")
	count(parts) > 1
	is_registry_host(parts[0])
} else := ["docker.io", concat("/", ["library", name])] if {
	not contains(name, "/")
} else := ["docker.io", name]
```
</details>

## 9. 発展課題

- `opa eval --strict-builtin-errors 'units.parse_bytes("abc")'` を試し、既定の動きとの違いを確かめる
- 大文字を含むレジストリ名(`REGISTRY.EXAMPLE.COM/app`)をどう扱うべきか考える(ホスト名は大文字小文字を区別しない)

## 10. 完了後に理解しておくべきこと

1. 関数とルールの違いは? 関数を複数定義すると、どうなるか
2. `512Mi` と `0.5Gi` を文字列のまま比べると、何が困るか
3. タグを省略したイメージを「latest」とみなすのはなぜか
4. 組み込み関数がエラーになったとき、ポリシーはどう振る舞うか。拒否のルールではそれがなぜ危ないか
