# SysMaster-Pro 技术栈文档
**文档版本**: 1.8.189
**对应应用版本**: 1.8.189

> **🟢 Rust 重构目标技术栈（2026-10-15 确立，已完成并切换）**
>
> 项目正全面转用 Rust 一次性重写（R-13），v2.0 起目标技术栈如下；**§1~§10 描述当前 v1.8.x（Flutter/Dart）主线**，在重构完成前仍有效，切换时按 [tasks.md §0](../tasks.md) M-24 收口。
>
> | 领域 | 目标技术 | 说明 |
> |------|----------|------|
> | 系统语言 | **Rust**（stable，MSRV **1.99**，钉死于 `rust-toolchain.toml`） | `windows-rs` 原生 API，消除 PowerShell 外部进程依赖 |
> | UI 框架 | **Tauri 2** | Rust 桌面壳：窗口/托盘/快捷键/单实例/CSP 权限模型 |
> | 前端 | **React 18 + TypeScript + Vite** | `src/` 目录，路由对齐现有 18 条 |
> | 状态管理 | **Zustand（前端）+ Tauri commands/events（IPC）** | 替代 Provider/ChangeNotifier |
> | 图表 | Recharts 或 ECharts（前端） | 替代 fl_chart |
> | 持久化 | JSON 文件（`serde`/`serde_json`）+ Tauri store | 替代 SharedPreferences + path_provider |
> | 系统交互 | `windows` crate（PDH/SCM/Toolhelp32/IFileOperation 等） | 仅无法原生化者保留 PowerShell |
> | 提权 | Rust `sm-elevate`（manifest requireAdministrator） | 重写 C++ `elevated_helper`，契约不变 |
> | 测试 | `cargo test` + `cargo clippy -D warnings` + `cargo fmt --check` + vitest + tsc | 门禁见 [tasks.md §0.3 M-22](../tasks.md) |
>
> 完整选型理由、目录映射与里程碑见 **[tasks.md §0](../tasks.md)**。

## 1. 项目概览
SysMaster-Pro 是系统性能优化工具（**仅适用于 Windows 平台，Windows 10/11，64 位**），专注于监控系统资源（CPU、内存、磁盘、网络）与执行系统清理 / 优化（临时文件与缓存清理、启动项管理、内存优化、系统优化等），不支持非 Windows 平台。当前实现（v1.8.x 主线）基于 Flutter/Dart，底层依赖 Windows 系统 API 与 PowerShell；**Rust/Tauri 2 重写（R-13）进行中，v2.0 起以 Rust 原生 API 为主**。
## 2. 核心技术栈
### 2.1 基础框架
| 技术              | 版本 | 用途                          | 来源 |
| ------------------ | ---- | ------------------------------ | ---- |
| **Dart** > =3.3.0   |      | 开发语言 | pubspec.yaml:7 |
| **Flutter**        | >=3.0.0 | 跨平台 UI 框架 | pubspec.yaml:10-11 |
| **flutter_localizations** | - | 本地化支持（**依赖在库但当前未接线**：`lib/l10n/` 已于 v1.8.145 移除，见 `docs/standards/l10n-standard.md`） | pubspec.yaml:12-13 |
### 2.2 状态管理
| 技术              | 版本   | 用途                          | 来源 |
| ----------------- | ------ | ------------------------------ | ---- |
| **Provider** 6.0+ | ^6.1.0 | 状态管理 | pubspec.yaml:14 |
### 2.3 系统交互
| 技术                      | 版本                | 用途        | 来源 |
| -------------------------- | ------------------- | ------------ | ---- |
| **Material Design 3**      | - | UI 设计规范 | lib/main.dart:75-79 |
| **fl_chart**               | ^0.69.0 | 图表可视化 | pubspec.yaml:21 |
| **window_manager** 0.4+    | ^0.4.2 | 窗口管理 | pubspec.yaml:22 |
### 2.4 数据处理与存储
| 技术                        | 版本   | 用途           | 来源 |
| ---------------------------- | ------ | --------------- | ---- |
| **shared_preferences** 2+    | ^2.2.2 | 持久化数据存储 | pubspec.yaml:17 |
| **path_provider** 2.1+       | ^2.1.3 | 文件路径管理 | pubspec.yaml:16 |
### 2.5 网络与通信
| 技术                 | 版本     | 用途     | 来源 |
| --------------------- | -------- | --------- | ---- |
| **dio** 5.4+           | ^5.4.0 | HTTP 客户端 | pubspec.yaml:20 |
| **url_launcher** 6+    | ^6.2.0 | 链接打开 | pubspec.yaml:23 |
### 2.6 数据可视化
| 技术 | 版本 | 用途 | 来源 |
| ---- | ---- | ---- | ---- |
| fl_chart | 0.69.0 | 图表绘制 | pubspec.yaml |
### 2.7 工具库
| 技术 | 版本 | 用途 | 来源 |
|------|------|------|------|
| intl | 0.20.2 | 国际化支持（随 `flutter_localizations` 间接引入，pubspec 未直接声明；当前未接线） | pubspec.yaml |
| flutter_localizations | - | 本地化支持（依赖在库，**`main.dart` 未引用**；`lib/l10n/` 已于 v1.8.145 移除） | pubspec.yaml:12-13 |
## 3. 架构设计
### 3.1 分层架构
```
┌────────────────────────────────────────────────────────────┐
│                  Presentation                             │
│ (screens/ 页面、widgets/ 组件、导航)                        │
├────────────────────────────────────────────────────────────┤
│                    State                                  │
│ (providers/ 状态管理，基于 Provider)                         │
├────────────────────────────────────────────────────────────┤
│               Business Logic                              │
│ (modules/ 功能模块单例，如 PerformanceMonitor/SystemOptimizer)│
├────────────────────────────────────────────────────────────┤
│               System Services                            │
│ (services/ 细粒度系统服务：file/memory/network/storage/system)│
├────────────────────────────────────────────────────────────┤
│                    Data                                   │
│ (models/ 数据模型)                                         │
├────────────────────────────────────────────────────────────┤
│              System Interaction                           │
│ (process_run/system_info2/file/window_manager/dio)        │
└────────────────────────────────────────────────────────────┘
```
### 3.2 核心模块架构
#### 3.2.1 性能监控模块
```
PerformanceMonitorScreen (UI, 监听 Stream)
       ↓
PerformanceMonitor (modules/ 单例, 通过 Stream 推送实时数据)
       ↓
System Info APIs (system_info2 等) (System Interaction)
```
> 说明：性能监控采用 `PerformanceMonitor` 单例 + `Stream` 实时推送，
> 页面通过 `Stream.listen` 订阅并在 `dispose` 中取消订阅；
> `providers/performance_monitor_provider.dart` 用于计划任务等需要 Provider 集成的场景。

