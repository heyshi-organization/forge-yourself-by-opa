# ADR-0001: 技術選定

- 状態: 採用
- 日付: 2026-12-01

## 背景

K8s のリソースのガバナンスを、OPA(Rego)で管理する方法を学ぶ教材を作る。学習者は K8s をある程度理解している。

## 決定

| 用途 | 採用 | 主な理由 | 比べたもの |
|---|---|---|---|
| ポリシーの言語・エンジン | OPA(Rego) | 教材の主題。K8s 以外(CI・アプリの認可)にも使える | — |
| K8s のアドミッション制御 | **OPA Gatekeeper**(Helm で導入) | OPA のプロジェクトが K8s 用に提供している。ConstraintTemplate と Constraint で、ポリシーと適用範囲を分けられる。audit・Mutation・`gator` を持つ | OPA + kube-mgmt(素の OPA を Webhook にする。古い方式)/ ValidatingAdmissionPolicy(CEL。発展課題で扱う)/ Kyverno(OPA ではない。発展課題で比べる) |
| クラスタの手前の検査 | Conftest | Rego をそのまま使え、`helm template` の出力も検査できる | `gator test`(Gatekeeper の形のポリシーが必要) |
| Rego の linter | Regal | OPA のプロジェクトのもの | — |
| オフラインの検査 | `gator verify` | ConstraintTemplate・Constraint をクラスタなしで検査できる | — |
| 検証用のクラスタ | kind | 素の K8s。CI(GitHub Actions)でも動く | k3d(k3s の独自の改変がある)/ minikube |

バージョン(2026-12-01 時点): Gatekeeper v3.23.1・OPA CLI v1.17.1([ADR-0003](0003-opa-version.md))・Regal v0.43.0・Conftest v0.71.1・kind v0.33.0(K8s v1.37.0)・kubectl v1.37.3・Helm v4.3.2。正は `scripts/tools.lock`。

## 結果

- 前半(01〜09)は `opa`・Regal・Conftest だけ、後半(10〜12)で kind・Gatekeeper・`gator` を使う
- Mutation・CEL・OPA サーバー・External Data・Argo CD・Kyverno は発展課題にする
