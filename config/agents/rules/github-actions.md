---
paths:
  - "**/.github/workflows/*.yml"
  - "**/.github/workflows/*.yaml"
  - "**/action.yml"
  - "**/action.yaml"
---

# GitHub Actions実装ポリシー

- actionはcommit SHAとバージョンのコメント（`@<40桁SHA> # vX.Y.Z`）で固定する。`@main` などのブランチやタグを参照しない。
- SHAを推測で書かない。`gh api` か `git ls-remote` で取得する。
- トップレベルに `concurrency` を必ず書く。デプロイ系は `cancel-in-progress: false` にする。
- トップレベルに `permissions: contents: read` を書く。追加の権限は、必要なジョブにだけジョブ単位で付ける。
- `push` と `pull_request` に同じ `paths` を書き、ワークフロー自身のファイルも含める。必須ステータスチェックにするワークフローでは `paths` を使わない（スキップされるとPRのマージが止まるため）。
- `actionlint` がある場合は、編集後に実行する。
