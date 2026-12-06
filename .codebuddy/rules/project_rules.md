# SysMaster-Pro 项目规则

**文档版本**: 1.8.225
**更新日期**: 2026-12-06
**适用范围**: 全体贡献者（人 / AI 代理）
**规则等级**: 项目级入口（P1）；权威源见 §1

> 本文件是**项目规则的精简入口**：只声明适用范围、约束条件、优先级与规范地图，**不复制技术细则正文**。
> 正文若与权威源冲突，一律按 §1 优先级裁决；已被取代的旧约定见 §7，不再具有约束力。
> 记忆与历史结论见 [`memory/MEMORY.md`](../memory/MEMORY.md)。

---

## 1. 权威层级与冲突裁决

| 级别 | 权威文档 | 管辖范围 | 冲突时 |
| ---- | -------- | -------- | ------ |
| **P0** | 用户显式决策 + [`docs/openspec/AGENTS.md`](../../docs/openspec/AGENTS.md) §0 | 架构硬约束（禁用前端栈 / 不漂移守卫 / 三语 i18n） | 最高，不可协商 |
| **P1** | 根 [`CONTRIBUTING.md`](../../CONTRIBUTING.md) | 术语基线、编码风格、命名、目录、提交、分支、审查、版本、CI、安全红线 | 高于本目录与 `docs/standards/` |
| **P2** | [`docs/standards/`](../../docs/standards/README.md) 技术细则 | 架构 / 目录 / 命名 / 文档格式 / 版本管理 / 测试 / 错误处理 / 状态 / UI / 模块 / i18n | 服从 P0/P1，细则间冲突由规范地图裁决 |
| **P3** | `docs/ARCHIVE.md`、`docs/code_review/`、`docs/features/` 归档正文、`docs/openspec/specs/` | 历史留痕 | **仅回溯，不约束现行实现** |

**裁决规则**：低级别文档不得覆盖高级别；同一级别以**更具体**者为准；仍冲突时上报用户决定，不自行猜测。

## 2. 约束等级（本文件与细则统一使用）

- 🔴 **硬约束（MUST）**：违反即 CI 阻断或视为缺陷（如不漂移守卫、三语齐全、单文件 ≤200 行、失败不静默吞）。
- 🟡 **强约定（SHOULD）**：应当遵循；偏离需在 PR 说明原因（如提交信息格式、语义化 id、文档同步）。
- 🔵 **建议（MAY）**：提升可读性 / 可维护性的做法（如用例名表达行为、主动补充边界断言）。

## 3. 项目身份与技术基线（现行）

| 项 | 事实 |
| -- | ---- |
| 定位 | Windows 10/11 64 位专属系统性能优化工具 |
| 实现 | **纯 Rust 工作区**：Iced 0.14 桌面 UI（`crates/sm-ui`）+ `crates/{sm-core,sm-sys,sm-app,sm-elevate}` + `windows-rs` 原生 API |
| 宿主 | `src-tauri/`（Tauri 2，**独立 workspace**，过渡宿主，CI 仍构建交付，待 P3 移植后弃用） |
| 站点 | `site/` 纯 HTML 介绍页（零构建链，**不是**应用前端） |
| 版本 | 权威源 = 仓库根 `VERSION`（当前 **1.8.225**），由 `scripts/version_sync.mjs` 同步、`scripts/check_version_consistency.mjs` 校验全部槽位 |
| MSRV | Rust 1.99（`rust-version`），工具链 `stable` + clippy + rustfmt（`rust-toolchain.toml`） |
| 许可证 | **GPL-2.0-only**（根 `LICENSE`；旧记载的 MIT 已作废） |
| 仓库 | https://github.com/sutchan/SysMaster-Pro.git |

> 🚫 **已移除且禁止回流**：React / TS / Node / Vite / Zustand 前端、`src/` 与根 `package.json`、Flutter / Dart / `lib/` / `pubspec.yaml`、`windows/`、`web/`。由 `crates/sm-core/tests/no_frontend_drift.rs` 在 CI 拦截。

## 4. 架构硬约束（P0 · MUST）

1. **依赖方向单向向下**：`sm-ui → sm-app → sm-sys → sm-core`；`sm-elevate` 为独立叶子；下层禁止反向依赖上层。
2. **UI 仅用 Rust/Iced**：根 `package.json`、`vite.config.ts`、`tsconfig.json`、`src/*.tsx`、`node_modules`、根 `index.html`、`src/` 任一出现即视为漂移，CI 判失败。
3. **不漂移守卫必绿**：`crates/sm-core/tests/no_frontend_drift.rs` 随 `cargo test` 执行，不得跳过或豁免。
4. **i18n 三语齐全**：所有用户可见文案集中于 `crates/sm-ui/src/i18n/table.rs`，简体中文（默认）→ 繁体中文 → English；屏代码禁止硬编码文案；占位符用 `tf()` 单趟插值。
5. **如实红线**：缺测返回 `None` 且 UI 标「无数据」；失败上抛 `Err` 或 `PlatformCall::Failed`；禁止静默回退、虚假成功、伪造数据；**「命令退出码 0」≠「验证通过」**，声明完成须有实干证据。
6. **安全红线**：禁止 shell 字符串拼接（参数数组化 / `windows-rs` 传参）；结束进程须 `expected_name` 身份复核且失败 fail-closed；提权仅白名单 op + CSPRNG 一次性 token + 路径前缀边界校验；PID 越界拒绝；敏感日志脱敏；回收站软删不得吞并错误。
7. **源码单文件 ≤200 行**：超限按职责拆分（参见 `scripts/check_large_files.mjs`）；**文档 `.md` 不拆分**（无论多长）。

