# SysMaster-Pro 落地页部署指南（腾讯云 EdgeOne Pages）

落地页位于 `site/` 目录，是一个**完全自包含**的静态站点：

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
| 输出目录 | **`site`** |
| 触发分支 | `main`（或你的发布分支） |
| 安装命令 | 留空 |

> **启用 GA4 统计时例外**：需把「构建命令」改为 `node scripts/build-site.mjs --out site_dist`、
> 「输出目录」改为 `site_dist`，否则不会注入统计脚本（`site/` 内的模板只有占位符，没有真实 ID）。

> 当前 `edgeone-pages` 连接器为 disconnected，需在 EO 控制台连接本仓库后按上表配置。
> 沙箱环境无法联网，无法代为执行连接/部署。

## 统计（GA4）配置：衡量 ID 走环境变量，不入库

衡量 ID **只存在于部署环境**，源码与 `site/` 模板内均无真实 ID（模板仅有占位符
`<!-- @GA_SNIPPET@ -->`，由构建脚本替换）。

| 环境 | 配置方式 |
|---|---|
| 本地 | 复制 `.env.example` 为仓库根 `.env`（已 gitignore），填入 `GA_MEASUREMENT_ID=G-XXXXXXXXXX` |
| GitHub Pages | 仓库 Settings → Secrets → Actions → 新增 secret `GA_MEASUREMENT_ID`，`pages.yml` 已接线 |
| EdgeOne Pages | 在项目设置的环境变量中配置同名变量，并启用上文「构建命令 / 输出目录」例外项 |

可选 `GA_ENABLED=0`（或 `false` / `no` / `off`）可显式关闭统计，即使配置了 ID 也不注入。

### 回退与校验行为

- **缺失**（未配置或空值）→ 移除整个统计脚本块，产物为纯自包含页面，构建成功；
- **格式非法**（非 `G-` + 4~20 位大写字母数字）→ 同样回退为不注入，并打印原因；
- 上述两种情况加 `--strict` 时退出码 `1`，便于把「配置就绪」变成 CI 硬门禁；
- 构建脚本会扫描 `site/` 源码，发现硬编码衡量 ID 即失败（可用 `--allow-hardcoded` 放行），
  确保 ID 不会绕过环境变量回流进版本库。

本地验证命令：

```bash
node scripts/build-site.mjs                 # 产物 site_dist/
node scripts/build-site.mjs --strict        # 配置缺失/非法则失败
```

## 缓存与响应头

仓库中**没有** `site/_headers` 文件（历史文档曾称已附带，实际未入库，且根 `.gitignore` 的
`_*` 规则会忽略以下划线开头的文件）。因此响应头与缓存策略需在平台侧配置：
建议 JS/CSS 设 `max-age=3600`，`index.html` 设 `no-cache`；发版后若需即时生效，
可在 `index.html` 引用处追加查询参数（如 `app.js?v=1.8.144`）。
如需启用 CSP，注意必须放行 `https://www.googletagmanager.com`（script-src）
与 `https://www.google-analytics.com`（connect-src / img-src），否则统计会被拦截。


## 上线后需手动补的项（非阻塞）

1. **替换 og:url / JSON-LD url**：`index.html` 当前指向 `https://github.com/sutchan/SysMaster-Pro`。
   部署到 EO 后，请把 `og:url`（第 11 行）与 `<script type="application/ld+json">` 里的 `"url"`（第 24 行）
   改为你的 EO 域名，避免分享卡片 SEO 权重指向 GitHub。
2. **版本号同步**：落地页版本号需与 `pubspec.yaml` 对齐，共三处——`index.html` 的 JSON-LD
   `softwareVersion`、页面版本徽章 `versionBadge`，以及 `app.js` 的 `APP_VERSION`。
   后续发版请同步更新这三处。
3. **自定义域名 + SSL**：EO 可自动签发，按需绑定。

## 本地预览

```bash
# 任选其一在 site/ 目录起静态服务器
python -m http.server 8080       # 然后访问 http://localhost:8080
npx serve .
```
