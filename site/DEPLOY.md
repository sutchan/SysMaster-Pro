# 落地页部署指南（GitHub Pages）

`site/` 是 SysMaster-Pro 的产品落地页，**主部署通道为 GitHub Pages**，由 `.github/workflows/pages.yml` 自动完成，无需手工操作。

## 页面构成

- `index.html` / `styles.css` / `app.js` 均为本地文件，无 CDN、无 fetch、无构建步骤
- 图标为内联 SVG，中英 i18n 字典内联（`app.js`），**离线可用**
- 资源引用均为相对路径（`styles.css`、`app.js`），子路径部署同样可用

> 例外：配置 GA4 后会注入 `googletagmanager` 外链统计脚本（见下文「统计配置」）。

## 一次性前置条件

1. 仓库 **Settings → Pages → Build and deployment → Source** 选择 **"GitHub Actions"**
2. 无需其他设置，本地也不需要任何配置

完成后，推送到 `main` 即自动部署。

## 自动部署的触发条件

`pages.yml` 仅在以下路径变更时运行，避免无关提交触发重复部署：

| 路径 | 原因 |
|---|---|
| `site/**` | 页面本体变更 |
| `scripts/build-site.mjs` | 构建与注入脚本变更 |
| `scripts/site-analytics-config.mjs` | 统计配置逻辑变更 |
| `.env.example` | 配置样例变更 |
| `.github/workflows/pages.yml` | 部署流程自身变更 |

也可用 **workflow_dispatch** 手动触发（Actions 面板 → Deploy Landing Page → Run workflow）。

> 并发策略：`group: pages` + `cancel-in-progress: false` —— 部署排队执行，不会因新提交而中断正在进行的部署，避免线上处于半更新状态。

## 统计（GA4）配置：衡量 ID 走 Secret，不入库

衡量 ID **只存在于部署环境**，源码与 `site/` 模板内均无真实 ID（模板仅有占位符
`<!-- @GA_SNIPPET@ -->`，由构建脚本替换）。

线上通过 GitHub Secret 注入：**Settings → Secrets and variables → Actions → New repository secret**，
名称 `GA_MEASUREMENT_ID`，值为 `G-XXXXXXXXXX`（GA4 衡量 ID）。`pages.yml` 已接线。

| 环境 | 配置方式 |
|---|---|
| 本地验证 | 复制 `.env.example` 为仓库根 `.env`（已 gitignore），填入 `GA_MEASUREMENT_ID=G-XXXXXXXXXX` |
| GitHub Pages | 仓库 Settings → Secrets and variables → Actions → 新增 secret `GA_MEASUREMENT_ID` |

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
`_*` 规则会忽略以下划线开头的文件）。**GitHub Pages 同样不读取 `_headers`**，
因此响应头与缓存策略需在平台侧或经 CDN 实现；常规做法是发版后手动给引用追加版本查询参数，
触发客户端刷新（如 `app.js?v=1.8.153`）。
如需启用 CSP，注意必须放行 `https://www.googletagmanager.com`（script-src）
与 `https://www.google-analytics.com`（connect-src / img-src），否则统计会被拦截。


## 上线后需手动补的项（非阻塞）

1. **替换 og:url / JSON-LD url**：`index.html` 当前指向 `https://github.com/sutchan/SysMaster-Pro`。
   部署到 GitHub Pages 后，请把 `og:url`（第 11 行）与 `<script type="application/ld+json">` 里的
   `"url"`（第 24 行）改为你的 Pages 域名（如 `https://<user>.github.io/SysMaster-Pro/`），
   避免分享卡片 SEO 权重指向仓库页。
2. **版本号同步**：落地页三处版本号（`index.html` 的 JSON-LD `softwareVersion`、版本徽章
   `#versionBadge`、`app.js` 的 `APP_VERSION`）需与 `pubspec.yaml` 对齐。
   **这三处已纳入 `scripts/check_version_consistency.mjs` 的 13 个检查项**，发版时由 CI 门禁强制校验。
3. **自定义域名 + HTTPS**：Settings → Pages → Custom domain 设置，证书由平台自动签发。

## 本地预览

```bash
# 任选其一在 site/ 目录起静态服务器
python -m http.server 8080       # 然后访问 http://localhost:8080
npx serve .
```

## 备选：开发期联调服务器（非部署通道）

仓库根 `src/` 为 Tauri 桌面前端（React/TS），经 Tauri invoke 调用 `crates/`（Rust）实现真实系统采集；
`docs/design/prototype/` 为已归档的高保真交互原型，M-24 后不再随仓库根预览服务器托管（原 `server/` 已移除）。

它**不是生产部署通道**，不要用于对外服务。
