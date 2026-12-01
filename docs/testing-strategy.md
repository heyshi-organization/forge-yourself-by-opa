# テスト戦略

## 4つの段階

| 段階 | ツール | 何を確かめるか | 章 | クラスタ |
|---|---|---|---|---|
| 単体 | `opa test` | Rego のルール・関数 | 01〜09 | 不要 |
| マニフェスト | `conftest test`・`conftest verify` | Conftest の入口と、`scenarios/`・Helm チャートの出力 | 09 | 不要 |
| オフライン | `gator verify` | ConstraintTemplate + Constraint(+ ExpansionTemplate・inventory)と `scenarios/` | 10〜12 | 不要 |
| E2E | kind + `kubectl apply --dry-run=server` | Webhook・audit・Config・同期・warn が、クラスタで実際に働くか | 10〜12・発展 | 必要 |

上の3つは数秒〜数十秒で終わる。E2E は数分かかるので、CI では条件付きで回す([ADR-0007](adr/0007-conditional-e2e.md))。

## 受け入れテストと、学習者のテスト

- 受け入れテスト(`exercises/`)は、課題の仕様。完成形で通り、starter のままでは失敗する
- 学習者のテストは、毎回1つ以上書く。受け入れテストにない、自分で考えたケースを書く
- 課題05では、テストの質をミューテーション検査で確かめる(カバレッジ 90% 以上 + 9個のミュータントをすべて検出)

## シナリオ(scenarios/)

- `allowed/`: すべてのルールを満たす
- `denied/<ルール>--<内容>.yaml`: そのルールだけを破る。各段階の検査は「そのルールの denied は違反あり、ほかのルールの denied は違反なし」を確かめる
- `existing/`: 参照ポリシーの相手(先にクラスタに作る・`gator verify` の inventory)
- `legacy/`: ポリシーより前からある違反(11章の audit)
- `exempt/`: 適用除外の確認(`--dry-run=server` でだけ使う)

## 教材そのものの検査(CI)

| コマンド | 内容 |
|---|---|
| `make lint` | `opa check --strict`・`opa fmt`・Regal(reference・exercises)、課題05のポリシーのコピーが正本と同じ |
| `make verify` | 完成形で、すべての課題が合格する |
| `make check-starter` | starter のままでは、すべての課題が不合格 |
| `make genstarter-check` | starter が reference から作ったものと一致する |
| `scripts/check-workflow.sh` | ワークフローの権限・SHA 固定など |
| `e2e.yml` | kind で 10〜12章と発展課題の完成形 |
