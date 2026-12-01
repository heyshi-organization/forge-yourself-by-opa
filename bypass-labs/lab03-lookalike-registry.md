# lab03: 似た名前のレジストリ

**直す場所**: `starter/ex08/lab03/policy.rego` / **受け入れテスト**: `exercises/ex08/lab03/lab03_test.rego`

## 状況

許可したレジストリ(`registry.example.com`・`ghcr.io`)のイメージだけを使わせるポリシーが、`startswith(image, "registry.example.com")` で判定している。

## すり抜け方

- `registry.example.com.evil.test/app:1.0`: 許可したレジストリ名で**始まる**、別のドメイン。誰でも取得できるドメインなら、攻撃者が自分のレジストリを立てられる
- `ghcr.iox/app:1.0`: レジストリの部分ではなく、Docker Hub のユーザー名(`docker.io/ghcr.iox/app`)

## 直し方の方向

イメージ名からレジストリの部分を正しく取り出し、**完全一致**で判定する(課題04の `parse_image`)。前方一致を使うなら、末尾に `/` を付ける。

## 考えること

- glob のパターン(課題04の `image_matches_any`)で `registry.example.com/**` と書いたときは、このすり抜けに強いか
- レジストリを限るだけで十分か(同じレジストリの中の、別のチームのイメージは?)
