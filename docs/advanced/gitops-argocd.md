# 発展課題: Argo CD でポリシーを配る

## 目的

ConstraintTemplate・Constraint を Git で管理し、Argo CD でクラスタに配る(Policy as Code を GitOps で運用する)。

## やること

1. kind クラスタに Argo CD を入れる
2. `starter/ex11/` と `starter/ex10/templates/` を Application として配る
3. ConstraintTemplate より先に Constraint を同期しようとして失敗する問題を、sync wave(`argocd.argoproj.io/sync-wave`)や `SkipDryRunOnMissingResource` で解決する

## 背景知識

- Constraint の CRD は、ConstraintTemplate が作られてから Gatekeeper が作る。Argo CD はその CRD を知らないので、dry-run で失敗する
- Gatekeeper が Constraint の `status` を書き換えるので、Argo CD の差分の扱い(`ignoreDifferences`)も考える

## 考えること

- ポリシーの変更を、どのようにレビュー・リリースし、問題があったら戻すか
- Mutation(発展課題)と GitOps の相性
