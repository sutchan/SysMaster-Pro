# 数据模型与状态管理规范（Rust / Iced 主线）

**文档版本**: 1.8.225
**更新日期**: 2026-11-09
**作者**: Sut
**对应应用版本**: 1.8.225

> **当前主线：纯 Rust（Iced 桌面 UI + `crates/` 后端）**。本文取代 v1.8.x（Flutter/Dart）时代的规范。旧版中 `Provider` / `ChangeNotifier` / `final` / `lib/models/` 等表述已作废；行为契约（模型不可变、类型安全、状态集中管理）不变，实现载体换为 `sm-core` 模型 + Iced `State`。

## 1. 概述

本规范定义数据模型与状态管理的 Rust 约定，确保数据层一致、可维护、可测试。

## 2. 数据模型规范

### 2.1 模型归属
| 分类 | 位置 | 说明 |
|------|------|------|
| 领域模型 | `sm-core/src/models/` | 系统指标 / 启动项 / 连接 / 大文件等（`SystemMetric` / `StartupItem` / `NetworkConnection` / `LargeFileItem`） |
| 错误模型 | 各 crate | **无自定义错误枚举**、未引入 `thiserror`；`sm-sys` / `sm-elevate` 用 `Result<T, String>`，`sm-app` 门面用 `PlatformCall<T>`（`Ok` / `Fallback` / `Failed`） |
| UI 视图模型 | `sm-ui/src/<screen>.rs` | 屏内 `State` 与消息枚举 |

### 2.2 设计原则
- **不可变性优先**：模型用 `struct` + 不可变字段；变更通过构造新实例（`sm-core` 零可变全局状态）
- **可序列化**：跨 crate / 持久化模型用 `serde`（`Serialize`/`Deserialize`）
- **类型安全**：用 `Option<T>` / `Result<T,E>` 表达缺测与错误，编译期保证（替代 Dart 的 `dynamic` / 可空）
- **构造校验**：PID / 路径等可在构造函数或校验函数中断言（`4 ≤ pid ≤ 65535`）

### 2.3 命名
- 模型结构体 `UpperCamelCase`（`NetworkConnection`、`SystemSnapshot`）
- 文件 `snake_case.rs`（`network_connection.rs`）
- 枚举变体 `UpperCamelCase`（`CleanupLevel::Light`）

```rust
// sm-core/src/models/metric.rs（真实契约：数值字段全部可空）
#[derive(Debug, Clone, Default, Serialize, Deserialize)]
pub struct SystemMetric {
    pub cpu_percent: Option<f64>,
    pub ram_used_gb: Option<f64>,
    pub ram_total_gb: Option<f64>,
    pub disk_used_gb: Option<f64>,
    pub net_download_mbs: Option<f64>,
    // 其余字段（cpu_core_usages / gpu_* / ping_ms / health_score 等）见源码
}
// 缺测：字段为 None；整体采集失败返回 Result<SystemMetric, String> 的 Err
```

## 3. 状态管理规范（Iced / Elm 架构）

### 3.1 策略
| 场景 | 方案 |
|------|------|
| 全局应用状态 | Iced 各屏 `State`（根 Model 在 `app.rs`）+ `sm-core` 模型/`prefs`（无单一 `AppState` 聚合类型） |
| 屏内状态 | `sm-ui/src/<screen>.rs` 的 `struct State` + 消息枚举 |
| 异步数据流 | Iced `Task` / `Command` 发消息回主循环，禁止在 `view()` 内 IO |
| 采集调度 | `sm-core` 采样调度，`sm-app` 编排门面 |

### 3.2 Iced 状态示例
```rust
pub struct Dashboard {
    metrics: Option<SystemMetric>, // 缺测显式 None
    status: AsyncState,
}
#[derive(Debug)]
pub enum Message {
    MetricsLoaded(Result<SystemMetric, String>),
    Tick,
}
impl Dashboard {
    pub fn update(&mut self, msg: Message) {
        match msg {
            Message::MetricsLoaded(Ok(m)) => { self.metrics = Some(m); self.status = AsyncState::Ready; }
            Message::MetricsLoaded(Err(_)) => { self.metrics = None; self.status = AsyncState::Error; }
            Message::Tick => { /* 发 Task 采集 */ }
        }
    }
}
```

### 3.3 状态更新规则
- 状态变更经 `update(msg)`，不在 `view()` 直接改后重建
- 互斥状态用枚举（`AsyncState`），避免「布尔标志汤」
- 用户偏好（界面模式 / 主题 / 语言）经 `sm-core::prefs` 以 JSON 原子写跨重启持久化（F-1 / F-4）；`window_state` 仅负责窗口几何状态

## 4. 数据持久化

| 数据类型 | 存储方式 | 说明 |
|----------|----------|------|
| 设置 / 窗口状态 | JSON 文件（`serde`）+ `window_state_io` | 轻量键值/结构 |
| 日志 | `sm-core::maintenance::log`（`sanitize_line` / `LogArchive` 索引） | **当前无日志写入方、无落盘与轮换**；日志查看屏如实标注「未接入」 |
| 清理历史 | 待定（后续增强） | — |

## 5. 数据流规范

```
UI(State) ──message──▶ update() ──▶ sm-app 编排 ──▶ sm-sys 采集
                              │                          │
                              └──── Task/Command ◀────────┘
                                     (结果经 Message 回 UI)
```

- **单向数据流**：UI 发消息 → 编排/采集 → 结果经消息更新 State → `view()` 重建
- **错误处理**：采集失败映射为 `Err` → UI 三态，不崩溃

## 6. 最佳实践

- 模型复用，避免重复定义
- 最小化全局可变状态；Iced 状态集中在 `State`
- 状态与模型随测试同步更新
- 缺测/错误路径必须有测试覆盖

## 7. 版本历史

| 版本 | 更新日期 | 更新内容 | 作者 |
|------|----------|----------|------|
| 1.8.202 | 2026-11-04 | 由 Flutter/Dart 状态规范重写为纯 Rust（sm-core 模型 + Iced State + serde + Option/Result） | Sut |
| 1.8.189 | 2026-10-21 | 旧版：Flutter 状态管理规范（已作废） | Sut |
