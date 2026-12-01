# 要件定義

## 1. 対象の学習者

- K8s をある程度理解している(Deployment・Service・Ingress のマニフェストを読み書きでき、`kubectl` を使える)
- OPA・Rego は初めて
- 平日1時間 × 週5日 × 13週

## 2. 学習後にできるようになること

1. Rego の評価モデル(AND/OR・未定義・`not`・`else`)を理解し、未定義による「すり抜け」を起こさないポリシーを書ける
2. `opa test` で、モックを使ったテストを書き、ミュータントを検出できるテストを設計できる
3. ポリシーをライブラリ・パラメータ・違反の形に分けて設計し、Regal・`opa check --strict` で品質を保てる
4. Conftest で、マニフェストや Helm チャートを PR の段階で検査できる
5. kind に Gatekeeper を入れ、ConstraintTemplate・Constraint を書き、`gator verify` でテストできる
6. `dryrun` → `warn` → `deny` で、既存の違反があるクラスタにポリシーを安全に入れられる。audit の結果を取り出せる
7. 参照ポリシー(`data.inventory`・SyncSet)を書き、その限界を説明できる

## 3. 教材として満たすこと

| # | 要件 |
|---|---|
| R1 | 各課題は「目的 / 概念 / 背景知識 / 機能 / 対象ファイル / 受け入れ条件 / テスト方法 / 段階的ヒント / 発展課題 / 理解すべきこと」で書く |
| R2 | 受け入れテストを `make test EX=NN` で実行でき、合否と、不合格のテストの名前(受け入れ条件)が分かる |
| R3 | 学習者は毎回、自分のテストを1つ以上書く(10〜12章は `gator verify` のスイート) |
| R4 | 完成形(reference)で、すべての受け入れテストが通る(CI で確かめる) |
| R5 | starter のままでは、すべての課題が不合格になる(答えが漏れていない。CI で確かめる) |
| R6 | ツールのバージョンを固定し、チェックサムを検証して入れる |
| R7 | 前半はクラスタなしで完結する。後半は、ホストの kind だけで完結する(クラウド不要) |
| R8 | 10〜12章の完成形は、kind でも確かめる(CI の E2E) |
| R9 | public リポジトリとして運用する(秘密情報・個人情報をコミットしない。GitHub Actions は最小権限・SHA 固定。セルフホストランナーを使わない) |
| R10 | 普段の `~/.kube/config` を変更しない |

## 4. スコープ外(発展課題)

Mutation・CEL と ValidatingAdmissionPolicy(この2つは完成形あり)/ OPA サーバー(REST API・bundle・decision log)・部分評価 / External Data / Argo CD でのポリシーの配布 / Kyverno との比較

## 5. 前提とする環境

macOS または Linux(arm64・amd64)、Windows は WSL2。bash・make・curl・jq。後半は Docker 互換のランタイム。
