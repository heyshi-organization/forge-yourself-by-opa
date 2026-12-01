# shellcheck shell=bash
# 学習用のシェルの設定。リポジトリの直下で読み込む:  source scripts/env.sh
#   - .tools/bin(固定したバージョンのツール)を PATH の先頭に入れる
#   - kubeconfig を、このリポジトリの .out/kubeconfig にする(普段使っている ~/.kube/config を汚さない。
#     本番などのクラスタに、間違って適用しないため)
_forge_root="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")/.." && pwd)"
export PATH="$_forge_root/.tools/bin:$PATH"
export KUBECONFIG="$_forge_root/.out/kubeconfig"
echo "PATH に $_forge_root/.tools/bin を追加し、KUBECONFIG=$KUBECONFIG にした"
unset _forge_root
