# SysMaster-Pro 规范文档总览（Standards Index）

**文档版本**: 1.8.197
**更新日期**: 2026-10-23
**作者**: Sut
**对应应用版本**: 1.8.197

> **🟢 Rust 重构（2026-10-15 启动）**：项目已全面转用 **Rust + Tauri 2**（crates workspace + `src-tauri` 宿主）；React/TS 前端 `src/` 规划中、尚未落地，当前 Web 产物为零依赖静态落地页 `site/`。本文对 Flutter/Dart 主线部分已转为历史归档（仅供回溯），现行权威源与版本门禁见 §3.1。

> 本目录集中收纳全局编码、架构、设计、国际化、测试与错误处理规范，正文一律中文、文件名英文。
> 本文档是规范体系的**入口与地图**：不重复各规范正文，仅声明每个模块的**职责 / 核心约束 / 更新触发 / 版本字段**，并规定统一的文档维护流程。具体细则请点击下表链接。

---

## 1. 规范模块地图

| # | 规范文件 | 职责（管辖范围） | 核心约束（摘要） | 更新触发 |
|---|----------|------------------|------------------|----------|
| 1 | [architecture-spec.md](architecture-spec.md)（v2.0 需按 Rust 收口） | 项目架构分层与目录边界 | lib 仅 `main.dart + models/screens/services/theme/widgets`；单一职责、高内聚低耦合、可测试 | lib 顶层结构或分层原则变更时 |
| 2 | [module-design-spec.md](module-design-spec.md)（v2.0 需按 Rust 收口） | 各功能模块的详细设计契约 | 模块路径在 `services/` 或 `screens/`；不可变模型、明确依赖、测试契约 | 某模块接口/模型/依赖变更时 |
| 3 | [directory-structure.md](directory-structure.md) | 目录结构优化提案（**已执行，仅留痕**） | 2026-10-01 重构已落地（docs 归位、索引改名、standards 归集）；剩余 P2-2/P2-3 见 INDEX | 仅当再次大规模调整目录时 |
| 4 | [doc-format.md](doc-format.md) | Markdown 文档格式与元信息 | UTF-8 无 BOM；统一标题层级；头部四字段；行宽 ≤80 | 新增/修订任何 .md 文档时 |
| 5 | [naming-conventions.md](naming-conventions.md)（v2.0 需按 Rust 收口） | 命名与代码风格 | 文件/变量/函数小驼峰、类大驼峰、私有 `_` 前缀、布尔 `is/has` | 新增约定或风格分歧时 |
| 6 | [error-handling.md](error-handling.md)（v2.0 需按 Rust 收口） | 错误分类、捕获、日志级别 | 5 级日志（DEBUG/INFO/WARNING/ERROR/CRITICAL）；特定异常类型处理；无密钥/无 XSS | 新增错误类型或日志策略变更时 |
| 7 | [state-management.md](state-management.md)（v2.0 需按 Rust 收口） | 数据模型与状态管理 | 模型不可变（`final`）、类型安全（禁 `dynamic`）、空安全；状态管理方案 | 新增全局状态或模型范式变更时 |
| 8 | [testing-standard.md](testing-standard.md)（v2.0 需按 Rust 收口） | 测试分类、位置、命名 | 单测隔离、文件 `_test.dart`；CI 先 `flutter analyze`；T-14/15 已补 MaintenanceExecutor/IdleTrigger 与组件 Widget 测试 | 新增测试类型或 CI 门禁变更时 |
| 9 | [l10n-standard.md](l10n-standard.md)（v2.0 需按 Rust 收口） | 国际化（当前未接入） | `lib/l10n/` 已于 v1.8.145 移除，界面中文硬编码；保留为重新接入指引 | 重新接入 i18n 前/后 |
| 10 | [ui-component-spec.md](ui-component-spec.md)（v2.0 需按 Rust 收口） | UI 组件层次与目录 | 原子/分子/页面三层；组件在 `lib/widgets/`（glass_card/metric_card/health_score_dial/status_badge/sparkline/fluent_widgets） | 组件库增删或设计令牌变更时 |

---

## 2. 各模块核心约束明细（速查）

### 2.1 architecture-spec.md
- **当前 lib 顶层**：`main.dart` + `models/` + `screens/` + `services/` + `theme/` + `widgets/`（**无 `modules/`、`providers/`**——2026-10-01 重构已将模块逻辑下沉至 `services/` 与 `screens/`）。
- 分层：视图（`screens/`）→ 逻辑编排（`services/` + `main.dart`）→ 模型（`models/`）→ 通用组件（`widgets/`）。
- 单一职责、高内聚低耦合、可测试性、可扩展性为四项设计原则。

