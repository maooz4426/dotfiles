---
paths:
  - "**/*.tf"
  - "**/.terraform.lock.hcl"
  - "**/.terraform-version"
---

# Terraform実装ポリシー

## バージョン
- Terraform本体・provider・moduleのバージョンを自分の判断で上げない。人間がリリースノートと公開日を確認してから上げる。
- `terraform init -upgrade` を実行しない。

## root module
- `hashicorp/*` providerは完全なバージョン（例: `version = "6.72.0"`）に固定する。ほかのproviderは `~>` の制約とlockファイルで固定する。
- `.terraform.lock.hcl` を必ずコミットする。

## 再利用module
- `required_version` とproviderの下限だけを書く。lockファイルをコミットしない。

## moduleの参照
- Gitのmodule sourceは `?ref=<commit SHA>` で固定する。`?ref=main` などのブランチを参照しない。
