# 规范文档总览（Standards Index）

**文档版本**: 1.8.210
**更新日期**: 2026-11-09
**作者**: Sut
**对应应用版本**: 1.8.210

> **当前主线：纯 Rust（Iced 0.14 桌面 UI + `crates/` 后端工作区 + windows-rs）**。本目录集中收纳全局编码、架构、目录、文档格式、测试、错误处理、状态、UI、i18n 规范，正文一律中文、文件名英文。
>
> 本文是规范体系的**入口与地图**：不重复各规范正文，仅声明每个模块的**职责 / 核心约束 / 更新触发**。
> ⚠️ **唯一权威源是根 [`CONTRIBUTING.md`](../../CONTRIBUTING.md)**（术语基线 / 编码风格 / 命名 / 目录 / 提交 / 分支 / 审查 / 版本 / CI / 安全红线）；本目录各文件是其**技术细则**，冲突时以根 `CONTRIBUTING.md` 为准。归档治理见 [`docs/ARCHIVE.md`](../ARCHIVE.md)。

---

## 1. 规范模块地图

| # | 规范文件 | 职责（管辖范围） | 核心约束（摘要） | 更新触发 |
|---|----------|------------------|------------------|----------|
| 1 | [architecture-spec.md](architecture-spec.md) | 项目架构分层与 crate 边界 | `sm-core`(零依赖底座)→`sm-sys`→`sm-app`→`sm-ui` 单向依赖；`sm-elevate` 独立叶子；不漂移硬约束 | crate 分层 / 依赖方向变更时 |
| 2 | [directory-structure.md](directory-structure.md) | 源码与文档目录组织 | `crates/<name>/src/` + `src-tauri/`(过渡) + `site/`(介绍页)；`docs/` 子目录索引 `README.md`，规范归集 `standards/` | 大规模目录调整时 |
| 3 | [naming-conventions.md](naming-conventions.md) | 命名与代码风格（Rust） | 文件/模块 `snake_case`、类型 `UpperCamelCase`、常量 `SCREAMING_SNAKE_CASE`、布尔 `is/has`；`cargo fmt`+`clippy -D warnings`；单文件 ≤200 行 | 新增约定或风格分歧时 |
| 4 | [doc-format.md](doc-format.md) | Markdown 文档格式与元信息 | UTF-8 无 BOM；标题层级唯一 `#`；段间空行；行宽 ≤80；头部四字段 | 新增/修订任何 .md 时 |
| 5 | [testing-standard.md](testing-standard.md) | 测试分类、位置、命名 | 单测 `#[cfg(test)]` / 集成 `tests/*.rs`；`cargo test --workspace`；覆盖成功/错误/边界/缺测路径 | 新增测试类型或 CI 门禁变更时 |
| 6 | [error-handling.md](error-handling.md) | 错误分类、建模、日志 | `Result<T, String>` + `PlatformCall<T>` 三态；无 `thiserror` / 自定义错误枚举；**当前无日志写入方与统一日志设施**；原始错误脱敏、无密钥 | 新增错误类型或日志策略变更时 |
| 7 | [state-management.md](state-management.md) | 数据模型与状态管理（Rust/Iced） | `sm-core` 模型 `serde` 序列化；Iced `State`+`Task`/`Command`；状态分散于各屏 `State`；`Option`/`Result` 编译期安全 | 状态范式或模型变更时 |
| 8 | [ui-component-spec.md](ui-component-spec.md) | Iced UI 组件层次与目录 | 每屏一个 `.rs`（dashboard/startup/memory/...）；主题令牌 `theme.rs`；`Tooltip` 文本稳定标识（Iced 0.14 无 `id()` API） | 组件增删或主题变更时 |
| 9 | [module-design-spec.md](module-design-spec.md) | 各功能模块设计契约（Rust 映射） | 模块以 `sm-sys/src/<domain>` / `sm-ui/src/<screen>` 归属；契约稳定 | 模块接口/模型变更时 |
| 10 | [l10n-standard.md](l10n-standard.md) | 国际化（F-4：三语已接入） | 文案集中于 `sm-ui/src/i18n/`（`mod.rs` + `table.rs`）三语表（zh-CN 默认 → zh-TW → en）；新增文案三语必须齐全 | i18n 表 / 语言策略变更时 |

