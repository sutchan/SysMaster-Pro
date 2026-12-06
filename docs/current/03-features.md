# 功能模块说明

**文档版本**: 1.8.225
**更新日期**: 2026-11-30
**作者**: Sut
**对应应用版本**: 1.8.225

> 本文描述**当前代码真实具备**的能力。🚧 表示占位 / 未接入；不得据此推断为可用能力。事实来源：`crates/sm-ui/src/screen.rs`、`src-tauri/src/commands.rs`、`crates/sm-app/src/collection.rs`、`crates/sm-core/src/models/*`。

## 1. 模块划分总览

| 层 | crate / 目录 | 职责 | 对外形态 |
|----|--------------|------|----------|
| 展示 | `crates/sm-ui` | 10 屏 Iced 界面、三语文案、主题令牌、侧边栏导航 | binary，无公共库 API |
| 用例 | `crates/sm-app` | 13 个采集 / 写操作门面，统一 `PlatformCall<T>` 三态 | `collection::*`、`PlatformCall` |
| 系统 | `crates/sm-sys` | `windows-rs` 原生采集与写操作（`native` feature 门控） | 领域函数 |
| 底座 | `crates/sm-core` | 模型契约、列表三态、配置、维护编排、空闲触发 | 数据契约与可单测逻辑 |
| 提权 | `crates/sm-elevate` | 提权 token 与 `run_elevated`（🚧 占位） | 独立叶子 crate |
| 宿主 | `src-tauri` | 系统托盘、单实例锁、窗口状态、13 个 IPC 注册（**过渡**，当前发布产物） | `sysmaster-tauri.exe` |

依赖方向严格单向：`sm-ui → sm-app → sm-sys → sm-core`；`sm-elevate` 独立。分层细则见 [`../standards/architecture-spec.md`](../standards/architecture-spec.md)。

## 2. 界面功能（10 屏）

`Screen` 枚举定义 10 个屏位，`is_expert()` 决定可见性（简单版隐藏专家屏即不可达，避免空屏）。稳定标识：屏内容器 `.id("screen:<id>")`、根容器 `screen-root:<id>`、导航按钮 `Tooltip` 文本 `nav:<id>`，三者共用同一 `Screen::id()`（下划线命名，如 `disk_cleanup`）。键盘导航：`Ctrl+Tab` / `Ctrl+方向键` 在可见屏位间循环（专家屏仅专家版可达）。

| 屏位 | 标识 | 模式 | 核心内容 | 数据来源 |
|------|------|------|----------|----------|
| 仪表盘 | `dashboard` | 基础 | CPU / 内存 / 磁盘 / 网络指标与健康分 | `collect_metrics` |
| 启动项 | `startup` | 基础 | 自启项列表、影响等级、开关 | `list_startup_items` / `toggle_startup_item` |
| 内存整理 | `memory` | 基础 | 工作集整理结果与释放量 | `trim_memory` |
| 垃圾清理 | `disk_cleanup` | 基础 | 白名单分类清理、回收站软删 | `clean_junk` + `clean:progress` |
| 系统优化 | `optimize` | 基础 | 优化入口与状态呈现 | 本地逻辑（无独立 IPC） |
| 设置 | `settings` | 基础 | 界面模式（简单 / 专家）、主题（亮 / 暗）、三语切换 | 本地持久化 |
| 进程管理 | `process` | 专家 | 进程列表、PID→名称复核、结束进程 | `list_processes` / `query_process_name` / `end_process` |
| 网络连接 | `network` | 专家 | 连接表与延迟测速 | `list_connections` / `probe_network_latency` |
| 日志查看 | `logs` | 专家 | ✅ 读取最近 200 行真实日志、关键字过滤、空态 / 读取失败区分、脱敏预览、归档索引 | `%LOCALAPPDATA%\SysMaster-Pro\logs\app.log`（2 MiB 轮转） |
| 定时维护 | `maintenance` | 专家 | ✅ 手动执行清理 / 整理；✅ 空闲 30 分钟自动整理内存（60 秒 Tick、重入守卫） | `run_maintenance` / `app/scheduler.rs` |

> 偏好由根 `App` 持有，各屏只渲染并发出消息，避免双向状态同步。语言切换顺序：简体中文 → 繁體中文 → English。

## 3. IPC 命令（13 项）

`INVOKE_COMMANDS` 与 `src-tauri/src/commands.rs` 一一对应，由契约测试锁定数量与命名（禁止静默漂移）。全部命令委托 `sm_app::collection`，宿主层不含业务逻辑。

