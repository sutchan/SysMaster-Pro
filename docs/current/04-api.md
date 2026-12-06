# API 接口文档

**文档版本**: 1.8.225
**更新日期**: 2026-11-30
**作者**: Sut
**对应应用版本**: 1.8.225

> 本项目是**本地桌面应用，不提供 HTTP 服务**。所谓「API」指 Tauri IPC 命令面（13 项）与事件面（4 项）。本文用 OpenAPI 3.1 的**结构约定**描述该 IPC 契约，机器可读定义见 [`openapi.yaml`](openapi.yaml)。`servers.url = ipc://tauri` 是概念标识，**不代表可网络访问**。事实来源：`src-tauri/src/commands.rs`、`crates/sm-app/src/{ipc,collection}.rs`、`crates/sm-core/src/models/*`。

## 1. 通用约定

### 1.1 调用形式

```json
{
  "command": "query_process_name",
  "args": { "pid": 1234 }
}
```

- 命令名：`snake_case`，与 `INVOKE_COMMANDS` 一一对应，由契约测试锁定（13 项）。
- 参数：按命令定义逐项传入；无参数命令传空对象。
- 事件：`domain:event`，由宿主 `AppHandle::emit` 推送；前端订阅后消费。

### 1.2 统一返回封装 `PlatformCall<T>`

| 字段 | 类型 | 说明 |
|------|------|------|
| `status` | `"ok" \| "fallback" \| "failed"` | 三态：真实成功 / 部分退化 / 完全失败 |
| `value` | `T \| null` | `ok`/`fallback` 必有；`failed` 必为 `null` |
| `message` | `string` | `failed` 时为中文可展示原因；其余为空串 |
| `degradedFields` | `string[]` | `fallback` 时非空，列出退化字段；其余为空数组 |

补充规则：

- `CollectList<T>` 作为 `value` 时含 `items: T[]`、`ok: boolean`、`message: string`；`ok=false` 且空列表**表示采集失败**，禁止解释为「本机无数据」。
- `PlatformCall::neutral()` 表示**未执行**：`status="ok"` 但 `value=null`，不得视为成功读到数据。
- 数值字段的 `null` 表示**未测得**，禁止以 `0` 代替。

### 1.3 错误码定义

接口**不返回数字错误码**；错误通过 `status="failed"` + `message` 表达。下表为文档侧分类，便于排查，不是运行时枚举值。

| 分类码 | 触发条件 | 典型 message | 处置 |
|--------|----------|--------------|------|
| `E-ARG-001` | `end_process` 未提供 `expected_name` 或为空 | 结束进程必须提供预期进程名（PID 身份复核） | 补全预期名称后重试 |
| `E-ARG-002` | `run_maintenance` 收到未知 action | 未知维护动作（仅支持 clean_junk / trim_memory） | 改用白名单 action |
| `E-PERM-001` | 采集 / 写操作权限不足或平台 API 拒绝 | 由 `sm-sys` 原始中文原因透传 | 检查权限 / 以管理员身份运行 |
| `E-ENV-001` | `TEMP` / `WINDIR` / `SYSTEMDRIVE` 缺失导致路径校验 fail-closed | 环境变量缺失，已拒绝路径操作 | 补齐环境变量 |
| `E-COLLECT-001` | 列表采集失败（`CollectList.ok=false`） | 采集失败原因 | 按 message 排查，勿当作空数据 |
| `E-UNKNOWN` | 其他底层错误 | 原始错误文本（已脱敏） | 提交 Issue 并附复现步骤 |

业务层「拒绝但不算调用失败」的情形（如受保护进程、自启项开关被拒）返回 `status="ok"` 且载荷内 `ok=false` + `message` 说明原因，须一并检查。

## 2. 命令清单

### 2.1 `collect_metrics`

- 方法：IPC invoke；参数：无
- 返回：`PlatformCall<SystemMetric>`
- 载荷要点：`cpuPercent` / `ramUsedGB` / `ramTotalGB` / `diskUsedGB` / `diskTotalGB` / `netDownloadMBs` / `netUploadMBs` / `cpuCoreUsages` / `healthScore`；`cpuTemp`、`gpuPercent`、`gpuTemp`、`vramUsedGB`、`vramTotalGB`、`pingMs` 恒为 `null`。
- 示例：

```json
{
  "status": "ok",
  "value": {
    "cpuPercent": 12.5,
    "cpuTemp": null,
    "cpuFreqGHz": 3.4,
    "cpuCoreUsages": [9.1, 14.2],
    "ramUsedGB": 8.0,
    "ramTotalGB": 16.0,
    "gpuPercent": null,
    "pingMs": null,
    "healthScore": 88
  },
  "message": "",
  "degradedFields": []
}
```

### 2.2 `list_processes`

- 参数：无；返回：`PlatformCall<CollectList<ProcessInfo>>`
- `ProcessInfo`：`pid:int`、`name:string`、`cpuPercent:number|null`、`workingSetMB:number|null`、`isSystem:boolean`
- 示例（采集失败）：`status="failed"`、`value=null`、`message` 为原因；不得把 `items:[]` 当作空进程表。