> **上游文档（不在本目录，但属于规范体系，必须一并登记）**
>
> | 文档 | 定位 |
> |---|---|
> | [根 `CONTRIBUTING.md`](../../CONTRIBUTING.md) | **唯一权威 SSOT**：术语基线 / 编码风格 / 命名 / 目录 / 提交 / 分支 / 审查 / 版本 / CI / 安全红线 |
> | [`docs/ARCHIVE.md`](../ARCHIVE.md) | 三层文档模型、L3 归档清单、冻结规则、统一横幅模板 |
> | [`docs/INDEX.md`](../INDEX.md) | 文档总导航 |
> | [`.github/PULL_REQUEST_TEMPLATE.md`](../../.github/PULL_REQUEST_TEMPLATE.md) | PR 自查模板（仅复述 SSOT 要求） |

## 2. 贡献工作流（提交 / 分支 / PR / 版本）

> 以下主题**统一以根 [`CONTRIBUTING.md`](../../CONTRIBUTING.md) 为单一权威源**，本文仅索引，不重复：

- **提交信息格式**：`<type>: <description>`，type 白名单 **10 种**（`feat`/`fix`/`docs`/`style`/`refactor`/`test`/`chore`/`perf`/`ci`/`revert`）；description ≤50 字符、正文 ≤72 字符/行。唯一定义在根 `CONTRIBUTING.md` §7，PR 模板仅复述。
- **分支管理**：`main`（唯一主干、受保护）/ `feature/*` / `fix/*` / `docs/*` / `chore/*` / `ci/*`；**`dev`/`develop`/`hotfix/*` 已废除**。
- **PR 流程**：从 `main` 切分支 → 编码+测试 → 本地门禁 → 开 PR（勾选模板）→ CI 全绿 + CODEOWNERS 至少 1 人批准 → Squash 合并。
- **版本策略**：SemVer；唯一源 `Cargo.toml [workspace.package].version`；CI 全绿且屏面齐备后切 v2.0.0；10 展示位由 `scripts/check_version_consistency.mjs` 校验（细则见根 `CONTRIBUTING.md` §11）。

## 3. 代码审查体系

- 标准 / 流程 / 清单：`docs/code_review/standard.md` · `process.md` · `checklist.md`。
- 头号反模式（真实 Rust 代码仍适用）：**静默回退 / 虚假成功 / 缺测伪造数据**——指标缺测必须返回 `None`，UI 显式标注「无数据」。
- 安全基线：命令参数数组化（禁 shell 拼接）、PID/路径校验、CSPRNG 一次性 token、env 白名单展开。

## 4. 文档维护总流程（所有规范通用）

### 4.1 版本字段约定
- **唯一权威源**：`Cargo.toml` 的 `[workspace.package].version`（以 `node scripts/check_version_consistency.mjs` 输出的权威版本为准，**禁止在正文中写死具体版本号**）；`src-tauri/Cargo.toml` 同步；`Cargo.lock`（根 + `src-tauri`）成员版本亦须同步。
- 每个规范文档头部四字段须与权威源一致：修改文档时，「文档版本」与「对应应用版本」同步为权威源当前值，「更新日期」改为当天。
- 全仓展示位一致性由 `scripts/check_version_consistency.mjs` 校验（10 个展示位：Cargo.toml / src-tauri/Cargo.toml / README / CHANGELOG / prototype×3 / site×2 / tauri.conf.json）。**提交前必跑**。

### 4.2 更新触发与步骤
1. **改代码影响规范**：代码重构/新增 crate/约定变更后，定位受影响的规范文件，更新其正文与版本头。
2. **新增文档**：置于对应子目录，补四字段头，并在 `INDEX.md` 对应小节与本文档 §1 表格登记。
3. **不拆分文档**：`.md` 文档无论多长**不拆分**（仅代码文件 >200 行需按职责拆分）；超长文档保持完整。
4. **改动登记**：规范文档变更同步记录于 `docs/docs-changelog.md`，重大架构变更同步 `ROADMAP.md`。

### 4.3 跨文档去重原则
- 细则只在一处定义，**禁止复制粘贴**；他处需要时用链接引用（如本文档 §1 链接到具体规范）。
- 全局通用约定（命名、错误/日志、提交/分支）以对应规范 / `CONTRIBUTING.md` 为准，本索引仅做地图与摘要。

---

**SysMaster-Pro** — 为 Windows 系统提供专业的性能优化解决方案。
