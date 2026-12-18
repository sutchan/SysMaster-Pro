# 规范文档总览（Standards Index）

**文档版本**: 1.8.225
**更新日期**: 2026-12-07
**作者**: Sut
**对应应用版本**: 1.8.225

> **当前主线：纯 Rust（Iced 0.14 桌面 UI + `crates/` 后端工作区 + windows-rs）**。本目录集中收纳全局编码、架构、目录、文档格式、测试、错误处理、状态、UI、i18n 与 GitHub 仓库 SEO 规范，正文一律中文、文件名英文。
>
> 本文是规范体系的**入口与地图**：不重复各规范正文，仅声明职责 / 适用范围 / 约束等级 / 更新触发，并提供按问题检索的入口。

---

## 1. 权威层级与优先级（冲突裁决）

| 级别 | 权威文档 | 管辖范围 |
| ---- | -------- | -------- |
| **P0** | 用户显式决策 + [`docs/openspec/AGENTS.md`](../openspec/AGENTS.md) §0 | 架构硬约束（禁用前端栈 / 不漂移守卫 / 三语 i18n） |
| **P1** | 根 [`CONTRIBUTING.md`](../../CONTRIBUTING.md) | 术语基线 / 编码风格 / 命名 / 目录 / 提交 / 分支 / 审查 / 版本 / CI / 安全红线（**唯一 SSOT**） |
| **P2** | 本目录各技术细则 | 架构 / 目录 / 命名 / 文档格式 / 版本管理 / 测试 / 错误处理 / 状态 / UI / 模块 / i18n |
| **P3** | [`docs/ARCHIVE.md`](../ARCHIVE.md)、`docs/code_review/`、`docs/features/` 归档正文、`docs/openspec/specs/` | 历史留痕，**不约束现行实现** |

**裁决规则**：低级别不得覆盖高级别；同级别以更具体者为准；仍冲突则上报用户决定。
**约束等级**：🔴 硬约束（MUST，违反即 CI 阻断或视为缺陷）｜🟡 强约定（SHOULD，偏离须在 PR 说明）｜🔵 建议（MAY）。

> 项目级精简入口见 [`.codebuddy/rules/project_rules.md`](../../.codebuddy/rules/project_rules.md)；跨会话结论见 [`.codebuddy/memory/MEMORY.md`](../../.codebuddy/memory/MEMORY.md)。三处互相引用，修订任一处须校验另两处口径。

## 2. 规范模块地图（按职责分类）

| # | 规范文件 | 职责（管辖范围） | 适用对象 | 核心约束 | 等级 | 更新触发 |
|---|----------|------------------|----------|----------|------|----------|
| 1 | [architecture-spec.md](architecture-spec.md) | 项目架构分层与 crate 边界 | 全体 / 架构变更者 | `sm-core`（零 UI / 零 windows-rs 底座）→`sm-sys`→`sm-app`→`sm-ui` 单向依赖；`sm-elevate` 独立叶子；`sm-sys` 已全部原生化（唯一外部进程 `ping.exe`） | 🔴 | crate 分层 / 依赖方向变更 |
| 2 | [directory-structure.md](directory-structure.md) | 源码与文档目录组织 | 全体 | `crates/<name>/src/` + `src-tauri/`（过渡）+ `site/`（介绍页）；`docs/` 子目录索引 `README.md`，规范归集 `standards/` | 🟡 | 大规模目录调整 |
| 3 | [naming-conventions.md](naming-conventions.md) | 命名与代码风格（Rust） | 全体 / 评审 | 文件/模块 `snake_case`、类型 `PascalCase`、常量 `SCREAMING_SNAKE_CASE`、布尔 `is/has`；`cargo fmt` + `clippy -D warnings`；单文件 ≤200 行 | 🟡 | 新增约定或风格分歧 |
| 4 | [doc-format.md](doc-format.md) | Markdown 文档格式与元信息 | 文档作者 | UTF-8 无 BOM；标题层级唯一 `#`；段间空行；行宽 ≤80；头部四字段；`.md` 不拆分 | 🟡 | 新增/修订任何 `.md` |
| 5 | [testing-standard.md](testing-standard.md) | 测试分类、位置、命名 | 开发 / 测试 | 单测 `#[cfg(test)]` / 集成 `tests/*.rs`；`cargo test`；覆盖成功/错误/边界/缺测路径；无覆盖率门禁 | 🔴 | 测试类型或 CI 门禁变更 |
| 6 | [error-handling.md](error-handling.md) | 错误分类、建模、日志 | 全体 / 接口设计 | `Result<T, String>` + `PlatformCall<T>` 三态；无 `thiserror` / 自定义错误枚举；原始错误脱敏、无密钥 | 🔴 | 错误类型或日志策略变更 |
| 7 | [state-management.md](state-management.md) | 数据模型与状态管理（Rust/Iced） | UI / 模型开发者 | `sm-core` 模型 `serde` 序列化；Iced 各屏 `State`；无 `sm-core::AppState` 聚合类型；`Option`/`Result` 编译期安全 | 🟡 | 状态范式或模型变更 |
| 8 | [ui-component-spec.md](ui-component-spec.md) | Iced UI 组件层次与目录 | UI 开发者 | 10 屏（6 基础 + 4 专家）；主题令牌 `theme.rs`；`Tooltip` 文本稳定标识（Iced 0.14 无 `id()` API） | 🟡 | 组件增删或主题变更 |
| 9 | [module-design-spec.md](module-design-spec.md) | 各功能模块设计契约（Rust 映射） | 系统层 / 用例层 | 模块以 `sm-sys/src/<domain>` / `sm-ui/src/<screen>` 归属；契约稳定 | 🟡 | 模块接口或模型变更 |
| 10 | [l10n-standard.md](l10n-standard.md) | 国际化（F-4：三语已接入） | 全体 / 文案维护者 | 文案集中于 `sm-ui/src/i18n/`（`mod.rs` + `table.rs`）三语表（zh-CN 默认 → zh-TW → en）；新增文案三语必须齐全 | 🔴 | i18n 表或语言策略变更 |
| 11 | [versioning.md](versioning.md) | 版本唯一源、槽位同步与一致性门禁 | 全体 / 发布负责人 | 根 `VERSION` 唯一权威；`version_sync.mjs` 同步 56 个槽位（以脚本输出为准）；禁止手改消费者、禁止降版、历史归档冻结 | 🔴 | 版本流程 / 槽位清单 / 发布链路变更 |
| 12 | [github-seo.md](github-seo.md) | GitHub 仓库 SEO / GEO 页面口径与验收 | 维护者 / 发布负责人 | About 80–120 字；Topics 18–20 个；README 13 个必备章节；Release 不指向旧仓库；体检脚本总分 100 | 🟡 | 仓库描述 / Topics / README 结构 / Release / Wiki 变更 |

