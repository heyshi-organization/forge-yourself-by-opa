# GitHub 側の設定

テンプレートのリポジトリと、払い出した学習用のリポジトリで、次の設定をすすめる。

| 設定 | 場所 | 値 |
|---|---|---|
| Actions の既定の権限 | Settings → Actions → General → Workflow permissions | Read repository contents(読み取りだけ) |
| fork からの PR のワークフロー | Settings → Actions → General | 初めての貢献者は承認が必要(Require approval for first-time contributors) |
| セルフホストランナー | — | 使わない |
| ブランチの保護(main) | Settings → Rules → Rulesets | PR を必須にし、`CI` の `quality` ジョブを必須のチェックにする |
| Secret scanning・Push protection | Settings → Code security | 有効 |
| Dependabot alerts・security updates | Settings → Code security | 有効 |
| テンプレート | Settings → General → Template repository | テンプレートのリポジトリだけ有効 |

参考: [Security hardening for GitHub Actions](https://docs.github.com/en/actions/security-for-github-actions/security-guides/security-hardening-for-github-actions)
