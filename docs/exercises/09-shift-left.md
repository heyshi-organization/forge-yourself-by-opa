# 課題09: シフトレフト(Conftest と CI)

**週9** / 実装場所: `starter/ex09/policy/main.rego`・`starter/ex09/policy/main_test.rego`・`starter/ex09/data/params.yaml`・`starter/ex09/workflow.yml`

## 1. 課題の目的

課題06のポリシーを **Conftest** で使えるようにし、マニフェストや Helm チャートの出力を、**クラスタに入れる前に**(PR の段階で)検査する。
同じ Rego を、CI(Conftest)とクラスタ(Gatekeeper・10章)の両方で使う。

## 2. 学習する概念

シフトレフト / Conftest(`conftest test`・`conftest verify`・`-p`・`-d`・`deny`/`violation`/`warn`)/ `package main` / パッケージを反復する(`some name, policy in data.ex06.policies`)/ `helm template` の出力の検査 / public リポジトリの GitHub Actions(最小権限・SHA 固定・`persist-credentials`・`pull_request_target`)

## 3. 背景知識

**Conftest**: 設定ファイル(YAML・JSON など)を Rego で検査する CLI。既定では `package main` の `deny`・`violation`・`warn` を見る。
`deny`・`violation` に要素があれば失敗、`warn` は警告だけ。複数のドキュメントを含む YAML(`helm template` の出力)は、ドキュメントごとに検査する。

```bash
conftest test -p starter/ex06 -p starter/ex09/policy -d starter/ex09/data scenarios/allowed/deployment-web.yaml
helm template sample scenarios/charts/sample-app --namespace team-a | conftest test -p starter/ex06 -p starter/ex09/policy -d starter/ex09/data -
```

`-p` はポリシーのディレクトリ(複数指定できる)、`-d` はデータ。`-d` に渡した YAML のトップレベルのキーが、`data` の直下に入る(`params:` と書けば `data.params`)。

**パッケージを反復する**: `data.ex06.policies` は、ポリシーのパッケージを値に持つオブジェクトとして扱える。

```rego
deny contains msg if {
	some name, policy in policies      # import data.ex06.policies
	some v in policy.violation
	msg := sprintf("[%s] %s: %s", [name, k8s.display_name(input), v.msg])
}
```

新しいポリシーを `policies/` に足しても、`main.rego` を変えずに検査の対象になる。

**シフトレフトの意味と限界**: PR の段階で気づければ、直すのが安い。ただし、CI を通さずに `kubectl apply` する人や、ほかの経路(Helm・Argo CD・コントローラー)で作られるリソースは検査できない。
クラスタ側のアドミッション制御(10章)は、それでも必要。

**public リポジトリのワークフロー**: このリポジトリは誰でも PR を作れる。

- トップレベルを `permissions: {}` にし、job ごとに最小限の権限を付ける
- `uses:` はタグではなくコミットの SHA で固定する(タグは付け替えられる)
- `actions/checkout` に `persist-credentials: false` を付ける(トークンを `.git` に残さない)
- `pull_request_target` を使わない(fork のコードを、書き込み権限つきで動かしてしまう)
- `run:` の中で `${{ github.event.* }}` を直接展開しない(スクリプトインジェクション)

`scripts/check-workflow.sh` がこれらを検査する。

## 4. 実装する機能

| ファイル | 内容 |
|---|---|
| `policy/main.rego` | `deny`: `data.ex06.policies` のすべてのポリシーの違反を `[ポリシー名] 種類/名前: メッセージ` で集める。`warn`: ワークロード(`k8s.is_workload`)に owner ラベルがなければ `[recommended_labels] 種類/名前: owner ラベルを付けると、問い合わせ先が分かる` |
| `policy/main_test.rego` | `conftest verify` で実行するテスト(1つ以上) |
| `data/params.yaml` | このクラスタのパラメータ(`params.allowed_images` など。用意済み) |
| `workflow.yml` | PR で `conftest verify` と `conftest test` を実行するワークフロー |

## 5. 実装対象ファイル

上の表のファイル(`params.yaml` は用意済み)。

## 6. 受け入れ条件

- `exercises/ex09/ex09_test.rego` のテストが通る
- `scenarios/allowed/` はすべて通り、`scenarios/denied/` のうち課題06のルール(required-labels・allowed-images・container-resources・pod-security・service-type)のものは、すべて失敗する
- `helm template scenarios/charts/sample-app` の出力が通る
- `conftest verify` で、自分のテストが1つ以上あり、すべて通る
- `scripts/check-workflow.sh starter/ex09/workflow.yml --require-conftest` が通る

## 7. テスト方法

```bash
make test EX=09
conftest test -p starter/ex06 -p starter/ex09/policy -d starter/ex09/data scenarios/denied/
helm template sample scenarios/charts/sample-app --namespace team-a --set image.tag=latest | conftest test -p starter/ex06 -p starter/ex09/policy -d starter/ex09/data -
scripts/check-workflow.sh starter/ex09/workflow.yml --require-conftest
```

## 8. 段階的なヒント

<details><summary>ヒント1</summary>

`unique-ingress-host`・`tenant-replicas` の違反は、Conftest では検出できない(既存の Ingress やNamespace のラベルは、マニフェスト1つからは分からない)。これらは12章でクラスタ側で扱う。
</details>

<details><summary>ヒント2</summary>

ワークフローでは、`scripts/install-tools.sh opa conftest helm` でツールを入れ、`.tools/bin/conftest` を使う。
</details>

## 9. 発展課題

- 自分のリポジトリの `.github/workflows/` に `workflow.yml` を置き、PR を作って動かす。`--set image.tag=latest` のチャートで失敗することを確かめる
- Conftest の `--output github` で、PR に注釈を付ける
- `exceptions`(Conftest の例外の仕組み)を調べ、課題05の「期限つきの例外」と比べる

## 10. 完了後に理解しておくべきこと

1. Conftest と Gatekeeper で、同じ Rego を使えるのはなぜか
2. クラスタの手前で検査しても、アドミッション制御が必要な理由
3. public リポジトリのワークフローで、`pull_request_target` が危ないのはなぜか
