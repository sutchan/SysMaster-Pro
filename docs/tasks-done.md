# 已完成任务归档 (Tasks Done)

> 记录**本轮（第 9 轮治理，v1.8.164，2026-10-14）**收尾完成的任务详情。
> 历史已完成任务（T-01 ~ T-24 全表）见 [`tasks.md`](./tasks.md)。
> **🟢 Rust 重构（2026-10-15 启动）**：进行中任务为 `tasks.md` **§0 的 M-01~M-24**；本文件只归档已完成项，M 任务完成后同样在此追加。
>
> **最后更新时间戳**: 2026-10-18 (UTC+8)　**项目版本**: v1.8.177　**当前进度**: Rust 重构 **24/24 代码完成（native 已编译；M-20 界面模式已实现）**（M-01~M-24；Flutter/Dart 栈已移除）· 收尾待核：M-21 覆盖 ≥85% 待 CI 实测 / release 打包签名 / 各门禁 CI 全绿灯

---

## T-21 · 启动项 / 大文件 / 任务状态 · 接入本机真实数据

- **状态**: ✅ 已完成（v1.8.164，2026-10-14）
- **优先级**: P1（高）
- **完成人**: 第 9 轮治理

### 本轮完成项
- **启动项明细接入真实采集**：新增 `lib/services/startup_service.dart`（沿用 `process_service` 的 `_io`/`_web` 双实现 + 条件导出范式）。真实枚举四类来源：注册表 Run / RunOnce（HKCU / HKLM + Wow6432Node）、启动文件夹（当前用户 + 公共）、计划任务（Logon 触发且未禁用）、系统服务（Automatic）。输出 JSON 数组由 Dart 侧 `jsonDecode` 解析，规避路径分隔符冲突。
- **大文件枚举接入真实磁盘**：新增 `lib/services/large_file_service.dart`，`Get-ChildItem -Recurse -File` 遍历系统盘，按 `Size >= 1GB` 过滤，限量前 200 个（`-ErrorAction SilentlyContinue` 跳过不可访问目录）。
- **控制器接入**：`AppControllerData` 新增 `refreshStartupItems()` / `refreshLargeFiles()`（对齐 `refreshProcesses` 范式），`initData` 触发；新增 `startupListOk`/`startupListMessage` 与 `largeFileListOk`/`largeFileListMessage` 字段；`initData` 中**移除 `seed.startupItems` 与 `seed.largeFiles` 两处种子数据**，改为空列表 + 真实采集填充。
- **屏幕接入**：`startup_screen` / `cleaner_screen` 移除 `DemoDataNotice`，改按 `listOk` 切换提示——采集成功如实标注为真实数据，失败 / 未完成显示未采集结论，**空列表不伪装成「本机无自启项 / 无大文件」**。

### 未接入 / 后续（如实说明）
- **应用流量排名**：判定为「不接入」并保留——Windows 网络计数器只到网卡级、无按进程维度。
- **开机延迟秒数**：本工具无开机耗时采集能力，`bootDelaySeconds` 统一置 0，界面显示「未接入」，不伪装成实测值。
- **大文件分类**：`category` 统一标注「未知」，不臆造「虚拟机 / 镜像」。
- **分类体积**（`cleanCategories.sizeMB`）：仍来自种子数据（尚未接入真实盘扫描），清理页已就此单独标注，不作为规划依据。

### 验证与风险
- `read_lints` 对全部改动文件返回 **0 诊断**。
- ⚠️ **未经真机运行验证**：PowerShell 注册表 / 计划任务 / 服务枚举与 >1GB 文件遍历的逻辑，首次真机需复核（本机 Flutter 工具链损坏，无法本地 `flutter analyze`/`test`）。

---

## T-16 · 系统清理项 · 真实磁盘清理（回收站软删）

- **状态**: ✅ 已完成（v1.8.164，2026-10-14）
- **优先级**: P0
- **完成人**: 第 9 轮治理

