# 文档结构总索引与归档治理

**文档版本**: 1.8.209
**更新日期**: 2026-11-09
**作者**: Sut
**对应应用版本**: 1.8.209

> 本文定义 SysMaster-Pro 的**文档分层、归档范围与冻结规则**，是「梳理文档结构」的落地依据。
> 规范唯一权威源是根 [`CONTRIBUTING.md`](../CONTRIBUTING.md)；任务 SSOT 是 [`tasks.md`](tasks.md)；文档总导航是 [`INDEX.md`](INDEX.md)。

---

## 1. 三层文档模型（唯一分类口径）

| 层 | 定义 | 是否随版本 bump | 可否作为「现行实现」依据 |
|---|---|---|---|
| **L1 权威规范** | 根 `CONTRIBUTING.md`；`docs/tasks.md`（任务状态） | 改动时同步头部 | ✅ 是，冲突时以此为准 |
| **L2 现行细则 / 索引** | `docs/standards/`（10 份细则 + 1 份地图（README），共 11 份）、`docs/INDEX.md`、`docs/ROADMAP.md`、`docs/docs-changelog.md`、`docs/security-regression.md`、`docs/code_review/{README,standard,process,checklist}.md` | 改动时同步头部 | ✅ 是（细则不得与 L1 冲突） |
| **L3 历史归档（冻结）** | 下表所列目录与文件 | ❌ **头部版本冻结，不回刷** | ❌ 否，仅供历史追溯 |

> 判定原则：**描述 R-13 前 Flutter/Dart 或 Tauri/React 过渡期实现的文档一律 L3**；描述当前 `crates/` + Iced 0.14 的文档为 L2；全局规则为 L1。

---

## 2. L3 归档清单

| 目录 / 文件 | md 数 | 归档理由 | 现行替代 |
|---|---|---|---|
| `docs/development/` | 8 | R-13 前 Flutter/Dart 开发规范、代码风格、命名、目录约定 | 根 `CONTRIBUTING.md` §3/§4/§7/§8；`docs/standards/naming-conventions.md` |
| `docs/features/` | 10 | Flutter 时代功能设计文档 | `docs/tasks.md`；`docs/openspec/specs/*/spec.md`（历史需求锚点） |
| `docs/installation/` | 3 | Flutter / 旧包安装说明 | `README.md` §构建；`docs/build/BUILD_INSTRUCTIONS.md` |
| `docs/design/`（含 `prototype/`） | 5 | R-13 前高保真原型与交互规范、设计令牌 | `docs/standards/ui-component-spec.md`；`site/`（现行介绍页） |
| `docs/technical/` | 5 | Flutter/安全实践旧报告、开发环境搭建（含 `flutter pub`） | `docs/standards/error-handling.md`；`docs/security-regression.md` |
| `docs/testing/` | 8 | Flutter widget 测试 / `flutter test` 流程 | 根 `CONTRIBUTING.md` §6；`docs/standards/testing-standard.md` |
| `docs/operations/` | 6 | 旧运维/发布流程 | `docs/build/ci-cd.md`；根 `CONTRIBUTING.md` §10/§11 |
| `docs/user-guide/` | 5 | Flutter 版本用户手册 | `README.md`；`site/` |
| `docs/architecture/architecture.md`、`iced-refactor-plan.md` | 2 | Flutter/早期 Iced 重构归档（**仅此 2 份归档**；同目录 `README.md` / `project.md` / `tech-stack.md` 为现行文档，不冻结） | `docs/standards/architecture-spec.md`；`docs/standards/directory-structure.md` |
| `docs/build/BUILD_INSTRUCTIONS.md` | 1 | Flutter/`flutter build` 构建方案归档（**仅此 1 份归档**；同目录 `ci-cd.md` 为 CI 现行文档，不冻结） | `.github/workflows/build.yml`（CI 真源）；根 `CONTRIBUTING.md` §10 |
| `docs/openspec/specs/*/spec.md`（13 个） | 13 | **历史需求锚点**：R-13 前行为契约，部分行为（三档清理、趋势图、分层刷新等）已与现行实现脱节，**不构成现行实现契约**；实现锚点为 Flutter 路径，正文冻结保留 | 实现状态以 `docs/tasks.md` 与 `crates/` 源码为准；现行 10 屏见 `docs/INDEX.md` §2.4 |
| `docs/code_review/code-review-*.md`（历次报告） | ~44 | 逐轮审查结论，含已修复问题与旧版本快照 | `docs/code_review/{standard,process,checklist}.md`（现行流程） |
| `docs/rust-migration/` | 1 | 迁移期计划，状态已过时 | `docs/tasks.md` |
| 根 `CHANGELOG.md` 历史小节 | — | 变更历史，**不篡改** | 仅新增小节 |

