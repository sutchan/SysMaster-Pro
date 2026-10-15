# SysMaster-Pro Rust 迁移规格说明 (Rust Migration Spec)

> **状态**: 🟢 已立项（进行中）　**作者**: Sut　**创建日期**: 2026-10-15　**对应应用版本**: v1.8.166
> **目标**: 将现有基于 Dart/Flutter 的全部功能与模块完整迁移重构为 Rust 实现，保持业务逻辑、功能特性与接口行为一致。
> **来源**: `docs/architecture/README.md §11.2` 远期畅想「Rust 集成：核心性能模块使用 Rust 开发，提高性能」——本规格将其正式立项为可执行的迁移计划。
>
> **职责定位**：本文是迁移**规格/映射参考**（Dart→Rust 逐层映射、行为契约、Windows API 对照）；**任务拆分与进度的唯一来源（SSOT）是 [tasks.md §0](../tasks.md)**（M-01~M-24、MS-1~MS-4）。
>
> **⚠️ 选型已拍板（2026-10-15，与本文初稿不同）**：GUI 框架 = **Tauri 2 + React 18/TS/Vite**（非 egui/iced）；迁移策略 = **一次性重写**；状态管理 = Zustand。§2/§10 中标注「待拍板/推荐 egui」的内容按此决策执行，相关评估表仅作历史记录保留。

---

## 0. 背景与目标

### 0.1 动机
- 现有实现为 **Dart/Flutter 桌面应用**（94 个 Dart 文件，`lib/` 分层：表示层 + 业务逻辑层 + 数据层 + 系统交互层）。
- 架构文档 `docs/architecture/README.md` 已把「Rust 集成」列为技术栈演进方向，但**仅有单行畅想，无范围、无验收标准、未立项**。
- 本规格将其正式立项：以 Rust 重写**整个应用**（不仅是「核心性能模块」），目标是功能/行为一致地替换现有 Flutter 产物。

### 0.2 目标（必须达成）
- **功能一致**：现有 12+ 屏幕、全部维护动作、全部采集源，在 Rust 产物中可一一对应且行为等价。
- **数据真实一致**：严格保留现有「**如实**」数据契约——不编造指标/容量/延迟，缺测即 `null`/未采集，采集失败如实上报（详见 §8）。这是本项目最高优先级的价值观，迁移不得退步。
- **接口行为一致**：启动项开关、清理软删（回收站）、内存整理、快捷键契约、空闲触发器、审计日志等行为与现网一致。

### 0.3 非目标（本次不要求）
- 不要求跨平台（仍聚焦 Windows 10/11 64 位）。
- 不要求移动端/Web。
- 不引入与现有功能无关的新特性（R-05 AI 引擎、R-06 远程监控等 roadmap 项不在此迁移范围内）。

---

## 1. 范围与验收标准总览

### 1.1 迁移范围（必须覆盖）
1. 系统交互层：全部 `_io` 服务的 Windows 调用（进程 / 指标 / 网络 / 硬件 / ping / 内存整理 / 自启项 / 大文件 / 回收站 / 日志归档 / 计划任务）。
2. 业务逻辑层：`AppController` 全部状态与 7 个 mixin 分片、调度器、`MaintenanceExecutor`。
3. 数据层：全部 `models/` 数据契约 + 配置持久化（`app_prefs`）。
4. 表示层：12 个屏幕 + 全部自定义 Widget（玻璃卡 / 迷你折线 / 健康盘 / 状态徽章 / 命令面板等）+ 主题 + 导航 + 快捷键。
5. 工程化：CI 门禁（版本一致性、大文件门禁、护栏扫描）改写为 Rust 栈等价物。

### 1.2 验收标准（DoD，详见 §11）
- [ ] 所有 `_io` 服务在 Rust 中有等价实现，且**真机实跑**产出与现有 PowerShell 实跑数量级一致（如自启项 ~82 项、全盘大文件枚举可完成）。
- [ ] 全部 `flutter analyze`/`flutter test` 等价门禁（cargo clippy / cargo test）通过。
- [ ] 现有「如实」数据契约（§8）逐条在新实现中保留，且有单测/集成测试锁定。
- [ ] 快捷键契约（`shortcut_contract_scan.cjs` 锁定的 `Ctrl+K`/`Ctrl+Shift+O`/`Ctrl+Shift+C`/`Ctrl+Shift+M`）在新 UI 中行为一致。
- [ ] 版本一致性门禁在新栈重实现并保持「单一来源」纪律。

