#!/usr/bin/env bash
# 将本分支构建出的 dist/ 发布到 main 分支（GitHub Pages 源）。
# 用法：在 theme-source 分支根目录执行： bash scripts/deploy-gh-pages.sh
set -euo pipefail
SRC="$(cd "$(dirname "$0")/.." && pwd)"
REPO="https://github.com/smallGuDu/smallgudu.github.io.git"
KEEP=(jpg music "smallGuDuの小站")   # 旧站大目录只存在于 main，不在主题源码里

[ -d "$SRC/dist" ] || { echo "先执行 pnpm build"; exit 1; }
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
git clone -q --depth 1 "$REPO" "$TMP/site"
cd "$TMP/site"
for d in "${KEEP[@]}"; do [ -d "$d" ] && mv "$d" "$TMP/keep-$d"; done
find . -mindepth 1 -maxdepth 1 ! -name .git -exec rm -rf {} +
cp -a "$SRC/dist/." .
for d in "${KEEP[@]}"; do [ -d "$TMP/keep-$d" ] && cp -a "$TMP/keep-$d" "$d"; done
git add -A
git commit -q -m "deploy: 更新个人主页 $(date +%F)"
git push -q origin main
echo "已发布到 main"
