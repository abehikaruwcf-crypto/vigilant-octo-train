# GitHub 移行・複数PC開発ガイド

このドキュメントでは、ローカルプロジェクトを GitHub で管理し、複数PCから開発するための手順をまとめています。

---

## 1. 実行手順

### 1-1. このリポジトリで実施済み

- [x] Git リポジトリの初期化（`git init`）
- [x] `.gitignore` の作成（node_modules, .env, dist, build, OS ファイルなど）
- [x] 初回コミット（`initial commit`）

### 1-2. あなたが行うこと

1. **GitHub で新規リポジトリを作成**（下記「4. GitHub に新規リポジトリを作る手順」を参照）
2. **リモートを追加してプッシュ**（下記「2. コマンド一覧」の「GitHub 接続」を実行）
3. **別PCでは clone**（下記「7. 別PCで開発する手順」を参照）

---

## 2. コマンド一覧

### 初回セットアップ（すでに実行済みの場合は不要）

```bash
git init
git add .
git commit -m "initial commit"
```

### GitHub 接続（リポジトリ作成後に実行）

```bash
git remote add origin <REPOSITORY_URL>
git branch -M main
git push -u origin main
```

- `<REPOSITORY_URL>` の例: `https://github.com/あなたのユーザー名/リポジトリ名.git` または `git@github.com:あなたのユーザー名/リポジトリ名.git`

### 日常の開発フロー

```bash
# 変更を確認
git status

# 変更をステージ
git add .
# または特定ファイルのみ
git add path/to/file

# コミット
git commit -m "feat: 〇〇を追加"

# プッシュ（main の場合）
git push origin main

# 最新を取得（他PCで更新した場合）
git pull origin main
```

---

## 3. 推奨フォルダ構造

将来の VPS デプロイ・自動化を見据えた構成例です。

```
プロジェクトルート/
├── .git/
├── .gitignore
├── .env.example          # 必要な環境変数のサンプル（値は空でOK）
├── README.md
├── GITHUB_SETUP.md       # このファイル
│
├── src/                  # ソースコード
│   ├── index.js          # または app.ts, main.py など
│   └── ...
│
├── scripts/              # 自動化・デプロイ用スクリプト
│   ├── deploy.sh         # VPS デプロイ用
│   ├── backup.sh         # バックアップ
│   └── setup-env.sh      # 初回環境構築
│
├── dist/                 # ビルド出力（.gitignore 済み）
├── build/
├── node_modules/         # 依存（.gitignore 済み）
│
├── package.json          # Node の場合
├── Dockerfile            # コンテナデプロイする場合
└── docker-compose.yml    # ローカル／VPS 両方で使う場合
```

- **`.env`** はリポジトリに含めず、各PC・VPS で `.env.example` をコピーして `.env` を作成する運用にすると安全です。

---

## 4. GitHub に新規リポジトリを作る手順

1. [GitHub](https://github.com) にログイン
2. 右上 **+** → **New repository**
3. 設定例:
   - **Repository name**: 任意（例: `my-project`）
   - **Description**: 任意
   - **Public** または **Private** を選択
   - **Add a README file** は **チェックしない**（既にローカルに README があるため）
   - **Add .gitignore** も **不要**（既にローカルにあるため）
4. **Create repository** をクリック
5. 表示された **Repository URL** をコピー（HTTPS または SSH）
6. 次のコマンドで接続・プッシュ:

   ```bash
   git remote add origin <コピーしたURL>
   git branch -M main
   git push -u origin main
   ```

---

## 5. Cursor 開発環境の設定

### 推奨拡張機能

- **Git 関連**: GitLens または Cursor 標準の Git 機能
- **フォーマット**: Prettier - Code formatter
- **リンター**: ESLint

### 推奨設定（settings.json）

Cursor の設定で以下を有効にすると、保存時に自動フォーマット・リンターが動きやすくなります。

```json
{
  "editor.formatOnSave": true,
  "editor.defaultFormatter": "esbenp.prettier-vscode",
  "editor.codeActionsOnSave": {
    "source.fixAll.eslint": "explicit"
  },
  "eslint.validate": ["javascript", "typescript", "javascriptreact", "typescriptreact"]
}
```

### プロジェクトで Prettier / ESLint を使う場合

- **Prettier**: ルートに `.prettierrc` と `.prettierignore` を置く
- **ESLint**: `package.json` の `devDependencies` に `eslint` を入れ、`npx eslint --init` で設定生成、または `.eslintrc.js` を手動で作成

これらはリポジトリに含めておくと、**別PCでも同じコードスタイル・ルール**で開発できます。

---

## 6. 別PCで開発する手順

### 初回（そのPCで初めてこのプロジェクトを触る場合）

```bash
git clone <REPOSITORY_URL>
cd リポジトリ名
```

- 依存関係がある場合（Node など）:
  ```bash
  npm install
  # または yarn install / pnpm install
  ```
- 環境変数が必要な場合:
  ```bash
  cp .env.example .env
  # .env を編集して値を設定
  ```

### 2台目以降のPCで「最新の状態」で作業する場合

```bash
git pull origin main
```

### 作業後に GitHub に反映する場合

```bash
git add .
git commit -m "メッセージ"
git push origin main
```

---

## 7. 将来的な拡張（VPS・自動化）

### VPS で実行する場合

- **構成案**:
  - アプリ: `src/` をビルドして `dist/` や `build/` をサーバに配置
  - 環境変数: VPS 上で `.env` を用意（Git には含めない）
  - デプロイ方法:
    - **手動**: `scripts/deploy.sh` で `rsync` や `scp` で転送
    - **CI/CD**: GitHub Actions で `main` プッシュ時にビルド → VPS へデプロイ

### 自動化スクリプトの配置

- `scripts/deploy.sh`: ビルド → 転送 → サービス再起動
- `scripts/setup-env.sh`: 新規サーバ／新PC用の環境構築（Node インストール、`.env` の雛形作成など）
- `.github/workflows/deploy.yml`: GitHub Actions でデプロイやテストを自動実行

このように **スクリプトとワークフローをリポジトリ内に置いておく** と、複数PC・VPS で同じ手順を再現しやすくなります。

---

## クイックリファレンス

| 目的               | コマンド |
|--------------------|----------|
| 初回セットアップ   | `git init` → `git add .` → `git commit -m "initial commit"` |
| GitHub に接続      | `git remote add origin <URL>` → `git push -u origin main` |
| 別PCで取得         | `git clone <REPOSITORY_URL>` |
| 最新を取得         | `git pull origin main` |
| 変更を送信         | `git add .` → `git commit -m "メッセージ"` → `git push origin main` |
