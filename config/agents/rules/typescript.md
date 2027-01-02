---
paths:
  - "**/*.ts"
  - "**/*.tsx"
---

# TypeScript実装ポリシー

- `any` を使わない。外部から来る値は `unknown` で受けて絞り込む。
- `as` による型の変換は、ほかに方法がないときだけ使う。`as const` は使ってよい。
- named exportを使う。default exportは、ツールやフレームワークが要求するファイルだけに使う。