**上游文档（不在本目录，但属于规范体系）**

| 文档 | 定位 |
| --- | --- |
| [根 `CONTRIBUTING.md`](../../CONTRIBUTING.md) | **唯一权威 SSOT**：术语基线 / 编码风格 / 命名 / 目录 / 提交 / 分支 / 审查 / 版本 / CI / 安全红线 |
| [`.codebuddy/rules/project_rules.md`](../../.codebuddy/rules/project_rules.md) | 项目级规则入口（优先级、硬约束、规范地图、废止约定） |
| [`docs/ARCHIVE.md`](../ARCHIVE.md) | 三层文档模型、L3 归档清单、冻结规则、统一横幅模板 |
| [`docs/INDEX.md`](../INDEX.md) | 文档总导航（§2.0 登记 L2 现行文档集） |
| [`docs/STATE.md`](../STATE.md) | 跨轮状态与已知坑唯一入口（当前任务、待 CI 验证项、下一步与已知坑） |
| [`docs/current/README.md`](../current/README.md) | **L2 现行用户与接口文档集**：概述 / 安装 / 功能 / API + OpenAPI / 用户指南 / FAQ / 优化建议；以代码与 CI 为事实来源 |
| [`docs/current/01-overview.md`](../current/01-overview.md) | L2 概述：背景、目标 / 非目标、技术栈选型、架构设计 |
| [`docs/current/02-installation.md`](../current/02-installation.md) | L2 安装部署：依赖、配置、多环境、验证 |
| [`docs/current/03-features.md`](../current/03-features.md) | L2 功能模块：10 屏、13 个 IPC 命令、关键逻辑 |
| [`docs/current/04-api.md`](../current/04-api.md) | L2 API：调用约定、返回封装、错误码、事件契约 |
| [`docs/current/05-user-guide.md`](../current/05-user-guide.md) | L2 用户指南：角色权限、逐屏操作、结果判读 |
| [`docs/current/06-faq.md`](../current/06-faq.md) | L2 FAQ 与故障排除：症状索引、排查工作流 |
| [`docs/current/07-optimization.md`](../current/07-optimization.md) | L2 优化建议与未来展望：背景 / 方案 / 优先级 |
| [`.github/PULL_REQUEST_TEMPLATE.md`](../../.github/PULL_REQUEST_TEMPLATE.md) | PR 自查模板（仅复述 SSOT 要求） |

## 3. 按问题检索（快速入口）

