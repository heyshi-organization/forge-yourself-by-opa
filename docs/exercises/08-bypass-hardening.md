# 課題08: すり抜けに強いポリシー

**週8** / 実装場所: `starter/ex08/lab01`〜`lab05`・`starter/ex08/ex08_test.rego` / 説明: [bypass-labs/](../../bypass-labs/README.md)

## 1. 課題の目的

一見正しく動くが、**すり抜けられる穴がある**ポリシーを5つ直す。
「拒否すべきものを拒否できるか」だけでなく、「攻撃者(またはうっかりした利用者)が、どう書けば検査を避けられるか」を考えられるようになる。

## 2. 学習する概念

すり抜け(bypass)/ 拒否のルールの未定義 = 許可 / 見落としやすい場所(`initContainers`・`ephemeralContainers`・Pod 以外のワークロード)/ 文字列の前方一致の危うさ / 暗黙の既定値(タグの省略 = latest)/ テストで再現してから直す

## 3. 背景知識

ポリシーは「拒否すべきものを拒否する」テストだけでは不十分。「**拒否すべきものが、別の書き方をしたら通ってしまわないか**」を考える。

| 演習 | すり抜けの方法 | 対応する章 |
|---|---|---|
| [lab01](../../bypass-labs/lab01-init-containers.md) | `initContainers`・`ephemeralContainers` に特権コンテナを置く | 03 |
| [lab02](../../bypass-labs/lab02-workload-kinds.md) | Pod ではなく Deployment・CronJob などで作る | 02 |
| [lab03](../../bypass-labs/lab03-lookalike-registry.md) | 許可したレジストリ名で始まる別のドメインを使う | 04 |
| [lab04](../../bypass-labs/lab04-undefined-means-allow.md) | フィールドを書かない(未定義になって、拒否のルールが成り立たない) | 02 |
| [lab05](../../bypass-labs/lab05-implicit-latest.md) | タグを省略する(latest とみなされる) | 04 |

クラスタ側のすり抜け(lab06)は11章で扱う。

**直し方の手順**:

1. `bypass-labs/labNN-*.md` を読む
2. すり抜けを**再現するテスト**を `starter/ex08/ex08_test.rego` に書き、失敗することを確かめる
3. `starter/ex08/labNN/policy.rego` を直し、テストを通す
4. `make lab LAB=NN` で受け入れテストを確かめる

## 4. 実装する機能

`starter/ex08/labNN/policy.rego` を直す(ルールの名前・違反の形・メッセージは変えない)。

## 5. 実装対象ファイル

`starter/ex08/lab01/policy.rego` 〜 `lab05/policy.rego`、`starter/ex08/ex08_test.rego`(自分のテスト)

## 6. 受け入れ条件

`exercises/ex08/labNN/labNN_test.rego` のテストがすべて通る。各ファイルの最初のテストは「もともと防げているもの」なので、最初から通る。

## 7. テスト方法

```bash
make lab-status          # 演習ごとの進捗
make lab LAB=01          # lab01 を詳しく
make test EX=08          # 5つまとめて + 自分のテスト
```

## 8. 段階的なヒント

<details><summary>ヒント1</summary>

それぞれ、課題02〜04で書いたものが使える(lab01 は `all_containers`、lab02 は `pod_spec`、lab03・05 はイメージ名の分解、lab04 は `container_runs_as_non_root`)。
</details>

<details><summary>ヒント2</summary>

lab03 は「前方一致」をやめ、レジストリの部分を取り出して、集合に含まれるかで判定する。lab05 は「タグがなく、ダイジェストもない」場合を latest とみなす。
</details>

## 9. 発展課題

- 6つ目のすり抜けを自分で考え、テストと修正を書く(例: `UPDATE` のときの `oldObject`、イメージ名の大文字、CronJob の `jobTemplate` の `initContainers`)
- 課題06の5つのポリシーが、lab01〜05 のすり抜けに強いかを確かめるテストを書く

## 10. 完了後に理解しておくべきこと

1. 「拒否のルールが未定義なら許可」になる書き方は、どう見つけ、どう直すか
2. 文字列の前方一致で判定すると、どんな穴ができるか
3. ポリシーだけでは防げないもの(RBAC・ネットワーク・ランタイムの保護)には何があるか