---

## 2. 技术选型决策（✅ 已拍板 2026-10-15）

> ✅ **已拍板**：GUI 框架 = **Tauri 2 + React 18/TS/Vite**；系统交互 = 阶段 1 复用 PowerShell 保真、阶段 2 windows-rs 原生渐进替换。以下评估表为拍板前的历史记录。

### 2.1 GUI 框架评估与推荐
| 框架 | 适合度 | 理由 | 风险 |
|------|--------|------|------|
| **egui**（推荐） | ⭐⭐⭐⭐⭐ | 立即模式，天然适配「采样→重绘」的实时仪表盘；内置 `Painter` 直接替代 Flutter `CustomPainter`（迷你折线/健康盘/玻璃卡）；无外部 webview，单原生二进制，依赖极小；core 层可零 UI 依赖 | 大应用状态管理需自建（但现有架构已是「headless 控制器 + UI 只读」范式，契合） |
| **iced** | ⭐⭐⭐⭐ | 保留模式 + Elm 架构，多屏幕/消息传递更结构化，长期可维护性更好 | 样板代码多；自定义图表需 `canvas`，初期慢于 egui |
| **tauri** | ⭐⭐ | Web 前端 + Rust 后端，可复用 `prototype/` 的 HTML/CSS/JS | 引入 webview 重量依赖；而 `prototype/` 非真实应用，复用价值有限；与「原生性能工具」定位不符 |
| **slint** | ⭐⭐⭐ | 声明式 UI，性能好 | 自定义图表绘制灵活度低于 egui/iced canvas |

**~~推荐：egui 为主力，iced 为结构化备选。~~（初稿结论，已被 2026-10-15 拍板取代 → 最终选 Tauri 2 + React 18/TS/Vite）** 理由存档：现有应用是实时仪表盘 + 大量自定义绘制，egui 的立即模式与 `Painter` 最贴合，且能完美保留「headless core + UI 只读」的现有架构分隔。最终选择 Tauri 2 的考量：React 生态图表（Recharts）承接现有 CustomPainter 需求、web 技术栈利于快速迭代 UI、tasks.md §0 已按此定全线任务。

### 2.2 系统交互层策略（关键）
现有 Dart「原生层」**几乎全部是 PowerShell 子进程 + 少数 P/Invoke/COM**，并非直接 Windows API：
- 进程/指标/网络/硬件/ping：PowerShell / CIM（`Get-Process`、`Win32_*`、`Get-NetTCPConnection`、`ping.exe`）。
- 内存整理：`kernel32!EmptyWorkingSet`（P/Invoke）。
- 回收站软删：Shell.Application COM（`MoveHere`）。
- 自启项：注册表 Run/RunOnce + 启动文件夹 + 计划任务 + 服务。
- 大文件：`Get-ChildItem -Recurse`。

**分阶段策略**：
- **阶段 1（保真优先，低风险）**：Rust 侧用 `std::process::Command` 直接调用**现有 PowerShell 脚本**（脚本文本从 Dart 源码搬入 Rust，逻辑不变）→ 行为 100% 等价、可验证，几乎零语义风险。这是「先跑起来」的最快路径。
- **阶段 2（性能/纯净化）**：逐步用 `windows` crate（`windows-rs`）原生替换高频/敏感的 PowerShell 调用：
  - 内存整理/空工作集：`EmptyWorkingSet` 原生 P/Invoke（Dart 已是 P/Invoke，直接对应）。
  - 进程枚举：Toolhelp32 / `sysinfo`。
  - 网络连接：`GetExtendedTcpTable`/`GetExtendedUdpTable`（IP Helper）。
  - 注册表：`winreg`。
  - 回收站：`windows` COM 或 `SHFileOperation`/`IFileOperation`。
  - 计划任务/服务：对应的 `windows` API。
  - 硬件/指标：WMI（`wmi` crate）或 PDH 性能计数器（`windows` PerfLib）。

> 阶段 1 复用现有 PowerShell 脚本也**直接继承第 10 轮修复的 4 个「真机 100% 失效」缺陷修复与命令注入防护**——这是重大风险规避。

