# 発展課題: CEL と ValidatingAdmissionPolicy

## 目的

同じルール(Service の type を ClusterIP に限る)を、3つの方法で書いて比べる。

1. Rego(課題10の `k8sallowedservicetypes`)
2. Gatekeeper の ConstraintTemplate に CEL で書く(`engine: K8sNativeValidation`)
3. K8s 組み込みの ValidatingAdmissionPolicy + ValidatingAdmissionPolicyBinding(Gatekeeper を使わない)

## 背景知識

- **CEL**(Common Expression Language): K8s の CRD の検証や ValidatingAdmissionPolicy で使う式の言語。Rego より表現力は小さいが、API サーバーの中で評価できる
- **ValidatingAdmissionPolicy**: K8s v1.30 で GA。Webhook を使わないので、Gatekeeper が落ちていても効き、レイテンシも小さい
- **Gatekeeper の K8sNativeValidation**: ConstraintTemplate に CEL を書ける。Gatekeeper の audit や `gator verify` もそのまま使える。Gatekeeper が VAP を生成する連携もある(beta)
- CEL では、参照ポリシー(`data.inventory`)と External Data は書けない(Rego だけ)
- ドキュメント: [Gatekeeper と Validating Admission Policy](https://open-policy-agent.github.io/gatekeeper/website/docs/validating-admission-policy)・[K8s の ValidatingAdmissionPolicy](https://kubernetes.io/docs/reference/access-authn-authz/validating-admission-policy/)

## やること

- 課題10のポリシーのうち、CEL で書けるもの・書けないものを分ける
- `gator verify` で CEL の ConstraintTemplate を検査する(`reference/advanced/cel/suite.yaml` を参考に)

## 考えること

- 小さなルールは CEL(VAP)、複雑なルールは Rego(Gatekeeper)、という分け方の利点と欠点
- VAP だけにすると、audit(既存のリソースの検査)はどうするか
