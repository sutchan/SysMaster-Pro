# CI/CD 架构与流水线说明

> 适用版本：v1.8.156 | 最后更新：2026-10-07
> 覆盖文件：`.github/workflows/build.yml`、`release.yml`、`pages.yml`、`scripts/*.mjs`
>
> ⚠️ **本文件已于 v1.8.156 全量重写**。上一版停留在 v1.8.138，其中**版本展示位数量、l10n、
> 大文件阈值、重名护栏、产物策略五处描述与实际 CI 全部不符**。下述内容均经 2026-10-07 实测核对。

## 1. 项目架构速览

| 维度 | 现状 |
|---|---|
| 类型 | Flutter Windows 桌面应用（**非** Web / 移动端，仓库虽含 `web/` 但非发布目标） |
| 技术栈 | Flutter 3.38.5 / Dart 3（`pubspec.yaml` 约束 `>=3.0.0 <4.0.0`），SDK 固定走 `subosito/flutter-action@v2` |
| 依赖 | `provider`、`fl_chart`、`window_manager`、`path_provider`、`crypto`、`intl`、`uuid` |
| 平台能力 | 通过 `Process.run` 调 PowerShell（`Get-CimInstance` / `Get-Counter` / `typeperf`）采集系统指标，**强依赖 Windows** |
| 本地化 | **已移除**（v1.8.145 移除伪国际化）。`pubspec.yaml` 无 `generate:`、无 `l10n.yaml`、`lib/l10n/` 目录不存在。**CI 不需要也不执行 `flutter gen-l10n`** |
| 构建产物 | `build/windows/x64/runner/Release/`（`sysmaster_pro.exe` + `flutter_windows.dll` + `data/`） |
| 静态站点 | `site/` 自包含落地页（无 CDN、无 fetch、无构建）。**GitHub Pages 为主通道**（`pages.yml` 在 `site/**` 变更时自动部署） |
| 质量门禁 | `check_version_consistency.mjs`（**13 处**版本展示位一致）、`check_large_files.mjs`（**200 行**阈值，**恒exit 0仅告警**） |

### 关键约束（写流水线前必须知道）

1. **Windows-only**：所有与采集层相关的构建和测试必须在 `windows-latest` 上跑；`ubuntu-latest` 仅用于 Pages 部署（纯静态文件搬运）。
2. **`.gitignore` 陷阱**：根规则含 `*.mjs`，靠 `!scripts/*.mjs` 例外放行门禁脚本。**负向规则 `!scripts/*.mjs` 必须排在 `*.mjs` 之后，且需先解除父目录忽略才生效**。新增 `scripts/` 下脚本若放到其他目录会被静默忽略 → CI 报 `MODULE_NOT_FOUND`（v1.8.137 已踩）。
   - **识别信号**：`git ls-files scripts/` 为空但 `git status` clean ⇒ 说明是被 ignore 而非 untracked。
3. **版本真源**是 `pubspec.yaml` 的 `version`，**13 处展示位**必须同步（清单见 §1.1）。批量替换须**白名单文件 + 显式排除历史记录**（CHANGELOG 旧小节）。
4. **无 `dart format` 门禁**：CI 不校验格式，80 字符 warning 不阻断。`flutter analyze` **不加** `--fatal-infos` / `--fatal-warnings`，故 info/warning 级诊断同样不阻断。
5. **无 `flutter gen-l10n` 步骤**：l10n 已整体移除，若看到旧文档提到该步骤，一律以本文件为准。
6. **无代码签名**：产出的 exe 未签名，Windows SmartScreen 会提示，需在 Release 说明中告知用户。

### 1.1 版本一致性门禁的 13 个校验位

`scripts/check_version_consistency.mjs` 对每个文件收集**全部**匹配后去重比对
（因此同一文件多处硬编码也能查出）：