### 2.3 构建与工程结构（cargo workspace）

> ✅ 已按拍板决策对齐为 [tasks.md §0](../tasks.md) §0.1 的目标结构：

```
SysMaster-Pro/
├─ src/                        # React 18 + TS + Vite 前端（Tauri 2 webview UI）
├─ src-tauri/                  # Tauri 宿主（窗口/托盘/快捷键/IPC 入口）
├─ crates/                     # cargo workspace
│  ├─ sm-core/                 # 无 UI 依赖：状态、调度、维护编排、数据契约
│  ├─ sm-sys/                  # Windows 系统交互（阶段1: PS 脚本; 阶段2: windows-rs 原生）
│  ├─ sm-elevate/              # 提权代理（Rust 重写现有 C++ elevated_helper）
│  └─ sm-app/                  # 业务编排（承接 lib/modules/ 职责）
├─ scripts/                    # 迁移后的门禁等价物（Rust 栈）
└─ installer                   # Tauri bundler（NSIS/MSI）单文件分发
```

<details>
<summary>初稿结构（egui/iced 时代，已废弃，仅存档）</summary>

```
sysmaster-rs/
├─ Cargo.toml                 # workspace
├─ crates/
│  ├─ sysmaster-core/         # 无 UI 依赖：状态、调度、维护编排、数据契约
│  ├─ sysmaster-system/       # Windows 系统交互（阶段1: PS 脚本; 阶段2: windows-rs 原生）
│  ├─ sysmaster-gui/          # egui/iced 表示层（仅依赖 core）
│  └─ sysmaster-cli/          # 可选：无头自检/CI 验证命令
├─ scripts/                   # 迁移后的门禁等价物（Rust 栈）
└─ build.rs / installer       # 单文件分发（沿用现有 windows/ C++ runner 思路）
```
</details>
- **core 零 UI 依赖**是硬约束：现有 `AppController`（ChangeNotifier）已把状态与 UI 分离，迁移为 `sysmaster-core` 的 `AppState`（可观测状态，如 `tokio::sync::watch` 或 `Notify`+共享 `Arc<Mutex<>>`），GUI 仅订阅并渲染。
- 异步/实时采样：用 **tokio** 复现现有 Dart 周期定时器（`Timer.periodic` 等价 `tokio::time::interval`）、空闲触发器、节流。

### 2.4 状态/UI 分离（必须保留的核心架构约束）
现有 `AppController` 7 个 mixin 分片 + 注入式探针（`MaintenanceExecutor` 注入 `_trimMemoryFn` 等，v1.8.165 修复测试超时）——这套「可测试、无 UI 依赖」的范式是迁移的**架构资产**，必须原样保留到 `sysmaster-core`：
- `refreshProcesses`/`refreshConnections`/`refreshStartupItems`/`refreshLargeFiles` → core 的异步采样任务。
- `listOk`/`listMessage` 三态语义 → core 的状态字段（Rust `bool` + 中文 `String`）。
- 注入式探针 → Rust 用 `trait`/`Box<dyn Fn>` 注入，单测替换真实 Windows 调用。

---

## 3. Windows API 层映射表（Dart 服务 → Windows 机制 → Rust 实现）