## 5. 模块分类规范地图（P2 · 按职责索引）

| 分类 | 规范 | 适用对象 | 约束等级 | 更新触发 |
| ---- | ---- | -------- | -------- | -------- |
| 架构 | [`architecture-spec.md`](../../docs/standards/architecture-spec.md) | 全体 / 架构变更者 | 🔴 硬 | crate 分层、依赖方向变更 |
| 目录 | [`directory-structure.md`](../../docs/standards/directory-structure.md) | 全体 | 🟡 强 | 大规模目录调整 |
| 命名与风格 | [`naming-conventions.md`](../../docs/standards/naming-conventions.md) | 全体 / 代码评审 | 🟡 强 | 新增约定或风格分歧 |
| 文档格式 | [`doc-format.md`](../../docs/standards/doc-format.md) | 文档作者 | 🟡 强 | 修订任何 `.md` |
| 测试 | [`testing-standard.md`](../../docs/standards/testing-standard.md) | 开发 / 测试 | 🔴 硬 | 测试类型或 CI 门禁变更 |
| 错误处理 | [`error-handling.md`](../../docs/standards/error-handling.md) | 全体 / 接口设计 | 🔴 硬 | 错误类型或日志策略变更 |
| 状态管理 | [`state-management.md`](../../docs/standards/state-management.md) | UI / 模型开发者 | 🟡 强 | 状态范式或模型变更 |
| UI 组件 | [`ui-component-spec.md`](../../docs/standards/ui-component-spec.md) | UI 开发者 | 🟡 强 | 组件增删或主题变更 |
| 模块设计 | [`module-design-spec.md`](../../docs/standards/module-design-spec.md) | 系统层 / 用例层开发者 | 🟡 强 | 模块接口或模型变更 |
| i18n | [`l10n-standard.md`](../../docs/standards/l10n-standard.md) | 全体 / 文案维护者 | 🔴 硬 | i18n 表或语言策略变更 |

> 完整地图（含职责、核心约束、更新触发、检索指南）见 [`docs/standards/README.md`](../../docs/standards/README.md)。

## 6. 工程约定摘要（细节以 P1/P2 为准）

- **提交**：`<type>: <description>`，type 白名单 10 种；**UTF-8 中文提交**用 `write_to_file` 写消息文件 + `git commit -F`，禁止 `node -e`/`echo` 传中文。
- **分支**：`main`（唯一主干、受保护）/ `feature/*` / `fix/*` / `docs/*` / `chore/*` / `ci/*`；`dev` / `develop` / `hotfix/*` 已废除。
- **门禁**：`node scripts/version_sync.mjs`（升版后）→ `node scripts/check_version_consistency.mjs` → `cargo fmt --all --check` → `cargo clippy --workspace --all-targets --locked -- -D warnings` → `cargo test --workspace --locked --exclude sm-ui`（UI 另测）→ `cargo deny check` → `node scripts/check_large_files.mjs`。CI 为 `build.yml` 四 job（`rust` / `sm-ui` / `windows-app` / `auto-release`）。
- **临时文件**：一律写入项目根 `.tmp/`（已 gitignore），会话结束清理本轮产物；正式脚本放 `scripts/`，产物放 `reports/` / `dist/` 等约定目录。
- **编辑纪律**：同一文件多处 `replace_in_file` 必须**串行**；批量编辑后重读或用脚本核对真实落盘。
- **会话纪律**：会话间隙项目常被并行流程改动——开工先 `git log` + `list_dir` + 实查版本，不依赖旧快照。
- **验证纪律**：本机缺 Windows SDK（`kernel32.lib`）时编译结论以 CI 为准，须如实标注「待 CI 验证」。

## 7. 文档与记忆

- **文档模型**：L1 根级（`README.md` / `CONTRIBUTING.md` / `CHANGELOG.md`）→ L2 `docs/` 现行规范 → L3 `docs/ARCHIVE.md` 归档；规则见 [`docs/ARCHIVE.md`](../../docs/ARCHIVE.md)。
- **变更登记**：文档变更写入 `docs/docs-changelog.md`，代码变更写入根 `CHANGELOG.md` 对应版本小节。
- **记忆文档**：跨会话稳定结论见 [`memory/MEMORY.md`](../memory/MEMORY.md)；本规则与记忆文档**互相引用**，任一侧修订均须校验另一侧路径与口径一致。

## 8. 已废止约定（勿再遵循）

| 旧约定 | 现行替代 |
| ------ | -------- |
| Dart/Flutter 命名（`*.dart`、小驼峰文件、Provider、`lib/**`） | Rust 命名（`snake_case` 文件/模块、`PascalCase` 类型、Iced `State`） |
| `flutter run` / `flutter build windows` / `flutter test` / `flutter analyze` | `cargo run -p sm-ui --locked` / `cargo build` / `cargo test` / `cargo clippy` |
| `develop` 分支为开发主干 | `main` 唯一主干，短生命周期分支从 `main` 切出 |
| MIT 许可证 | GPL-2.0-only |
| 覆盖率 ≥85% / ≥80% 为已生效门禁 | 当前**无覆盖率门禁**（目标态，落地任务见 `docs/tasks.md` PR-13） |
| 前端 `npm ci` / `tsc` / `vitest` / Zustand | 前端已删除；仅 Node 标准库门禁脚本 |
| 版本权威源 `pubspec.yaml` | 根 `Cargo.toml [workspace.package].version` |