### 2.1 明确重复组（不删除，仅在此登记，删除需单独 PR）

| 重复组 | 关系 | 处置 |
|---|---|---|
| `docs/user-guide/user_guide.md` ↔ `docs/user-guide/操作指南.md` | 中英/主题重叠 | 均 L3 冻结；新文档不得再复制第三份 |
| `docs/architecture/architecture.md` ↔ `architecture/README.md` ↔ `docs/development/架构设计.md` | 主题重叠 | 均 L3 冻结；现行以 `docs/standards/architecture-spec.md` 为准 |
| `docs/development/UPGRADE_FLUTTER_VS2026.md` ↔ `VS2026_SUPPORT.md` | 主题重叠 | 均 L3 冻结 |
| `.github/CONTRIBUTING.md` ↔ 根 `CONTRIBUTING.md` | 曾双份且冲突 | **已收敛**：`.github/CONTRIBUTING.md` 降为指针，正文只在根 |
| 根 `CHANGELOG.md` ↔ `docs/docs-changelog.md` | 完整记录 ↔ 文档更新索引 | 均为现行（职责不同），不算冗余 |

---

## 3. 冻结规则（强制）

1. **头部版本冻结**：L3 文档头部的 `文档版本` / `对应应用版本`（如 1.8.166、1.8.189、1.8.202）保留历史原貌，**属设计如此、非版本漂移**；不参与 `scripts/check_version_consistency.mjs` 的 10 展示位校验，**禁止批量回刷到当前版本**。
2. **正文不篡改**：历史归档正文、根 `CHANGELOG.md` 历史小节、`tasks-done.md`、历次 `code_review` 报告不得改写以「迎合」现状；发现旧栈被写成「当前实现」时，**加统一归档横幅订正措辞，而非删改历史**。
3. **仅加横幅**：修订 L3 时只允许追加 §4 的统一横幅与「现行替代」链接，不得顺手重写结论。
4. **不拆文档**：`.md` 单文件无论多长保持完整，不按 200 行规则拆分（该规则仅适用于代码文件）。
5. **删除需单独 PR**：任何 L3 文件的删除须单独评审、同步更新 `docs/INDEX.md` 与 `README.md` 导航，并说明历史追溯影响。

---

## 4. 统一归档横幅模板（复制到 L3 文件首行之后）

```markdown
> 🗄 **历史归档（R-13 前 Flutter/Dart 或 Tauri/React 过渡期）** · 仅供回溯，非现行实现依据。
> 现行规范见 [根 CONTRIBUTING.md](/CONTRIBUTING.md)，技术细则见 [docs/standards/README.md](/docs/standards/README.md)，任务状态见 [docs/tasks.md](/docs/tasks.md)。
```

其他两态措辞（已移除能力 / 过渡宿主）见根 `CONTRIBUTING.md` §0.3。

---

## 5. 术语统一（归档文件同样适用）

- 归档正文中残留的 `Tauri 2` / `React/TS` / `Flutter/Dart` / `lib/*.dart` / `pubspec.yaml` / `flutter build` 等**仅可出现在历史叙述**；新增或修订语句一律使用根 `CONTRIBUTING.md` §0.2 术语对照表右列。
- 禁止在现行文档中出现「当前 / 现行 / 主线」+ 左列旧术语的组合。
- `src-tauri/` 统一称**过渡宿主**（独立 workspace，CI `windows-app` job 与 `release.yml` 仍在构建，待 P3 移植后弃用）；**不得写「已完全退出交付链路」**。
- `site/` 统一称**项目介绍页**（纯静态 HTML/CSS/JS，经 Tauri `frontendDist` 内嵌），不称「前端应用」。