| 现有 Dart 服务 (`_io`) | Windows 机制 | 阶段1 Rust（保真） | 阶段2 Rust（原生） |
|------------------------|--------------|--------------------|--------------------|
| `process_service_io` | `Get-Process` | `Command("powershell","Get-Process")` | `sysinfo` / Toolhelp32 |
| `system_metrics_io` | CIM `Win32_Processor`/`Win32_PerfFormattedData_*`/`Win32_OperatingSystem`/`Win32_LogicalDisk` | 复用现有 CIM 脚本 | `windows` PDH / WMI |
| `network_connection_service_io` | `Get-NetTCPConnection`/`Get-NetUDPEndpoint` + `Get-Process` 关联 | 复用现有脚本 | `windows` IP Helper `GetExtendedTcpTable` |
| `hardware_service_io` | CIM `Win32_Processor`/`Win32_VideoController`/`Win32_BaseBoard`/`Win32_ComputerSystem`/`Win32_DiskDrive` | 复用现有 CIM 脚本 | `windows` WMI |
| `ping_service_io` | `ping.exe`（argv，无 shell） | `Command("ping.exe",[...])` | `ping` crate / raw socket |
| `memory_trim_io` | `kernel32!EmptyWorkingSet` P/Invoke | 同（已原生）→ `windows::Windows::Win32::System::Memory::EmptyWorkingSet` | 同上 |
| `junk_clean_service_io` | Shell.Application COM `MoveHere`（回收站） | 复用现有脚本（含 base64 注入防护） | `windows` COM / `IFileOperation` |
| `startup_service_io` + `startup_service_script` | 注册表 Run/RunOnce（HKCU/HKLM+Wow6432Node）/ 启动文件夹 / 计划任务（Logon）/ 系统服务（Automatic） | 复用现有脚本（已修复累加器/空格截断/单元素数组退化） | `winreg` + 任务计划 API + 服务管理 API |
| `large_file_service_io` | `Get-ChildItem -Recurse` >1GB，限时 420s | 复用现有脚本 | `walkdir`/`ignore` 遍历系统盘 |
| `startup_inspection_io`（T-16 只读巡检） | 注册表 Run + 启动文件夹（只读） | 复用脚本 | 合并入 startup 原生实现 |
| `log_archive_io` | 扫描过期日志文件 | `walkdir` | 同上 |
| `system_load_io` | PowerShell 轻量探测 | 复用脚本 | 原生 |
| `idle_trigger_service` | 无（定时器 + 活动基准） | tokio 定时器 + 活动钩子 | 同上 |

> ⚠️ **命令注入防护必须原样迁移**：`junk_clean_service` 的 base64(UTF-8(JSON)) 通道（第 10 轮修复 `$(...)` 子表达式注入）是安全关键项，Rust 侧仍必须经 base64 通道，不得退回字符串拼接。

---

## 4. 模块映射表（Dart → Rust crate/模块）

### 4.1 表示层 (`lib/screens/*`, `lib/ui/*`, `lib/widgets/*`, `lib/theme/*`) → `src/`（React 18 + TS，Tauri 2 webview）

> ✅ 拍板后落点：Dart Screen → React 页面组件（`src/screens/*`），自定义 Widget → React 组件 + Recharts，主题 → CSS 设计令牌（`src/theme/`），状态 → Zustand store（承接 `lib/providers/`）。下表的 `gui/*.rs` 落点为初稿（egui）存档，按 Tauri 决策改读为对应 React 模块。
| Dart 文件 | Rust 落点 | 备注 |
|-----------|-----------|------|
| `main.dart` | `sysmaster-gui/src/main.rs` | 入口、窗口创建 |
| `ui/main_shell*.dart` | `gui/app.rs` + 屏幕路由表 | 主壳编排（现有已 ≤200 行，直接对应） |
| `ui/main_shell_keys.dart` | `gui/keys.rs` | 全局快捷键（`shortcut_contract_scan` 锁定契约） |
| `ui/app_sidebar / app_top_bar / command_palette / nav_items / quick_optimize_dialog` | `gui/widgets/{sidebar,topbar,palette,...}.rs` | |
| `screens/dashboard_screen.dart` | `gui/screens/dashboard.rs` | 仪表盘（实时采样 + 自定义绘制） |
| `screens/process_screen / network_screen(+tab) / cleaner_screen / startup_screen / optimizer_screen / tasks_screen(+dialog/parts) / logs_screen / settings_screen / about_screen` | `gui/screens/*.rs` | 12 屏一一对应 |
| `widgets/glass_card / metric_card / health_score_dial / sparkline / status_badge / demo_data_notice / unwired_feature_notice / fluent_widgets` | `gui/widgets/*.rs`（egui `Painter`/iced `Canvas`） | 自定义绘制核心 |

