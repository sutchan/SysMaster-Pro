# 落地页部署指南

`site/` 是 SysMaster-Pro 的产品落地页：纯 HTML / CSS / JS，零依赖、无构建步骤、无运行时外部 CDN（图标为内联 SVG，中英 i18n 字典内联于 `app.js`），静态文件原样发布。

## 用途（两条，均非 Rust 桌面应用本体）

1. **公开发布页**：由静态托管服务按根目录 `cloudbaserc.json` 部署——`outputDir` / `dist` 均指向 `site`，安装与构建命令为空、原样发布；托管忽略 `crates/`、`src-tauri/` 等工程目录（历史 `src/` 前端目录已删除）。
2. **Tauri 过渡宿主内嵌资源**：`src-tauri/tauri.conf.json` 的 `frontendDist = "../site"` 将本目录作为过渡宿主窗口内嵌页面。桌面应用主线 UI 为 `crates/sm-ui`（Iced），落地页不等于应用界面。

## 本地预览

在仓库根执行（仅需本机 Python，项目零依赖、无 npm / npx 构建步骤）：

```bash
python -m http.server 8080 --directory site   # 浏览器访问 http://localhost:8080
```

## 版本号口径

- 唯一权威源：仓库根 `VERSION`（单行 `X.Y.Z`）；`Cargo.toml [workspace.package].version` 只是消费者，禁止手改。
- 落地页展示位：`index.html` 的 `#versionBadge` 初始文本与 JSON-LD `softwareVersion`、`site/app.js` 的 `APP_VERSION`。
- `scripts/check_version_consistency.mjs` 在 CI 与本地校验各展示位与权威版本一致：`node scripts/check_version_consistency.mjs`（退出码 0 为通过）。切版本时同步更新上述展示位，勿在落地页硬编码与权威源不一致的版本串。

## 设计原型归档

`docs/design/prototype/` 为早期高保真交互原型归档，仅供设计参考，不参与落地页构建与对外部署。

## 发布边界

- 落地页区分「已支持 / 部分可用 / 规划中」能力，不代表已发布安装包；当前主线为开发版本，稳定安装包以 `docs/tasks.md` 门控项为准，落地页不虚构下载产物链接。
- 绑定自定义域名时，按托管平台控制台配置 HTTPS；`og:url` 与 JSON-LD `url` 应与最终对外域名保持一致。