| 域 | 命令 | 参数 | 返回载荷 |
|----|------|------|----------|
| 指标 | `collect_metrics` | — | `SystemMetric` |
| 进程 | `list_processes` | — | `CollectList<ProcessInfo>` |
| 进程 | `query_process_name` | `pid: i64` | `ProcessNameQuery` |
| 进程 | `end_process` | `pid: i64`, `expected_name: Option<String>` | `ProcessTerminateResult` |
| 网络 | `list_connections` | — | `CollectList<NetworkConnection>` |
| 网络 | `probe_network_latency` | `target: String` | `LatencyResult` |
| 启动项 | `list_startup_items` | — | `CollectList<StartupItem>` |
| 启动项 | `toggle_startup_item` | `id: String`, `enabled: bool` | `StartupToggleResult` |
| 清理 | `clean_junk` | — | `CleanResult` |
| 清理 | `trim_memory` | — | `TrimResult` |
| 清理 | `list_large_files` | — | `CollectList<LargeFileItem>` |
| 硬件 | `collect_hardware` | — | `HardwareInfo` |
| 维护 | `run_maintenance` | `action: String` | `MaintenanceResult` |

事件面 `EVENT_CHANNELS` 共 4 项：`metrics:sample`、`clean:progress`、`largefile:progress`、`system:notify`。**当前仅后两者中的 `clean:progress` / `largefile:progress` 有真实 emit**；其余两项 🚧 无发送点。详细契约见 [`04-api.md`](04-api.md) 与 [`openapi.yaml`](openapi.yaml)。

## 4. 业务流程图

### 4.1 指标采集（只读）

```mermaid
sequenceDiagram
    participant U as 用户
    participant UI as sm-ui 仪表盘
    participant H as src-tauri IPC
    participant A as sm-app 门面
    participant S as sm-sys (windows-rs)
    U->>UI: 打开仪表盘
    UI->>H: collect_metrics
    H->>A: collection::collect_metrics
    A->>S: 原生采样
    S-->>A: Ok(metric) / Err(msg)
    A-->>UI: PlatformCall{status,value,message,degradedFields}
    UI->>U: 渲染实测值；None 渲染「未接入」
```

### 4.2 垃圾清理（写操作 + 真实进度）

```mermaid
flowchart LR
    A[用户点击清理] --> B[白名单分类匹配]
    B --> C[回收站软删]
    C --> D[emit clean:progress]
    D --> E[CleanResult: 文件数/字节/分类]
    E --> F[界面显示实际释放量]
```

### 4.3 结束进程（受保护 + 身份复核）

```mermaid
flowchart TD
    A[end_process pid + expected_name] --> B{expected_name 非空?}
    B -- 否 --> F[Failed: 缺少预期进程名]
    B -- 是 --> C{sm-sys 受保护名单?}
    C -- 是 --> G[Ok result.ok=false 如实回报]
    C -- 否 --> D[复核 PID 当前进程名一致]
    D -- 不一致 --> F
    D -- 一致 --> E[终止进程并返回真实结果]
```

## 5. 关键逻辑与红线

1. **缺测不得编零**：`SystemMetric` 全部数值字段为 `Option`，`None` 表示本次未测得；派生百分比在总量 ≤0 / NaN / ∞ 时返回 `None`，并钳制到 `[0,100]`。UI 必须渲染「未接入」。
2. **列表三态区分**：`CollectList<T>.ok=false` + 空 `items` 表示**采集失败**，不得渲染成「本机无此项」；`ok=true` + 空列表才是真实无数据。
3. **三态原样透传**：`PlatformCall<T>` 的 `ok` / `fallback` / `failed` 不得在 IPC 边界退化为默认值。`neutral()` 表示**未执行**，虽序列化为 `ok` 但 `value=None`，语义不是「成功读到数据」。
4. **失败即失败**：`end_process` 缺 `expected_name` 或空白直接 `Failed`；受保护进程返回 `ok=false`；`run_maintenance` 未知 action 返回 `ok=false` 并列出允许值，禁止「计数 0 恒 ok」。
5. **写操作白名单**：清理仅匹配系统 Temp / 浏览器缓存 / WinUpdate 下载三类；清理采用回收站软删；路径校验依赖 `TEMP` / `WINDIR` / `SYSTEMDRIVE`，缺失时 fail-closed。
6. **真实进度**：长任务（大文件枚举每 1000 文件、清理完成）通过事件回报实测进度，禁止伪进度动画。

## 6. 当前实现边界（🚧）

- `collect_hardware`：`disks` 为空、`smart.status` 恒为「未接入」；CPU 温度、GPU 指标、ping 延迟恒 `None`。
- `sm-elevate`：`run_elevated` 返回「宿主尚未实现 `--elevated` 分发模式」；宿主参数解析未接线。
- 日志读取与空闲调度已接入 UI；`metrics:sample` / `system:notify` 仍无发送点。
- 系统优化屏无独立 IPC 契约；相关能力范围以代码为准，见 `tasks.md §A.1 G-8` 的过度承诺清单。

未完成任务与改进项见 [`../tasks.md`](../tasks.md) 与 [`07-optimization.md`](07-optimization.md)。
