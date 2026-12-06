# SysMaster-Pro 开发规范（唯一权威 / SSOT）

**文档版本**: 1.8.225
**更新日期**: 2026-12-06
**作者**: Sut
**对应应用版本**: 1.8.225

> **本文是开发规范的唯一权威源（SSOT）**，覆盖术语、编码风格、命名、目录、提交信息、分支、代码审查、CI 门禁、版本策略、文档治理与安全红线。`docs/standards/`、`docs/code_review/`、`.github/CONTRIBUTING.md`、`PULL_REQUEST_TEMPLATE.md` 只提供细则、索引或模板，不得另行定义本文已规定内容；**冲突一律以本文为准**。
> 所有技术栈与命令以仓库代码（`Cargo.toml` / `crates/` / `.github/workflows/build.yml`）为真源。归档口径见 [`docs/ARCHIVE.md`](docs/ARCHIVE.md)。

---

## 0. 术语与事实基线

### 0.1 代码事实（禁止写成相反表述）

| 项 | 现行事实 |
|---|---|
| 权威版本 | 仓库根 `VERSION`（单行 `X.Y.Z`；所有构建/展示/文档槽位由脚本同步） |
| 语言 / 工具链 | Rust edition 2021 · MSRV 1.99（`Cargo.toml` `[workspace.package].rust-version`；`rust-toolchain.toml` 仅锁 stable 通道） |
| 工作区成员 | `sm-core` / `sm-sys` / `sm-elevate` / `sm-app` / `sm-ui` 五个 crate |
| 桌面 UI 主线 | **Iced 0.14**（纯 Rust、Elm 架构，`crates/sm-ui`） |
| 系统能力 | `windows-rs` 原生 API；无法原生化者用 PowerShell 离散参数 |
| 过渡宿主 | `src-tauri/`（Tauri 2，**独立 workspace**） |
| 交付产物 | **CI `windows-app` job 与 `release.yml` 当前仍构建 `sysmaster-tauri.exe`**；`sm-ui` job 只做编译门禁，暂不产出可交付二进制 |
| 介绍页 | `site/` 纯 HTML/CSS/JS，零构建步骤，经 Tauri `frontendDist` 内嵌 |
| 国际化 | F-4 三语已接入：`zh-CN`（默认）→ `zh-TW` → `en`，文案在 `crates/sm-ui/src/i18n/`（`mod.rs` + `table.rs`） |
| Node 用途 | **仅**两个零依赖 CI 门禁脚本 `scripts/*.mjs`，不参与应用构建 |

> ⚠️ 表述红线：不得写「Tauri 已完全退出交付链路」「日志文件读取已接入」「空闲触发调度已接入」「i18n 未接入」等与代码/CI 不符的既成事实。`docs/tasks.md` 是任务状态唯一来源，对外文案口径须与其一致。

### 0.2 术语对照（新增文档一律用右列）

| 旧术语（仅历史叙述可用） | 现行用语 |
|---|---|
| Tauri 2 / `cargo tauri dev\|build` 作为「当前宿主」 | `crates/sm-ui`（Iced 0.14）为 UI 主线；`src-tauri/` 称**过渡宿主**（独立 workspace，CI 仍构建） |
| React / TS / Vite / Zustand / Node 前端 / `package.json` / `vitest` / `pnpm` | **无应用前端**；`site/` 称「项目介绍页」；Node 仅指 CI 门禁脚本 |
| Flutter / Dart / `lib/` / `*.dart` / `pubspec.yaml` / `flutter analyze\|test\|build` | `crates/<crate>/src/*.rs` / `Cargo.toml` / `cargo fmt\|clippy\|test\|build` |
| Provider / ChangeNotifier / `src/`（React UI） | `sm-core::AppState` + Iced `State` / `Message` / `update()` / `view()` / `Task` |
| Widget 测试 / `_test.dart` / Mockito / Flutter Driver | `#[cfg(test)]` / `crates/<crate>/tests/*.rs` / `tempfile` / `no_frontend_drift.rs` |
| 「当前 / 现行 / 主线」+ 左列 | 「**历史归档（R-13 前）**」/「**已移除**」/「**过渡宿主（CI 仍构建）**」 |

