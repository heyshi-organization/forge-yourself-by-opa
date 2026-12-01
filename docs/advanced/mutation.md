# 発展課題: Mutation

## 目的

Gatekeeper の Mutation(変更)で、リソースの作成時に**値を補う・そろえる**。「拒否して直させる」と「自動で直す」の使い分けを考える。

## やること

1. `allowPrivilegeEscalation` を書いていないコンテナに `false` を補う(`Assign`。書いてあれば変えない: `pathTests` の `MustNotExist`)
2. `imagePullPolicy` を `IfNotPresent` にそろえる(`Assign`。書いてあっても変える)
3. `tenant-tier` ラベルのない Namespace に `small` を付ける(`AssignMetadata`)

確認: `kubectl apply --dry-run=server -o yaml -f <Pod>` で、変更後の内容が返る。

## 背景知識

- Mutation は Validating より先に動く(Mutating Webhook)。補った値で Validation(課題10のポリシー)を通るようになる
- `AssignMetadata` はラベル・アノテーションを**追加するだけ**(既存の値は変えない)
- ExpansionTemplate(課題11)で展開した Pod にも、`source: Generated` の Mutation で値を補える
- ドキュメント: [Mutation](https://open-policy-agent.github.io/gatekeeper/website/docs/mutation)

## 考えること

- 「自動で直す」と、利用者のマニフェストとクラスタの中身がずれる。GitOps(Argo CD)を使っていると何が起きるか
- Mutation で隠れてしまう問題は何か(利用者が `securityContext` を学ばなくなる、など)
