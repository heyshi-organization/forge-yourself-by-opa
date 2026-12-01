# 発展課題(任意)

本編(00〜13)のあとに取り組む。課題文だけを用意し、完成形(reference)は **Mutation** と **CEL** の2つだけにある(`reference/advanced/`)。

| 課題 | 内容 | 完成形 |
|---|---|---|
| [Mutation](mutation.md) | Gatekeeper でリソースを変更する(Assign・AssignMetadata など) | `reference/advanced/mutation/` |
| [CEL と ValidatingAdmissionPolicy](cel-and-vap.md) | Rego ではなく CEL で書く。K8s 組み込みのアドミッション制御 | `reference/advanced/cel/` |
| [OPA サーバー](opa-server.md) | OPA を REST API のサーバーとして使う。bundle・decision log | なし |
| [External Data](external-data.md) | ポリシーの評価中に、外部のサービスに問い合わせる | なし |
| [Argo CD でポリシーを配る](gitops-argocd.md) | ポリシーを GitOps で管理する | なし |
| [Kyverno との比較](kyverno-comparison.md) | 同じルールを Kyverno で書き、比べる | なし |

完成形の確認: `make e2e-advanced`(kind と Gatekeeper が必要)。自分の答えは `DIR=<ディレクトリ> scripts/e2e-advanced.sh`(ファイル名は完成形と同じにする)。
