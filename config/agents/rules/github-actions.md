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
