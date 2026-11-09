# 安全回归审计（SEC-001 ~ SEC-013）

**文档版本**: 1.8.210
**更新日期**: 2026-11-09
**作者**: Sut
**对应应用版本**: 1.8.210

> SEC-001 ~ SEC-013 逐条对照**纯 Rust** 实现现状。**红线：不得把「未验证」写成「已防护」。**
> 本文件只记录**代码层已落地**的缓解措施与**尚待 CI / 真机验证**的缺口。

- 记录时间戳：2026-11-05 (UTC+8)
- 项目版本：v1.8.210
- 关联：`docs/technical/安全设计.md`、`docs/standards/error-handling.md`、`docs/rust-migration/rust-migration-plan.md §8`

## 逐条状态

| 编号 | 安全项 | 实现与位置 | 状态 |
|------|--------|------------|------|
| SEC-001 | 命令注入 0 容忍 | 原生 windows-rs 采集（`sm-sys/*`）替代旧 PowerShell 拼接；`probe_network_latency` 经 `ping.exe`，目标以 `Command::arg` 独立传入、不经 shell；`sm-elevate` 参数严格校验 | ✅ 代码层已缓解 |
| SEC-002 | base64 参数通道 | 原生路径已消除 PowerShell 往返；base64 通道仅作**保留兜底**（若未来某能力仍需 PS） | ✅ 结构上消除（保留兜底） |
| SEC-003 | 提权白名单 + 一次性 token | `sm-elevate`：白名单 op + 参数校验（拒绝 `..` 遍历）+ 一次性 token 握手 | 🟡 逻辑已实现；`runas` 拉起与宿主分发待接线 / CI |
| SEC-004 | 回收站软删白名单 | `sm-sys/src/cleanup.rs` 仅清理 `%TEMP%` / `%WINDIR%\Temp`，经 `SHFileOperationW + FOF_ALLOWUNDO`，不触用户文档 | ✅ 代码层已缓解 |
| SEC-005 | 路径穿越 | `sm-elevate` 拒绝含 `..` 的路径；文件/目录操作以结构化 API 为主 | 🟡 部分（elevate 侧已校验；大文件遍历等读路径待真机复核） |
| SEC-006 | PID 复用误杀（TOCTOU） | `sm-sys/src/process/terminate.rs` 终止前按 `expected_name` **实时复核进程身份**；`trim_memory` 跳过系统进程与 `pid<=4` | ✅ 代码层已缓解 |
| SEC-007 | 注入型 UI 渲染（原 XSS 项） | 现 UI 为 **Iced 原生渲染**，无 HTML/DOM 渲染面，文本按纯文本绘制；`site/` 静态页无用户输入回填 | ✅ 结构上消除（无 HTML sink） |
| SEC-008 | 密钥 / token 不落日志 | `sm-core/src/maintenance/log.rs` 脱敏长令牌（≥24 字符 base64）→ `<REDACTED>` | ✅ 代码层已缓解 |
| SEC-009 | 日志脱敏 | `LogManager::sanitize_line`：`Users\<name>` → `Users\***` + 令牌脱敏 | ✅ 代码层已缓解 |
| SEC-010 | CSP / 宿主权限最小化 | `src-tauri/tauri.conf.json` 生产 CSP 禁 `unsafe-inline`/`unsafe-eval`（仅 `devCsp` 放行开发源）；`capabilities/default.json` 显式权限、无通配。**注**：`src-tauri` 为过渡宿主，CI 仍构建并交付二进制（过渡宿主），现行 Iced 主界面不经 webview | ✅ 代码层已缓解（作用于过渡宿主） |
| SEC-011 | 提权白名单**裸前缀**越界 | `sm-elevate/src/lib.rs` 白名单匹配补**分隔符边界校验**（`%TEMP%` 展开后 `...\TempEvil\payload` 必须拒绝）+ 回归断言 | ✅ 已修复（第 22 轮） |
| SEC-012 | 提权 token 熵源不足 | `sm-elevate/src/token.rs` 改 **OS CSPRNG**（`getrandom` → BCryptGenRandom/RtlGenRandom），空 token fail-closed | ✅ 已修复（v1.8.184） |
| SEC-013 | env 展开 fail-open | `sm-elevate/src/validate.rs::expand_env` 返回 `Option`：凡输入引用到的变量缺失即 `None`（失败即拒）；路径与前缀展开均失败则拒绝 | ✅ 已修复（v1.8.187） |

## 维护执行器安全（M-14）

- `MaintenanceExecutor` 注入式探针：单测注入假探针，**不在测试中触碰真实平台**。
- 计数为 0 ⇒ `ok=false`，**不伪造释放量**；重入守卫拒绝并发执行；探针 panic 由 Drop 作用域守卫复位 `running`，避免永久锁死。
- `IdleTrigger` 纯函数 + 单调性保护（忽略回拨时钟），CPU 门限 + 重入守卫避免打扰用户。

## 待验证（如实，不谎报）

- 原生 windows-rs 代码（SEC-001/004/006）与 `sm-elevate` runas（SEC-003）**未经本机编译验证**（沙箱无 MSVC 链接器），以 CI 宿主门禁 + 真机为准。
- `sm-elevate` 单测（9 例）与 `sm-core` 单测可在本机 `cargo check` 层面校验编译，**`cargo test` 需链接、沙箱不可跑**。
- 逐条**动态验证**（真机跑采集 / 清理 / 提权）尚未执行，需在 MS-2 出口前完成。

## 结论

- 代码层：SEC-001/002/004/006/007/008/009/010/011/012/013 已落地；SEC-003 逻辑已实现待接线；SEC-005 部分。
- 门禁：以上均待 CI（`rust` + `sm-ui` job）与真机复核后方可标「已验证」；本条不因文档更新而改变。
