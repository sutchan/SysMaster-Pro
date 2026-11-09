# UI 组件设计规范（Iced 主线）

**文档版本**: 1.8.205
**更新日期**: 2026-11-07
**作者**: Sut
**对应应用版本**: 1.8.205

> **当前主线：纯 Rust（Iced 0.14 桌面 UI，`crates/sm-ui`）**。本文取代 v1.8.x（Flutter/Dart）时代的 UI 组件规范。旧版中 `lib/widgets/` / `Sys*` 组件 / `Theme.of(context)` 等 Flutter 表述已作废；行为契约（令牌不硬编码、暗色兼容、`Tooltip` 文本稳定标识、组件复用、单文件 ≤200 行）不变，实现载体换为 Iced widget + `theme.rs`。

## 1. 概述

本规范定义 `sm-ui` 的 Iced 组件 / 屏布局 / 主题约定，确保 UI 一致性、可复用性与可维护性。

## 2. 组件组织

### 2.1 屏与组件层次
| 层次 | 类型 | 说明 | 示例 |
|------|------|------|------|
| 屏（页面） | `sm-ui/src/<screen>.rs` | 完整页面（Elm 架构：`State` + 消息 + `update` + `view`） | 10 屏：`dashboard` / `startup` / `settings` / `disk_cleanup` / `memory` / `optimize`（基础）+ `process`（含 `process/rows.rs`）/ `network` / `logs` / `maintenance`（专家） |
| 组件（复用） | 屏内函数 / 私有 `fn view_*` 或独立 widget | 由原子 widget 组合 | 指标卡 / 开关 / 进度条 |
| 原子 widget | Iced 内置 `widget::*` | 按钮 / 文本 / 容器 | `button` / `text` / `container` |

### 2.2 目录
```
sm-ui/src/
├── main.rs          # 入口：iced::application() 构建器
├── app.rs           # 根 Model + 根 Message（全局状态分散于各屏 State）
├── screen.rs        # 10 屏枚举（Dashboard/Startup/Settings/DiskCleanup/Memory/Optimize/Process/Network/Logs/Maintenance）+ is_expert()
├── nav.rs           # 侧栏导航（令牌配色）
├── dashboard.rs     # 系统概览屏
├── startup.rs       # 启动项管理屏（三态 + 二次确认）
├── settings.rs      # 设置屏（模式 + 主题 + 语言）
├── disk_cleanup.rs  # C 盘清理屏
├── memory.rs        # 内存清理屏
├── optimize.rs      # 系统优化屏
├── process.rs       # 进程管理屏（含 process/rows.rs 行渲染）
├── network.rs       # 网络连接屏
├── logs.rs          # 日志查看屏
├── maintenance.rs   # 定时维护屏
├── prefs.rs         # 偏好类型化映射
├── theme.rs         # 亮/暗主题令牌（唯一来源）
└── i18n/            # 三语字符串表（mod.rs + table.rs）
```

## 3. 命名规范

- 屏文件 `snake_case.rs`（`dashboard.rs`）；屏 `State` 结构体 `UpperCamelCase`（`Dashboard`）
- 消息枚举 `UpperCamelCase`，变体 `UpperCamelCase`（`Message::MetricsLoaded`）
- 视图辅助函数 `snake_case`（`view_metric_card`）
- 稳定标识（`Tooltip` 文本）：`nav:*` / `btn:<screen>:<action>` / `screen:<name>`（便于测试与无障碍；Iced 0.14 无 `id()` API，`site/` 静态页仍用 DOM `id`）

## 4. 设计令牌（主题）

🔴 **颜色 / 间距 / 圆角一律来自 `theme.rs` 令牌**，禁止硬编码 hex / 魔法数字（如 `padding: 12`）。
- 明暗双主题：所有界面在暗色下可读，不得假设浅色背景。
- 语义色：成功/警告/信息取自令牌，勿用主色充当语义色。

```rust
// 🔴 BAD：硬编码颜色 + 魔法数字
container.style(|_| container::Style { background: Some(Color::from_rgb(0.0,0.5,0.0).into()), .. })
// 🟢 GOOD：取自 theme.rs
let t = theme::current(self.dark);
container.style(move |_| t.card())
```

## 5. 组件设计原则

### 5.1 单文件 ≤200 行
单屏 `.rs` 保持聚焦；过长的屏逻辑抽成子模块 / 私有 `view_*` 函数（CI `check_large_files.mjs` 拦截）。

### 5.2 组件纯净（Iced）
🔴 `view()` 内禁止 IO / 重计算 / 阻塞；异步经 `Task` / `Command` 发消息回主循环。
🟡 大列表用 Iced 虚拟滚动 / 键控，避免每帧全树重建。

### 5.3 稳定标识与无障碍
- **Iced 0.14 无通用 `Id` / `id()` API**：关键容器 / 屏 / 按钮的稳定标识改用 `Tooltip` 文本（`nav:*` / `btn:<screen>:<action>` / `screen:<name>`），不得写成 `id()` 调用；`site/` 静态页仍用 DOM `id`。
- 对比度 ≥ 4.5:1（令牌保证）；颜色非唯一状态指示（配图标/文字）。

### 5.4 响应式
容器宽度用 Iced `container::max_width` / `row`/`column` 自适应；桌面应用以窗口尺寸为基准。

## 6. 交互规范

- **按钮态**：禁用态由 `on_press` 为 `None` 表达，禁用视觉来自令牌。
- **加载态**：`AsyncState::Loading` 显示占位 / 进度，不阻塞 UI 线程。
- **错误态**：`AsyncState::Error` 显示脱敏错误与重试入口，禁止红屏。
- **二次确认**：破坏性操作（禁用启动项、清理）必须经确认对话框（见 `startup.rs`）。

## 7. 最佳实践

- 复用 Iced 内置 widget，避免裸重建 / 重复布局
- 主题令牌单一来源（`theme.rs`），明暗双主题
- 组件职责单一；屏逻辑与视图分离（`update` vs `view`）
- 缺测数据显示「无数据」而非 `0`（反模式：缺测伪造）

## 8. 版本历史

| 版本 | 更新日期 | 更新内容 | 作者 |
|------|----------|----------|------|
| 1.8.202 | 2026-11-04 | 由 Flutter/Dart UI 规范重写为 Iced（theme.rs 令牌 / 语义 id / 屏结构 / 纯净 view） | Sut |
| 1.8.189 | 2026-10-21 | 旧版：Flutter UI 组件规范（已作废） | Sut |