#### 3.2.2 启动项管理模块
```
StartupManagerScreen (UI)
       ↓
StartupManagerProvider (State)
       ↓
StartupManager (modules/ 单例)
       ↓
Windows Registry + Startup Folders (System Interaction)
```
### 3.3 设计模式
1. **单例模式**：功能模块层（modules/）使用单例模式，确保全局只有一个实例
   - 示例：`PerformanceMonitor`、`SystemOptimizer`、`NetworkMonitorService`
2. **工厂模式**：用于创建对象实例
   - 示例：`StartupApp.fromJson()`
3. **观察者模式**：使用 Stream 进行实时数据更新
   - 示例：`PerformanceMonitor.cpuDataStream` 等五路实时流
4. **依赖注入**：使用 Provider 进行依赖注入
   - 示例：`MultiProvider` 在 `main.dart` 中配置
## 4. 核心功能实现
### 4.1 性能监控
- **实现方式**：通过 `PerformanceMonitor` 单例采集 CPU、内存、磁盘、网络、GPU 性能数据，并以 Stream 实时推送
- **更新频率**：由 `setUpdateInterval` 控制（默认每秒）
- **数据流转**：System APIs → `PerformanceMonitor` 单例 → Stream → UI（Stream.listen + dispose 取消）
### 4.2 启动项管理
- **实现方式**：
  - 从 Windows 注册表获取启动项
  - 从启动文件夹读取快捷方式
  - 使用 `reg` 命令修改注册表
- **支持操作**：查看、启用、禁用、添加、删除启动项
### 4.3 日志管理
- **实现方式**：自定义日志管理器，支持不同日志级别
- **日志存储**：本地文件存储
- **日志级别**：Info、Warning、Error
## 5. 开发工具链
| 工具 | 用途 | 来源 |
|------|------|------|
| Visual Studio Code | 主要开发工具 | - |
| Flutter SDK | 开发框架 | - |
| Dart SDK | 开发语言 | - |
| Git | 版本控制 | - |
| flutter_test | 测试框架 | pubspec.yaml |
| flutter_lints | 代码检查 | pubspec.yaml |
## 6. 构建与部署
### 6.1 构建命令
- 开发运行：`flutter run`
- 发布构建：`flutter build windows --release`
### 6.2 部署方式
- 构建产物：`build/windows/runner/Release/`
- 发布目录：`dist/`
## 7. 代码质量与测试
### 7.1 代码规范
- 遵循 Dart 官方代码规范
- 使用 `flutter_lints` 进行代码检查
- 函数和类都有详细的注释
### 7.2 测试策略
- 单元测试：测试核心功能模块
- 集成测试：测试模块间的交互
- UI 测试：测试用户界面的交互和表现
## 8. 未来技术规划
1. **Rust/Tauri 重写（R-13，已立项，最高优先级）**：
   - 系统能力 Rust 原生化（`windows-rs`），消除 PowerShell 拼接与注入面
   - UI 切换 Tauri 2 + React/TS，任务拆分见 [tasks.md §0](../tasks.md)
2. **性能优化**：
   - 优化系统调用频率，实现更高效率的数据处理算法
3. **功能扩展**：
   - 添加更多系统优化功能
   - 支持更多系统信息监控
   - 进程监控功能已实现（进程管理模块）
4. **用户体验**：
   - 优化界面设计
   - 提高响应速度
   - 支持更多个性化设置

> 原「升级到 Flutter 4.x / 维持 Provider / 实现 CI/CD 流水线」规划中，前两项随 R-13 失效；CI/CD 流水线已落地并将在 M-22 切换为 Rust 工序。
## 9. 依赖关系图
```
Flutter SDK  ──┬─── flutter_localizations
              ├─── provider
              ├─── intl
              ├─── path_provider
              ├─── shared_preferences
              ├─── process_run
              ├─── system_info2
              ├─── dio
              ├─── fl_chart
              ├─── window_manager
              └─── url_launcher
```
## 10. 关键文件清单
| 文件路径 | 用途 |
|----------|------|
| lib/main.dart | 应用入口文件 |
| lib/models/startup_app.dart | 启动项数据结构 |
| lib/services/performance_monitor_service.dart | 性能监控服务 |
| lib/services/startup_manager_service.dart | 启动项管理服务 |
| lib/providers/ | 状态管理 providers |
| lib/screens/ | 页面组件（UI） |
| pubspec.yaml | 项目依赖配置 |
| docs/openspec/ | 项目规范文档 |
---
**文档版本**: 1.8.166
**更新日期**：2026-10-15
**作者**：Sut