### 0.3 归档三态标准措辞

- 历史资料：`> 🗄 **历史归档（R-13 前 Flutter/Dart 或 Tauri/React 过渡期）** · 仅供回溯，现行见 [<链接>]。`
- 已删能力：`> ⚠️ **已移除**：<能力>，由 <现行实现> 取代；禁止回流。`
- 过渡宿主：`> **过渡宿主**：src-tauri/ 为独立 workspace，CI 仍构建，待 P3 移植进 sm-ui 后弃用。`

---

## 1. 环境要求

| 依赖 | 说明 |
|---|---|
| Rust stable | 以 `rust-toolchain.toml` 与 `Cargo.toml` 的 `rust-version`（MSRV 1.99）为准；组件 `clippy` / `rustfmt` |
| VS2022 生成工具 + Windows SDK | **必需**，原生链接需 `link.exe` / `kernel32.lib` |
| Node.js | **仅**用于两个零依赖门禁脚本；CI runner 自带 |
| 操作系统 | Windows 10/11 x64（应用目标平台） |

---

## 2. 目录组织

```
SysMaster-Pro/
├── VERSION               # 版本唯一源（纯文本 X.Y.Z）
├── Cargo.toml            # 根 workspace + [workspace.package] 版本消费者
├── Cargo.lock            # 锁定依赖（git 跟踪，CI --locked）
├── rust-toolchain.toml / deny.toml
├── crates/
│   ├── sm-core/          # 零 UI / 零 windows-rs：模型、AppState、维护编排、net、prefs
│   ├── sm-sys/           # windows-rs 原生采集（native feature 门控）
│   ├── sm-elevate/       # 最小权限提权代理（独立叶子）
│   ├── sm-app/           # 业务编排与 collection 门面
│   └── sm-ui/            # Iced 0.14 桌面 UI；src/i18n/ 三语表
├── src-tauri/            # 过渡宿主（独立 workspace，自带 Cargo.toml / Cargo.lock）
├── site/                 # 纯静态介绍页（index.html / app.js / styles.css / DEPLOY.md）
├── scripts/              # CI 门禁：version_sync / version-core / version-check / version-shared / check_version_consistency · check_large_files
├── docs/                 # INDEX.md / ROADMAP.md / standards/ / ARCHIVE.md
├── .github/              # workflows/ · CODEOWNERS · CONTRIBUTING.md(指针) · PR 模板
└── .tmp/                 # 临时文件唯一固定目录（常驻；一次性脚本 / 取证输出 / 中间产物，只清内容，不入库）
```

- 每个 crate 以 `src/lib.rs` 为公开 API 边界；子域用单文件或子目录（`cleanup/`、`metrics/`、`startup/`），按内聚度取舍。
- 目录 / 文件名一律 `snake_case`；单测 `#[cfg(test)]` 内联，集成测试 `crates/<crate>/tests/*.rs`。
- **`src-tauri/` 与 `site/` 不属于根 workspace**，CI 单独门禁，不参与 `cargo --workspace`。
- 文档分层：现行规范 = `docs/standards/`（细则）+ 根 `CONTRIBUTING.md`（本文 SSOT）；任务 SSOT = `docs/tasks.md`；历史归档清单与冻结规则 = [`docs/ARCHIVE.md`](docs/ARCHIVE.md)。新增文档须在 `docs/INDEX.md` 与 `docs/standards/README.md` 登记。
- **临时文件统一存放**：一次性脚本、中间产物、日志、截图 / 抓取输出等**一律放根目录 `.tmp/` 这个唯一固定子目录**（目录常驻，用完只清内容、不删目录本身，不入库且已在 `.gitignore` 中）；优先内联命令（如 `node -e`）或复用固定文件名，避免在目录内堆积大量一次性脚本。**禁止在根目录或任何子目录散落临时文件**（不使用 `.tmp-xxx`、`*_tmp*` 这类散落命名；工具自建的缓存目录如 `.screenshots/` 同样忽略不入库）。需长期留存的审查/审计产物放 `/reports/`（同样不入库），二者不可混用：`.tmp/` 用完清内容，`/reports/` 保留备查。

