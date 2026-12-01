# 用語集

| 用語 | 意味 |
|---|---|
| OPA(Open Policy Agent) | 汎用のポリシーエンジン。入力をポリシー(Rego)で評価し、決定(JSON)を返す |
| Rego | OPA のポリシーの言語。宣言的で、ルールの集まりとして書く |
| Rego v1 | OPA 1.0 で既定になった構文。`if`・`contains` が必須 |
| `input` / `data` | 評価する対象 / ポリシーと外部のデータ |
| 完全ルール・部分ルール | 値を1つ持つルール(`x := ...`)/ 集合やオブジェクトを作るルール(`x contains ...`・`x[k] := ...`) |
| 未定義(undefined) | ルールや式の条件が成り立たないときの状態。`false` とは違う |
| ユニフィケーション | `=` による照合。両辺が一致するように変数を決める |
| モック | テストで `with` を使い、`input`・`data`・関数を差し替えること |
| ミュータント・ミューテーション検査 | わざとバグを入れたポリシー / それをテストが検出できるかを確かめること |
| Regal | Rego の linter |
| Conftest | 設定ファイルを Rego で検査する CLI |
| アドミッション制御 | API サーバーが、リクエストを保存する前に検査・変更する仕組み |
| `AdmissionReview` | API サーバーが Webhook に送るリクエストの内容 |
| `failurePolicy` | Webhook が応答しないときに、通す(`Ignore`)か拒否する(`Fail`)か |
| Gatekeeper | OPA を組み込んだ K8s 用のアドミッションコントローラー |
| ConstraintTemplate | Gatekeeper のポリシー(Rego またはCEL)と、パラメータのスキーマ。新しい Constraint の種類(CRD)を作る |
| Constraint | ConstraintTemplate を、どのリソースに・どのパラメータで当てるか |
| `enforcementAction` | Constraint の違反を、拒否(`deny`)・警告(`warn`)・記録だけ(`dryrun`)のどれで扱うか |
| audit | Gatekeeper が既存のリソースを定期的に検査し、違反を Constraint の status に記録する機能 |
| Config(Gatekeeper) | クラスタ全体の適用除外や同期の設定。名前は `config` |
| ExpansionTemplate | Deployment などを Pod に展開して検査する設定 |
| SyncSet | 参照ポリシーのために、リソースを `data.inventory` に同期する設定 |
| `data.inventory` | Gatekeeper が同期したリソースの置き場所 |
| 参照ポリシー | 検査する対象以外のリソースを参照するポリシー |
| gator | Gatekeeper のポリシーをクラスタなしで検査する CLI(`gator verify`・`gator test`・`gator expand`) |
| gatekeeper-library | Gatekeeper のプロジェクトが公開しているポリシー集 |
| Pod Security Admission | K8s 組み込みの、Pod のセキュリティの基準(privileged・baseline・restricted) |
| ValidatingAdmissionPolicy(VAP) | K8s 組み込みの、CEL で書くアドミッション制御(v1.30 で GA) |
| CEL | Common Expression Language。K8s の検証で使う式の言語 |
| Mutation | Gatekeeper でリソースを変更する機能(Assign・AssignMetadata など) |
| シフトレフト | 検査を、開発の流れの早い段階(PR・CI)に移すこと |
| すり抜け(bypass) | ポリシーの穴を突いて、拒否されるべきものを通すこと |
| kind | Docker のコンテナを K8s のノードにして、クラスタを作るツール |
| テナント | 共有クラスタを使う、1つのアプリチーム。この教材では Namespace で分ける |