| # | 文件 | 位置说明 |
| :-- | :--- | :--- |
| 1 | `pubspec.yaml` | `version`（**真源**） |
| 2 | `README.md` | 徽章 |
| 3 | `README.md` | 页脚版本 |
| 4 | `CHANGELOG.md` | 顶部小节 |
| 5 | `lib/screens/about_screen.dart` | `_appVersion` |
| 6 | `lib/main.dart` | `appVersion:` |
| 7 | `prototype/js/app.js` | `APP_VERSION` |
| 8 | `prototype/prototype.html` | `<title>` |
| 9 | `prototype/prototype.html` | `appVersionBadge` |
| 10 | `prototype/prototype.html` | `appVersionFooter` |
| 11 | `prototype/prototype.html` | 页脚徽章 |
| 12 | `prototype/wireframes.html` | 徽章 |
| 13 | `site/index.html` | `softwareVersion` + `versionBadge` |
| 14 | `site/app.js` | `APP_VERSION` |
| 15 | `package.json` | `version` |
| 16 | `package-lock.json` | 根包 `version`（两处） |

> `package.json` / `package-lock.json` 与 App 版本同值是**刻意耦合**（站点构建脚本读取该版本渲染落地页），勿删。
> 脚本输出示例：`版本一致性校验通过：13 个检查项的全部展示位均为 v1.8.156`。

## 2. 工作流矩阵

| 工作流 | 文件 | 触发 | Runner | 主要动作 | 产物 / 结果 |
|---|---|---|---|---|---|
| **Windows Build** | `build.yml` | push `main`、PR → `main`/`dev` | windows-latest |版本门禁 → 大文件监控 → `flutter analyze` → `flutter test` → `flutter build windows --release` | **不上传 artifact**（见 2.1） |
| **Release** | `release.yml` | push tag `v*.*.*`、手动 dispatch | windows-latest | 校验 tag≡pubspec 版本 → 完整门禁 → 构建 → 打包 zip + SHA256 → 抽取 CHANGELOG notes → 发布 | GitHub Release（zip + `.sha256`） |
| **Deploy Landing Page** | `pages.yml` | push 且 `site/**` 变更、手动 dispatch | ubuntu-latest | `.nojekyll` → 上传 Pages artifact → 部署 | GitHub Pages 站点（**落地页主通道**） |

### 2.1 build.yml（持续集成）

- **并发控制**：以 `ci-${{ github.workflow }}-${{ github.event.pull_request.head.sha || github.sha }}`
  分组并 `cancel-in-progress: true`。
  **关键点**：必须用**提交 SHA** 而非 ref——push 的 ref 是 `refs/heads/<branch>`，
  PR 的 ref 是 `refs/pull/<n>/merge`，两者恒不相同，用 ref 分组**永远不会互相取消**。
  PR 合并时（merge commit ≠ PR head.sha）仍会各跑一次，属预期行为。
- **分支名以远程实际存在者为准**：远程分支为 `dev`（**无 develop**），写 `develop` 会导致 dev 的 PR 完全不触发。
- **门禁顺序**：先跑秒级 Node 脚本门禁（快速失败），再跑耗时较长的 analyze 与 test。
- **产物策略**：CI **只验证「能编译通过」，不上传 artifact**。正式安装包由 `release.yml` 在打 tag 时统一产出。
  早期版本每次 push/PR 都上传完整 Release 运行时目录（含运行时 DLL，数十 MB），既与 release 产物重复又显著拖慢运行，故移除。
- **无重名护栏**：`scripts/check_duplicate_types.dart`、`lib/utils/duplicate_type_scanner.dart`、
  `test/check_duplicate_types_test.dart` 三个文件在 HEAD 与工作区**均不存在**（删除提交 `c469e64`）。
  `.gitignore` 注释与 `docs/code_review/duplicate-type-detection-test-plan.md` 仍在引用它们，
  但 **CI 从未真正跑过该护栏**。引用「已有护栏」前务必先 `git ls-files` 确认。

### 2.2 release.yml（持续交付 / 发布）

- **版本强校验**：tag 与 `pubspec.yaml` 的版本必须逐一字符相等，否则直接失败——防止「tag v1.8.156 但产物是 1.8.155」。
- **自带完整门禁**：tag 推送**不触发** `build.yml`（该工作流只过滤 `branches`，不过滤 `tags`），所以 release 内部重跑 analyze + test，避免发布未验证代码。
- **打包**：staging 到 `build/dist/SysMaster-Pro-<ver>-windows-x64/` 再压缩，解压后是单文件夹；优先用 7-Zip（`-mx=9`），缺失时回退 `Compress-Archive`。
- **产物自检**：校验 `sysmaster_pro.exe` 存在、zip ≥ 1MB，防止「构建静默失败仍发出空包」。
- **校验和**：生成 `<zip>.sha256`，便于用户验真。
- **发布说明**：`scripts/extract_release_notes.mjs <version>` 从 CHANGELOG 抽取对应小节；找不到时生成带 ⚠️ 的降级说明并继续发布（不阻断），事后补写 CHANGELOG 即可。
- **预发布判定**：版本号含 `-`（如 `1.9.0-beta.1`）自动标记 `prerelease`。