---

## 3. 编码风格（Rust）

1. `cargo fmt --all` 为唯一格式标准；`cargo clippy -D warnings` 零告警方可提交。禁止用 `#[allow(...)]` 掩盖告警，确需豁免须注释说明原因。
2. **单文件 ≤200 行**：仅适用于**代码文件**（`.rs`/`.ts`/`.js` 等）。超限按职责拆分，保持公开 API 稳定（先例：`sm-sys/src/cleanup.rs` → `cleanup/junk.rs` + `trim.rs`）。**文档 `.md` 不拆分**，无论多长保持单文件完整。CI 由 `scripts/check_large_files.mjs` 拦截。
3. 注释用中文解释「**为什么**」，不复述「做了什么」；公共 API 用 `///`；不留注释掉的代码块。文件头版本注释格式 `// path vX.Y.Z`，仅随该文件改动更新（§11.3）。
4. 错误用 `Result<T, String>` 显式传播（`sm-sys` / `sm-elevate` 现行载荷为 `String`，`sm-app` 门面用 `PlatformCall<T>` 三态）；**当前未引入 `thiserror`、无自定义错误枚举**；生产路径禁止 `unwrap()` / `expect()`；缺失值用 `Option`，**指标缺测返回 `None`，禁止编 0 或伪成功**。
5. 可见性：模块私有优先，跨模块 `pub(crate)`，跨 crate 用 `pub` 并经 `lib.rs` 的 `pub use` 再导出。
6. **语义化 id**：站点 HTML 主要区块（header/main/section/卡片根节点）须加语义化 `id`，命名用可读 kebab-case / 小驼峰（如 `site-header`、`status-grid`），便于调试、无障碍与测试定位；禁止 `div1` 之类无意义命名。**`sm-ui` 例外**：Iced 0.14 无通用 `Id` / `id()` API，稳定标识改用 `Tooltip` 文本（`nav:*` / `btn:*` / `screen:*`），不得写成 `id()` 调用。
7. **依赖方向单向向下**：`sm-ui → sm-app → sm-sys → sm-core`；`sm-elevate` 为独立叶子；`sm-core` 保持「零 UI / 零 windows-rs」。禁止反向依赖与循环依赖。
8. Iced 用 `State` + `Message` + `update()` + `view()`；异步用 `Task` 发消息回主循环；**禁止在 `view()` 内阻塞或做 IO**。

---

## 4. 命名约定

| 类型 | 规范 | 示例 |
|---|---|---|
| 类型 / 结构体 / 枚举 / trait | `UpperCamelCase` | `SystemMetric`、`PlatformCall` |
| 函数 / 方法 / 变量 / 模块 / 文件 | `snake_case` | `collect_metrics`、`disk_cleanup.rs` |
| 常量 / 静态量 | `SCREAMING_SNAKE_CASE` | `MAX_RETRY`、`ALLOWED_PATH_PREFIXES` |
| 布尔值 / 判定函数 | `is_` / `has_` / `can_` 前缀 | `is_enabled`、`has_data()` |
| 生命周期 | 小写短名 | `'a`、`'ctx` |
| crate 名 | `sm-` 前缀 + 短领域词 | `sm-core`、`sm-sys` |

- 一个概念只用一个词：采集统一 `collect`，不混用 `fetch`/`retrieve`/`get`。
- 缩写不叠加（`PingResult` 而非 `PNGResult`）；文件名英文，正文中文。
- 测试名描述行为：`should_reject_expired_token` 或中文 `枚举失败时返回 Err`。

---

## 5. 错误处理、日志与安全红线