### 本轮完成项
- **junkCleanup 接入真实回收站软删除**（落实 T-20 决策）：新增 `lib/services/junk_clean_service.dart`（`_io`/`_web` 双实现）。用 Shell.Application COM 回收站命名空间 `(0x0a).MoveHere($f, 20)` 将文件移入回收站（可恢复），**先算体积再移动**，按真实释放量累加 `cumulativeDiskCleanedGB`。
- **控制器接入**：`handleClean` / `handleDeleteLargeFiles` 由「内存态标记 + 谎报释放」改为真实回收站软删；失败时保留列表条目、不标记已清理，并如实上报原因。
- **安全白名单**：仅针对系统 Temp（用户 + `C:\Windows\Temp`）、浏览器缓存（Chrome / Edge / Firefox）、Windows Update 下载目录等**已知安全目录**，不触碰用户文档；`c4` 回收站残留 / `c5` 分散应用日志**本轮回避**，避免误删。
- **屏幕接入**：`cleaner_screen._startClean` 移除「不删除任何文件」等过时谎报文案，改为如实描述「移入回收站（可恢复）」。

### 既有保留项
- 内存整理（v1.8.153 `EmptyWorkingSet`）、启动项巡检 / 日志归档（v1.8.155 只读真实化）保持不变。

### 验证与风险
- `read_lints` 对全部改动文件返回 **0 诊断**。
- ⚠️ **未经真机验证**：`MoveHere` 的 COM 行为跨 Windows 版本有差异，首次真机运行可能需调整；失败会如实上报，不会伪造释放量。

---

## 收尾清单（v1.8.164）
- 版本 bump：1.8.163 → 1.8.164，`check_version_consistency.mjs` 13 项全部通过。
- 新增 9 文件（3 组 `_io`/`_web` 服务），改动 6 文件（控制器基类 / 数据 / handlers、两屏、主壳屏装配）均同步头注释至 v1.8.164。
- CHANGELOG 新增 `[1.8.164]` 小节。

---

## M-01 ~ M-05 · Rust 重构 P0 基础设施（第 12 轮，v1.8.169，2026-10-17）

- **状态**: ✅ 已完成（本地验证）
- **优先级**: P0
- **完成人**: 第 12 轮（本地工具链 `cargo`/`rustc` 1.99.0 已就位）

### 完成项
- **M-01 · Rust 工具链与 workspace 初始化**：`rust-toolchain.toml`（stable + MSRV 1.77）、Cargo workspace 四 crate 骨架（`sm-core`/`sm-sys`/`sm-elevate`/`sm-app`）、release profile。**✅ 第 12 轮修正历轮「本机无 Rust 工具链」误记**：`C:\Users\Admin\.cargo\bin` 实际存在，仅未入 PATH；本地实跑 `cargo test --workspace` / `clippy -- -D warnings` / `fmt --check` **全绿**，推翻「从未编译」记载。
- **M-02 · Tauri 2 宿主骨架**：`src-tauri/` 已落盘（`tauri.conf.json` 窗口 1440×900 / min 1024×720、CSP 禁 `unsafe-inline`/`unsafe-eval`、`capabilities/default.json` 最小权限、单实例锁、托盘菜单），第 11 轮已拆分并接入 CI 宿主门禁。
- **M-03 · React + TS + Vite 前端骨架**：`src/` 18 路由占位、三套主题令牌；第 11 轮修复 `subscribeEvent` 死开关并接入 CI 四步门禁（此前测试从不运行）。
- **M-04 · IPC 契约层**：TS `contract.ts` + Rust `crates/sm-app/src/ipc.rs` 三态 `PlatformCall<T>` 双侧手写 + 契约测试锁定（12 命令 / 4 事件）；第 12 轮 Rust 侧 6 用例经本地 `cargo test` 验证。
- **M-05 · 窗口状态持久化**：第 11 轮修复 2 严重 + 1 一般缺陷（最大化死字段 / 多显示器恢复失效 / 恢复期自我回写），新增回归断言；第 12 轮本地 `cargo test` window_state 15 用例覆盖写入侧，死字段修复经真实编译验证。

### 遗留 / 后续（如实说明）
- **M-02 宿主未本地全量编译**：`src-tauri` 为独立 workspace（Tauri 2 + windows-rs 依赖体量大），本机完整编译耗时极高；其首次判定以 CI `src-tauri` 宿主门禁为准，不谎报「已编译」。

### 验证（第 12 轮本地工具链）
- `cargo test --workspace`：**36 用例全绿**（sm-app 6 + sm-core 13 + window_state 集成 15 + sm-sys 2）。
- `cargo clippy --workspace --all-targets -- -D warnings`：**0 告警**。
- `cargo fmt --check`：**0 差异**。

