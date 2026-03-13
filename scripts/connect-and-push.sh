#!/bin/bash
# GitHub リポジトリに接続してプッシュするスクリプト
# 使い方: ./scripts/connect-and-push.sh <REPOSITORY_URL>
# 例: ./scripts/connect-and-push.sh https://github.com/username/repo.git

set -e
REPOSITORY_URL="${1:-$REPOSITORY_URL}"

if [ -z "$REPOSITORY_URL" ]; then
  echo "Usage: $0 <REPOSITORY_URL>"
  echo "  または: REPOSITORY_URL=<URL> $0"
  echo "例: $0 https://github.com/あなたのユーザー名/リポジトリ名.git"
  exit 1
fi

cd "$(dirname "$0")/.."
git remote remove origin 2>/dev/null || true
git remote add origin "$REPOSITORY_URL"
git branch -M main
git push -u origin main
echo "Done. リモート: origin -> $REPOSITORY_URL"