### 4.2 业务逻辑层 (`lib/controllers/*`) → `sysmaster-core`
| Dart 文件 | Rust 落点 |
|-----------|-----------|
| `app_controller.dart`（基类 + 状态字段 + 抽象桩） | `core/app_state.rs` + `core/traits.rs`（抽象方法 trait） |
| `app_controller_data.dart`（种子/初始化/日志/空闲触发） | `core/data.rs` |
| `app_controller_sampling.dart`（进程/连接定时器） | `core/sampling.rs` |
| `app_controller_metric_sample.dart` | `core/metric_sample.rs` |
| `app_controller_handlers.dart`（清理/自启/优化/一键体检） | `core/handlers.rs` |
| `app_controller_tasks.dart`（定时维护/空闲编排） | `core/tasks.rs` |
| `app_controller_process.dart`（真实结束进程） | `core/process.rs` |
| `app_controller_memory.dart`（真实内存整理） | `core/memory.rs` |
| `idle_trigger_service.dart` | `core/idle.rs` |
| `maintenance_executor.dart` | `core/maintenance.rs`（注入式 trait 探针） |

### 4.3 数据层 (`lib/models/*`) → `sysmaster-core/src/models/*`（serde）
`system_models.dart`（barrel）、`system_metric.dart`、`process.dart`、`network.dart`、`startup_item.dart`、`cleaner.dart`、`optimizer_item.dart`、`maintenance_task.dart`、`log_record.dart`、`hardware_spec.dart`、`app_prefs.dart` → Rust `struct` + `#[derive(Serialize, Deserialize)]`，字段可空性（`Option<f64>` 等）**逐字段对齐**现有可空语义（`SystemMetric` 的 `null`=未测得）。

### 4.4 数据访问 / 配置 → `sysmaster-core`
| Dart | Rust |
|------|------|
| `app_prefs.dart`（SharedPreferences） | `confy` / `directories` + JSON 配置文件（沿用现有 `config/app_config.json` 约定） |
| `mock/seed_data.dart` | 彻底移除——迁移后**无种子数据**（现有 T-21 已移除两处 seed，其余如 networkApps/optimizations/logs/tasks 也需确认是否仍依赖 seed：若依赖，迁移时必须改为真实采集或显式标注「未接入」，不得编造） |

### 4.5 系统交互层 (`lib/services/*_io`) → `sysmaster-system`
按 §3 映射表，每个 `_io` 服务 → `system/src/<domain>.rs`，双实现（`ps`/`native`）由 feature flag 或运行时配置切换，对齐现有 `_io`/`_web` 条件导出（web 版在非 Windows 返回三态 `failed`，Rust 侧对应「非 Windows 平台返回 Err/未采集」）。

### 4.6 工具与跨切面 (`lib/utils/*`) → `sysmaster-core/src/utils/*`
`format.dart`（`kNetFullScaleMBs` 等刻度常量、单位换算、`cim_unit_convert.dart`）→ Rust 常量 + 函数，**刻度口径必须逐常量对齐**（第 8 轮修复的网络吞吐满量程不一致即源于刻度各自发明）。

---

## 5. 数据模型映射要点
- **可空语义**：`SystemMetric.cpuPercent: null` 表示「本次未测得」——Rust 一律 `Option<f64>`，**绝不默认 0**。这是「缺键 ≠ 零」反 pattern 的核心，迁移必须保留。
- **三态结果契约**（`platform_call_result.dart`）：`ok`/`fallback`/`failed` + `degradedFields`/`message` → Rust `enum PlatformCall<T> { Ok(T), Fallback(T, Vec<String>), Failed(String) }`。`fallback` 须列出退化字段名，`failed` 须带中文原因。
- **列表如实语义**：`startupListOk`/`largeFileListOk`/`connectionListOk` 等 → 空列表 + `ok=false` 时 GUI **不得**渲染成「本机无数据」；`ok=true` 时如实标注「本机真实数据」。
- **累计释放量口径**：`cumulativeDiskCleanedGB` 仅按**真实释放量**累加（第 10 轮修复 c4/c5 谎报）；Rust 侧同口径。

---

## 6. 状态与控制器迁移
- `AppController extends ChangeNotifier` → `sysmaster-core` 的 `AppState`，用 `tokio::sync::watch::Sender<Snapshot>` 或 `Arc<RwLock<State>>` + 变更通知，GUI 订阅重绘（等价 `ListenableBuilder`）。
- 7 个 mixin 分片 → 7 个 `core` 子模块，跨模块调用方法在 `traits.rs` 声明 trait（等价 Dart 基类抽象桩 + 字段集中基类）。
- 注入式探针（`MaintenanceExecutor` 构造注入 `trimMemory`/`inspectStartup`/`scanLogs`）→ Rust 用 `Box<dyn MaintenanceProbe>` 或闭包注入，单测替换，避免单测真拉 PowerShell（v1.8.165 教训）。