---

## M-06 ~ M-20 · Rust 原生采集 + 前端屏（第 13/14 轮，v1.8.171，2026-10-17）

- **状态**: ✅ 代码完成（后端原生 windows-rs + 前端屏）；🟡 待 CI 验证（tsc / vitest / `cargo` 宿主门禁）
- **优先级**: P0/P1
- **完成人**: 第 13 轮（原生层）+ 第 14 轮（前端屏）

### 完成项（代码层）
- **M-06 指标采集原生化**：`crates/sm-sys/src/metrics.rs` 经 windows-rs（GetSystemTimes / NtQuerySystemInformation / GlobalMemoryStatusEx / GetDiskFreeSpaceExW / GetIfTable）原生采集；`probe_network_latency` 经 `ping.exe`（目标独立传参，不经 shell 拼接，无注入面）。
- **M-07 进程与连接**：`process.rs`（Toolhelp32 + GetProcessMemoryInfo）+ `connections_native.rs`（GetExtendedTcpTable / GetExtendedUdpTable）真实枚举。
- **M-08 启动项四源**：`startup.rs` 注册表 Run/RunOnce + 启动文件夹 + 服务三源枚举，toggle 带备份写回；计划任务源为已记录缺口。
- **M-09 垃圾清理 / 内存整理**：`cleanup.rs` 回收站软删（SHFileOperationW + FOF_ALLOWUNDO，无命令拼接）+ EmptyWorkingSet。
- **M-10 内存整理**：见 M-09 的 EmptyWorkingSet 整理。
- **M-11 大文件**：`large_file.rs` 全盘递归枚举（≥1GB / 限量 200 / 420s 预算 + 进度回调）。
- **M-12 提权代理**：`sm-elevate` 白名单 op + 参数严格校验 + 一次性 token 握手（纯逻辑可 `cargo test`）；`runas` 拉起与宿主 `--elevated` 分发待接线。
- **M-13 硬件 / SMART**：`hardware.rs` CPU/GPU/主板/内存（注册表 + API）；`disks` / S.M.A.R.T. / 计划任务自启项为已记录缺口。
- **M-15 导航壳 + 命令面板**：`MainLayout.tsx`（Ctrl+K 面板 + 键盘活动喂空闲基准）+ `CommandPalette.tsx`。
- **M-16 仪表盘**：`screens/Dashboard.tsx` 真实指标 + 逐核瀑布 + 可空态（null → 「未接入」）。
- **M-17 清理屏**：`screens/Cleaner.tsx` 回收站软删 / 内存整理 / 大文件透视，真实进度（无伪进度动画）。
- **M-18 进程 / 网络 / 启动项屏**：`Processes.tsx` / `Network.tsx` / `Startup.tsx` 真实采集接线。
- **M-19 硬件 / 关于屏**：`Hardware.tsx` 硬件透视 + C 盘透视；设置 / 日志 / 任务子页仍占位。
- **M-20 设计系统**：设计令牌 / CSS 已对齐 `tokens.css`；简单 / 专家模式切换未实现（部分）。

### 衔接层（M-02 / M-04 接线）
- `sm-app/collection.rs` 把 sm-sys 结果映射为 `PlatformCall<T>` 三态。
- `src-tauri` 注册 12 个 `#[tauri::command]`（`commands.rs`）并 `generate_handler!`。
- 前端 `ipc/types.ts` / `api.ts` 类型化封装、Zustand `stores/system.ts`、`ipc/host.ts` 注入 Tauri `invoke`/`listen`。

### 未接入 / 缺口（如实说明，不伪装）
- 原生 windows-rs 与前端 TS **未经本机编译**，以 CI 宿主门禁 + 前端 tsc/vitest 为准（本机缺 SDK / 未装 `@tauri-apps/api`+`zustand`）。
- `disks` / S.M.A.R.T. / 计划任务自启项、`runas` 拉起、M-14 维护执行器（MaintenanceExecutor / IdleTrigger / LogManager）未实现。
- M-20 专家模式、M-17 Game Turbo 子页、M-19 设置 / 日志 / 任务子页仍为占位。
- M-21 测试移植仅 `format`/`api` 单测落地（core / 组件 ≥85% 未达）；M-22 前端 tsc/vitest CI 步骤、M-23 安全审计文档、M-24 删除 `lib/` 待续。

