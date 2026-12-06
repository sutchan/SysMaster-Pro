# 目录结构规范（纯 Rust 工作区）

**文档版本**: 1.8.225
**更新日期**: 2026-12-06
**作者**: Sut
**对应应用版本**: 1.8.225

> **当前主线：纯 Rust（Iced + `crates/` 工作区）**。本文取代 v1.8.x（Flutter/Dart）时代的目录方案文档（旧版描述 `lib/` 结构，已作废）。本文同时规定**源码目录组织**与**文档目录组织**两套约定，二者均为现行规范。

## 1. 源码目录组织（权威）

`src-tauri/`（Tauri 2 过渡宿主）是**独立 Cargo workspace**，不属于根 workspace 成员；`site/` 是纯静态介绍页，经 Tauri 内嵌，**不是应用前端**。

```
SysMaster-Pro/                      # 仓库根（Git 单一仓库）
├── VERSION                         # 版本唯一源（纯文本 X.Y.Z；所有版本槽位由脚本同步）
├── Cargo.toml                      # 根 workspace：[workspace] 成员 + [workspace.package] 版本消费者
├── Cargo.lock                      # 锁定依赖（git 跟踪）
├── rust-toolchain.toml             # 固定 stable 工具链 + 组件
├── deny.toml                       # cargo-deny 依赖审计策略
├── crates/                         # Rust 后端 + 桌面 UI 工作区（根 workspace 成员）
│   ├── sm-core/                    # 核心层：数据契约 / 采样调度 / 维护编排（零 UI / 零 windows-rs）
│   │   ├── Cargo.toml
│   │   ├── src/
│   │   │   ├── lib.rs              # 模块再导出（pub use）
│   │   │   ├── models/             # 领域模型（SystemMetric / StartupItem / NetworkConnection / ...）
│   │   │   ├── maintenance/        # IdleTrigger / MaintenanceExecutor / LogManager / LogArchive（idle.rs · log.rs · mod.rs · tests.rs）
│   │   │   ├── net.rs              # 连接解析（parse_connection_line / 排序 / 归属判定）
│   │   │   ├── list_result.rs
│   │   │   ├── window_state.rs / window_state_io.rs
│   │   │   └── tests/              # 集成测试（含 no_frontend_drift.rs 守卫）
│   │   └── tests/
│   ├── sm-sys/                     # 系统交互层：windows-rs 原生采集（native feature 门控）
│   │   ├── src/
│   │   │   ├── lib.rs
│   │   │   ├── metrics.rs / process.rs / connections.rs / connections_native.rs
│   │   │   ├── hardware/ / cleanup/ / startup/   # 子域子目录（startup/ 7 文件）
│   │   │   └── large_file.rs / maintenance_probe.rs / cleanup.rs
│   ├── sm-elevate/                 # 提权代理：一次性 token（CSPRNG）/ 参数校验 / 白名单 op
│   │   └── src/                    # lib.rs · token.rs · ops.rs · validate.rs（`run_elevated` 占位，runas 未接线）
│   ├── sm-app/                     # 业务编排层：collection IPC 门面 / ipc 契约 / 用例组装
│   └── sm-ui/                      # 桌面 UI 层（Iced）：每屏一个 .rs 文件
│       └── src/
│           ├── main.rs             # 入口：iced::application() 构建器（替代废弃 Sandbox）
│           ├── app.rs / screen.rs / nav.rs / prefs.rs / theme.rs   # 应用装配 / 屏协议 / 导航 / 偏好 / 主题
│           ├── dashboard.rs / startup.rs / memory.rs / disk_cleanup.rs / optimize.rs / settings.rs   # P1 六屏
│           ├── process.rs + process/rows.rs / network.rs / logs.rs / maintenance.rs   # P2 专家四屏
│           └── i18n/               # 三语字符串表（mod.rs + table.rs）
├── src-tauri/                      # Tauri 2 过渡宿主（独立 workspace，CI 仍构建并交付二进制（过渡宿主））
│   ├── Cargo.toml                  # 独立 [workspace] + 独立版本（由根 VERSION 自动同步）
│   ├── tauri.conf.json             # frontendDist=../site（内嵌介绍页）；含版本字段（展示位之一）
│   └── src/
├── site/                           # 纯 HTML/CSS/JS 介绍页（零依赖静态资源，非应用前端）
│   ├── index.html                  # 含版本展示位 vX.Y.Z
│   ├── styles.css / app.js         # 样式与交互（app.js 含 APP_VERSION 展示位）
│   └── DEPLOY.md                   # EdgeOne Pages 部署说明
├── scripts/                        # CI 门禁脚本（Node，零依赖）
│   ├── version_sync.mjs             # 从 VERSION 同步全部消费者
│   ├── version-core.mjs             # 同步执行与写入
│   ├── version-check.mjs            # 逐槽位校验（只读）
│   ├── version-shared.mjs           # 版本读取 / 槽位枚举 / 文档头解析
│   ├── version-targets.mjs          # 版本槽位清单（新增展示位必须登记）
│   ├── check_version_consistency.mjs   # CI 入口：全槽位一致性
│   └── check_large_files.mjs          # 源文件 >200 行拦截
├── docs/                           # 项目文档（见 §2）
└── .github/                        # CONTRIBUTING.md · PULL_REQUEST_TEMPLATE.md · workflows/ · ISSUE_TEMPLATE/
```

