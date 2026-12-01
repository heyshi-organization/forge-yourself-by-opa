# 課題02: Rego の評価モデル

**週2** / 実装場所: `starter/ex02/policy.rego`・`starter/ex02/ex02_test.rego`

## 1. 課題の目的

Pod を作るリソース(Pod・Deployment・StatefulSet・DaemonSet・Job・CronJob)を受け取り、特権コンテナと root での実行を検査する。
この章の中心は、**Rego が手続き型の言語とどう違うか**を体験すること。Rego でつまずく原因のほとんどは、ここにある。

## 2. 学習する概念

式は AND・同じ名前のルールは OR / 完全ルールの競合 / `=`(ユニフィケーション)・`:=`(代入)・`==`(比較)/ 存在(`[_]`)と「すべて」(否定の否定)/ 未定義と `not` / `else` と `default` / safety / 再帰の禁止

## 3. 背景知識

**AND と OR**: ルールの本体の式はすべて成り立つ必要がある(AND)。**同じ名前のルールを複数書くと OR** になる。`if` の中に `or` はない。

```rego
is_workload if input.kind == "Pod"
is_workload if input.kind == "Deployment"   # どちらかが成り立てば is_workload は true
```

**完全ルールの競合**: `pod_spec := ...` のような完全ルール(値を1つ持つ)を複数書くとき、2つが同時に成り立ち、値が違うと**実行時エラー**(`eval_conflict_error`)になる。条件が重ならないように書く。

**3つの「=」**:

| 書き方 | 意味 | 例 |
|---|---|---|
| `x := 値` | 代入(新しい変数を作る)。同じ名前に2回は代入できない | `spec := input.spec` |
| `a == b` | 比較 | `input.kind == "Pod"` |
| `a = b` | ユニフィケーション(両辺が一致するように変数を決める)。代入にも比較にもなる | `[x, y] = [1, 2]` |

迷ったら `:=` と `==` を使う(Regal も `=` を使わないよう指摘する)。

**存在と「すべて」**: `pod_spec.containers[_].securityContext.privileged == true` は「**どれか1つ**が privileged」を表す(`_` は「どれでもよい」)。
「**すべて**のコンテナが root 以外で動く」は、Rego では「root で動くかもしれないコンテナが**1つもない**」と書く(03章で `every` も学ぶ)。

```rego
all_run_as_non_root if {
	pod_spec
	not any_may_run_as_root
}
```

**未定義の罠**: 次のポリシーには穴がある。

```rego
deny contains "root で動きます" if input.spec.securityContext.runAsNonRoot == false
```

`securityContext` を**書かなければ**、`input.spec.securityContext.runAsNonRoot` は未定義になり、式は成り立たず、違反にならない。
「書かないこと」ですり抜けられる(08章の lab04)。**拒否のルールが未定義になると、許可したことになる**。
「true であることを確かめ、そうでなければ違反」(`not ... == true`)と書く。

**else と default**: `else` は、上のルールが成り立たなかったときに次を試す(上から順に優先)。どれにも当てはまらないときの値は `default` で決める。

```rego
default risk := "low"

risk := "high" if {
	any_privileged
} else := "medium" if {
	not all_run_as_non_root
}
```

**safety**: ルールの頭や `not` の中で使う変数は、本体のどこかで値が決まっている必要がある。決まらない変数があるとコンパイルエラー(`var x is unsafe`)になる。

**再帰の禁止**: ルールは自分自身を(間接的にでも)参照できない。木構造をたどるときは組み込み関数 `walk` や `graph.reachable` を使う。

**テストが失敗したら**: `opa test starter/ex02 -v --var-values` で、失敗した式と、そのときの変数の値が表示される。

## 4. 実装する機能

| ルール | 内容 |
|---|---|
| `is_workload` | Pod・Deployment・StatefulSet・DaemonSet・Job・CronJob のどれかなら true。**同じ名前のルールを6つ**書く(`in` や集合は使わない) |
| `pod_spec` | Pod → `input.spec`、Deployment・StatefulSet・DaemonSet・Job → `input.spec.template.spec`、CronJob → `input.spec.jobTemplate.spec.template.spec` |
| `any_privileged` | どれか1つのコンテナで `securityContext.privileged` が `true`(真偽値)なら true |
| `pod_runs_as_non_root` | `pod_spec.securityContext.runAsNonRoot` が true なら true |
| `container_runs_as_non_root(c)` | コンテナ c で true と明示されている、または「c で false と明示されておらず、`pod_runs_as_non_root`」なら true(2つのルール) |
| `any_may_run_as_root` / `all_run_as_non_root` | 「root で動くかもしれないコンテナがある」と、その否定。`pod_spec` がないときは `all_run_as_non_root` も未定義 |
| `risk` | 特権コンテナがある → `"high"`、root で動くかもしれない → `"medium"`、それ以外 → `"low"`(`default` と `else`) |
| `deny` | ワークロードで特権コンテナ → `"特権コンテナは使えません"`、`all_run_as_non_root` でない → `"すべてのコンテナを root 以外で動かしてください(runAsNonRoot: true)"` |

`container_runs_as_non_root(c)` は「関数」(04章で詳しく扱う)。ルールと同じく、同じ名前で2つ書くと OR になる。

## 5. 実装対象ファイル

`starter/ex02/policy.rego` の `TODO(ex02)`、`starter/ex02/ex02_test.rego`(自分のテスト)

## 6. 受け入れ条件

`exercises/ex02/ex02_test.rego` のコメント。例:「privileged が false や文字列 "true" のときは true にならない」「securityContext がまったくないときは false 扱い(未定義になって許可、にはしない)」

## 7. テスト方法

```bash
make test EX=02
opa test starter/ex02 -v --var-values
opa eval -d starter/ex02 -i scenarios/denied/pod-security--deployment-run-as-root.yaml 'data.ex02.deny'
```

## 8. 段階的なヒント

<details><summary>ヒント1(考え方)</summary>

「すべて」を直接書く方法は、この章では使わない。「そうでないものが1つでもある」ルールを作り、`not` で否定する。
</details>

<details><summary>ヒント2(Rego の書き方)</summary>

- `pod_spec := input.spec.template.spec if input.kind in {"Deployment", "StatefulSet", "DaemonSet", "Job"}` のように、`in` で集合に含まれるかを調べられる(`is_workload` では使わない約束)
- 「false と明示されていない」は `not c.securityContext.runAsNonRoot == false`
</details>

<details><summary>ヒント3(ほぼ答え)</summary>

```rego
any_may_run_as_root if {
	some c in pod_spec.containers
	not container_runs_as_non_root(c)
}
```
</details>

## 9. 発展課題

- わざと `pod_spec` の条件を重ねて(Deployment を2つのルールに入れて)、`eval_conflict_error` を起こしてみる
- `opa eval --explain full` で、`not` がどのように評価されるかを追う
- `x = input.kind` と `x := input.kind` の違いを、REPL(`opa run`)で試す

## 10. 完了後に理解しておくべきこと

1. Rego で「または」を書く方法は?
2. 「すべてのコンテナが〜」を、`every` を使わずに書くには?
3. 拒否のルールが未定義になると、なぜ危ないのか。どう書けば防げるか
4. `else` と `default` は、それぞれいつ使うか
5. テストのルールが未定義になると、なぜ不合格なのか
