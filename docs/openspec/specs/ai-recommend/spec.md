# AI 优化建议引擎 规范（占位）

> **🟢 Rust 重构（2026-10-15 启动）**：项目正全面转用 **Rust + Tauri 2 + React/TS** 一次性重写（R-13）。本文描述 **v1.8.x（Flutter/Dart）主线**，在重构完成（v2.0，[tasks.md §0](../../tasks.md) M-24）前仍有效；v2.0 切换后按 Rust 工序收口。

**feature**: ai-recommend
**状态**: planned（尚未启动，路线图中 R-05）
**原型屏幕**: 待定
**Flutter 文件**: 待定
**依赖**: `design-system`、`../../../ROADMAP.md` R-05

> 本 spec 为**占位**，仅描述目标与约束，不含实现细节。启动开发前需补全 Requirements/Scenarios。

## 目标

基于**本地遥测与规则库**为用户提供系统调优建议，不向任何外部服务发送系统数据（本地优先原则，见 `../../../ROADMAP.md` §5 非目标）。

## 约束（安全基线）

- 建议模型仅消费本地采集的指标，禁止外发（见 `security_best_practices_report.md` 攻击面 C）。
- 任何建议动作须经用户**显式确认**方可执行，不得静默自动应用。

## Requirements（规划中）

### Requirement: 本地规则推荐
系统应基于本地指标与规则库生成优化建议列表。

#### Scenario: 生成建议
- **Given** 用户进入优化建议视图
- **When** 系统分析本地遥测
- **Then** 返回按优先级排序的建议，且每条标注依据与风险

### Requirement: 建议需确认执行
系统不应在未获确认时自动修改系统状态。

#### Scenario: 确认执行
- **Given** 用户查看某条建议
- **When** 用户点击「应用」
- **Then** 执行对应优化并写入操作日志
