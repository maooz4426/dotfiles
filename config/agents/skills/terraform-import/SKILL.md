---
name: terraform-import
description: ユーザーが既存インフラをTerraformにインポートしたい場合、「importブロック」「terraform import」「既存リソースをTerraformに取り込む」と言及した場合、またはGCP・AWS・Azureなどの既存リソースをTerraform管理下に置く方法を尋ねた場合に使用するスキル。
version: 1.0.0
---

# Terraform import ブロックを使った既存リソース移行

## context7 でドキュメントを取得する

作業開始前に、import 対象のリソースタイプの最新ドキュメントを context7 で取得する。context7 を使えない場合は、Terraform Registry の公式ドキュメントを読む。

```
# provider に応じたライブラリを指定する
# GCP:  "hashicorp/google"
# AWS:  "hashicorp/aws"
# Azure: "hashicorp/azurerm"

mcp__context7__resolve-library-id: "<provider>"
→ 取得した library-id を使って
mcp__context7__query-docs: "<resource_type> import"
```

取得したドキュメントから以下を確認する:
- `import` ブロックの `id` フォーマット（リソースごとに異なる）
- 必須フィールドとデフォルト値
- `generated.tf` 整理時に削除してよいフィールドの判断基準

## 事前確認（不明な場合はユーザーに質問する）

作業開始前に以下の情報が揃っているか確認する。不明なものはユーザーに質問すること。

| 情報 | 確認方法 |
|------|----------|
| リソースの種類・ID | context7 で取得したドキュメントの `import` セクションで `id` フォーマットを確認する |
| provider の向き先 | `main.tf` の provider 設定を読む。プロジェクト/アカウント/リージョンが対象リソースと一致しているか確認 |
| CLI で実態を確認 | GCP: `gcloud` / AWS: `aws` コマンドで対象リソースの存在・名前・IDを確認する |
| `RESOURCE_NAME` | Terraform 上でのリソース名（既存の命名規則に従って決定。不明ならユーザーに確認） |
| 書き込み先の `.tf` ファイル | 既存ファイル構成を見て判断。不明ならユーザーに確認 |

> これらが揃ってから以下の手順を進める。

## 手順

### 1. import ブロックだけを書く

対象の `.tf` ファイルに import ブロックのみ記述する。**空のリソースブロックは書かない。**

```hcl
import {
  id = "<RESOURCE_ID>"
  to = <RESOURCE_TYPE>.<RESOURCE_NAME>
}
```

Cloud Run の場合:

```hcl
import {
  id = "projects/<PROJECT_ID>/locations/<REGION>/services/<SERVICE_NAME>"
  to = google_cloud_run_v2_service.<RESOURCE_NAME>
}
```

> **注意:** `resource "..." "..." {}` という空ブロックがあると Terraform がバリデーションエラーを出す。import ブロックだけで十分。

### 2. provider / 認証情報を確認

provider の設定（プロジェクトID・リージョン・認証情報）が import 対象のリソースと一致しているか確認する。

```bash
# GCP の場合
gcloud config get-value project
```

import ブロックの `id` に含まれるプロジェクトID・リージョンと provider の設定が一致している必要がある。

### 3. 設定を自動生成する

```bash
terraform plan -generate-config-out=generated.tf
```

成功すると `generated.tf` に既存リソースの全フィールドが出力される。

### 4. generated.tf を整理して本来の .tf ファイルへ移動

`generated.tf` をベースに不要な記述を取り除き、対象の `.tf` ファイルに移す。

**まず無条件に削除するもの:**

- `null` 値のフィールド（例: `description = null`）
- 空の map / list（例: `annotations = {}`, `labels = {}`, `args = []`）
- `# __generated__ by Terraform` コメント

**次に、デフォルト値のフィールドを削除する（必ず plan で確認すること）:**

1. context7 で取得したドキュメントと照合し、デフォルト値と同じフィールドを削除する
2. フィールドを削除するたびに（またはまとめて削除後に）`terraform plan` を実行する
3. 差分が出た場合は **provider がそのフィールドを `null` として扱っている**ため、削除せずに残す

> **重要:** ドキュメント上デフォルト値でも、provider の実装によっては省略すると差分が出ることがある。`terraform plan` で `No changes.` になることが唯一の確認手段。

**残すべきもの:**

- デフォルトから外れた設定（挙動・セキュリティ・スケーリングに影響するもの）
- 意図を明示したいセキュリティ設定（`ingress` など）
- 削除すると差分が出るフィールド（デフォルト値でも残す）

### 5. generated.tf を削除

```bash
rm generated.tf
```

### 6. terraform plan で差分がないか確認

```bash
terraform plan
```

`No changes.` になれば import 完了。差分が出た場合は `.tf` ファイルの値を実態に合わせて修正する。
