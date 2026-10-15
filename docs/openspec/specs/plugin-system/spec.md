# 插件机制 规范（占位）

> **🟢 Rust 重构（2026-10-15 启动）**：项目正全面转用 **Rust + Tauri 2 + React/TS** 一次性重写（R-13）。本文描述 **v1.8.x（Flutter/Dart）主线**，在重构完成（v2.0，[tasks.md §0](../../tasks.md) M-24）前仍有效；v2.0 切换后按 Rust 工序收口。

**feature**: plugin-system
**状态**: planned（尚未启动，路线图中 R-10）
**原型屏幕**: 待定
**Flutter 文件**: 待定
**依赖**: `design-system`、`../../../ROADMAP.md` R-10

> 本 spec 为**占位**，仅描述目标与约束。启动开发前需补全 Requirements/Scenarios。

## 目标

允许第三方以**声明式 OpenSpec spec** 形式扩展功能模块，宿主按白名单授予权限，禁止运行时任意代码执行。

## 约束（安全基线）

- 插件禁止 `dart:mirrors` / `eval` 等动态执行（见 `security_best_practices_report.md` 攻击面 A）。
- 插件权限由宿主白名单控制，遵循最小权限原则。
- 插件 UI 须遵循 `design-system` 令牌，保证视觉一致。

## Requirements（规划中）

### Requirement: 声明式注册
插件应仅通过 spec 描述其功能与所需权限，由宿主加载。

#### Scenario: 注册插件
- **Given** 用户安装一个合规插件包
- **When** 宿主解析其 spec
- **Then** 按白名单授予权限并在界面注册入口

### Requirement: 权限隔离
宿主应拒绝超出白名单的插件能力请求。

#### Scenario: 越权拒绝
- **Given** 某插件请求白名单外权限
- **When** 宿主加载
- **Then** 拒绝加载并提示原因
