---
description: Pull Requestを安全に作成する。PRを作りたいとき、gh pr createを実行したいときに使う。
allowed-tools: Bash, Read, Glob
argument-hint: "[ready] [assignee:<user>] [reviewer:<user>]"
---

## 現在の状態
!`git branch --show-current`
!`git remote show origin | grep 'HEAD branch'`
!`git status --short`

## Step 1: デフォルトブランチの取得

`git remote show origin | grep 'HEAD branch'` の出力からデフォルトブランチ名を取得する。`main` と決め打ちしない。

## Step 2: デフォルトブランチ保護チェック（最重要）

現在のブランチ == デフォルトブランチ の場合：

1. diffの内容からブランチ名の候補を提案する（例: `feat/add-login`, `fix/null-pointer`）
2. ユーザーにブランチ名を確認する
3. 承認されたら以下を実行してブランチを切り替え、そのままPR作成フローを続ける

```bash
git checkout -b <branch-name>
```

## Step 3: 差分の確認

以下を並列実行する：
```
git log origin/<default>..HEAD --oneline
git diff origin/<default>..HEAD --stat
git diff HEAD --stat
git ls-files --others --exclude-standard
```

- `git diff HEAD --stat` に出力がある場合は、追跡ファイルの未コミット変更をコミット対象にする（Step 5 と Step 7 を参照）。
- 未追跡ファイルはコミットに含めない。`git ls-files --others --exclude-standard` に出力がある場合は、その一覧をユーザーに報告する。

コンフリクトがある場合は即停止して報告する。

## Step 4: コンテキスト収集

以下があれば読む：
- `.github/pull_request_template.md`
- `CONTRIBUTING.md`

ユーザーに関連issueがあるか確認する。

## Step 5: PR内容の生成

diffを読んでタイトルと本文を生成する。

**タイトル形式**: `<type>: <summary>`（70文字以内）
- type: `feat` / `fix` / `refactor` / `docs` / `chore` / `test`

**コミットメッセージ**（追跡ファイルに未コミット変更がある場合だけ生成する）:
- Conventional Commits 形式、本文は日本語にする（例: `feat: ユーザー認証にOAuth2を追加`）

**本文形式**:
- Step 4 で対象リポジトリの `.github/pull_request_template.md` が見つかった場合はそれに従う
- 見つからなかった場合は `~/.claude/.github/pull_request_template.md` を Read で読み、その構成に従う

## Step 6: ユーザー確認（必須・実行前に必ず行う）

既定値は以下とする。ユーザーの指示または引数（`$ARGUMENTS`）で指定があった項目だけ上書きする。

| 項目 | 既定値 | 上書きの例 |
|------|--------|------------|
| 状態 | draft | `ready` |
| assignee | なし | `assignee:@me`, `assignee:<user>` |
| reviewer | なし | `reviewer:<user>` |

draft・assignee・reviewer をユーザーに個別に質問しない。以下をまとめて提示し、1回だけ確認を取る：

1. コミットメッセージとコミット対象ファイル（未コミット変更がある場合）
2. タイトルと本文
3. **base ブランチ**: `<検出したデフォルトブランチ>`
4. 状態・assignee・reviewer の最終値

この確認で承認を得たら、Step 7 のコミットと push を追加の確認なしで実行する。

## Step 7: 実行

追跡ファイルに未コミット変更がある場合は、追跡ファイルだけをコミットする：

```bash
git add -u
git commit -m "<commit-message>"
```

ブランチを push する：

```bash
git push -u origin <current-branch>
```

PR を作成する：

```bash
gh pr create \
  --base <default-branch> \
  --title "<title>" \
  --body "$(cat <<'EOF'
<body>
EOF
)" \
  --draft
```

- ready を指定された場合だけ `--draft` を外す。
- assignee を指定された場合だけ `--assignee <user>` を足す。
- reviewer を指定された場合だけ `--reviewer <user>` を足す。

## 禁止事項

- デフォルトブランチへの直push（必ずユーザー確認）
- `git add -A` / `git add .` の使用（未追跡ファイルを含めない）
- デフォルトブランチ上でのPR作成（必ずブランチを切ってから行う）
- コンフリクトがある状態でのPR作成（即停止して報告）
- `main` / `master` の決め打ち
