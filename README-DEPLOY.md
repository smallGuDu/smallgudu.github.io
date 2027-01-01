# Soliar 小站（imsyy/home）

个人主页源码，来自开源项目 [imsyy/home](https://github.com/imsyy/home)（MIT），只改了配置和少量样式。

## 本地开发

```bash
pnpm install
pnpm dev      # 本地预览
pnpm build    # 构建到 dist/
```

配置在 `.env`（站点名/简介/音乐接口等）、`src/assets/siteLinks.json`（网站卡片）、
`src/assets/socialLinks.json`（社交图标）。

- 头像/名字：`VITE_SITE_MAIN_LOGO` + `VITE_SITE_AUTHOR`（头像旁显示 Soliar）
- 音乐：`VITE_SONG_API` + `VITE_SONG_ID`（网易云歌单 ID）
- 改完记得把 `dist/` 发布到 `main` 分支

## 发布到 GitHub Pages

`main` 分支是构建产物（Pages legacy 源），旧站子页面（`game/`、`musicdownload.html`、
`smallGuDuの小站/`、`jpg/`、`music/` 等）只存在于 `main`。

发布脚本思路：把 `dist/` 覆盖到 `main` 根目录，但保留这些旧目录、`CNAME`、`.nojekyll`。

## 其他分支

- `legacy-site`：最早的旧站备份
- `firefly-blog`：之前的 Firefly 博客版本
- `theme-source`：Firefly 博客主题源码
- `main`：当前线上（本项目的构建产物）
