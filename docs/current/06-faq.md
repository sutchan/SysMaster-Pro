# 常见问题解答与故障排除

**文档版本**: 1.8.225
**更新日期**: 2026-12-06
**作者**: Sut
**对应应用版本**: 1.8.225

> 排查原则：先看 `status` / `message` / 载荷内 `ok`，再按本文症状定位；**空数据不等于真实为空**。术语与边界见 [`01-overview.md`](01-overview.md)、[`03-features.md`](03-features.md)。

## 1. 快速索引

| 症状 | 可能原因 | 跳转 |
|------|----------|------|
| 找不到安装包 / 安装旧版不可用 | 当前 WIP 无正式包；历史 Release 为旧 Flutter 产物 | Q1 |
| `cargo build` 报链接失败 | 缺 MSVC `link.exe` / Windows SDK | Q2 |
| 指标显示「未接入」 | 字段无可靠来源或本次未测得 | Q3 |
| CPU 温度 / GPU 指标 / Ping 恒无值 | 当前实现未接入 | Q4 |
| 清理后磁盘占用未变 | 回收站软删、分类未命中 | Q5 |
| 结束进程被拒绝 | 未提供预期名称 / 受保护 / 身份复核不通过 | Q6 |
| 启动项开关显示成功但未生效 | 载荷 `ok=false` 未判读 | Q7 |
| 列表空但界面提示采集失败 | `CollectList.ok=false` | Q8 |
| 大文件扫描很慢 | 全盘遍历，按实测进度推进 | Q9 |
| 语言 / 主题 / 模式重启后丢失 | 偏好文件不可写或损坏 | Q10 |
| CI 报 `licenses FAILED` | 新依赖许可未进白名单 | Q11 |
| CI 报 clippy 告警 | `-D warnings` 严格门禁 | Q12 |
| 版本一致性门禁失败 | 某登记槽位与根 `VERSION` 不一致 | Q13 |
| 为什么还没有新 Release | `RELEASE_READY=none` 且 G-1 未解 | Q14 |

## 2. 常见问题

### Q1：在哪里下载安装包？

当前**没有正式安装包**。项目为开发 WIP，发布准入 8 项中仍有 6 项未达标（见 `docs/tasks.md §A.1`）。历史 GitHub Releases 是旧 Flutter 产物，与当前纯 Rust 主线**不兼容**，请勿安装。源码构建步骤见 [`02-installation.md`](02-installation.md)。

### Q2：构建时报 `link.exe not found` / LNK 错误？

需要 Visual Studio 2022 生成工具 + Windows SDK（`link.exe`、`kernel32.lib`），Rust 工具链为 `stable-x86_64-pc-windows-msvc`，MSRV 1.99。仅做静态检查可在无 MSVC 环境运行：

```powershell
cargo check --workspace --exclude sm-ui --locked --offline
cargo fmt --all --check
```

此时**不得声称 UI 已编译通过**。

### Q3：仪表盘显示「未接入」是什么意思？

表示该字段本次**未测得**（`null`），不是 0，也不是程序崩溃。派生百分比在总量 ≤0、NaN、∞ 时同样返回未接入，避免把「没数据」伪装成「0%」。若持续未接入，检查权限与系统 API 支持情况并按 Q14 反馈。

### Q4：CPU 温度、GPU 指标、Ping 延迟为什么一直没有值？

当前实现中 CPU 温度无跨厂商可靠原生来源、GPU 指标未接入真实来源、Ping 由独立测速命令提供而非指标采样；这些字段恒为 `None`。硬件透视的 `disks` 为空、`smart.status` 恒为「未接入」。均属已知边界，不是随机故障。

### Q5：清理完成但磁盘可用空间没增加？

清理采用**回收站软删**，文件仍在回收站占用空间；确认结果无误后可手动清空回收站（应用内不执行该动作）。另外清理仅覆盖用户 `%TEMP%` 与 `%WINDIR%\Temp` 两类白名单目录，未命中的目录不会被清理。请核对结果中的 `fileCount`、`cleanedBytes` 与 `categories`，以实际数值为准。

### Q6：结束进程为什么被拒绝？

三种真实拒绝路径：

1. 未提供 `expected_name`（或为空白）：门面直接返回 `failed`，提示「结束进程必须提供预期进程名（PID 身份复核）」。这是防 PID 复用误杀的设计，不可省略。
2. 目标是系统 / 受保护进程：`sm-sys` 拒绝，返回载荷 `ok=false`。
3. 进程名与 PID 当前身份不一致：复核失败，判定为 TOCTOU 风险并拒绝。

处置：重新采集进程列表，确认最新 PID 与名称后再操作；勿强行重试。

### Q7：启动项开关「看起来成功」但系统里仍启用？

