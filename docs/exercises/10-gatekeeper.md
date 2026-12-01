# 課題10: kind の構築と Gatekeeper の導入

**週10** / 実装場所: `starter/ex10/templates/`・`starter/ex10/constraints/`・`starter/ex10/suite.yaml`

## 1. 課題の目的

検証用の kind クラスタを作り、OPA Gatekeeper を Helm で入れる。課題06の5つのポリシーを **ConstraintTemplate** と **Constraint** にして、クラスタで実際にリソースの作成を拒否させる。

## 2. 学習する概念

kind(ノードイメージの固定・kubeconfig)/ アドミッション制御の流れ(認証 → 認可 → Mutating → スキーマ検証 → Validating)/ `AdmissionReview` / Validating Webhook と `failurePolicy` / Pod Security Admission / Gatekeeper の構成(controller-manager・audit)/ ConstraintTemplate と Constraint / `input.review.object`・`input.parameters` / `libs`(`lib.` で始まるパッケージ)/ Rego v1 の指定(`source.version: "v1"`)/ パラメータのスキーマ(`openAPIV3Schema`)/ `match` / `gator verify` / `kubectl apply --dry-run=server`

## 3. 背景知識

**クラスタを作る**(ホストで実行する):

```bash
make cluster-up            # kind create cluster(cluster/kind-config.yaml)。kubeconfig は .out/kubeconfig
make gatekeeper-install    # Helm で Gatekeeper v3.23.1(cluster/gatekeeper-values.yaml)
source scripts/env.sh      # 手で kubectl を使うとき(KUBECONFIG=.out/kubeconfig)
kubectl get pods -n gatekeeper-system
```

