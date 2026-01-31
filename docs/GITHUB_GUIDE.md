# GitHub公開ガイド

day-task-streak をGitHubに公開するための手順書です。

---

## Step 1: 機密情報チェック（公開前に必ず確認）

### ✅ チェックリスト

| 確認項目 | 状態 |
|----------|------|
| `.gitignore` に `.env` が含まれている | ✅ 対応済み |
| APIキー/シークレットがコードに直書きされていない | ✅ なし |
| `android/key.properties` が除外されている | ✅ 対応済み |
| Hiveデータファイル（*.hive）が除外されている | ✅ 対応済み |

**現在のプロジェクト**: 認証なし・ローカルDBのみなので機密情報は存在しません。

---

## Step 2: Git初期化

**ターミナル/PowerShellで実行:**

```bash
# プロジェクトディレクトリに移動
cd C:\Users\mixjo\OneDrive\Documents\antiguravity_project\day-task-streak\day_task_streak

# Git初期化
git init
```

**なぜ?** → ローカルフォルダをGitリポジトリ化する。`.git/` フォルダが作成される。

---

## Step 3: 初回コミット

```bash
# すべてのファイルをステージング
git add .

# コミット（メッセージ例）
git commit -m "feat: MVP実装完了 - 継続型TODO習慣トラッキングアプリ"
```

**コミットメッセージの形式（推奨）:**
```
<type>: <概要>

types:
- feat: 新機能
- fix: バグ修正
- docs: ドキュメント
- refactor: リファクタリング
```

---

## Step 4: GitHubでリポジトリ作成

### 手動で行う手順:

1. [GitHub](https://github.com) にログイン
2. 右上の **+** → **New repository**
3. 設定:
   - **Repository name**: `day-task-streak`
   - **Description**: 継続を可視化する習慣トラッキングアプリ（Flutter MVP）
   - **Public** を選択
   - ⚠️ **「Add a README file」のチェックを外す**（ローカルにあるため）
   - ⚠️ **「Add .gitignore」のチェックを外す**（ローカルにあるため）
4. **Create repository** をクリック

---

## Step 5: ローカルとGitHubを紐付け

GitHubでリポジトリ作成後、表示されるコマンドをコピペ:

```bash
# リモート追加（URLは自分のユーザー名に置き換え）
git remote add origin https://github.com/<あなたのユーザー名>/day-task-streak.git

# メインブランチ名を設定
git branch -M main

# プッシュ
git push -u origin main
```

**なぜ `-u origin main`?** → 以降 `git push` だけで済むようになる。

---

## Step 6: 確認

GitHubのリポジトリページをリロードして、ファイルが表示されていればOK！

---

## ブランチ運用（シンプル版）

### 推奨: main + feature ブランチ

```
main ──────●────────●────────●────────
            \      /          \      /
             \    /            \    /
feature/xxx   ●──●        feature/yyy
```

### ルール

| ブランチ | 用途 |
|----------|------|
| `main` | 動作する最新のコード。直接コミットしない。 |
| `feature/機能名` | 新機能開発用。完了したらmainにマージ。 |

### 実際の流れ

```bash
# 1. 新機能開発開始
git checkout -b feature/notification

# 2. 作業してコミット
git add .
git commit -m "feat: 通知機能の基盤実装"

# 3. mainに戻ってマージ
git checkout main
git merge feature/notification

# 4. リモートにプッシュ
git push

# 5. 不要になったブランチを削除
git branch -d feature/notification
```

### なぜこの運用？

- **シンプル**: 個人開発ではこれで十分
- **安全**: mainを直接触らないので壊れにくい
- **学習効果**: チーム開発の基礎が身につく

---

## よく使うGitコマンド

```bash
# 状態確認
git status

# 差分確認
git diff

# コミット履歴
git log --oneline -5

# 直前のコミットを修正（push前のみ）
git commit --amend

# リモートの変更を取得
git pull
```

---

## 次のステップ

1. 上記手順でGitHub公開
2. 機能追加時は `feature/xxx` ブランチで開発
3. 完了したら `main` にマージ

質問があればお気軽に！