必须检查返回载荷内的 `ok` 字段，而非仅看 IPC 调用状态。系统拒绝时 `status="ok"` 但 `ok=false` + `message` 说明原因（例如权限不足或项类型不可写）。接口层约定见 [`04-api.md`](04-api.md)。

### Q8：列表为空，是否说明本机没有该项目？

不一定。`CollectList<T>` 区分两种空：

- `ok=true` + `items=[]`：真实无数据。
- `ok=false` + `items=[]`：**采集失败**，界面会给出中文原因。

红线是禁止把后者渲染成「本机无此项」。若持续失败，按 `message` 排查权限与系统状态。

### Q9：大文件扫描很长时间没有结束？

该命令遍历用户目录并筛选大于 1GB 的文件，耗时与文件数量成正比。扫描期间每约 1000 文件推送一次 `largefile:progress`（`scanned` 为实测计数）。若进度长时间完全不变，再考虑权限或路径异常；不要以动画判断进度。

### Q10：切换语言 / 主题 / 模式后重启丢失？

偏好存于 `%USERPROFILE%\Documents\sysmaster_prefs.json`，窗口状态存于同目录 `window_state.json`。请确认：

1. `USERPROFILE` 环境变量存在且目录可写；
2. 文件未被安全软件拦截或手动删除；
3. JSON 未损坏（损坏时应用回退默认值，不会伪造原设置）。

同时运行两个实例时可能出现写覆盖，属已知风险（任务 `PR-21` / `PR-22`）。

### Q11：CI 报 `licenses FAILED`？

`cargo-deny check` 的许可白名单在 `deny.toml`。新增依赖若使用未列出的许可证会被拒绝（曾出现 `BSL-1.0`、`CC0-1.0`）。处置：核对依赖的真实许可证，**确认合规后**在 `[licenses] allow` 中补入，不要直接关闭检查。

### Q12：CI 报 clippy 告警？

门禁为 `cargo clippy -- -D warnings`，任何告警即失败。常见类型：`redundant_closure`（直接传函数项）、`let_and_return`。按提示改写后重跑；本机缺 MSVC 时以 CI 结论为准，不要把「计划验证」写成「已验证」。

### Q13：版本一致性门禁失败？

权威版本是仓库根 `VERSION`（单行 `X.Y.Z`）。每次改动按 `CONTRIBUTING.md §11.2` 用 `node scripts/version_sync.mjs`（或 `--set X.Y.Z` 升版）同步全部登记槽位，再补 `CHANGELOG.md` / `docs/docs-changelog.md` 当前小节；不要手改 `Cargo.toml`、锁文件或文档头。校验命令：

```powershell
node scripts/check_version_consistency.mjs
node scripts/check_large_files.mjs
```

### Q14：为什么还没有新 Release？

自动发布有三道闸：所有 CI job 全绿、`.github/RELEASE_READY` 首个非注释行等于权威版本（当前 `none`）、`CHANGELOG.md` 含当前版本小节。更根本的是 `G-1`：发布链路仍构建过渡宿主 `src-tauri/sysmaster-tauri.exe`，而非主线 `sm-ui`。G-1 解决前 `RELEASE_READY` 不得置位。详见 `docs/tasks.md §A.1` 与 [`07-optimization.md`](07-optimization.md)。

## 3. 故障排除工作流

```mermaid
flowchart TD
    A[出现异常] --> B[记录 status/message/ok]
    B --> C{status=failed?}
    C -- 是 --> D[按 message / 错误码分类定位]
    C -- 否 --> E{载荷 ok=false?}
    E -- 是 --> F[业务拒绝: 权限/保护/未知动作]
    E -- 否 --> G{值是 null 或列表空?}
    G -- 是 --> H[未测得/采集失败: 勿当作 0 或无数据]
    G -- 否 --> I[按功能章节复核操作步骤]
    D --> J[仍无法解决: 提交 Issue 附证据]
    F --> J
    H --> J
    I --> J
```

**提交 Issue 请附**：Windows 版本、`rustc --version` / `cargo --version`、复现步骤、期望与实际结果、界面提示原文、相关截图；**不要**附上 token、凭据或用户隐私数据。使用 [GitHub Issues](https://github.com/sutchan/SysMaster-Pro/issues)；安全漏洞按 `.github/SECURITY.md` 私有报告。

## 4. 相关文档

- 构建与验证：[`02-installation.md`](02-installation.md)
- 功能边界：[`03-features.md`](03-features.md)
- 接口返回与错误码：[`04-api.md`](04-api.md)
- 操作步骤：[`05-user-guide.md`](05-user-guide.md)
- 改进计划：[`07-optimization.md`](07-optimization.md)
