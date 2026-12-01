# 課題03: データの操作

**週3** / 実装場所: `starter/ex03/policy.rego`・`starter/ex03/ex03_test.rego`

## 1. 課題の目的

ワークロードの**すべてのコンテナ**(`containers`・`initContainers`・`ephemeralContainers`)を集め、イメージ・リソース指定・hostPath を検査する。
反復(`some`・`every`・`in`)と内包表記で、ネストしたデータを扱えるようになる。

## 2. 学習する概念

`some ... in` / `every` / 配列・集合・オブジェクトの内包表記 / 部分ルール(集合・オブジェクト)/ `object.get` と `object.union` / `sprintf` / 空の集合に対する `every`

## 3. 背景知識

**some と in**: `some c in pod_spec.containers` は「配列の各要素を c として」。オブジェクトなら `some key, value in obj`。
`some` の後の式は、要素ごとに評価される(成り立った要素の数だけ、部分ルールに要素が増える)。

**every**: 「すべての要素で成り立つ」。**空の集合に対する every は true**(反例がないため)。

```rego
all_images_allowed if {
	every img in images {
		some prefix in allowed_prefixes
		startswith(img, prefix)
	}
}
```

**内包表記**: `[式 | 条件]`(配列)・`{式 | 条件}`(集合)・`{キー: 値 | 条件}`(オブジェクト)。

```rego
all_containers := [object.union(c, {"field": field}) |
	some field in container_fields
	some c in object.get(pod_spec, field, [])
]
```

**部分ルールと内包表記**: 集合やオブジェクトは、部分ルールでも書ける。意味は同じで、Regal は部分ルールの形を勧める(`prefer-set-or-object-rule`)。

```rego
images := {c.image | some c in all_containers}   # 内包表記
images contains c.image if { some c in all_containers }   # 部分ルール(この教材ではこちら)

limits_by_container[c.name] := c.resources.limits if { some c in all_containers }   # オブジェクトの部分ルール
```

**欠けているフィールド**: `pod_spec.initContainers` がないと、`some c in pod_spec.initContainers` は何も返さない(エラーにはならない)。
ただし内包表記の途中で未定義になると、その要素が消えるだけでなく、式の組み立て方によっては全体が未定義になる。`object.get(obj, key, 既定値)` で既定値を決めておくと安全。

**ephemeralContainers**: `kubectl debug` で、動いている Pod に後から足せるコンテナ。リソース(`resources`)は指定できない。
`containers` だけを見るポリシーは、`initContainers` や `ephemeralContainers` ですり抜けられる(08章の lab01)。

## 4. 実装する機能

| ルール | 内容 |
|---|---|
| `all_containers` | 3種類のフィールドのコンテナをすべて集めた配列。各要素に `"field"`(どのフィールドにあったか)を足す |
| `images` | すべてのイメージの集合(部分ルール) |
| `limits_by_container` | コンテナ名 → `resources.limits`(limits があるものだけ。オブジェクトの部分ルール) |
| `containers_without_limits` | `ephemeralContainers` 以外で、`limits.cpu` と `limits.memory` のどちらかが欠けているコンテナ名の集合 |
| `latest_images` | `":latest"` で終わるイメージの集合 |
| `all_images_allowed` | すべてのイメージが、`allowed_prefixes` のどれかで始まれば true(`every`) |
| `host_path_volumes` | `hostPath` を持つボリュームの名前の集合 |

`deny` に入れるメッセージ:

| 条件 | メッセージ |
|---|---|
| `containers_without_limits` の各コンテナ | `コンテナ <名前> に limits.cpu と limits.memory を指定してください` |
| `latest_images` の各イメージ | `イメージ <イメージ>: latest タグは使えません` |
| `all_images_allowed` でない | `許可されていないレジストリのイメージがあります(許可: <sort(allowed_prefixes) の %v>)` |
| `host_path_volumes` の各ボリューム | `ボリューム <名前>: hostPath は使えません` |

## 5. 実装対象ファイル

`starter/ex03/policy.rego` の `TODO(ex03)`(`pod_spec` と `allowed_prefixes` は用意済み)、`starter/ex03/ex03_test.rego`

## 6. 受け入れ条件

`exercises/ex03/ex03_test.rego` のコメント。例:「all_containers: フィールドがなくてもエラーにならない」「containers_without_limits: cpu か memory が欠けていれば対象。ephemeralContainers は対象外」

## 7. テスト方法

```bash
make test EX=03
opa eval -d starter/ex03 -i scenarios/allowed/cronjob-report.yaml 'data.ex03.all_containers' --format pretty
```

## 8. 段階的なヒント

<details><summary>ヒント1(考え方)</summary>

まず `all_containers` を正しく作る。ほかのルールは、すべて `all_containers` か `images` から作れる。
</details>

<details><summary>ヒント2(Rego の書き方)</summary>

- 2重の反復は `some field in ...` と `some c in ...` を続けて書く
- 「limits.cpu と limits.memory の両方がある」を関数 `has_cpu_and_memory_limits(c)` にして、`not` で否定する
</details>

<details><summary>ヒント3(ほぼ答え)</summary>

```rego
containers_without_limits contains c.name if {
	some c in all_containers
	c.field != "ephemeralContainers"
	not has_cpu_and_memory_limits(c)
}
```
</details>

## 9. 発展課題

- `walk(pod_spec, [path, value])` を使い、どこにあっても `hostPath` を見つけるルールを書く。今のルールと比べて、良い点・悪い点は?
- `startswith(img, prefix)` で許可するレジストリを判定する方法の穴を考える(ヒント: `registry.example.com.evil.test`)。04章と08章の lab03 で扱う

## 10. 完了後に理解しておくべきこと

1. `some x in xs` と `xs[_]` の違いは(結果は同じ。読みやすさと、変数の範囲)
2. 空の集合に対する `every` が true なのはなぜか。ポリシーでは、それが問題になる場面はあるか
3. 内包表記と部分ルールは、どう使い分けるか
4. `containers` だけを見るポリシーには、どんな穴があるか
