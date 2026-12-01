# 課題07: 品質と性能

**週7** / 実装場所: `starter/ex07/policy.rego`・`starter/ex07/policy_test.rego`

## 1. 課題の目的

用意された「動くが、読みにくく遅い」ポリシーを、**動きを変えずに**直す。
フォーマッタ(`opa fmt`)・厳格なコンパイル(`opa check --strict`)・linter(Regal)・プロファイラ(`opa eval --profile`)の使い方を覚える。

## 2. 学習する概念

`opa fmt` / `opa check --strict` / Regal(ルール・設定・ドキュメント)/ `print` によるデバッグとその後始末 / `opa eval --profile` と `--explain` / 計算量(全組み合わせ O(n²) と、索引を作る O(n))/ 複数の値を持つオブジェクトのルール(`obj[key] contains value`)/ `opa test --bench`・`--watch` / リファクタリングの前にテストで動きを固定する

## 3. 背景知識

**題材**: Ingress のホスト名の重複を禁止するポリシー。既存の Ingress は `data.inventory` にある(Gatekeeper の `data.inventory` と同じ形。12章でそのまま使う)。

```
data.inventory.namespace[<Namespace>]["networking.k8s.io/v1"]["Ingress"][<名前>]
```

- `violation`: 入力の Ingress のホスト名を、既存の別の Ingress が使っていれば違反(`ホスト <host> は <namespace>/<name> が使っています`)
- `duplicated_hosts`: 既存の Ingress の中で、2つ以上が使っているホスト名の集合(監査用)

**なぜ速さが大事か**: Gatekeeper は API サーバーから呼ばれる Webhook として動き、既定のタイムアウトは3秒(`validatingWebhookTimeoutSeconds`)。
ポリシーが遅いと、リソースの作成が失敗したり、`failurePolicy` によっては検査されずに通ったりする(11章)。

**全組み合わせと索引**: 既存の Ingress をすべての組み合わせで比べると、件数の2乗に比例して遅くなる(3000件なら900万回)。
「ホスト名 → そのホスト名を使っている Ingress の集合」という索引を1回作れば、件数に比例するだけで済む。Rego では、複数の値を持つオブジェクトのルールで書ける。

```rego
host_owners[host] contains ingress_id(ing) if {
	some ing in existing_ingresses
	some host in ingress_hosts(ing)
}
```

**Regal**: Rego の linter。指摘ごとに、ルールの説明のリンクが出る。このリポジトリの設定は `.regal/config.yaml`。
自動で直せるものは `regal fix` で直せるが、まずは自分で読んで直す。

**直す前にテストを書く**: 動きを変えないことを確かめるため、直す前のポリシーで通るテストを書いておく。

## 4. 実装する機能

`starter/ex07/policy.rego` を、次の状態にする(**ルールの名前と結果は変えない**)。

1. `opa fmt --list starter/ex07` が何も出さない
2. `regal lint starter/ex07` の指摘が0件
3. `opa check --strict starter/ex07` が通る
4. 受け入れテスト(3000件の Ingress を含む)が、時間内(1テスト10秒)に通る
5. パッケージに METADATA(title・description・custom.severity)を書く

## 5. 実装対象ファイル

`starter/ex07/policy.rego`(全体を直してよい)、`starter/ex07/policy_test.rego`(自分のテスト)

## 6. 受け入れ条件

`exercises/ex07/ex07_test.rego` のテストが通り、上の 1〜3 を満たす。

## 7. テスト方法

```bash
make test EX=07
opa fmt -d starter/ex07                # 直す前に、差分を見る
regal lint starter/ex07
opa check --strict starter/ex07
make watch EX=07                       # 保存するたびに自分のテストを実行する(opa test --watch)
# 3000件のテストだけを、時間切れを長くして実行し、かかった時間を見る
opa test starter/ex07 exercises/ex07 --run many -v --timeout 120s
# ベンチマーク(1回あたりの時間)
opa test starter/ex07 exercises/ex07 --run many --bench --timeout 120s
# プロファイル(どの式に時間がかかっているか): 自分で data.json(data.inventory)を用意して
opa eval -d starter/ex07 -d data.json --profile --format pretty 'count(data.ex07.duplicated_hosts)'
```

## 8. 段階的なヒント

<details><summary>ヒント1(考え方)</summary>

遅いのは `duplicated_hosts`。既存の Ingress のすべての組(a, b)を作っている。ホスト名ごとに、使っている Ingress を集めれば、組を作らずに済む。
</details>

<details><summary>ヒント2(Regal の指摘)</summary>

よく出る指摘: 名前の書き方(`prefer-snake-case`)、`=` による代入(`use-assignment-operator`)、`print` の消し忘れ、使っていない変数。指摘のリンク先に、直し方が書いてある。
</details>

<details><summary>ヒント3(ほぼ答え)</summary>

```rego
duplicated_hosts contains host if {
	some host, owners in host_owners
	count(owners) > 1
}
```
</details>

## 9. 発展課題

- `opa test --bench` で、直す前と後の時間を比べる
- `print` を使ったデバッグの出力が、`opa test -v` でどう見えるかを試してから消す
- Regal の設定(`.regal/config.yaml`)で、ルールを1つ無効にしてみる。チームで使うなら、無効にする理由をどこに残すか

## 10. 完了後に理解しておくべきこと

1. アドミッション制御で、ポリシーの速さが大事なのはなぜか
2. 全組み合わせを比べる書き方と、索引を作る書き方の計算量の違い
3. リファクタリングの前にテストを書く理由
4. linter の指摘を、すべて直すべきか。無効にしてよいのはどんなときか