| 规则 | 落地位置 |
|---|---|
| 外部命令一律离散 `args` 数组，**禁 shell 拼接** | `sm-sys` 各模块 |
| PID / 进程身份 / 路径使用前校验；结束进程须 `expected_name` 复核（TOCTOU） | `sm-sys/src/process` |
| 一次性 token 用 CSPRNG，空 token fail-closed | `sm-elevate`（SEC-012） |
| 环境变量展开走白名单，缺失即 `None` | `sm-elevate/src/validate.rs`（SEC-013） |
| 指标缺测返回 `None`，UI 显式标注「无数据」，**禁编 0 / 禁假成功** | `sm-core` 模型 + `sm-ui` |
| 日志脱敏工具与归档索引已落地；**当前无日志写入方 / 无统一日志设施 / 无 5 级日志运行时**，日志查看屏如实标注「未接入」；禁打印密钥 / Token | `sm-core/src/maintenance/log.rs`、`sm-ui/src/logs.rs` |
| 破坏性操作（清理 / 结束进程 / 禁用启动项）须二次确认 + 可恢复 | `sm-ui` 各屏 |
| 清理删除先入回收站（软删除） | `sm-sys/src/cleanup` |

基线见 [`docs/standards/error-handling.md`](docs/standards/error-handling.md) 与 [`docs/security-regression.md`](docs/security-regression.md)。

---

## 6. 测试规范

- 单测内联 `#[cfg(test)]`（纯函数、边界、错误路径）；集成测试放 `crates/<crate>/tests/*.rs`（跨模块、文件 IO）。
- 每个公开行为须覆盖**成功 / 失败 / 边界 / 缺测**四类路径；临时目录用 `tempfile`。
- 三态契约 `PlatformCall<T>`：状态枚举 `Ok` / `Fallback` / `Failed`，构造器 `ok()` / `fallback()` / `failed()` / `neutral()`（中性态表示未执行）；缺测与未执行不得伪造为成功。
- 新增文案三语齐全（`crates/sm-ui/src/i18n/`），由单测保证非空与 key 唯一。
- `crates/sm-core/tests/no_frontend_drift.rs` 阻止 React/TS/Node 前端回流，**随 `rust` job 的 `cargo test` 执行，不是独立 CI step**。
- CI 命令矩阵见 §10；无 MSVC 链接器的受限环境不得声称已编译验证（如实红线）。

---

## 7. 提交信息格式

```
<type>: <description>

[可选正文]

[可选页脚]
```

- **type 白名单（10 种，唯一定义）**：`feat` / `fix` / `docs` / `style` / `refactor` / `test` / `chore` / `perf` / `ci` / `revert`。
- `description`：**≤50 字符**、首字母小写、动词开头、不以句号结尾。
- 正文每行 **≤72 字符**，说明**变更原因与影响**（不复述 diff）；涉及版本变更须在正文或页脚标注新版本号。
- 关联 Issue 用 `Closes #<id>`；破坏性变更在页脚注明 `BREAKING CHANGE:` 及兼容说明。
- 提交信息用 UTF-8：PowerShell 先 `chcp 65001`，或写消息文件后 `git commit -F <file>`，禁止 `echo` 直传中文。

```
feat(ui): 落地 P2 专家屏与偏好持久化并同步至 v1.8.203

- 新增进程管理/网络连接/日志查看/定时维护四屏，均接真实后端
- 偏好持久化落在 sm-core::prefs（JSON 原子写 + fail-closed）

Closes #128
```

---

## 8. 分支管理

| 分支 | 用途 |
|---|---|
| `main` | 唯一主干 / 受保护分支；push 与 PR 均触发全门禁 |
| `feature/<topic>` | 新功能 |
| `fix/<topic>` | 缺陷修复 |
| `docs/<topic>` | 文档变更 |
| `chore/<topic>` | 构建、依赖、配置 |
| `ci/<topic>` | CI 工作流变更 |
| `refactor/<topic>` | 重构（可选） |

- **`dev` / `develop` / `hotfix/*` / `bugfix/*` 已废除**：仓库为单主干模型，PR 一律面向 `main`；`build.yml` 仅对 `main` 触发。历史文档中出现 `develop` 集成分支的，一律按归档冻结处理，不作为现行规范。
- `main` 保护：禁止直接 push；必须经 PR + CI 全绿 + CODEOWNERS 批准；合并方式 **Squash**，保留可回滚的线性历史。
- `.github/workflows/`、`scripts/`、`crates/`、`Cargo.toml` 受 [`.github/CODEOWNERS`](.github/CODEOWNERS) 约束，改动须所有者复核。