---

## 7. UI 迁移要点
- **自定义绘制**：`CustomPainter`（迷你折线/健康盘/玻璃卡） → React 组件 + Recharts / SVG，逐组件等价。
- **主题**：`theme/app_theme.dart`（Fluent 玻璃风、明/暗） → Rust 主题常量 + 绘制样式。
- **快捷键契约**：`main_shell_keys.dart` 的 `Ctrl+K`/`Ctrl+Shift+O`/`Ctrl+Shift+C`/`Ctrl+Shift+M` + `isShiftPressed` 判别式 → Rust 全局键盘钩子，**必须保持契约**，并由迁移后的 `shortcut_contract_scan` 等价物锁定（第 8 轮教训：重建时静默改写契约）。
- **命令面板 / 导航 / 简单-专家模式**：现有 `command_palette.dart`/`nav_items.dart`/`settings_screen` 的 UI 模式持久化 → 对应 Rust 模块。

---

## 8. 行为一致性清单（「如实」数据契约，迁移不得退步）
现有实现经多轮审查建立的红线，Rust 版必须逐条满足：
1. 不编造任何指标/容量/延迟/温度；无可靠来源的字段（GPU 温度、显存、开机延迟秒数、大文件分类）一律 `null`/「未接入」，不反推、不写死。
2. 采集失败 = 失败（三态），不静默回落占位数据（T-19 根因）。
3. 缺键 ≠ 零（指标缺测留 `null`，非 0）。
4. 列表空 + 未采集 ≠ 本机无该项（启动项/大文件/连接）。
5. `c4`/`c5`（回收站残留/分散日志）无映射目录则**如实显示「未清理」**，不谎报「已清理」。
6. 清理仅白名单安全目录；真实释放量累加，非真实删除不累加。
7. 回收站软删走 base64 通道，防命令注入。
8. 单元素数组 / 超时预算 / 路径空格截断等第 10 轮修复的**真机失效缺陷**，Rust 复用现有脚本即继承修复；阶段2 原生重写时须以集成测试复验同等数量级。

---

## 9. 分阶段实施计划

> ✅ 拍板后阶段划分以 [tasks.md §0](../tasks.md) §0.3 的 **M-01~M-24（P0~P3）** 为准；下表为初稿阶段（P0~P6），P3「sysmaster-gui」对应现方案的 M-15~M-20（React 逐屏 UI），P5 原生替换对应 M-06~M-14 内的 windows-rs 渐进项。

| 阶段 | 范围 | 交付物 | 验收 |
|------|------|--------|------|
| **P0 立项与脚手架** | 本规格定稿 + 用户拍板 §2 选型；cargo workspace 初始化；CI 等价（cargo clippy/test + 版本一致性门禁 Rust 版 + 大文件门禁） | workspace + CI 绿灯 | 空壳可构建、门禁在 |
| **P1 系统交互层（保真）** | `sysmaster-system` 用 `Command` 复用全部现有 PowerShell 脚本；三态契约 + 注入探针 | 全部 `_io` 服务 Rust 等价 | 真机实跑数量级与现有一致（自启项 ~82、大文件可完成） |
| **P2 核心层** | `sysmaster-core`：models（serde）+ AppState + 7 子模块 + 调度器 + MaintenanceExecutor（注入） | 无 UI 可单测的核心 | `cargo test` 覆盖采样/维护/空闲编排，注入桩毫秒级 |
| **P3 表示层** | `sysmaster-gui`：egui 主壳 + 12 屏 + 自定义 Widget + 主题 + 快捷键 + 命令面板 | 可运行的原生 GUI | 屏幕渲染/交互等价；快捷键契约锁定 |
| **P4 打磨** | 明/暗主题、动画平滑、简单-专家模式、设置持久化、审计日志 UI | 体验等价 | 视觉得分一致 |
| **P5 原生替换** | feature flag 切换：高频/敏感 PS 调用 → `windows-rs` 原生（内存整理/进程/网络/注册表/回收站/硬件） | 可选原生后端 | 同等数量级 + 集成测试；保留 PS 后端作降级 |
| **P6 验收与切换** | 全量验收（§1.2/§11）；冻结 Dart 产物，Rust 成为主发布物 | 发布物切换 | DoD 全绿 |

