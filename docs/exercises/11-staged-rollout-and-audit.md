# 課題11: 段階的な導入と監査

**週11** / 実装場所: `starter/ex11/`

## 1. 課題の目的

すでに違反しているリソースがあるクラスタに、ポリシーを**安全に**入れる。クラスタ全体の適用除外(Config)、ワークロードの展開(ExpansionTemplate)、
`enforcementAction`(`dryrun`・`warn`・`deny`)による段階的な導入、監査(audit)の結果の取り出し方を学ぶ。クラスタ側のすり抜け(lab06)も直す。

## 2. 学習する概念

`enforcementAction` / audit と `status.violations` / Config(`match.excludedNamespaces`・`processes`)/ `admission.gatekeeper.sh/ignore` ラベル / ExpansionTemplate / `failurePolicy` と Webhook のタイムアウト / 緊急時の無効化 / ワイルドカードの適用除外のすり抜け

## 3. 背景知識

**いきなり deny にしない**: 既存のリソースが違反していると、そのリソースの**更新**(イメージのタグを上げる、など)も拒否されるようになる。新しいルールは次の順で入れる。

| enforcementAction | 作成・更新 | audit の結果 | 使いどころ |
|---|---|---|---|
| `dryrun` | そのまま通る(何も出ない) | 記録される | どれだけ違反があるかを調べる |
| `warn` | 通るが、`kubectl` に警告が出る | 記録される | 利用者に直してもらう期間 |
| `deny` | 拒否される | 記録される | 本番の運用 |

**audit**: Gatekeeper は、既存のリソースを定期的に(この教材では10秒ごと。`cluster/gatekeeper-values.yaml` の `auditInterval`)検査し、違反を Constraint の `status.violations` に書く(最大 `constraintViolationsLimit` 件)。

```bash
kubectl get constraints                                   # TOTAL-VIOLATIONS の列
kubectl get k8srequiredlabels deployment-owner-label -o yaml   # status.violations
```

**適用除外**: クラスタを動かすための Namespace(`kube-system` など)は検査しない。方法は3つある。

| 方法 | 範囲 | 特徴 |
|---|---|---|
| Constraint の `excludedNamespaces` | その Constraint だけ | 課題10で使った |
| Config(`config.gatekeeper.sh/v1alpha1`、名前は `config`、`gatekeeper-system` に置く) | すべての Constraint。処理(webhook・audit・sync・mutation)ごとに選べる | Gatekeeper の中で判定する。Gatekeeper が落ちていれば効かない |
| `admission.gatekeeper.sh/ignore` ラベル + `--exempt-namespace` フラグ | Webhook そのものを呼ばない | Gatekeeper が落ちても影響しない。ラベルを付けられる Namespace はフラグで限る |

**ワイルドカードの穴(lab06)**: `excludedNamespaces: ["kube-*"]` と書くと、テナントが `kube-tenant` という Namespace を作れば、検査をすり抜けられる。
適用除外は、名前を1つずつ書く。Namespace を作れる人を RBAC で限ることも合わせて考える。

**ExpansionTemplate**: Deployment から Pod を作るのは ReplicaSet のコントローラーなので、Pod だけを検査する Constraint では、Deployment を作った時点では拒否できない
(Deployment は作れてしまい、Pod が作られずに失敗し続ける)。ExpansionTemplate を使うと、Gatekeeper が Deployment などを**Pod に展開して**検査し、Deployment の作成時点で拒否できる。
Constraint は Pod だけを対象にすればよくなる。

**緊急時**: Gatekeeper のせいでクラスタの操作が止まったら、Constraint を `dryrun` にする・Constraint を消す・Webhook の設定(`ValidatingWebhookConfiguration`)を消す、の順で考える。手順を事前に決めておく。

## 4. 実装する機能

