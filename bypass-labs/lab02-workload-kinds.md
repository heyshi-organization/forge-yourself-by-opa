# lab02: Pod 以外のワークロードの見落とし

**直す場所**: `starter/ex08/lab02/policy.rego` / **受け入れテスト**: `exercises/ex08/lab02/lab02_test.rego`

## 状況

`hostNetwork`・`hostPID`・`hostIPC` を禁止するポリシーが、`input.kind == "Pod"` のときだけ検査している。

## すり抜け方

Deployment・StatefulSet・DaemonSet・ReplicaSet・Job・CronJob で作る。Pod の仕様は `spec.template.spec`(CronJob は `spec.jobTemplate.spec.template.spec`)にあるので、検査されない。
Gatekeeper では、Pod を作るのはコントローラーなので、Pod だけを検査していれば最終的には Pod の作成は拒否される。しかし、Deployment は作れてしまい、Pod が作られないまま失敗し続ける(利用者には原因が分かりにくい)。

## 直し方の方向

種類ごとに Pod の仕様の場所を決める(課題02の `pod_spec`)。

## 考えること

- 11章の ExpansionTemplate は、この問題をどう解決するか
- 将来、新しい種類のワークロード(独自のカスタムリソースなど)が増えたら、どうするか