> 建议**优先 P1→P2→P3 的「保真复用 PowerShell」路径**先达到可运行等价物，再在 P5 渐进替换为原生——这把"功能一致"风险压到最低，把"性能/纯净"作为后续优化。

---

## 10. 风险与未决决策（开工前必须拍板）

> ✅ **1/2 已拍板（2026-10-15）**：GUI 框架 = **Tauri 2**（非 egui/iced）；系统交互 = 阶段 1 PowerShell 保真起步、阶段 2 windows-rs 原生渐进（对应 tasks.md §0 的 M-06~M-14 系统层任务）。以下保留待拍板记录：

1. ~~**【决策】GUI 框架**：egui（推荐）vs iced（结构化备选）~~ → ✅ 已拍板 **Tauri 2 + React 18/TS/Vite**。
2. **【决策】是否保留 web 双实现**：现有 `_web` 仅在非 Windows 返回三态失败，Rust 侧若仅支持 Windows 可直接移除（简化），但需在门禁/文档中显式说明不支持 web。
3. **【风险】seed 残留**：`seed_data.dart` 中 `networkApps`/`optimizations`/`logs`/`tasks` 是否仍被 UI 依赖？迁移前须盘点，凡依赖处改为真实采集或显式「未接入」，杜绝编造。
4. **【风险】UI 动画/图表保真**：React/Recharts 实现平滑动画与 Flutter 等效的视觉工作量需评估（原生窗口体感亦受 Tauri webview 影响）。
5. **【风险】安装/分发**：现有 `windows/` C++ runner 的单文件分发方案需为 Tauri 产物重新设计（`cargo tauri build` + NSIS/MSI bundler）。
6. **【风险】工具链**：本机 Flutter/Dart 工具链曾损坏；Rust 工具链须先确认可用（`cargo`/`rustup`/Windows SDK + Node/pnpm）再开工。

---

## 11. 验收 / 完成定义 (DoD)
- [ ] `src/` + `src-tauri/` + `crates/` workspace 可构建并产出原生 Windows 可执行文件（`cargo tauri build` 单文件/安装包分发）。
- [ ] 全部 `cargo clippy`（零警告）+ `cargo test`（含注入式探针单测、三态契约、如实语义）通过。
- [ ] 真机实跑：进程/指标/网络/硬件/ping/自启项/大文件/回收站/内存整理/日志归档，输出数量级与现有 PowerShell 实跑一致。
- [ ] §8 行为一致性清单 8 条逐条由测试或审计锁定。
- [ ] 快捷键契约在新 UI 行为一致，且被迁移后的 `shortcut_contract_scan` 等价物锁定。
- [ ] 版本一致性门禁在 Rust 栈重实现并保持「单一来源」纪律。
- [ ] `docs/tasks.md` 新增对应 Rust 迁移任务条目（建议 R-13 或 M-01~M-0n），`ROADMAP.md` 将「Rust 集成」从畅想升级为正式条目。
- [ ] 本规格（§9 阶段全部完成）后，Dart/Flutter 产物冻结，Rust 成为唯一发布物。

---

## 12. 待办（立项后）
- [x] 用户拍板 §2 / §10 决策项（✅ 2026-10-15：Tauri 2 + React 18/TS/Vite、一次性重写、Zustand）。
- [x] 在 `docs/ROADMAP.md` 新增 Rust 迁移正式条目（R-13，🔵 进行中）。
- [x] 在 `docs/tasks.md` 新增迁移任务分解（§0，M-01~M-24，**任务进度唯一来源**）。
- [🟡] P0 脚手架（M-01~M-05）：`crates/` workspace 四 crate 已建立（M-01）；Rust 版 CI 门禁已落地于 `.github/workflows/build.yml` 的 `rust` job（fmt / clippy / build / test / cargo-deny，与 `flutter` job 双栈并行）；⛔ **本机无 Rust 工具链，`cargo clippy/fmt/test` 尚未实跑**，M-01 未验证；`src/`（M-03）与 `src-tauri/`（M-02）未开工。

---

## 13. P0 组行为契约（M-02 ~ M-05 · 开工前契约）