---

## 9. 代码审查流程

1. 从 `main` 切分支 → 编码 + 补测 → 本地跑完 §12 门禁。
2. 提交（§7）→ push → 开 PR（面向 `main`），填写 `.github/PULL_REQUEST_TEMPLATE.md`：变更类型、描述、关联 Issue、测试说明、自查清单。
3. **必过项**：`fmt --check` / `clippy -D warnings` 零告警 / `cargo test` 全绿 / 版本门禁全槽位通过 / 大文件门禁 0 超限 / `no_frontend_drift` 通过 / `CHANGELOG.md` 已更新。
4. **审查人**：按 `.github/CODEOWNERS` 自动指派；至少 **1 名所有者批准**方可合并，作者不得自行批准。
5. **审查清单**（审查人逐项确认）：
   - 变更与 PR 描述一致，无夹带无关改动；未把规划中功能写成既成事实。
   - 无 `dbg!` / 临时 `println!` / 注释掉的死代码；无新增 `unwrap()`。
   - 错误路径、边界、缺测均有测试覆盖；三态契约未被绕过。
   - 安全红线（§5）无违反；外部输入已校验；无密钥 / Token 入库。
   - 术语与文档口径符合 §0；改动文件头版本、展示位、`CHANGELOG` 已同步（§11）。
   - 单文件 ≤200 行；`.md` 未被拆分。
6. 合并用 Squash，PR 标题遵循 §7 格式；合并后 CI 对 `main` 再跑一次属「主干落地验证」，非重复故障。

细则见 [`docs/code_review/standard.md`](docs/code_review/standard.md) · [`process.md`](docs/code_review/process.md) · [`checklist.md`](docs/code_review/checklist.md)。

---

## 10. CI 门禁矩阵（以 `.github/workflows/build.yml` 为真源）

| job | 命令 / 检查 |
|---|---|
| `rust` | `cargo fmt --all --check` |
| | `cargo clippy --workspace --all-targets --exclude sm-ui -- -D warnings` |
| | `cargo build --workspace --locked --exclude sm-ui` |
| | `cargo test --workspace --locked --exclude sm-ui` |
| | `cargo test --workspace --all-features --locked --exclude sm-ui`（含 native 测试） |
| | `cargo-deny check`（根 + `src-tauri`；二进制经 SHA256 校验后安装） |
| | `src-tauri`：`cargo fmt --all --check` / `cargo clippy --all-targets --locked -- -D warnings` / `cargo build --locked` / `cargo test --locked` / `cargo-deny check`（工作目录 `src-tauri/`） |
| | `node scripts/check_version_consistency.mjs`（全部登记槽位） |
| | `node scripts/check_large_files.mjs`（源码 >200 行拦截） |
| `sm-ui` | `cargo fmt -p sm-ui -- --check` |
| | `cargo clippy -p sm-ui --all-targets -- -D warnings` |
| | `cargo build -p sm-ui --locked` |
| | `cargo test -p sm-ui --locked` |
| `windows-app` | `cd src-tauri && cargo build --release --features custom-protocol --locked`，上传 `sysmaster-tauri.exe` artifact |
| `auto-release` | **自动发布**：`needs: [rust, sm-ui, windows-app]` 全 success 且为 `main` push 时执行——读取根 `VERSION` → **显式就绪门：`.github/RELEASE_READY` 须置为当前版本（默认 `none` 即跳过）** → 校验 `CHANGELOG.md` 含 `## [<ver>]` 小节 → tag 幂等检查 → 推送 annotated tag `v<ver>`，交由 `release.yml`（tag push 触发）完成构建与发布 |
| `release.yml` | tag `v*.*.*` 与根 `VERSION` 强一致校验 → 构建 → 打包 zip + SHA256 → 发布 GitHub Release |

