# セキュリティ設計

## public リポジトリとしての注意

- 秘密情報(トークン・鍵・パスワード)と個人情報をコミットしない。この教材は秘密情報を使わない(kubeconfig は `.out/` に置き、`.gitignore` で除外する)
- コミットの author は GitHub の noreply アドレスにする
- 脆弱性の報告: [SECURITY.md](../SECURITY.md)

## GitHub Actions

- トップレベルを `permissions: {}` にし、job ごとに `contents: read` だけを付ける
- `uses:` はコミットの SHA で固定する。Dependabot(`github-actions`)で更新する
- `actions/checkout` に `persist-credentials: false`
- `pull_request_target` を使わない。`run:` で `${{ github.event.* }}` を直接展開しない
- **セルフホストランナーを使わない**(誰でも PR を作れる public リポジトリでは、ランナーで任意のコードが動くため)
- `scripts/check-workflow.sh` が上のルールを検査する(CI と課題09)

## ツールの取得

公式リリースから取得し、`scripts/tools.lock` の sha256 と一致しなければ使わない([ADR-0005](adr/0005-host-tools-with-checksum.md))。

## 学習用のクラスタ

- kind はローカルだけで動く。kubeconfig を `.out/kubeconfig` に分け、`~/.kube/config` のクラスタに間違って適用しないようにする
- `cluster/gatekeeper-values.yaml` は学習用の値(レプリカ1・audit の間隔10秒)。本番ではそのまま使わない

## すり抜け演習

脆弱なポリシー(starter)は、教材のために意図的に穴を開けたもの。実際のクラスタに使わない。