> 依 §0.2 原则 1「规范先行」：M-02~M-05 动工前先固化下列契约；契约未定义的功能不得实现，实现后由契约测试锁定。

### 13.1 M-02 · Tauri 2 宿主骨架（`src-tauri/`）

| 契约项 | 约定 |
|---|---|
| 产物名 / 窗口标题 | `SysMaster-Pro`（对齐 `windows/runner` 的 `BINARY_NAME "sysmaster_pro"` 语义），标题随屏显示版本 `v{version}` |
| 窗口默认尺寸 | 宽 1440 × 高 900（对齐 DESIGN.md §9.3 `--maxw:1440px` 设计令牌基线），最小 1024×720 |
| 单实例锁 | `tauri.conf.json` 启用单实例；二次启动聚焦既有窗口而非新开 |
| CSP | `app.security.csp` 显式声明，**禁止** `unsafe-inline` / `unsafe-eval` 与任意 `http:` 源；仅 `self` + `tauri:` / `asset:` |
| 最小化到托盘 | 关闭主窗口 → 最小化到系统托盘（**真实接线**，不得是「死开关」——第 4 轮教训），托盘菜单含「打开 / 退出」 |
| 权限最小化 | `capabilities/` 只授予实际用到的命令与窗口 API，禁用通配 |

### 13.2 M-03 · React + TS + Vite 前端骨架（`src/`）

| 契约项 | 约定 |
|---|---|
| 包管理器 | **npm**（沿用仓库现有 `package.json` / `package-lock.json`，与 `site/`、`server/` 一致，避免第二套 lock） |
| 路由 | 18 条路由占位，与 `lib/screens/` 现有 10 个顶级导航屏 + 子页一一对应（对齐 P2 的 M-15~M-19） |
| 主题令牌 | 三套：dark / light / highContrast，取值对齐 `docs/design/*` 与 DESIGN.md §9.3（`--maxw:1440px`、`--gold-deep:#B8914C`、间距 `--sp-*` = 4/8/16/24/40/64/96） |
| 状态管理 | Zustand（承接 `lib/controllers/` + `lib/providers/`），不可变视图 + 卸载取消订阅 |
| 校验门禁 | `tsc --noEmit` 与 ESLint 必须清零方可算完成 |

### 13.3 M-04 · IPC 契约层

| 契约项 | 约定 |
|---|---|
| 命令面 | `invoke` 命令名统一 `snake_case`，与 `lib/services/*_io.dart` 的 12 个采集服务调用面一一映射 |
| 事件面 | `event` 用于采样推送与流式进度（大文件枚举、清理进度），命名 `domain:event` |
| 类型真源 | Rust `serde` 结构 ↔ TS interface **单一真源优先**（`ts-rs` 生成）；若双侧手写，**必须有契约测试锁定**，禁止静默漂移 |
| 三态过 IPC | §5 的三态契约（`PlatformCall<T>` = `Ok` / `Fallback(T, Vec<String>)` / `Failed(String)`）**必须原样透传到前端**，禁止在 IPC 边界把 `Fallback`/`Failed` 退化成默认值（第 7 轮教训：失败被 `catch` 成默认值是四个问题的共同根源） |
| 如实语义 | 指标缺测得 `None` ⇒ 前端 `null` ⇒ 渲染「未接入」，**绝不**渲染成 0（§8 红线 3） |

### 13.4 M-05 · 窗口状态持久化

| 契约项 | 约定 |
|---|---|
| 存储位置 | `%USERPROFILE%\Documents\window_state.json`（与现有 `WindowStateService` **格式兼容**，便于并行期对照） |
| 写入时机 | 尺寸/位置变更**防抖**（建议 500ms）后写入，避免每次 resize 落盘 |
| 边界保护 | 最大化 / 最小化状态不写入；恢复时若目标位置超出当前显示器工作区，回退到居中默认（防窗口「消失」） |
| 失败语义 | 读写失败不影响启动（降级为默认尺寸），但须如实记录，不得静默吞异常 |

> ⚠️ **工具链前置**：M-02/M-03 的实现需 Rust（`cargo`）与 Node/npm（`tsc`）工具链就绪；M-02 另需 Windows SDK 与 WebView2。当前本机**无 Rust 工具链**，故上述契约先固化、实现待工具链（详见 `docs/tasks.md` §0.3 阻塞说明）。
