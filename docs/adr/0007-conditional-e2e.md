# ADR-0007: CI の E2E を条件付きで回す

- 状態: 採用
- 日付: 2026-12-01

## 背景

kind に Gatekeeper を入れて E2E を回すと、数分かかる。Rego だけの変更で毎回回す必要はない。

## 決定

- 毎回の PR(`ci.yml`): `opa check --strict`・`opa fmt`・Regal・`make verify`(`opa test`・Conftest・`gator verify`)
- `e2e.yml`: 10〜12章・発展課題・シナリオ・クラスタ関係のスクリプトが変わったとき(`paths`)と、手動実行(`workflow_dispatch`)だけ

## 結果

- `gator verify` で、ConstraintTemplate と Constraint の大部分は、クラスタなしで確かめられる。E2E は、Webhook・audit・同期・ExpansionTemplate など、クラスタでしか確かめられないものに絞る
