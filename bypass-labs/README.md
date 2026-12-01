# すり抜け演習(bypass-labs)

一見正しく動くが、**すり抜けられる穴がある**ポリシーを直す演習。TS版・Go版の `security-labs/`(脆弱性の演習)に相当する。

| 演習 | 内容 | 直す場所 | 課題 |
|---|---|---|---|
| [lab01](lab01-init-containers.md) | initContainers・ephemeralContainers の見落とし | `starter/ex08/lab01/policy.rego` | 08 |
| [lab02](lab02-workload-kinds.md) | Pod 以外のワークロードの見落とし | `starter/ex08/lab02/policy.rego` | 08 |
| [lab03](lab03-lookalike-registry.md) | 似た名前のレジストリ | `starter/ex08/lab03/policy.rego` | 08 |
| [lab04](lab04-undefined-means-allow.md) | フィールドを書かないと許可される | `starter/ex08/lab04/policy.rego` | 08 |
| [lab05](lab05-implicit-latest.md) | タグの省略 | `starter/ex08/lab05/policy.rego` | 08 |
| [lab06](lab06-exempt-namespace-wildcard.md) | 適用除外のワイルドカード | `starter/ex11/lab06/pod-security.yaml` | 11 |

```bash
make lab-status       # 一覧
make lab LAB=01       # 詳しく(starter)
scripts/lab.sh run 01 --reference   # 完成形で(答え合わせ)
```

進め方: 説明を読む → すり抜けを**再現するテスト**を自分で書き、失敗することを確かめる → ポリシーを直す → 受け入れテストを通す。

**このディレクトリにはコードを置かない**。脆弱な版は `starter/`、直した版は `reference/` にある(starter は reference から作る。[ADR-0004](../docs/adr/0004-acceptance-tests.md))。
