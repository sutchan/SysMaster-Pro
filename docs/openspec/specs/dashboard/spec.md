# Dashboard 规范

> **🟢 Rust 重构（2026-10-15 启动）**：项目正全面转用 **Rust + Tauri 2 + React/TS** 一次性重写（R-13）。本文描述 **v1.8.x（Flutter/Dart）主线**，在重构完成（v2.0，[tasks.md §0](../../tasks.md) M-24）前仍有效；v2.0 切换后按 Rust 工序收口。

**feature**: dashboard
**原型屏幕**: `screen-dashboard`
**Flutter 文件**: 模块 API 聚合（CPU/Mem/Disk 首屏预取）；Screen `lib/screens/dashboard_screen.dart`
**依赖**: `../../../design/design_system.md`、`component_library.md` §2.2 MetricCard、§3、`interaction_standards.md` §7/§8

## Requirements

### Requirement: 首屏信息密度
仪表盘首屏信息密度受限，避免过载。

#### Scenario: 默认布局
- **Given** 桌面（≥1024px）首屏
- **When** 渲染仪表盘
- **Then** 不超过 4 张 MetricCard + 1 张趋势图 + 1 张快捷操作；超出折叠至"更多指标"

### Requirement: 数据刷新频率
仪表盘数据按分层频率刷新，且可被用户调整。

#### Scenario: 轻量更新
- **Given** 仪表盘已打开
- **When** 每 2 秒
- **Then** CPU/内存趋势图轻量更新（soft-update，不打断交互）

#### Scenario: 整页刷新
- **Given** 仪表盘已打开
- **When** 每 60 秒
- **Then** 整页数据刷新一次（用户可在设置中调整间隔）

### Requirement: 响应式布局
仪表盘在不同断点采用不同密度。

#### Scenario: 平板布局
- **Given** 视宽 < 768px
- **When** 渲染仪表盘
- **Then** 自动切换为纵向单列

#### Scenario: 手机核心指标
- **Given** 视宽 < 480px
- **When** 渲染仪表盘
- **Then** 仅保留 CPU/内存两个核心指标

### Requirement: 错误与回退
首屏数据获取失败时优雅降级。

#### Scenario: 部分数据源失败
- **Given** 某个指标数据源返回异常
- **When** 渲染仪表盘
- **Then** 该卡片显示错误态 + [重试]，其余卡片正常显示（脱敏提示，不暴露堆栈）
