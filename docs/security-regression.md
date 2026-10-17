# 安全回归审计（M-23）

> SEC-001 ~ SEC-010 逐条对照 Rust/Tauri 实现状态。红线：不得把「未验证」写成「已防护」。
> 本文件记录**代码层已落地**的缓解措施与**尚待 CI / 真机验证**的缺口。

- 记录时间戳：2026-10-17 (UTC+8)
- 项目版本：v1.8.172
- 关联：`docs/tasks.md §0.3 M-23`、`docs/rust-migration/rust-migration-plan.md §8`

## 逐条状态

| 编号 | 安全项 | 实现与位置 | 状态 |
|------|--------|------------|------|
| SEC-001 | 命令注入 0 容忍 | 原生 windows-rs 采集（`sm-sys/*`）替代 PowerShell 拼接；`probe_network_latency` 经 `ping.exe` 且目标以 `Command::arg` 独立传入，不经 shell；`sm-elevate` 参数严格校验 | ✅ 代码层已缓解 |
| SEC-002 | base64 参数通道 | 原生路径已消除 PowerShell 往返；base64 通道仅作**保留兜底**（若未来某能力仍需 PS） | ✅ 结构上消除（保留兜底） |
| SEC-003 | 提权白名单 + 一次性 token | `sm-elevate`：白名单 op + 参数校验（拒绝 `..` 遍历）+ 一次性 token 握手 | 🟡 逻辑已实现；`runas` 拉起与宿主 `--elevated` 分发待接线 / CI |
| SEC-004 | 回收站软删白名单 | `sm-sys/cleanup.rs` 仅 `%TEMP%` / `%WINDIR%\Temp`，经 `SHFileOperationW + FOF_ALLOWUNDO`，不触用户文档 | ✅ 代码层已缓解 |
| SEC-005 | 路径穿越 | `sm-elevate` 拒绝含 `..` 的路径；前端文件/目录操作以结构化 API 为主 | 🟡 部分（ elevate 侧已校验；大文件遍历等读路径待真机复核） |
| SEC-006 | PID 复用误杀 | 结束进程前 `query_process_name` 实时复核 PID 归属（前端 `stores/system.ts`）；`trim_memory` 跳过 `is_system` 与 `pid<=4` | ✅ 代码层已缓解 |
| SEC-007 | XSS | React 渲染不使用 `dangerouslySetInnerHTML`；用户输入仅作文本展示 | ✅ 代码层已缓解 |
| SEC-008 | 密钥 / token 不落日志 | `sm-core` `LogManager` 脱敏 base64 长令牌（≥24 字符）→ `<REDACTED>` | ✅ 代码层已缓解 |
| SEC-009 | 日志脱敏 | `LogManager::sanitize_line`：`Users\<name>` → `Users\***` + base64 令牌脱敏 | ✅ 代码层已缓解 |
| SEC-010 | CSP / Tauri 权限最小化 | `src-tauri/tauri.conf.json` CSP 禁 `unsafe-inline`/`unsafe-eval`；`capabilities/default.json` 5 条显式权限、无通配 | ✅ 代码层已缓解 |

## 维护执行器安全（M-14）
- `MaintenanceExecutor` 注入式探针：单测注入假探针，**不在测试中触碰真实平台**。
- 计数为 0 ⇒ `ok=false`，**不伪造释放量**；重入守卫拒绝并发执行。
- `IdleTrigger` 纯函数 + 单调性保护（忽略回拨时钟），CPU 门限 + 重入守卫避免打扰用户。

## 待验证（如实，不谎报）
- 原生 windows-rs 代码（SEC-001/004/006）与 `sm-elevate` runas（SEC-003）**未经本机编译**，以 CI 宿主门禁 + 真机为准。
- 前端 TS（SEC-007/008）未经本机 tsc/vitest，以 CI 为准。
- 逐条**动态验证**（真机跑采集/清理/提权）尚未执行，需在 MS-2 出口前完成。

## 结论
- 代码层：SEC-001/002/004/006/007/008/009/010 已落地；SEC-003 逻辑已实现待接线；SEC-005 部分。
- 门禁：以上均待 CI（rust + 前端）与真机复核后方可标「已验证」。
