# forge-yourself-by-opa の入口。処理の中身は scripts/ のシェルスクリプトに書く(ADR-0006)。
# 使い方: make help

SHELL := /usr/bin/env bash
ROOT := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))
export PATH := $(ROOT)/.tools/bin:$(PATH)
# kubeconfig はリポジトリの中に分ける(~/.kube/config を汚さない)
export KUBECONFIG := $(ROOT)/.out/kubeconfig

EX ?=
LAB ?=

.DEFAULT_GOAL := help

.PHONY: help
help: ## コマンドの一覧
	@grep -hE '^[a-zA-Z0-9_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN{FS=":.*?## "}{printf "  make %-22s %s\n", $$1, $$2}'

##@ ツール(00章)
.PHONY: tools tools-check
tools: ## ツールを固定したバージョンで .tools/bin に入れる(sha256 を検証する)
	@scripts/install-tools.sh

tools-check: ## ツールのバージョンを確かめる
	@scripts/check-tools.sh

##@ 課題
.PHONY: status test test-ref mine watch
status: ## 課題の進捗一覧(starter)
	@scripts/exercise.sh status

test: ## 課題の受け入れテスト(例: make test EX=03)
	@test -n "$(EX)" || { echo "EX を指定する(例: make test EX=03)"; exit 2; }
	@scripts/exercise.sh run $(EX)

test-ref: ## 完成形(reference)で受け入れテストを実行する(例: make test-ref EX=03)
	@test -n "$(EX)" || { echo "EX を指定する(例: make test-ref EX=03)"; exit 2; }
	@scripts/exercise.sh run $(EX) --reference

mine: ## starter にある自分のテストを全部実行する
	@opa test starter -v

watch: ## 自分のテストをファイルの変更のたびに実行する(例: make watch EX=03)
	@test -n "$(EX)" || { echo "EX を指定する(例: make watch EX=03)"; exit 2; }
	@opa test --watch starter/ex$(EX)

##@ すり抜け演習(08・11章)
.PHONY: lab lab-status
lab-status: ## すり抜け演習の進捗一覧
	@scripts/lab.sh status

lab: ## すり抜け演習を実行する(例: make lab LAB=01)
	@test -n "$(LAB)" || { echo "LAB を指定する(例: make lab LAB=01)"; exit 2; }
	@scripts/lab.sh run $(LAB)

##@ クラスタ(10章〜)
.PHONY: cluster-up cluster-down gatekeeper-install gatekeeper-uninstall e2e e2e-advanced
cluster-up: ## 検証用の kind クラスタを作る
	@scripts/cluster-up.sh

cluster-down: ## 検証用の kind クラスタを消す
	@scripts/cluster-down.sh

gatekeeper-install: ## Gatekeeper を Helm で入れる
	@scripts/gatekeeper-install.sh

gatekeeper-uninstall: ## Gatekeeper を消す
	@scripts/gatekeeper-uninstall.sh

e2e: ## kind に適用して、scenarios/ の結果を確かめる(例: make e2e EX=10。完成形は TARGET=reference)
	@test -n "$(EX)" || { echo "EX を指定する(例: make e2e EX=10)"; exit 2; }
	@scripts/e2e.sh $(EX) $(or $(TARGET),starter)

e2e-advanced: ## 発展課題(Mutation・CEL)を kind で確かめる(既定は reference/advanced。自分の答えは DIR=...)
	@scripts/e2e-advanced.sh

##@ 教材の検査(CI でも使う)
.PHONY: verify check-starter lint fmt-check genstarter genstarter-check
verify: ## 完成形で、すべての課題(すり抜け演習を含む)が合格する
	@scripts/exercise.sh verify

check-starter: ## starter では、すべての課題が失敗する(答えが漏れていない)
	@scripts/exercise.sh check-starter

lint: ## reference と exercises を opa check --strict・opa fmt・Regal で検査する
	@opa check --strict reference exercises
	@out=$$(opa fmt --list reference exercises); if [ -n "$$out" ]; then echo "opa fmt されていないファイル:"; echo "$$out"; exit 1; fi
	@regal lint reference exercises
	@cmp -s exercises/ex05/policy.rego reference/ex05/policy.rego || { echo "reference/ex05/policy.rego が exercises/ex05/policy.rego と違う(コピーし直す)"; exit 1; }
	@cmp -s exercises/ex05/policy.rego starter/ex05/policy.rego || { echo "starter/ex05/policy.rego が exercises/ex05/policy.rego と違う(make genstarter)"; exit 1; }

genstarter: ## reference から starter を作り直す(教材の作者向け)
	@scripts/genstarter.sh

genstarter-check: ## starter が reference から作ったものと一致する
	@scripts/genstarter.sh --check
