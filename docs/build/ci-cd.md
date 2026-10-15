# CI/CD 架构与流水线说明

> 适用版本：v1.8.166 | 最后更新：2026-10-15
> 覆盖文件：`.github/workflows/build.yml`、`release.yml`、`pages.yml`、`scripts/*.mjs`、`scripts/*.dart`

> **🟢 Rust 重构（2026-10-15 启动）**：项目正全面转用 **Rust + Tauri 2 + React/TS** 一次性重写（R-13）。本文描述 **v1.8.x（Flutter/Dart）主线**，在重构完成（v2.0，[tasks.md §0](../tasks.md) M-24）前仍有效；v2.0 切换后按 Rust 工序收口。

## Rust/Tauri CI 切换（M-22/M-24，进行中）

- `build.yml` 将由 `flutter analyze/test/build` 切为：
  `cargo fmt --check` + `cargo clippy --workspace -- -D warnings` + `cargo test --workspace` + `pnpm typecheck` + `pnpm test` + `cargo tauri build`。
- `release.yml` 校验 tag 与 `Cargo.toml`/`tauri.conf.json` 版本一致性（替代 `pubspec.yaml`），
  产物改为 **MSI/NSIS 安装包 + SHA256**。
- 新增 `cargo deny` 依赖审计。
- 原有三条流水线（build / release / pages）结构不变，仅替换工序与产物。

## 1. 项目架构速览

| 维度 | 现状 |
|---|---|
| 类型 | Flutter Windows 桌面应用（**非** Web / 移动端，仓库虽含 `web/` 但非发布目标） |
| 技术栈 | Flutter 3.38.5 / Dart 3（`pubspec.yaml` 约束 `>=3.0.0 <4.0.0`），SDK 固定走 `subosito/flutter-action@v2` |
| 依赖 | `provider`、`fl_chart`、`window_manager`、`path_provider`、`crypto`、`intl`、`uuid` |
| 平台能力 | 通过 `Process.run` 调 PowerShell（`Get-CimInstance` / `Get-Counter` / `typeperf`）采集系统指标，**强依赖 Windows** |
| 本地化 | 无 gen-l10n：`lib/l10n/` 已于 v1.8.145 移除（无 `.arb` 真源、应用层零引用），界面文案为中文硬编码；CI 无 `flutter gen-l10n` 步骤 |
| 构建产物 | `build/windows/x64/runner/Release/`（`sysmaster_pro.exe` + `flutter_windows.dll` + `data/`） |
| 静态站点 | `site/` 自包含落地页（无 CDN、无 fetch、无构建），主部署通道腾讯云 EdgeOne Pages |
| 质量门禁 | `scripts/check_version_consistency.mjs`（版本 5 处展示位一致）、`check_large_files.mjs`（300 行预警）、`check_duplicate_types.dart`（跨文件重名护栏） |

### 关键约束（写流水线前必须知道）

1. **Windows-only**：所有与采集层相关的构建和测试必须在 `windows-latest` 上跑；`ubuntu-latest` 仅用于 Pages 部署（纯静态文件搬运）。
2. **`.gitignore` 陷阱**：根规则含 `*.mjs`，靠 `!scripts/*.mjs` 例外放行门禁脚本；新增 `scripts/` 下脚本无需改忽略规则，但**若放到其他目录会被静默忽略**，导致 CI 报 `MODULE_NOT_FOUND`（v1.8.137 已踩）。
3. **版本真源**是 `pubspec.yaml` 的 `version`，5 处展示位（README 徽章/页脚、CHANGELOG 顶部小节、关于页 `_appVersion`、原型 `APP_VERSION`）必须同步。
4. **无 `dart format` 门禁**：CI 不校验格式，80 字符 warning 不阻断；但 `flutter analyze` 会拦住 error/lint。
5. **无代码签名**：产出的 exe 未签名，Windows SmartScreen 会提示，需在 Release 说明中告知用户。

## 2. 工作流矩阵

| 工作流 | 文件 | 触发 | Runner | 主要动作 | 产物 / 结果 |
|---|---|---|---|---|---|
| **Windows Build** | `build.yml` | push `main`/`develop`、PR → `main` | windows-latest | pub get → analyze → 版本一致性 → 大文件监控 → 重名护栏（非阻断）→ `flutter test` → `flutter build windows --release` | Actions Artifact：`SysMaster-Pro-<ver>-windows-x64` |
| **Release** | `release.yml` | push tag `v*.*.*`、手动 dispatch | windows-latest | 校验 tag≡pubspec 版本 → 完整门禁 → 构建 → 打包 zip + SHA256 → 抽取 CHANGELOG notes → 发布 | GitHub Release（zip + `.sha256`） |
| **Deploy Landing Page** | `pages.yml` | push `main` 且 `site/**` 变更、手动 dispatch | ubuntu-latest | 自包含性检查 → `.nojekyll` → 上传 Pages artifact → 部署 | GitHub Pages 站点（备用通道） |

### 2.1 build.yml（持续集成）

- **并发控制**：同 ref 的新 push 自动取消在跑的 run，节省 Windows runner 时长。
- **门禁顺序**：`flutter analyze` 为首个代码门禁。**当前无 `flutter gen-l10n` 步骤**——`lib/l10n/` 已移除、应用层零引用 `AppLocalizations`（v1.8.145）；若将来重新接入 i18n，须在 analyze 之前补该步骤，否则会报一片 `undefined_identifier`。
- **重名护栏**设为 `continue-on-error: true`：历史上存在 5 组 split-brain 重复类型（`OptimizationSuggestion`/`LogLevel`/`LogEntry`/`MemoryUsage`/`MemoryCleanupResult`）在白名单内，收敛前不阻断合并，但结果在 Actions 面板可见。
- **产物命名**：`{产品名}-{版本}-{平台}-{架构}`，版本由 PowerShell 从 `pubspec.yaml` 提取，避免硬编码。

