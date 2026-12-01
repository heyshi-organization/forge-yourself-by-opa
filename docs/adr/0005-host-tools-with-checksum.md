# ADR-0005: ツールをホストに入れ、チェックサムを検証する

- 状態: 採用
- 日付: 2026-12-01

## 背景

ツールの入れ方には、ホストに入れる・DevContainer を使う、の2つがある。この教材は kind(Docker の上の K8s)を使う。
DevContainer(docker-outside-of-docker)の中から `kind create cluster` を実行すると、名前解決の問題([kind#2867](https://github.com/kubernetes-sigs/kind/issues/2867))に当たりやすく、コンテナから kind の API サーバーに届かない問題の回避も必要になる。

## 決定

- ツールはホストの `.tools/bin` に入れる。`scripts/tools.lock` にバージョン・URL・sha256(公式リリースのチェックサム)を書き、一致しなければ使わない
- kind クラスタはホストで作る
- kubeconfig はリポジトリの `.out/kubeconfig` に分ける(`~/.kube/config` を変更せず、本番などのクラスタに間違って適用しないため)
- CI(GitHub Actions)でも同じスクリプトでツールを入れる

## 結果

- macOS と Linux(arm64・amd64)に対応する。Windows は WSL2
- Dependabot はツールを更新しないので、`docs/development-environment.md` の手順で手で更新する