| ファイル | 内容 |
|---|---|
| `config.yaml` | Config。システムの Namespace(5つ)を、すべての処理(`processes: ["*"]`)から外す。ワイルドカードは使わない |
| `expansion.yaml` | ExpansionTemplate を2つ: `expand-workloads`(Deployment・StatefulSet・DaemonSet・ReplicaSet・Job。`spec.template`)と `expand-cronjobs`(CronJob。`spec.jobTemplate.spec.template`) |
| `constraints/allowed-images.yaml`・`pod-security.yaml` | 課題10のものを、**Pod だけ**を対象にする(`deny`) |
| `constraints/container-resources.yaml` | Pod だけを対象にし、`enforcementAction: warn` |
| `constraints/namespace-required-labels.yaml`・`service-type.yaml` | Config と重なる `excludedNamespaces` を整理する(Namespace の Constraint では `default` だけを外す) |
| `constraints/deployment-owner-label.yaml` | 新しいルール: Deployment に owner ラベル(`K8sRequiredLabels`)。`enforcementAction: dryrun` |
| `list-violations.sh` | audit の結果を、タブ区切り(`Constraint  種類  Namespace  名前  メッセージ`)で一覧にする |
| `lab06/pod-security.yaml` | すり抜けを直す([bypass-labs/lab06](../../bypass-labs/lab06-exempt-namespace-wildcard.md)) |
| `suite.yaml` | 自分の `gator verify` のスイート。ExpansionTemplate を使うテストは `expansion:` で指定する |

ConstraintTemplate は課題10のもの(`starter/ex10/templates/`)を使う。

## 5. 実装対象ファイル

上の表のファイル。

## 6. 受け入れ条件

- `exercises/ex11/suite.yaml` の `gator verify` が通る(lab06 を含む)
- 自分のスイートが通る
- クラスタで `make e2e EX=11` が通る:
  - 課題10と同じく、拒否されるべきものが拒否される(container-resources を除く)
  - container-resources の違反は、**警告つきで通る**
  - `kube-system` の特権の Pod は通る(Config の適用除外)
  - ポリシーより前からある `team-legacy/legacy`(`scenarios/legacy/`)の違反が、`list-violations.sh` の出力に出る

## 7. テスト方法

```bash
make test EX=11
make lab LAB=06
make e2e EX=11
source scripts/env.sh && starter/ex11/list-violations.sh
kubectl apply --dry-run=server -f scenarios/denied/container-resources--deployment-no-limits.yaml   # Warning: [container-resources] ...
gator expand --help    # ExpansionTemplate がどう展開するかを手元で見る
```

## 8. 段階的なヒント

<details><summary>ヒント1: list-violations.sh</summary>

`kubectl get constraints -o json` で、すべての種類の Constraint が取れる。違反は `.items[].status.violations[]` にあり、`kind`・`namespace`・`name`・`message` を持つ。jq の `@tsv` でタブ区切りにできる。
</details>

<details><summary>ヒント2: 監査の結果が出ない</summary>

audit は定期的に動く。Constraint を作ってから数十秒待つ。`kubectl logs -n gatekeeper-system -l control-plane=audit-controller` も見る。
</details>

## 9. 発展課題

- Gatekeeper の `failurePolicy` を `Fail` にし(Helm の `validatingWebhookFailurePolicy`)、`kubectl scale -n gatekeeper-system deploy/gatekeeper-controller-manager --replicas=0` で Gatekeeper を止めて、何が起きるかを見る。`Ignore` のときと比べる
- `scopedEnforcementActions`(enforcementAction の `scoped`)で、Webhook では warn、audit では deny のように分けられるかを調べる
- 違反を外部に送る仕組み(Export)を調べる

## 10. 完了後に理解しておくべきこと

1. いきなり `deny` で入れると、既存のリソースに何が起きるか
2. Config の適用除外と、`admission.gatekeeper.sh/ignore` ラベルの違い
3. `excludedNamespaces` にワイルドカードを使うと、何が危ないか
4. ExpansionTemplate がないと、Pod だけを対象にした Constraint で何が起きるか
5. 例外(適用除外)を、誰がどう承認するか