### 2.3 `query_process_name`

- 参数：`pid: int64`（必填）
- 返回：`PlatformCall<ProcessNameQuery>`（`pid`、`name`）

### 2.4 `end_process`

- 参数：`pid: int64`（必填）、`expected_name: string|null`（**事实必填**：缺失或空白直接 `E-ARG-001`）
- 返回：`PlatformCall<ProcessTerminateResult>`（`pid`、`ok`、`message`）
- 关键逻辑：`sm-sys` 拒绝受保护进程；宿主以 `expected_name` 复核 PID 当前身份，消弭 PID 复用竞态（TOCTOU）。`ok=false` 须如实展示。

### 2.5 `list_connections`

- 参数：无；返回：`PlatformCall<CollectList<NetworkConnection>>`
- `NetworkConnection`：`protocol`、`localAddress`、`remoteAddress`、`state`、`processName`、`pid`

### 2.6 `probe_network_latency`

- 参数：`target: string`（必填，主机名或 IP）
- 返回：`PlatformCall<LatencyResult>`（`target`、`pingMs:int|null`、`message`）
- 唯一调用外部进程 `ping.exe` 的路径，参数离散传递，不经 shell。

### 2.7 `list_startup_items`

- 参数：无；返回：`PlatformCall<CollectList<StartupItem>>`
- `StartupItem`：`id`、`name`、`publisher`、`path`、`type`（注册表 / 服务 / 计划任务）、`impact`、`bootDelaySeconds`、`isEnabled`

### 2.8 `toggle_startup_item`

- 参数：`id: string`（必填）、`enabled: boolean`（必填）
- 返回：`PlatformCall<StartupToggleResult>`（`id`、`enabled`、`ok`、`message`）
- 写操作：`ok=false` 表示系统拒绝，不得在界面显示切换成功。

### 2.9 `clean_junk`

- 参数：无；返回：`PlatformCall<CleanResult>`
- `CleanResult`：`fileCount:int`、`cleanedBytes:int`、`categories:string[]`、`message`
- 进度事件：`clean:progress`，载荷 `{ phase: "done", ok: boolean, bytes: number }`
- 范围：白名单分类（系统 Temp / 浏览器缓存 / WinUpdate 下载），回收站软删。

### 2.10 `trim_memory`

- 参数：无；返回：`PlatformCall<TrimResult>`
- `TrimResult`：`trimmedCount:int`、`failedCount:int`、`freedMB:number`、`message`

### 2.11 `list_large_files`

- 参数：无；返回：`PlatformCall<CollectList<LargeFileItem>>`
- `LargeFileItem`：`name`、`path`、`sizeGB`、`category`、`lastModified`（ISO-8601）、`isSelected`
- 进度事件：`largefile:progress`，载荷 `{ phase: "scanning", scanned: number }`（每约 1000 文件一次）。

### 2.12 `collect_hardware`

- 参数：无；返回：`PlatformCall<HardwareInfo>`
- `HardwareInfo`：`cpuName`、`cpuPhysicalCores`、`cpuLogicalCores`、`ramTotalGB`、`gpuName`、`motherboard`、`disks: DiskInfo[]`、`smart: SmartInfo|null`
- 🚧 `disks` 当前为空；`smart.status` 恒为「未接入」；`DiskHealth.lifeLeftPercent` / `temperatureC` 与 `SmartInfo` 同名字段为 `null`。

### 2.13 `run_maintenance`

- 参数：`action: string`（必填，当前仅 `clean_junk` / `trim_memory`）
- 返回：`PlatformCall<MaintenanceResult>`（`action`、`ok`、`detail`、`freedRamGB`、`freedDiskGB`）
- 未知 action 返回 `ok=false` + `detail` 说明允许值，不抛异常、不谎报成功。

## 3. 事件契约

| 事件名 | 载荷 | 当前状态 |
|--------|------|----------|
| `clean:progress` | `{ phase, ok, bytes }` | ✅ 有 emit |
| `largefile:progress` | `{ phase, scanned }` | ✅ 有 emit |
| `metrics:sample` | 未定义 | 🚧 无发送点 |
| `system:notify` | 未定义 | 🚧 无发送点 |

> 事件名由 `EVENT_CHANNELS` 锁定为 4 项。未定义载荷的事件**不得被前端当作稳定契约使用**；补齐前请在 `docs/tasks.md` 跟踪。

## 4. 兼容性与变更

- 契约变更必须同步修改 `crates/sm-app/src/ipc.rs` 与前端 TypeScript 侧常量，否则 `ipc_contract_test.rs` 失败。
- 字段重命名属于破坏性变更：按 `CONTRIBUTING.md §11` 走版本 bump 与 CHANGELOG 小节；不得静默退化三态。
- 新增对外展示位须同步追加到 `scripts/check_version_consistency.mjs` 的 `positions` 数组。

错误排查见 [`06-faq.md`](06-faq.md)；接口层改进项见 [`07-optimization.md`](07-optimization.md)。