| 问题 | 查阅规范 |
| ---- | -------- |
| 新功能该放哪个 crate？ | [architecture-spec §2](../standards/architecture-spec.md)、[module-design-spec](module-design-spec.md) |
| 新增屏位 / 专家屏怎么接？ | [ui-component-spec](ui-component-spec.md)、[state-management](state-management.md) |
| 文件超过 200 行怎么办？ | [naming-conventions](naming-conventions.md)、[directory-structure](directory-structure.md) |
| 新增文案怎么加？ | [l10n-standard](l10n-standard.md)（三语齐全） |
| 失败 / 缺测怎么返回？ | [error-handling](error-handling.md)（三态 `PlatformCall`、`Option::None`） |
| 测试写在哪、怎么命名？ | [testing-standard](testing-standard.md) |
| 文档头字段 / 排版怎么写？ | [doc-format](doc-format.md)、本文 §4 |
| 提交 / 分支 / PR / 版本怎么定？ | 根 [`CONTRIBUTING.md`](../../CONTRIBUTING.md) §7 / §10 / §11 |
| 安全红线有哪些？ | [`.codebuddy/rules/project_rules.md`](../../.codebuddy/rules/project_rules.md) §4、[`AGENTS.md §0`](../openspec/AGENTS.md) |
| 某结论是否还有效？ | [`.codebuddy/memory/MEMORY.md`](../../.codebuddy/memory/MEMORY.md)（含时效性与可信度标注） |

## 4. 贡献工作流（提交 / 分支 / PR / 版本）

> 以下主题统一以根 [`CONTRIBUTING.md`](../../CONTRIBUTING.md) 为单一权威源，本文仅索引：

- **提交信息**：`<type>: <description>`，type 白名单 **10 种**（`feat`/`fix`/`docs`/`style`/`refactor`/`test`/`chore`/`perf`/`ci`/`revert`）；中文提交用 `write_to_file` + `git commit -F`（UTF-8 防乱码）。
- **分支**：`main`（唯一主干、受保护）/ `feature/*` / `fix/*` / `docs/*` / `chore/*` / `ci/*`；`dev` / `develop` / `hotfix/*` 已废除。
- **PR 流程**：从 `main` 切分支 → 编码+测试 → 本地门禁 → 开 PR → CI 全绿 + CODEOWNERS 至少 1 人批准 → Squash 合并。
- **版本**：SemVer；唯一源为根 `VERSION`；`scripts/version_sync.mjs` 同步全部槽位，`scripts/check_version_consistency.mjs` 校验。

## 5. 代码审查与安全基线

- 标准 / 流程 / 清单：[`docs/code_review/standard.md`](../code_review/standard.md) · [`process.md`](../code_review/process.md) · [`checklist.md`](../code_review/checklist.md)。
- 头号反模式：**静默回退 / 虚假成功 / 缺测伪造数据**——指标缺测必须返回 `None`，UI 显式标「无数据」。
- 安全基线：命令参数数组化（禁 shell 拼接）、PID 越界拒绝与身份复核 fail-closed、CSPRNG 一次性 token、路径白名单前缀边界、敏感日志脱敏。

## 6. 文档维护总流程

### 6.1 版本字段约定
- **唯一权威源**：仓库根 `VERSION`（单行 `X.Y.Z`）。`Cargo.toml`、`src-tauri/Cargo.toml`、双 `Cargo.lock`、README / CHANGELOG / 原型 / site / `tauri.conf.json`、现行文档头均为消费者，由 `node scripts/version_sync.mjs` 自动同步；完整规范见 [`versioning.md`](versioning.md)。
- 现行文档头部四字段（文档版本 / 更新日期 / 作者 / 对应应用版本）：版本字段随 `VERSION` 自动同步；「更新日期」只在正文实际修订时更新。
- 提交前必跑 `node scripts/check_version_consistency.mjs`；CI 在 Rust 门禁 job 内阻断任何槽位漂移。L3 历史归档文档不纳入自动同步。

### 6.2 更新触发与步骤
1. **改代码影响规范**：定位受影响细则，更新正文与版本头；
2. **新增文档**：置于对应子目录，补四字段头，并在 [`docs/INDEX.md`](../INDEX.md) 与本文 §2 表格登记；
3. **不拆分文档**：`.md` 无论多长不拆分（仅代码文件 >200 行按职责拆分）；
4. **改动登记**：同步 `docs/docs-changelog.md`；重大架构变更同步 `ROADMAP.md`。

### 6.3 跨文档去重与引用一致性
- 细则只在一处定义，**禁止复制粘贴**；他处需要时用链接引用；
- 本文件、[`.codebuddy/rules/project_rules.md`](../../.codebuddy/rules/project_rules.md)、[`.codebuddy/memory/MEMORY.md`](../../.codebuddy/memory/MEMORY.md) 构成「规范—规则—记忆」三角引用，**任一处修订须校验另两处路径存在且口径一致**；
- 归档内容只标注不重写；已废止约定统一收敛到项目规则文件 §8，不在各细则重复罗列。

---

**SysMaster-Pro** — 为 Windows 系统提供专业的性能优化解决方案。
