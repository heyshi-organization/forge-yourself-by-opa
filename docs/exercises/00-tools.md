# 課題00: ツールの準備

**1週目の前半** / 実装場所: なし(コマンドを実行するだけ)

## 1. 課題の目的

この教材で使うツールを、**決められたバージョン**で手元に用意する。あわせて、課題の進め方(starter に書く → 受け入れテストを通す → reference と比べる)を確かめる。

## 2. 学習する概念

ツールのバージョンの固定 / チェックサム(sha256)の検証 / `.tools/bin` と `PATH` / 課題の実行の流れ

## 3. 背景知識

**なぜバージョンを固定するのか**: Rego の書き方や組み込み関数は、OPA のバージョンで変わる(例: OPA 1.0 で Rego v1 が既定になった)。
教材の受け入れテストが「ある人の手元では通り、別の人の手元では通らない」ことがないように、全員が同じバージョンを使う。

| ツール | バージョン | 何に使う | 章 |
|---|---|---|---|
| `opa` | 1.17.1 | Rego の実行・テスト(`opa eval`・`opa test`)・フォーマット | 01〜 |
| `regal` | 0.43.0 | Rego の linter | 07 |
| `conftest` | 0.71.1 | マニフェストを Rego で検査する | 09 |
| `gator` | 3.23.1 | Gatekeeper のポリシーを、クラスタなしで検査する | 10〜 |
| `kind` | 0.33.0 | 検証用の K8s クラスタ(Docker の上に作る) | 10〜 |
| `kubectl` | 1.37.3 | クラスタの操作 | 10〜 |
| `helm` | 4.3.2 | Gatekeeper の導入 | 10〜 |

`opa` を最新版(1.23.0)ではなく 1.17.1 にしているのは、Gatekeeper v3.23.1 に組み込まれている OPA が 1.17.1 だから([ADR-0003](../adr/0003-opa-version.md))。
前半で書いた Rego を後半で Gatekeeper に移したとき、「手元では使えた組み込み関数が Gatekeeper にはない」ということが起きないようにする。

**チェックサムの検証**: `scripts/install-tools.sh` は、公式リリースからバイナリを取得し、`scripts/tools.lock` に書いた sha256 と一致することを確かめてから `.tools/bin` に置く。
一致しなければ使わない(途中で改ざんされたファイルや、壊れたファイルを使わないため)。

**Homebrew などで入れたツールとの関係**: `make` 経由のコマンドは `.tools/bin` を `PATH` の先頭にして実行するので、ほかの方法で入れたツールがあっても、こちらが使われる。
直接コマンドを打つときは `source scripts/env.sh` で同じ状態にする。

## 4. 実装する機能

なし。次のコマンドを実行し、結果を確かめる。

## 5. 実装対象ファイル

なし。

## 6. 受け入れ条件

- `make tools-check` で、7つのツールがすべて `ok` になる
- `make verify` が通る(教材が壊れていないことの確認)
- `make status` で、課題の一覧が表示される

## 7. テスト方法

```bash
make tools          # ツールを入れる(数分かかる。入っているものは飛ばす)
make tools-check    # バージョンの確認
make verify         # 完成形(reference)で、すべての課題が合格することを確かめる
make status         # 自分の進捗(最初はすべて「まだ」)
source scripts/env.sh   # 直接 opa などを使うときに、PATH と KUBECONFIG を設定する
opa version
```

課題の進め方:

1. `docs/exercises/NN-*.md`(課題文)を読む
2. `starter/exNN/` のファイルの `TODO(exNN)` を実装する。**テストも自分で書く**(`starter/exNN/*_test.rego`)
3. `make test EX=NN` で受け入れテストと自分のテストを実行する
4. 合格したら、`reference/exNN/` と読み比べる(合格する前には見ない)

## 8. 段階的なヒント

<details><summary>ヒント1: make tools が失敗する</summary>

- `sha256 が一致しません`: ダウンロードが途中で切れた可能性がある。もう一度実行する。何度やっても一致しなければ、`scripts/tools.lock` の更新漏れの可能性があるので Issue で知らせる
- `未対応の OS です`: macOS か Linux で実行する。Windows は WSL2 の中で実行する
</details>

<details><summary>ヒント2: make verify が失敗する</summary>

`make tools-check` でバージョンを確かめる。`FORCE=1 make tools` で入れ直せる。
</details>

## 9. 発展課題

- `scripts/tools.lock` の1行を読み、URL と sha256 がどこから来たのか(公式リリースのどのファイルか)を調べる
- `shasum -a 256 .tools/bin/opa` と比べてみる(単体のバイナリのツールは一致する。アーカイブから取り出したものは、アーカイブの sha256 なので一致しない)

## 10. 完了後に理解しておくべきこと

1. ツールのバージョンを固定しないと、何が困るか
2. チェックサムの検証は、何を防いでいるか。何は防げないか(公式のリリースそのものが改ざんされた場合は?)
3. OPA CLI のバージョンを、Gatekeeper に組み込まれている版に合わせている理由
