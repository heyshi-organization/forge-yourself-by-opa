# 開発環境

## 必要なもの

| もの | 用途 | 章 |
|---|---|---|
| macOS または Linux(arm64・amd64)。Windows は WSL2 | — | すべて |
| bash・make・curl・jq | スクリプト | すべて |
| Docker 互換のランタイム(Docker Desktop・OrbStack・colima など) | kind | 10〜 |

ツール(opa・regal・conftest・gator・kind・kubectl・helm)は `make tools` で `.tools/bin` に入る。ほかの方法で入れたものは使わない(バージョンがずれるため)。
DevContainer は用意していない。kind のクラスタはホストで作る([ADR-0005](adr/0005-host-tools-with-checksum.md))。

## よく使うコマンド

```bash
make help                    # 一覧
make tools / tools-check     # ツールを入れる / 確かめる
source scripts/env.sh        # 直接コマンドを打つとき(PATH と KUBECONFIG)

make status                  # 進捗
make test EX=03              # 課題03の受け入れテスト + 自分のテスト
make test-ref EX=03          # 完成形で同じテスト
make mine                    # starter の自分のテストを全部
make watch EX=03             # 保存するたびに自分のテストを実行
make lab-status / lab LAB=01 # すり抜け演習

make cluster-up              # kind クラスタ(forge-opa)を作る
make gatekeeper-install      # Gatekeeper を入れる
make e2e EX=10               # kind で確かめる(TARGET=reference で完成形)
make e2e-advanced            # 発展課題の完成形
make gatekeeper-uninstall
make cluster-down            # クラスタを消す

make lint / verify / check-starter / genstarter-check   # 教材の検査(CI と同じ)
```

## kubeconfig

`make cluster-up` は kubeconfig を `.out/kubeconfig` に書く(`~/.kube/config` は変更しない)。手で `kubectl` を使うときは `source scripts/env.sh`。

## エディタ

VS Code なら OPA の拡張機能([open-policy-agent/vscode-opa](https://github.com/open-policy-agent/vscode-opa))で、構文の色付け・評価・Regal の指摘(言語サーバー)が使える。

## ツールの更新(教材の作者向け)

1. Gatekeeper の新しいリリースと、組み込まれている OPA のバージョンを [OPA Versions](https://open-policy-agent.github.io/gatekeeper/website/docs/opa-versions) で確かめる
2. `scripts/tools.lock` の該当するツールの全プラットフォームの行を、公式リリースのチェックサムファイルの値で書き換える(OPA は `*.sha256`、kind は `*.sha256sum`、gator は `sha256sums.txt`、Regal・Conftest は `checksums.txt`、kubectl は `dl.k8s.io` の `.sha256`、Helm は `get.helm.sh` の `.sha256sum`)
3. Gatekeeper を上げるときは `scripts/lib-cluster.sh` の `GATEKEEPER_VERSION` と `cluster/gatekeeper-values.yaml` のコメントのリンクも直す。kind を上げるときは `cluster/kind-config.yaml` のノードイメージ(ダイジェスト)を、そのリリースノートの値にする
4. `FORCE=1 make tools && make tools-check && make lint verify check-starter`、kind で `make e2e EX=10 TARGET=reference`(11・12・`e2e-advanced` も)
5. 課題文・ADR に書いたバージョンを直す