- `--locked` 仅用于 build/test/release 构建；fmt/clippy 不加。
- `no_frontend_drift` 是 `sm-core` 的一个 `#[test]`，随 `cargo test` 执行，**不是独立门禁步骤**。
- `sm-ui`（iced/wgpu 重编译）与过渡宿主 `src-tauri` 各有独立 job/step，勿写成 `cargo --workspace` 全覆盖。
- 受限沙箱（无 MSVC 链接器）只能做可验证子集：`cargo check --workspace --exclude sm-ui --locked --offline`；**不得声称 `sm-ui` 已编译通过**。

---

## 11. 版本策略

### 11.1 SemVer 与权威源

- **唯一权威源**：仓库根 `VERSION`（单行 `X.Y.Z`）。`Cargo.toml [workspace.package].version` 只是消费者，禁止手改。
- `patch`（修复 / 文档 / 重构 / 样式 / 配置 / 依赖）→ 第三位 +1；`minor`（新功能、向后兼容）→ 第二位 +1 且第三位归零；`major`（破坏性变更）→ 第一位 +1。
- **每次改动至少 bump 一次最小版本**；level 按变更性质取最高者，不叠加。
- 完整规范见 [`docs/standards/versioning.md`](docs/standards/versioning.md)。

### 11.2 必须同步的版本槽位

槽位清单以 `scripts/version-targets.mjs` 为准，由 `scripts/version_sync.mjs` 自动同步、`scripts/check_version_consistency.mjs` 校验，覆盖：

- Rust 构建：根 / 宿主 `Cargo.toml`，根 / 宿主 `Cargo.lock` 的 9 个项目包；
- 发布与展示：`README.md` 徽章、`CHANGELOG.md` 当前小节、`src-tauri/tauri.conf.json`、`site/index.html`、`site/app.js`、原型 `prototype.html` / `wireframes.html` / 拆分 JS 头注释；
- 现行文档：`docs/standards/`、`docs/current/`、`docs/build/`、`docs/architecture/`（除明确归档篇）、`docs/design/`、`CONTRIBUTING.md` 与根索引 / 任务 / 变更日志头部字段。

新增任何对外展示版本的文件必须登记到 `version-targets.mjs`。现行流程：`node scripts/version_sync.mjs --set X.Y.Z` → 写 `CHANGELOG.md` 当前小节 → `node scripts/check_version_consistency.mjs`。

### 11.3 头注释与归档冻结

- 现行槽位由同步脚本统一维护，禁止逐文件手改造成漂移；正文内容仍需人工修订并登记变更。
- **归档文件头部版本冻结**：`docs/ARCHIVE.md` 列出的历史归档、`docs/code_review/` 轮次报告、`docs/rust-migration/`、`docs/openspec/` 及 Flutter 时代档案，其旧版本号为历史原貌，不参与同步 / 门禁，仅加统一归档横幅。
- 文档「更新日期」只在正文实际修订时更新，版本同步不伪造更新日期。

### 11.4 发布（自动链路 + 显式就绪门）

**规则：GitHub Actions 所有门禁全绿、`main` 落地、且 `.github/RELEASE_READY` 已置为当前权威版本时，自动发布 Release，无需手动打 tag。**

```
main push → build.yml（rust / sm-ui / windows-app 三 job）
         → 全部 success ⇒ auto-release job：
             ① 读取根 VERSION 权威版本
             ② 显式就绪门：.github/RELEASE_READY 首个非注释行 ≡ 当前版本（默认 none ⇒ 跳过）
             ③ 护栏：CHANGELOG.md 必须已含 `## [<ver>]` 小节（未写发版说明 = 未定版，跳过）
             ④ 护栏：tag 已存在 ⇒ 幂等跳过（不覆盖历史发布）
             ⑤ 推送 annotated tag v<ver>
         → release.yml（tag push 触发）：版本强校验 → 构建 → 打包 zip + SHA256 → 发布 Release
