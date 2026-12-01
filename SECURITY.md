# セキュリティポリシー

## 脆弱性の報告

このリポジトリ(教材・スクリプト・ワークフロー)の脆弱性を見つけたら、公開の Issue ではなく、GitHub の **Private vulnerability reporting**(Security タブ → Report a vulnerability)で知らせてください。

## 対象外

- `starter/ex08/` と `starter/ex11/lab06/` の脆弱なポリシー: すり抜け演習のために、意図的に穴を開けたもの([bypass-labs/](bypass-labs/README.md))
- `cluster/gatekeeper-values.yaml` の学習用の値

## 秘密情報を漏らしてしまったら

まずその秘密情報を無効化・ローテーションする。履歴を書き換えても、fork や GitHub のキャッシュに残りうる。