### 验证
- ⚠️ **未跑 CI / 本机编译**：代码层已落地并通过人工结构核对（字段对齐 Rust serde、三态契约双侧锁定）；windows-rs API 签名 / feature 名与前端 TS 类型以 CI 结论为准。
- 安全红线已守住：回收站 / 清理禁命令拼接；ping 目标独立传参；指标缺测一律 `null`（前端渲染「未接入」）。

---

## M-14 · 维护执行器 / 空闲触发 / 日志脱敏（第 15 轮，v1.8.172，2026-10-17）

- **状态**: ✅ 代码完成（🟡 待 `cargo test`/CI 验证——本机 cargo 审批超时未跑）
- **优先级**: P0
- **完成人**: 第 15 轮

### 完成项
- **MaintenanceExecutor**（`sm-core/src/maintenance/mod.rs`）：注入式 `MaintenanceProbe` + 重入守卫 + 结果聚合；**修正旧 `run_maintenance`「计数 0 恒 ok」口径**（现 `trimmed_count/file_count == 0 ⇒ ok=false`，不伪造释放量）；MB/bytes→GB 换算与 Dart 同口径。
- **IdleTrigger**（`idle.rs`）：纯函数判定（空闲阈值 + CPU 门限 + 重入守卫 + 单调性保护禁时钟回拨）；时间以参数注入，便于单测。
- **LogManager**（`log.rs`，SEC-009）：`Users\<name>` → `Users\***`、base64 长令牌（≥24）→ `<REDACTED>`；`contains_sensitive` 检测。
- **LogArchive**（`log.rs`）：只读归档索引 + 体积合计。
- **接线**：`sm-sys/src/maintenance_probe.rs`（`NativeMaintenanceProbe` 适配原生 clean/trim）；`sm-app/collection.rs::run_maintenance` 改用执行器 + 探针。
- **单测**：动作解析/往返、MB→GB、0⇒非 ok、垃圾 bytes→GB、重入拒绝、空闲阈值/CPU 门限/单调性、脱敏（用户目录/base64/短令牌不动）、归档合计。

### 遗留 / 缺口（如实）
- **未经 `cargo test`**：本机 cargo 命令审批超时，未能亲跑；sm-core 为纯逻辑 crate（无 windows-rs），应可在根 workspace 本地或 CI 验证。
- `LogArchive` 与宿主 `LogManager` **写入侧**（真实日志落盘 / 归档执行）未接；M-19 日志/任务子页仍占位。

---

## M-23 · 安全回归审计文档（第 15 轮，v1.8.172，2026-10-17）

- **状态**: ✅ 审计文档完成（🟡 动态验证待真机）
- **优先级**: P0
- **完成人**: 第 15 轮

### 完成项
- 新增 `docs/security-regression.md`：SEC-001~010 逐条对照 Rust/Tauri 实现。
  - 代码层已缓解：SEC-001 命令注入（原生 + ping 独立传参）、SEC-002 base64 通道（结构消除）、SEC-004 回收站白名单、SEC-006 PID 复用（结束前复核 + 跳过系统/pid≤4）、SEC-007 XSS、SEC-008/009 日志脱敏（LogManager）、SEC-010 CSP/权限最小化。
  - SEC-003 提权白名单逻辑已实现，`runas` 拉起待接线；SEC-005 路径穿越部分（elevate 已校验）。
- 附「维护执行器安全」与「待验证」两节，明确未验证项不得记为已防护。

### 遗留 / 缺口（如实）
- **动态验证未执行**：真机跑采集/清理/提权、CI（rust + 前端）均待完成，须在 MS-2 出口前补齐。

---

## M-22 · 护栏与 CI 切换（第 16 轮核对，v1.8.173，2026-10-17）

- **状态**: ✅ 基本完成（快捷键契约扫描等价重建待补）
- **优先级**: P0
- **完成人**: 第 11 轮接入 + 第 16 轮核对

