# 主题源码分支说明

- 本分支是 [Firefly](https://github.com/CuteLeaf/Firefly)（MIT）主题源码，站点配置在 `src/config/`。
- `main` 分支是构建产物（GitHub Pages 的 legacy 源，根目录静态文件）。
- 本地构建：`pnpm install && pnpm build`，产物在 `dist/`。
- 发布：`bash scripts/deploy-gh-pages.sh`。
- 旧站大目录 `jpg/`、`music/`、`smallGuDuの小站/` 只存在于 `main`，本分支不含。
- 旧站完整备份在 `legacy-site` 分支。
