# SysMaster-Pro 落地页部署指南（腾讯云 EdgeOne Pages）

落地页位于 `landing/` 目录，是一个**完全自包含**的静态站点：

- `index.html` / `styles.css` / `app.js` 均为本地文件，无 CDN、无 fetch、无构建步骤；
- 图标为内联 SVG，中英 i18n 字典内联（`app.js`），离线可用；
- 资源引用均为相对路径（`styles.css`、`app.js`），根目录部署即可。

## ⚠️ 致命配置陷阱（不处理 = 空白页 / 构建失败）

仓库根目录是 Flutter 项目（`pubspec.yaml` + `lib/` + `windows/` + `web/index.html`）。
EdgeOne Pages 的框架自动探测**会误判为 Flutter**，并尝试 `flutter pub get && flutter build web`，
在 EO 构建环境失败，或把 `web/` 当产物发出（线上变成 Flutter web 壳/空白页）。

**必须在 EO 控制台显式配置：**

| 配置项 | 值 |
|---|---|
| 框架 | **纯静态 / 无框架**（不要选 Flutter） |
| 构建命令 | **留空** |
| 输出目录 | **`landing`** |
| 触发分支 | `main`（或你的发布分支） |
| 安装命令 | 留空 |

> 当前 `edgeone-pages` 连接器为 disconnected，需在 EO 控制台连接本仓库后按上表配置。
> 沙箱环境无法联网，无法代为执行连接/部署。

## 已附带的部署增强文件

- `landing/_headers`：安全响应头（CSP / X-Content-Type-Options / Referrer-Policy / X-Frame-Options）+ 缓存策略。
  EdgeOne Pages 支持 Netlify 风格 `_headers`，部署时自动生效。
- 资源缓存：JS/CSS 设 `max-age=3600`，`index.html` 设 `no-cache`。发版后若需即时生效，
  可在 `index.html` 引用处追加查询参数（如 `app.js?v=1.8.32`）。

## 上线后需手动补的项（非阻塞）

1. **替换 og:url / JSON-LD url**：`index.html` 当前指向 `https://github.com/sutchan/SysMaster-Pro`。
   部署到 EO 后，请把 `og:url`（第 11 行）与 `<script type="application/ld+json">` 里的 `"url"`（第 24 行）
   改为你的 EO 域名，避免分享卡片 SEO 权重指向 GitHub。
2. **版本号同步**：落地页版本号已与 `pubspec.yaml` 对齐为 `1.8.32`
   （`index.html` 第 22、76 行 + `app.js` 第 13 行）。后续发版请同步更新这三处。
3. **自定义域名 + SSL**：EO 可自动签发，按需绑定。

## 本地预览

```bash
# 任选其一在 landing/ 目录起静态服务器
python -m http.server 8080       # 然后访问 http://localhost:8080
npx serve .
```