### 2.2 module-design-spec.md
- 模块以 `services/<domain>/` 或 `screens/` 为归属；核心类与数据模型随模块定义。
- 模型不可变、依赖显式声明、对外契约稳定。

### 2.3 doc-format.md
- 编码 UTF-8 无 BOM；标题唯一 `#`；段间空行；行宽 ≤80。
- 每个文档头部四字段：`**文档版本**` / `**更新日期**` / `**作者**` / `**对应应用版本**`。

### 2.4 naming-conventions.md
- 文件/变量/函数：小驼峰（`memoryCleaner`）；类：大驼峰（`MemoryMonitorService`）。
- 私有成员 `_` 前缀；布尔 `is/has` 开头；禁蛇形命名。

### 2.5 error-handling.md
- 日志 5 级；捕获用具体异常类型；日志与代码不得含密钥/Token；用户输入校验防 XSS。

### 2.6 state-management.md
- 模型 `final` 不可变、类型安全（禁 `dynamic`）、空安全；集中式状态方案。

### 2.7 testing-standard.md
- 单测隔离、命名 `*_test.dart`；CI 门禁顺序 `flutter analyze` 优先。
- 已落地：T-14（`MaintenanceExecutor`/`IdleTriggerService` 单测，v1.8.151）、T-15（组件 Widget 测试，v1.8.152）。

### 2.8 l10n-standard.md
- 现状：`lib/l10n/` 已于 v1.8.145 移除，应用层零引用 `AppLocalizations`，界面中文硬编码。
- 重新接入路径见该文档第 2 节（gen-l10n 正规流程，勿手写生成产物）。

### 2.9 ui-component-spec.md
- 组件三层：原子（Button/Text）→ 分子（Card/Dialog）→ 页面（Dashboard/Settings）。
- 当前 `lib/widgets/`：`fluent_widgets` / `glass_card` / `health_score_dial` / `metric_card` / `sparkline` / `status_badge`。

---

## 3. 文档维护总流程（所有规范通用）

### 3.1 版本字段约定
- **唯一权威源**：`Cargo.toml` 的 `[workspace.package].version` 字段（当前 **1.8.197**），`src-tauri/Cargo.toml` 同步。
- 每个规范文档头部四字段须与权威源一致：修改文档时，`**文档版本**` 与 `**对应应用版本**` 同步为权威源当前值，`**更新日期**` 改为当天。
- 全仓展示位一致性由 `scripts/check_version_consistency.mjs` 校验（覆盖 `Cargo.toml` / `src-tauri/Cargo.toml` / `README.md` 徽章+页脚 / `CHANGELOG.md` / `prototype` 的 `js`+`html`+`wireframes` / `site/index.html`+`site/app.js` / `src-tauri/tauri.conf.json` 共 **10** 项）。**提交前必跑**。

### 3.2 更新触发与步骤
1. **改代码影响规范**：代码重构/新增模块/约定变更后，定位受影响的规范文件，更新其正文与版本头。
2. **新增文档**：置于对应子目录，补四字段头，并在 `INDEX.md` 对应小节与本文档 §1 表格登记。
3. **不拆分文档**：`.md` 文档无论多长**不拆分**（仅代码文件 >200 行需按职责拆分）；超长文档保持完整。
4. **`site/` 零依赖落地页不拆分（明确豁免）**：`site/app.js`（当前 308 行）与 `site/index.html`（当前 301 行）同属**零依赖静态落地页**——前者为自包含脚本，拆成 ES Module 会破坏 `file://` 本地预览或被迫引入打包器；后者为纯 HTML 标记（非「应用源码」、无构建器可模块化），二者拆分均无收益且违背「零依赖」设计，故作为明确例外**不拆分**。其余 Rust 源码（`crates/`、`src-tauri/`）均已 ≤199 行合规。
5. **改动登记**：规范文档变更同步记录于 `docs/docs-changelog.md`，重大架构变更同步 `docs/ROADMAP.md`。

### 3.3 跨文档去重原则
- 细则只在一处定义，**禁止复制粘贴**；他处需要时用链接引用（如本文档 §1/§2 链接到具体规范）。
- 全局通用约定（版本来源、命名、错误/日志）以对应规范为准，本索引仅做地图与摘要。

---

**SysMaster-Pro** — 为 Windows 系统提供专业的性能优化解决方案。
