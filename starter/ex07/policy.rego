# TODO(ex07): このファイルを、動きを変えずに直す。
#   1. opa fmt -w starter/ex07         … フォーマット
#   2. regal lint starter/ex07         … 指摘をすべてなくす(指摘ごとにドキュメントのリンクが出る)
#   3. opa check --strict starter/ex07 … 厳格なコンパイル
#   4. make test EX=07                 … 3000件の Ingress でも、時間内に終わるようにする
package ex07

existingIngresses contains ing if {
  some ns
  some name
  ing = data.inventory.namespace[ns]["networking.k8s.io/v1"]["Ingress"][name]
}

ingress_id(ing) := sprintf("%s/%s", [ing.metadata.namespace, ing.metadata.name])

ingress_hosts(ing) := {rule.host | some rule in ing.spec.rules; rule.host}

# 既存の Ingress のすべての組み合わせを比べている
duplicated_hosts contains h if {
  some a in existingIngresses
  some b in existingIngresses
  ingress_id(a) != ingress_id(b)
  some r1 in a.spec.rules
  some r2 in b.spec.rules
  r1.host == r2.host
  h = r1.host
  print("duplicated:", h)
}

violation contains {"msg": msg, "details": {"host": host, "owner": owner}} if {
  input.kind == "Ingress"
  some host in ingress_hosts(input)
  some other in existingIngresses
  host in ingress_hosts(other)
  owner := ingress_id(other)
  owner != ingress_id(input)
  unused := count(existingIngresses)
  msg := sprintf("ホスト %s は %s が使っています", [host, owner])
}