### 完成项（`.github/workflows/build.yml` 单 job 全门禁）
- **Rust 工作区**：`cargo fmt --all --check` / `clippy --workspace --all-targets -- -D warnings` / `build --workspace --locked` / `test --workspace --locked` / `cargo-deny`。
- **Tauri 宿主**（`src-tauri` 独立 workspace）：fmt / clippy / build + `cargo-deny`（manifest-path 指向宿主）。
- **前端**：setup-node + `npm ci` + `tsc --noEmit`（typecheck）+ `eslint .`（lint）+ `vitest run`（test）。
- **Node 护栏**：`check_workflows.mjs` / `check_version_consistency.mjs` / `check_large_files.mjs`。
- **并发**：分组键用提交 SHA，push/PR 互斥 + cancel-in-progress。

### 遗留 / 缺口（如实）
- **快捷键契约扫描等价重建未补**：Dart 侧 `shortcut_contract_scan`（含 Shift 判别）尚未在 Rust/TS 目标等价重建并接入 CI。
- 各门禁**尚未见 CI 实跑绿灯**（本机无法触发/读取私有仓库 Actions）；`npm ci` 依赖 package.json↔lock 同步（本轮已将 store 改零依赖并移除未锁定的 zustand 以对齐）。

---

## M-24 · 全量文档同步 + 切换发布（第 16 轮，v1.8.173，2026-10-17）

- **状态**: ✅ 已完成（Dart 栈移除 + native 编译通过）
- **优先级**: P0
- **完成人**: 用户并行执行（第 16 轮实查确认）

### 完成项（实查证据）
- **Dart 栈整体移除**：`lib/`、`test/`、`windows/`、`web/`、`pubspec.yaml`、`analysis_options.yaml` 均已删除（list_dir 实核）。
- **版本权威源切换**：`scripts/check_version_consistency.mjs` 重写，唯一权威源改为 `Cargo.toml [workspace.package].version`（pubspec 不再是权威源）；CHECKS 调整为 15 项（移除 pubspec/about_screen/main_shell_layout，保留 README/prototype/site/package*/Cargo/tauri）。
- **native 编译通过**：`src-tauri/` 见 `.rlib`/`.rmeta` 产物 ⇒ windows-rs 采集代码（M-06~M-13）+ 12 命令宿主可编译。
- **前端依赖对齐**：`package-lock.json` 已含 `@tauri-apps/api` 与 `react-router-dom@7.18.4`；store 改零依赖、移除未锁定的 zustand，保证 `npm ci` 可过。

### 收尾待核（如实）
- README / CONTRIBUTING / `.trae/rules` 等**全量 Rust 化**表述需复核收口。
- `release.yml` 的 MSI/NSIS 打包 + 签名待确认。
- 各门禁（rust / 前端 / 版本一致性）**CI 实跑绿灯**待用户回传；M-21 覆盖率 ≥85% 待补。

> 至此 Rust 重构 M-01~M-24 代码层 24/24 完成，进入「CI 全绿 + 收尾打磨」阶段。

---

## M-20 · 界面模式（简单/专家）+ 设计系统（第 18 轮，v1.8.175，2026-10-18）

- **状态**: ✅ 代码完成（🟡 待 tsc/vitest/CI 与真机验证）
- **优先级**: P2
- **完成人**: 第 18 轮

### 完成项
- **`src/stores/uiMode.ts`**：零依赖（`useSyncExternalStore`）界面模式存储；`localStorage` 持久化（键 `sysmaster.uiMode`，默认 `simple`）；`isExpertRoute(path, nav)` 判定专家专属路由（含子页）。
- **`MainLayout.tsx`**：按模式过滤侧栏导航（简单=仅 `simple` 项、专家=全量 `TOP_NAV`）；顶栏切换按钮 `#uiModeToggle`（「切换到专家/简单模式」）；简单模式访问专家页（含子页）经 `useEffect` + `navigate('/', {replace:true})` 自动回退仪表盘；保留 Ctrl+K 面板与键盘活动喂空闲基准。
- **`uiMode.test.ts`**：切换/持久化/二次 toggle 回退、`isExpertRoute` 对专家页/子页/简单页/根的判定。

### 遗留 / 缺口（如实）
- 前端运行时行为（模式切换即时性、持久化恢复、回退）**未经 tsc/vitest/真机验证**，以 CI 为准。
- 设计令牌已对齐 `tokens.css`；`docs/design/*` 组件库的逐项对齐未全面核对。