```

- 任一门禁 job 失败或被跳过 ⇒ 不发布（`needs` 默认语义，绝不带病发布）；PR 验证不发布。
- **显式就绪门（PR-05 / G-2）**：`.github/RELEASE_READY` 默认 `none`，WIP 期间即使 CHANGELOG 已写本版本小节也不会发布。置位须经 PR 评审、与权威版本逐字符相等，发布完成后改回 `none`；因此版本 bump 不会自动放行。跳过原因写入 Job Summary。
- tag 一律取自根 `VERSION`，与 `release.yml` 的版本强校验天然一致；tag push 不反向触发 `build.yml`（`push.branches=[main]` 已过滤）。
- 因此 **bump 版本时必须同步新增 `CHANGELOG.md` 对应小节**（否则版本一致性门禁失败、自动发布亦被定版护栏跳过），但**仅有小节不足以触发发布**（§11.1/§11.2）。
- 手动兜底：仍可 `git tag v<x.y.z> && git push origin v<x.y.z>` 或 Actions 面板 `workflow_dispatch` 触发 `release.yml`；⚠️ 手工 tag 不经就绪门，须人工确认发布准入（见 `tasks.md` §A.1）。
- 破坏性变更切 **v2.0.0**（纯 Rust 重构属 breaking）；预发布版本号含 `-`（如 `v2.0.0-rc.1`）自动标记 prerelease 且不抢占 Latest。历史 Release（旧 Flutter 产物）与当前 Rust 主线不兼容。

---

## 12. 可执行门禁清单（复制即跑）

```powershell
cargo run -p sm-ui --locked                 # 运行桌面应用（Iced 原生窗口，无需 Node/WebView2）
cargo fmt --all --check                   # 格式（含 sm-ui）
cargo clippy --workspace --all-targets --exclude sm-ui -- -D warnings
cargo build  --workspace --locked --exclude sm-ui
cargo test   --workspace --locked --exclude sm-ui
cargo test   --workspace --all-features --locked --exclude sm-ui
cargo-deny check
node scripts/check_version_consistency.mjs
node scripts/check_large_files.mjs
cd src-tauri && cargo fmt --all --check && cargo clippy --all-targets --locked -- -D warnings && cargo build --release --features custom-protocol --locked && cargo test --locked
```

提交前自查：`git status --short` 无意外文件 → `git diff --stat` 复核范围 → 按 §7 写提交信息 → `git commit -F <msg-file>`。

---

## 13. 文档治理

- 头部四字段格式见 [`docs/standards/doc-format.md`](docs/standards/doc-format.md)；UTF-8 无 BOM、LF、行宽 ≤80、正文中文文件名英文。
- 新增 / 修订 `.md`：补四字段头 → `docs/INDEX.md` + `docs/standards/README.md` 登记 → `docs/docs-changelog.md` 记录 → 修订引用它的导航链接。
- **细则只在一处定义**，他处用链接引用，禁止复制粘贴；提交 / 分支 / PR / 版本 / 术语基线以本文为准。
- 归档文件统一加 §0.3 横幅，完整清单与冻结规则见 [`docs/ARCHIVE.md`](docs/ARCHIVE.md)；发现旧栈被写成「当前实现」时，优先订正措辞而非删文件。
- 提交前校验链接有效性（尤其 `.github/` 内模板须用仓库根路径 `/docs/...`，不能用相对路径）。

---

## 14. 相关文档

| 文档 | 定位 |
|---|---|
| [`docs/INDEX.md`](docs/INDEX.md) | 文档总导航 |
| [`docs/standards/README.md`](docs/standards/README.md) | 规范细则地图 |
| [`docs/ARCHIVE.md`](docs/ARCHIVE.md) | 归档总索引与冻结规则 |
| [`docs/openspec/AGENTS.md`](docs/openspec/AGENTS.md) | 不漂移硬约束 §0 |
| [`docs/tasks.md`](docs/tasks.md) | 任务 SSOT（仅未完成） |
| [`docs/build/ci-cd.md`](docs/build/ci-cd.md) | CI / 发布流程说明 |
| [`CHANGELOG.md`](CHANGELOG.md) | 版本变更记录 |