### 5.1 发布产物契约（PR-01 定版 · 2026-11-30）

> **唯一权威处**：交付二进制的定义以本节为准；`README.md` 与两份 workflow（`build.yml` / `release.yml`）注释只作指向与一致表述，不得各自另立口径。

- **交付二进制（目标态）= `sm-ui`（Iced 原生桌面应用）**：由 `crates/sm-ui` 以 `cargo build -p sm-ui --release --locked` 产出 `sm-ui.exe`，单文件、无 WebView2 / Node 依赖。
- **过渡期（当前）交付物 = `sysmaster-tauri.exe`**（`src-tauri` 过渡宿主，内嵌 `site/` 介绍页）：属 **G-1 未达标**状态；切换到 `sm-ui` 的执行链 = `PR-02 → PR-03 → PR-04`，切换完成前 CI `windows-app` job 与 `release.yml` 仍构建过渡宿主。
- **产物名**：过渡期 `sysmaster-tauri.exe`（= `src-tauri/Cargo.toml [package].name`，无 `[[bin]]` 覆盖）；目标态 `sm-ui.exe`（= `crates/sm-ui` bin 名）。发布包名 `SysMaster-Pro-<version>-windows-x64` 保持不变。
- **版本资源来源**：根 `Cargo.toml [workspace.package].version`（唯一权威版本源，10 展示位由 `scripts/check_version_consistency.mjs` 校验）。exe 版本资源的嵌入实现随 `PR-02` 落地，来源只认该权威版本，**禁止第二版本源**。
- **`src-tauri` 退役须迁入 `sm-ui` 的能力清单**（逐项对账后方可弃用过渡宿主）：
  1. **系统托盘**：托盘图标 + 「打开 / 退出」菜单，关闭主窗口隐藏到托盘（`src-tauri/src/main.rs` 托盘接线语义）；
  2. **单实例锁**：二次启动聚焦既有窗口，不新开实例（`tauri_plugin_single_instance` 语义）；
  3. **窗口状态持久化**：几何恢复 + 最大化标记 + 防抖落盘（`window_state_host.rs` / `window_state_io.rs` 语义，核心层 `sm-core::window_state*` 已具备）；
  4. **13 个 IPC 命令注册面**：`collect_metrics` / `list_processes` / `query_process_name` / `list_connections` / `list_startup_items` / `toggle_startup_item` / `clean_junk` / `trim_memory` / `list_large_files` / `probe_network_latency` / `collect_hardware` / `run_maintenance` / `end_process`——对应采集 / 维护能力须在 `sm-ui` 内直调 `sm-core` / `sm-sys`（10 屏已接真实后端），退役前逐项对账，不保留 IPC 层。

---

## 6. 新增 / 修订文档流程

1. 判定层级（L1 / L2 / L3）→ L3 一律按 §3 冻结处理。
2. 补头部四字段（模板见 `docs/standards/doc-format.md` §3.2，用 `X.Y.Z` 占位符）。
3. 在 `docs/INDEX.md` 与 `docs/standards/README.md` §1 登记；在 `docs/docs-changelog.md` 追加条目。
4. 修订引用该文档的导航链接（含 `.github/` 模板，须用仓库根路径 `/docs/...`）。
5. 按根 `CONTRIBUTING.md` §11 同步版本展示位与 `CHANGELOG.md` 新小节。
6. 跑 `node scripts/check_version_consistency.mjs` 与 `node scripts/check_large_files.mjs`。

---

## 7. 受保护对象（任何情况不得删除）

`Cargo.lock`、`src-tauri/Cargo.lock`、`LICENSE`、根 `CHANGELOG.md`、`.github/workflows/*`、`scripts/*.mjs`、`cloudbaserc.json`、`site/` 全部、`docs/design/prototype/` 全部（版本门禁校验其中 3 处）、`docs/INDEX.md` / `tasks.md` / `tasks-done.md` / `ROADMAP.md`、`.codebuddy/`、`.workbuddy/`、`*.code-workspace`。