kubeconfig をリポジトリの中(`.out/kubeconfig`)に分けているのは、普段使っている `~/.kube/config` を変更せず、本番などのクラスタに間違って適用しないため。
DevContainer の中から `kind create cluster` を実行すると、名前解決の問題([kind#2867](https://github.com/kubernetes-sigs/kind/issues/2867))に当たりやすいので、ホストで実行する。

**アドミッション制御**: API サーバーは、リクエストを認証・認可したあと、Mutating Webhook(変更)→ スキーマの検証 → Validating Webhook(検査)の順に通してから保存する。
Gatekeeper は Validating Webhook として登録され、API サーバーから `AdmissionReview`(リクエストの内容)を受け取って、許可・拒否を返す。

- `failurePolicy`: Webhook が応答しないときにどうするか。Gatekeeper の既定は `Ignore`(**検査せずに通す**)。`Fail` にすると、Gatekeeper が落ちたときにクラスタの操作が止まる(11章)
- **Pod Security Admission**: K8s に組み込まれた、Pod のセキュリティの基準(privileged・baseline・restricted)。Namespace のラベルで有効にする。基準そのものを変えられないので、組織独自のルール(レジストリ・ラベル・リソース)は Gatekeeper で書く
- **kube-mgmt**: 素の OPA を Webhook として動かす、Gatekeeper より前からある方式。ConfigMap でポリシーを配る。この教材では扱わない

**ConstraintTemplate と Constraint**:

| | 書く人 | 内容 |
|---|---|---|
| ConstraintTemplate | ポリシーを作る人(プラットフォームチーム) | Rego と、パラメータのスキーマ。新しい種類(例: `K8sAllowedImages`)の CRD ができる |
| Constraint | ポリシーを使う人(クラスタの運用者) | どのリソースに(`match`)、どの値で(`parameters`)当てるか |

**Rego の書き換え**(課題06 → Gatekeeper):

| 課題06 | Gatekeeper |
|---|---|
| `input`(マニフェスト) | `input.review.object` |
| `data.params.<ポリシー名>` | `input.parameters` |
| `package ex06.lib.k8s` / `import data.ex06.lib.k8s` | `libs` に `package lib.k8s` を書き、`import data.lib.k8s` |
| `package ex06.policies.allowed_images` | `package k8sallowedimages`(テンプレートごとに) |
| Rego v1 は既定 | `source.version: "v1"` を書く(書かなければ v0 として扱われる) |

```yaml
  targets:
    - target: admission.k8s.gatekeeper.sh
      code:
        - engine: Rego
          source:
            version: "v1"
            rego: |
              package k8sallowedimages
              import data.lib.k8s
              violation contains {"msg": msg, "details": {...}} if { ... }
            libs:
              - |
                package lib.k8s
                ...
```

`violation` の形(`{"msg", "details"}`)は課題06と同じなので、そのまま使える。

**gator**: Gatekeeper のポリシーを、クラスタなしで検査する CLI。`gator verify` はスイート(ConstraintTemplate・Constraint・検査する対象・期待する結果)を実行する。
スイートの中のパスは、スイートのファイルからの相対パスで書く(絶対パスは使えない)。

## 4. 実装する機能

| ConstraintTemplate(`templates/`) | kind | Constraint(`constraints/`) | match | parameters |
|---|---|---|---|---|
| `k8srequiredlabels.yaml` | `K8sRequiredLabels` | `namespace-required-labels.yaml` | Namespace。`default` とシステムの Namespace を除く | owner・cost-center(課題06と同じ正規表現) |
| `k8sallowedimages.yaml` | `K8sAllowedImages` | `allowed-images.yaml` | Pod・Deployment・StatefulSet・DaemonSet・ReplicaSet・Job・CronJob。システムの Namespace を除く | 課題06の既定値 |
| `k8scontainerresources.yaml` | `K8sContainerResources` | `container-resources.yaml` | 同上 | max_cpu "2"・max_memory 2Gi |
| `k8spodsecurity.yaml` | `K8sPodSecurity` | `pod-security.yaml` | 同上 | なし |
| `k8sallowedservicetypes.yaml` | `K8sAllowedServiceTypes` | `service-type.yaml` | Service。システムの Namespace を除く | allowed_types: ClusterIP |

システムの Namespace: `kube-system`・`kube-public`・`kube-node-lease`・`local-path-storage`・`gatekeeper-system`。Constraint の名前はメッセージの先頭(`[allowed-images]`)に出るので、表のとおりにする。

`suite.yaml`: 自分の `gator verify` のスイート(1つ以上のケース)。

## 5. 実装対象ファイル

`starter/ex10/templates/*.yaml`・`starter/ex10/constraints/*.yaml`・`starter/ex10/suite.yaml`

## 6. 受け入れ条件

- `exercises/ex10/suite.yaml` の `gator verify` が通る(各ルールについて、`scenarios/allowed` は違反なし、そのルールの `scenarios/denied` は違反あり、ほかのルールの `scenarios/denied` は違反なし)
- 自分のスイート(`gator verify starter/ex10/...`)が通る
- クラスタで: `make e2e EX=10` が通る

## 7. テスト方法

```bash
make test EX=10                       # gator verify(クラスタ不要)
make e2e EX=10                        # kind で確かめる(前回のポリシーは消してから入れ直す)
kubectl apply -f starter/ex10/templates/ && kubectl get constrainttemplates   # status.created と status.byPod[].errors を見る
kubectl apply --dry-run=server -f scenarios/denied/allowed-images--deployment-docker-hub.yaml
```

## 8. 段階的なヒント

<details><summary>ヒント1: ConstraintTemplate がエラーになる</summary>

`kubectl get constrainttemplate k8sallowedimages -o yaml` の `status.byPod[].errors` に、Rego のコンパイルエラーが出る。
`libs` は `source` の下(`rego` と同じ高さ)に書く。`libs` のパッケージ名は `lib.` で始める。
</details>

<details><summary>ヒント2: Constraint を適用できない</summary>

ConstraintTemplate が作る CRD ができるまで数秒かかる。`no matches for kind "K8sAllowedImages"` なら、少し待ってからもう一度適用する。
</details>

<details><summary>ヒント3: 拒否されない</summary>

- Constraint の `status.byPod[].enforced` が true か
- `match.kinds` の `apiGroups`(Deployment は `apps`、Job・CronJob は `batch`)
- Webhook のキャッシュに反映されるまで、数秒かかる
</details>

## 9. 発展課題

- `kubectl get validatingwebhookconfiguration gatekeeper-validating-webhook-configuration -o yaml` を読み、`failurePolicy`・`timeoutSeconds`・`namespaceSelector` を確かめる
- Pod Security Admission の `restricted` を、テナントの Namespace のラベル(`pod-security.kubernetes.io/enforce: restricted`)で有効にし、`pod-security` の Constraint と重なる部分・重ならない部分を調べる
- gatekeeper-library の [allowedrepos](https://open-policy-agent.github.io/gatekeeper-library/website/validation/allowedrepos) と自分の `k8sallowedimages` を比べる(12章でも扱う)

## 10. 完了後に理解しておくべきこと

1. ConstraintTemplate と Constraint を分けるのはなぜか
2. 課題06の Rego から、何を変え、何を変えずに済んだか
3. Gatekeeper の `failurePolicy` の既定が `Ignore` なのはなぜか。何が危ないか
4. `gator verify` と `kubectl apply --dry-run=server` で、それぞれ何を確かめているか
