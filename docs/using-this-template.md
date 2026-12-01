# テンプレートから払い出して学習を始める

このリポジトリは GitHub のテンプレート。**払い出した自分のリポジトリで学習する**(教材に学習中の変更を入れないため)。

```bash
gh repo create <owner>/<repo> --public --template heyshi-organization/forge-yourself-by-opa
git clone https://github.com/<owner>/<repo>.git && cd <repo>
make tools && make tools-check
make verify      # 教材が壊れていないことの確認
make status
```

- public で作ってよい(秘密情報を使わない)。[GitHub 側の設定](github-settings.md)を参考に設定する
- CI(`ci.yml`)の `check-starter`・`genstarter-check` は、テンプレートのリポジトリでだけ動く。払い出したリポジトリでは、代わりに進捗がジョブのサマリーに出る
- 教材の更新を取り込みたいときは、テンプレートのリポジトリを `upstream` として追加し、必要なファイルだけを取り込む(`starter/` は自分の変更とぶつかるので注意)
