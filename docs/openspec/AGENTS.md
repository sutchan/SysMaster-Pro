# OpenSpec 协作指南（AGENTS）

> **🟢 Rust 重构（2026-10-15 启动）**：项目正全面转用 **Rust + Tauri 2 + React/TS** 一次性重写（R-13）。本文描述 **v1.8.x（Flutter/Dart）主线**，在重构完成（v2.0，[tasks.md §0](../tasks.md) M-24）前仍有效；v2.0 切换后按 Rust 工序收口。

> openspec spec 是行为契约、跨技术栈不变；实现锚点从 Flutter 文件路径改为 `crates/` + `src/` 映射（[tasks.md §0.1](../tasks.md)），v2.0 时统一更新 spec 内的实现锚点。

本文件为跨会话协作（含 AI 代理）提供 OpenSpec 规范的编写与对齐 SOP。规范格式权威定义见 [README.md](README.md)。

## 1. 目录约定

- 每个 feature 一个目录：`specs/<feature>/spec.md`。
- `<feature>` 使用 **kebab-case**（如 `scheduled-tasks`、`ai-recommend`）。
- 配套文档在 `../`（项目文档根目录）：`../features/<模块名>.md`、`../design/*`。

## 2. spec.md 结构

```
# <Feature 名称> 规范

**feature**: <kebab-case>
**状态**: planned | in-progress | done
**原型屏幕**: screen-<id> 或 待定
**Flutter 文件**: lib/modules/<x>.dart（真实 API）
**依赖**: design-system、component_library、interaction_standards

## Requirements
### Requirement: <需求标题>
系统应 <行为描述>。

#### Scenario: <场景名>
- **Given** <前置>
- **When** <动作>
- **Then** <结果>
```

## 3. 对齐原则（不可违背）

- **原型 ↔ 代码 ↔ 规范** 最小颗粒度对齐：spec 的 Requirement 必须来自 `lib/modules/*.dart` 真实 API 与 `prototype.html` 实际交互。
- 修改 spec 时同步检查 `prototype.html` 对应 `screen-<id>` 交互是否一致。
- 新增 feature 必须在 `../features/` 有对应文档，并在 `../INDEX.md` §2.4 功能模块表登记。

## 4. 占位 spec 规则

- 仅 `status: planned` 的 spec 允许"不含实现约束"。
- 占位 spec 必须引用 `../ROADMAP.md` 对应条目，并声明安全约束（如涉及 AI/远程/插件）。
- 启动开发（转 `in-progress`）前必须补全 Requirements/Scenarios。

## 5. 版本与变更

- spec 文档头注释版本随应用版本（`pubspec.yaml`）同步，仅被改文件更新。
- 交付的功能在 `../docs-changelog.md` 与根 `CHANGELOG.md` 记录版本。

## 6. 校验清单（提交前）

- [ ] 目录名 kebab-case，含 `spec.md`
- [ ] Requirement 来自真实代码 API
- [ ] 原型 screen-id 存在且交互一致
- [ ] 若新功能：已登记 `../INDEX.md` 与 `../ROADMAP.md`
- [ ] 未批量刷写无关文档头注释
