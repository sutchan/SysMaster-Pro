# 测试文档

**文档版本**: 1.8.205
**更新日期**: 2026-11-07
**作者**: Sut
**对应应用版本**: 1.8.205

> **🟢 纯 Rust 主线（已切换，当前 v1.8.205 · 2026-11-07 文档同步）**：桌面 UI 为 **纯 Rust（Iced 0.13，`crates/sm-ui`）**，后端为 `crates/` 工作区（`sm-core` / `sm-sys` / `sm-app` / `sm-elevate`，`windows-rs` 原生 API）。**原 Flutter/Dart 与 React/TS/Node 前端已彻底移除**，由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防回流（架构硬约束见 [`AGENTS.md §0`](../openspec/AGENTS.md)）。
> `src-tauri/`（Tauri 2 宿主）为过渡宿主（CI 仍构建并交付二进制，待 P3 移植完成后弃用）；`site/` 仅为纯 HTML 项目介绍页。**本文正文若描述 Flutter/Dart 实现，属 R-13 前历史归档、仅供回溯**；现行规范见 [`standards/README.md`](../standards/README.md)，任务追踪见 [`tasks.md`](../tasks.md)。

**v2.0 测试对照**：`flutter test` → `cargo test --workspace`（门禁 `cargo clippy -- -D warnings` + `cargo fmt --check`）；Widget 测试 → vitest + React Testing Library（`*.test.tsx`）；`flutter_test` mock → mockall/wiremock；测试用例设计与执行流程本身不变；Dart 67+ 用例逐条移植见 [tasks.md M-21](../tasks.md)。

## 1. 测试概述

测试文档目录包含 SysMaster-Pro 项目的测试相关文档，涵盖测试策略、测试计划和测试报告。这些文档旨在确保项目的质量和可靠性，提高开发效率和用户满意度。

测试代码位于项目根目录的 `test/` 目录（如 `test/widget_test.dart`），遵循 Flutter 官方测试规范。

## 2. 测试文档结构

| 文档名称 | 主要内容 | 目标读者 |
|----------|----------|----------|
| 测试策略.md | 测试的方法、范围和标准 | 测试人员、开发人员 |
| 测试计划.md | 测试的时间安排和资源分配 | 项目经理、测试人员 |
| 测试报告.md | 测试的结果和缺陷统计 | 项目经理、测试人员、开发人员 |

## 3. 测试策略

### 3.1 测试类型

| 测试类型 | 说明 | 工具 |
|----------|------|------|
| 单元测试 | 验证独立函数、类与方法的正确性 | flutter_test |
| 组件测试 | 验证独立组件的功能和交互 | flutter_test / flutter_driver |
| 集成测试 | 验证多个组件协同工作的正确性 | integration_test |
| 性能测试 | 验证应用的性能指标 | Dart DevTools / flutter profile |
| 用户接受测试 | 验证应用满足用户需求 | 手动测试 |

### 3.2 测试范围

- 核心功能：内存清理、系统清理、磁盘分析、进程管理、启动项管理、网络监控、计划任务、系统优化
- 关键模块：各 `lib/modules/` 业务模块、各 Provider、各 Service 层
- 非功能验证：性能、稳定性、兼容性（Windows 10/11 x64）

### 3.3 测试标准

- 代码覆盖率目标 ≥ 80%
- 关键路径必须有单元测试覆盖
- 所有缺陷应在发布前修复或评估风险后接受

## 4. 测试计划

### 4.1 测试阶段

| 阶段 | 内容 | 时间 |
|------|------|------|
| 单元测试 | 对模块和函数进行单元测试 | 开发阶段 |
| 集成测试 | 对模块集成进行测试 | 集成阶段 |
| 系统测试 | 对整个系统测试 | 测试阶段 |
| 验收测试 | 用户验收测试 | 发布前 |

### 4.2 测试环境

- 操作系统: Windows 10 / 11（64 位）
- Flutter SDK: 3.x
- 测试框架: flutter_test
- 覆盖率工具: flutter test --coverage

## 5. 测试报告

### 5.1 报告内容

- 测试执行情况（通过/失败用例数）
- 缺陷统计（按严重程度分类）
- 覆盖率数据
- 遗留风险与建议

### 5.2 报告频率

- 每次发布前生成完整测试报告
- 持续集成中每次提交触发自动化测试并汇总结果

## 6. 测试最佳实践

- 测试代码与生产代码同等重要，需随功能同步维护
- 优先覆盖边界条件与异常路径
- 使用 `flutter test --coverage` 跟踪覆盖率，确保不下降
- Mock 外部依赖（如 system_info2、process_run）以保证测试稳定性

## 7. 联系方式

- GitHub: [https://github.com/Tanox](https://github.com/Tanox)
- 电子邮箱: test@sysmaster-pro.com