### 2.3 pages.yml（落地页部署）

- **GitHub Pages 是落地页主通道**（`site/**` 变更即自动部署）。path 过滤只在白名单内，避免无关提交浪费 Pages 配额。
- 首次启用需在 Settings → Pages 把 Source 切到 "GitHub Actions"。
- `.nojekyll` 必须存在：Jekyll 会剥离 `_headers` 等下划线开头文件（安全响应头配置）。
- 权限最小化：`contents: read` + `pages: write` + `id-token: write`。

## 3. 发布操作手册（SOP）

```bash
# 1. 同步 13 处版本展示位（真源：pubspec.yaml）
node scripts/check_version_consistency.mjs     # 本地先跑，应输出一致

# 2. 提交并推送
git add -A && git commit -m "chore: bump version to 1.8.156"
git push origin main

# 3. 等 main 的 build.yml 转绿后打 tag（tag 名 = v + pubspec 版本）
git tag v1.8.156
git push origin v1.8.156

# 4. Actions → Release 工作流完成后，到 Releases 页面检查：
#    - 附件：SysMaster-Pro-1.8.156-windows-x64.zip + .sha256
#    - 正文：来自 CHANGELOG 的该版本小节
```

手动发布（不打 tag）：Actions → Release → Run workflow → 填 `tag`（如 `v1.8.156`），仍需与 `pubspec.yaml` 一致。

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
| 版本门禁报「展示位不一致」但只显示一个文件 | 脚本对每文件收集**全部**匹配后去重；同文件多处硬编码也会命中 | 搜索该文件中所有版本字面量一并修正 |
| Release 报「标签与 pubspec 版本不一致」 | 先打 tag 后改版本（或反之） | 先bump 版本并合入 main，再打同名 tag |
| Release 附件为空 / 无 zip | 打包路径或通配符问题 | 检查 `build\dist\*.zip`；工作流在 exe 缺失时已显式抛错 |
| 大文件门禁「通过」但仓库有超限文件 | `check_large_files.mjs` **恒 exit 0**，仅打印告警 | 属已知设计缺陷；需人工看告警输出或改为阻断 |
| Pages 部署后 `_headers` 丢失 | Jekyll 剥离下划线文件 | 工作流已 `touch site/.nojekyll` |
| Pages 工作流显示成功但站点 404 | 仓库 Pages Source 未切到 GitHub Actions | Settings → Pages → Source 选 "GitHub Actions" |
| Windows runner 上 CIM 采集测试失败 |沙箱无 WMI 提供程序 | 采集层测试应可跳过或 mock；不要在 CI 断言真实硬件数值 |

## 6. 后续增强建议（按性价比）

1. **让大文件门禁真正阻断**：`check_large_files.mjs` 目前恒 exit 0，对新增超限文件无约束力。`lib/main.dart` 已 800+ 行，建议对**新增**超限文件阻断而非放行存量。
2. **恢复或彻底移除重名护栏**：当前「文档引用但文件已删」的幽灵状态比没有护栏更危险——会让人误以为有防护。
3. **产物签名**：接入 Azure Trusted Signing 或自签证书，消除 SmartScreen 拦截（对桌面分发体验提升最大）。
4. **自动 bump + 打 tag**：加 `release-please` 或自建脚本，从 Conventional Commits 生成 CHANGELOG 并开 PR，减少手工同步 13 处版本位的出错面。
5. **测试覆盖率门禁**：`flutter test --coverage` + 阈值校验。当前 `test/` 仅 6 个文件，屏幕级测试为 0（见 `docs/tasks.md` T-17）。
6. **winget / Scoop 分发**：Release 发布后自动向 `winget-pkgs` 提 PR，形成完整的桌面软件分发闭环。