### 2.2 release.yml（持续交付 / 发布）

设计要点：

- **版本强校验**：tag 与 `pubspec.yaml` 的版本必须逐一字符相等，否则直接失败——防止「tag v1.8.138 但产物是 1.8.137」。
- **自带完整门禁**：tag 推送不会触发 `build.yml`（该工作流只过滤 `branches`，不过滤 `tags`），所以 release 内部重跑 analyze + test，避免发布未验证代码。
- **打包**：staging 到 `build/dist/SysMaster-Pro-<ver>-windows-x64/` 再压缩，解压后是单文件夹；优先用 7-Zip（`-mx=9`），缺失时回退 `Compress-Archive`。
- **产物自检**：校验 `sysmaster_pro.exe` 存在、zip ≥ 1MB，防止「构建静默失败仍发出空包」。
- **校验和**：生成 `<zip>.sha256`，便于用户验真。
- **发布说明**：`scripts/extract_release_notes.mjs <version>` 从 CHANGELOG 抽取对应小节；找不到时生成带 ⚠️ 的降级说明并继续发布（不阻断），事后补写 CHANGELOG 即可。
- **预发布判定**：版本号含 `-`（如 `1.9.0-beta.1`）自动标记 `prerelease`。

### 2.3 pages.yml（落地页部署）

- 主通道仍是 EdgeOne Pages（输出目录 `site`、无构建命令，见 `site/DEPLOY.md`）；本工作流提供 GitHub 原生备用通道，**需先在 Settings → Pages 把 Source 切到 "GitHub Actions"**：path 过滤只在白名单内，避免无关提交浪费 Pages 配额。
- `.nojekyll` 必须存在：Jekyll 会剥离 `_headers` 等下划线开头文件（那是 EO/Netlify 风格的安全响应头配置）。
- 权限最小化：`contents: read` + `pages: write` + `id-token: write`。

## 3. 发布操作手册（SOP）

```bash
# 1. 同步 5 处版本展示位（真源：pubspec.yaml）
node scripts/check_version_consistency.mjs     # 本地先跑，应输出一致

# 2. 提交并推送
git add -A && git commit -m "chore: bump version to 1.8.138"
git push origin main

# 3. 等 main 的 build.yml 转绿后打 tag（tag 名 = v + pubspec 版本）
git tag v1.8.138
git push origin v1.8.138

# 4. Actions → Release 工作流完成后，到 Releases 页面检查：
#    - 附件：SysMaster-Pro-1.8.138-windows-x64.zip + .sha256
#    - 正文：来自 CHANGELOG 的该版本小节
```

手动发布（不打 tag）：Actions → Release → Run workflow → 填 `tag`（如 `v1.8.138`），仍需与 `pubspec.yaml` 一致。

回滚：GitHub Release 页面直接删除该 Release 或取消 `Latest` 标记；zip 仅存在于 Release 附件，删除即下线。

## 4. 权限与 Secrets

| 项 | 来源 | 说明 |
|---|---|---|
| `GITHUB_TOKEN` | 自动注入 | Release 工作流显式传入 `softprops/action-gh-release`，需要 `contents: write` |
| Pages 部署 | 自动注入 | 依赖 `pages: write` + `id-token: write`，无需配置 secrets |
| 代码签名证书 | 未接入 | 若后续加签名，需新增 `CERT_BASE64` / `CERT_PASSWORD` secrets，并在打包后调 `signtool` |

仓库需确认：Settings → Actions → General → Workflow permissions 选 **Read and write**（否则 `contents: write` 不生效，Release 会 403）。

## 5. 故障排查

| 症状 | 根因 | 处理 |
|---|---|---|
| `MODULE_NOT_FOUND: scripts/check_version_consistency.mjs` | `.gitignore` 吞掉 `scripts/` | 已修复（v1.8.137）：移除 `scripts/` 忽略 + `!scripts/*.mjs`；新脚本放 `scripts/` 下 |
| Release 报「标签与 pubspec 版本不一致」 | 先打 tag 后改版本（或反之） | 先 bump 版本并合入 main，再打同名 tag |
| Release 附件为空 / 无 zip | 打包路径或通配符问题 | 检查 `build\dist\*.zip`；工作流在 exe 缺失时已显式抛错 |
| Pages 部署后 `_headers` 丢失 | Jekyll 剥离下划线文件 | 工作流已 `touch site/.nojekyll` |
| Pages 工作流显示成功但站点 404 | 仓库 Pages Source 未切到 GitHub Actions | Settings → Pages → Source 选 "GitHub Actions" |
| Windows runner 上 CIM 采集测试失败 | 沙箱无 WMI 提供程序 | 采集层测试应可跳过或 mock；不要在 CI 断言真实硬件数值 |

## 6. 后续增强建议（按性价比）

1. **构建缓存**：已开 `flutter-action` 的 `cache: true`；可进一步缓存 `build\windows` 中间产物（收益有限，Windows 全量构建约 3–5 分钟）。
2. **产物签名**：接入 Azure Trusted Signing 或自签证书，消除 SmartScreen 拦截（对桌面分发体验提升最大）。
3. **自动 bump + 打 tag**：加 `release-please` 或自建脚本，从 Conventional Commits 生成 CHANGELOG 并开 PR，减少手工同步 5 处版本位的出错面。
4. **测试覆盖率门禁**：`flutter test --coverage` + 阈值校验（当前 widget/screen 测试为 0，见 `docs/development/development-tasks.md` T-08/T-09）。
5. **winget / Scoop 分发**：Release 发布后自动向 `winget-pkgs` 提 PR，形成完整的桌面软件分发闭环。