### 1.1 源码目录使用规则

- **`crates/<name>/src/`**：每个 crate 一个 `lib.rs` 作为公开 API 边界；子域按目录（`cleanup/`、`hardware/`、`process/`）或单文件（`metrics.rs`）组织，按内聚度取舍。
- **命名**：目录 / 文件一律 `snake_case.rs`（见 `naming-conventions.md`）。
- **单文件 ≤200 行**：超限拆子模块 / 子目录（`sm-sys/src/cleanup.rs` 209→`cleanup/junk.rs`+`trim.rs`）。
- **测试位置**：单元测试 `#[cfg(test)]` 内联；集成测试 `crates/<crate>/tests/*.rs`。
- **`src-tauri/` 与 `site/` 不被根 workspace 编译**：CI 单独门禁；不属于应用交付主路径。

## 2. 文档目录组织

`docs/` 子目录索引统一为 `README.md`（避免与 `openspec/specs/*/spec.md` 同名歧义）；规范类集中在 `docs/standards/`；根 `docs/` 仅保留索引级文件：`INDEX.md` / `ARCHIVE.md` / `ROADMAP.md` / `tasks.md` / `tasks-done.md` / `security-regression.md` / `docs-changelog.md`（与 `architecture/project.md` §3.1 口径一致）。

| 目录 | 职责 | 现状 |
|------|------|------|
| `docs/INDEX.md` · `ROADMAP.md` · `docs-changelog.md` | 文档导航 / 路线图 / 文档更新日志 | 现行索引 |
| `docs/standards/` | **规范合集**（命名 / 架构 / 目录 / 文档格式 / 测试 / 错误处理 / 状态 / UI / i18n / 模块） | 现行规范 |
| `docs/code_review/` | 代码审查体系（standard / process / checklist / 历次报告） | 现行 |
| `docs/architecture/` · `docs/build/` · `docs/technical/` · `docs/operations/` · `docs/testing/` · `docs/user-guide/` · `docs/design/` · `docs/rust-migration/` | 架构 / CI / 技术 / 运维 / 测试 / 用户 / 设计 / 迁移 | 现行（部分含历史归档） |
| `docs/development/` · `docs/features/` · `docs/installation/` · `docs/openspec/` | Flutter 时代历史文档 | **历史归档，非现行规范** |

> ⚠️ `development/` / `features/` / `installation/` / `openspec/` 为 R-13 前 Flutter/Dart 历史文档，仅供回溯；现行以 `crates/`（纯 Rust Iced 主线）为准，`src-tauri/` 为过渡参考、`site/` 仅为介绍页。新增规范放入对应子目录并在 `INDEX.md` 与 `standards/README.md` 登记。

## 3. 文档维护流程

- 新增 / 修订 `.md`：补头部四字段（文档版本 / 更新日期 / 作者 / 对应应用版本）；「文档版本」「对应应用版本」由 `scripts/version_sync.mjs` 自动对齐根 `VERSION`，禁止手改。
- **不拆分文档**：`.md` 无论多长不拆分（仅代码文件 >200 行需按职责拆）；超长文档保持完整。
- 跨文档去重：细则只在一处定义，他处用链接引用，禁止复制粘贴。
- 规范变更同步登记 `docs/docs-changelog.md`，重大架构变更同步 `ROADMAP.md`。

## 4. 版本历史

| 版本 | 更新日期 | 更新内容 | 作者 |
|------|----------|----------|------|
| 1.8.225 | 2026-12-06 | 根目录新增 `VERSION` 唯一源；补充版本同步脚本与槽位清单 | Sut |
| 1.8.202 | 2026-11-04 | 由 Flutter 目录方案重写为纯 Rust 目录组织规范（crates/ 源码 + docs/ 文档两套约定） | Sut |
| 1.0 | 2026-10-01 | 旧版：Flutter 目录优化方案（历史留痕，已作废） | Sut |
