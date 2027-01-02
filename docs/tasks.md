# SysMaster-Pro 未完成任务清单 (Tasks)

**文档版本**: 1.8.225（与产品版本对齐）
**更新日期**: 2027-01-02
**最新轮次**: 第 98 轮（2027-01-02 · CI 四门禁全绿：覆盖率 83.7%、`sm-ui.exe` 启动冒烟通过；修 COM MTA 崩溃、服务源注册表路径、空标题唤回三处真实缺陷）
**本次评估时间戳**: 2026-12-07 00:30（UTC+8，§A 基线未重评；§B 状态按第 98 轮 CI 实证更新）
**发布准入**: 🔴 未达标（§A.1 八项 Gate 中 G-3 / G-5 / G-7 未达标（G-7 已从上轮 ❌ 推进为 🟡）；**G-1 已于第 98 轮凭 CI 实证转 ✅**；G-8 第 84 轮、G-6 第 89 轮已转 ✅）

> 本文件**仅记录未完成任务清单**（任务看板的「活跃」视图）。
> 已完成任务明细与第 1~61 轮审查史见 [`tasks-done.md`](./tasks-done.md)；§2 仅保留最近三轮轮次摘要，其余摘要迁入 `tasks-done.md`。
> 战略方向 / 非目标 / 状态定义见 [`ROADMAP.md`](./ROADMAP.md)。
> 第 74 轮（2026-11-09）为全量文档↔代码一致性审查，仅订正文档与注释，未改动运行时行为；逐项清单见 `docs/docs-changelog.md` 1.8.210 条目，待人工确认项见该轮审查报告。
> **§B 为唯一执行口径**：§0 工程项与 §1 路线图开放项已全部映射为最小可验收模块（`PR-xx`），后续推进按 §B 验收，§0/§1 保留作来源视图。

## A. 生产就绪差距基线（第 71 轮 · 2026-11-09）

> 本节为**分析结论**，只描述差距与目标态，执行口径见 §B。证据来自本轮实读的 `Cargo.toml`、`CHANGELOG.md`、`.github/workflows/{build,release}.yml`、`crates/` 源码与 `README.md`；本轮**未做编译 / 运行验证**，凡涉及二进制行为的结论均标注为待验证。

### A.1 结论与发布准入

**成熟度判定：不可投入生产（内部验证 / Pre-release 阶段）**。纯 Rust 主线（`crates/` workspace + Iced 0.14 的 10 屏 UI + 三语 i18n）已成形，第 98 轮 CI 四门禁全绿（run `53272424589`，覆盖率 83.4%），发布准入八项中剩余 **3 项未达标（G-3 / G-5 / G-7，其中 G-7 已由「无安装链路」推进到「安装/卸载/回滚齐备、仅缺签名」）**，**G-1（发布产物错配）已于第 98 轮凭 `sm-ui.exe` 构建 + 启动冒烟实证转 ✅**；其中 G-2（WIP 误发）已缓解、G-4（发版 commit 过门禁）已基本达成、**G-8（文档承诺）已于第 84 轮核实转 ✅**、**G-6（用户数据原子写 / 备份 / 迁移）已于第 89 轮复评转 ✅**（`prefs` 与 `window_state_io` 均已改走 `fs_atomic::write_replacing`，含 `schema_version` 门与 legacy 迁移，`prefs` 8 例 / `window_state_io` 8 例单测在 CI 通过）。第 85 轮（2026-11-29）复核实读：本机已装 VS 2026 Community 且 `link.exe` 可用，但 Windows SDK 仅有 `arm64` 导入库、缺 `x64/kernel32.lib`（链接报 `LNK1181`）⇒ `sm-ui` / `sm-app` 本机仍不可编译；`V-01` 已于第 92 轮由 CI 全绿归档，`V-02` 仍门控。

**第 71 轮历史结论（G-1 发布对象错配；第 97 轮已改代码、待 CI 验证）**：`release.yml` L118-121 与 `build.yml` `windows-app` job L253-265 构建 / 打包的始终是过渡宿主 `src-tauri/sysmaster-tauri.exe`——一个 Tauri 2 宿主，其 WebView2 前端是静态 `site/` HTML 落地页（`src-tauri/src/main.rs` L109-124 注册的 13 个 IPC 命令 + L59-89 系统托盘）。而真正的产品 UI（`crates/sm-ui`，Iced 原生 10 屏）是**与之互斥的另一套独立二进制**，从未进入发布链路 ⇒ **用户拿到的永远是过渡宿主的 HTML 落地页，而非 10 屏主线**。这是发布阻断的源头，须先于任何发版解决。

| Gate | 发布准入条件 | 当前 | 关键证据 |
|------|--------------|------|----------|
| G-1 | 发布产物 = 主线 `sm-ui` 二进制，且可启动 | ✅ | 第 98 轮 CI run `53276694215`：`Build Windows app` 构建 `sm-ui.exe` 并跑 `scripts/smoke_sm_ui.ps1` 启动冒烟成功，artifact `sysmaster-ui-750679dc…` 可下载 |
| G-2 | WIP 状态不会被自动推成正式 Release | ⚠️ 已缓解 | `.github/RELEASE_READY` 存在且值 = `none`；`auto-release` L315-327 仅当该文件首行 = 权威版本才推 tag；置位须经 PR 评审（PR-05 已落地） |
| G-3 | 提权链路端到端可用，且无「虚假成功」 | 🟡 失败路径已自动断言，待实机 UAC | `--elevated` 的三条拒绝路径已在 run `53284659189` 由 `smoke_cli_contract.ps1` 实测：非白名单操作 exit 1 + `拒绝非白名单提权操作`、握手文件缺失 exit 1 + `提权握手路径无效`、多余参数 exit 1 + `CleanJunk 不接受参数`，均落盘 `last-result.log`；真实 UAC 弹窗的成功 / 取消两条路径仍未实测 |
| G-4 | 发版 commit 已过 fmt / clippy / test / audit | ✅ 基本达成 | `build.yml` rust + sm-ui 双 job 全套门禁，`auto-release` 需 `needs:[rust,sm-ui,windows-app]` 全绿才推 tag；`release.yml` 自带 cargo-deny + 构建（L79-80 复用声明）；tag 取自根 `VERSION` 权威版本 |
| G-5 | 覆盖率与屏级回归达标 | 🟡 覆盖率达标，屏级 GUI 回归缺 | 第 98 轮已建强制 coverage job 并以 **4909/5867 = 83.7%** 通过 `--fail-under-lines 80`（run `53272424589`）；10 屏有状态 / 格式化单测 + 启动冒烟 + 12×Ctrl+Tab 导航冒烟（窗口响应性）+ 窗口像素非空白冒烟（run `53293893883`：228 色 / 主色 0.9084）+ `--screen=<id>` 深链 10 屏像素两两互异冒烟（run `53305071527` 实测 10 屏签名两两不同，绕开按键注入的内容证据）+ 快捷键映射单测（`app/keyboard/tests.rs` 5 例）；**合成按键在无人值守会话无法送进 iced 窗口**（PostMessage / keybd_event / 点击激活三路实测均无效），故无「切屏后画面确实变化」的自动化证据，也无屏内容（文案 / 布局）校验 / E2E |
| G-6 | 用户数据写入具备原子性 / 备份 / 迁移 | ✅ 已达成（第 89 轮复评） | 旧描述（`prefs.rs` L94-96 / `window_state_io.rs` L67-69「删旧文件 → `rename`」）为 **v1.8.218 之前**的状态。现两条写入路径均改走 `crates/sm-core/src/fs_atomic.rs::write_replacing`：临时文件 `write_all` + `sync_all` 落盘 → 旧文件挪为 `.bak` → rename 到目标，替换失败回滚 `.bak`；`schema_version` 门（缺失=v0 兼容 / 非整数=fail-closed / 高于当前=fail-closed）与 legacy 迁移在两条路径统一，主文件损坏回退 `.bak`。单测 `prefs` 8 例 + `window_state_io` 8 例在 CI `Rust gates` 通过。用户数据写入面经全仓核查仅此两处（其余 `fs::write` / `File::create` 均在 `fs_atomic` 内与测试夹具） |
| G-7 | 产物可验证、可安装、可卸载、可回滚 | 🟡 用户级 + 系统级安装链路齐备，签名缺 | 用户级：`install_sm_ui.ps1` / `uninstall_sm_ui.ps1`（HKCU 卸载项 + 开始菜单快捷方式 + `install.json` 版本/SHA256/scope 清单 + `sm-ui.exe.prev` 单步回滚），`smoke_install_cycle.ps1` 在 run `53280831618` 实测 安装→升级→回滚→卸载→幂等复卸→`-PurgeUserData` 全通过；系统级：`-Machine`（Program Files + HKLM + 公共开始菜单，非管理员 **exit 3 且零写入** fail-closed），`smoke_install_machine.ps1` 按 runner 提权状态分支断言（未提权验 fail-closed 无残留 / 已提权验全链路），本机已实测提权路径 装→HKLM 项 + `scope=machine` →卸→幂等复卸 且无残留；`-PurgeUserData` 改为显式 `UserDataRoot`（不再用「安装目录父目录」推断，系统级父目录是 Program Files）。仍缺 Authenticode 签名（PR-16） |
| G-8 | 文档承诺与代码现实一致 | ✅ 已达成（第 84 轮） | `README.md` L28 显式列出「尚未接入」项（GPU / 温度 / 频率 / 页面文件 / 读写活动等）；L77 标注提权为「骨架，`runas` 与 `--elevated` 未接线，不可视为已可用」；L264 明确「没有『清空回收站』勾选项」；功能表逐项 ✅/🚧 |

**当前版本策略**：权威版本 = 仓库根 `VERSION`，当前 **v1.8.225**；由 `scripts/version_sync.mjs` 同步 54 个登记槽位，`check_version_consistency.mjs` 校验。第 71 / 72 轮因「bump + CHANGELOG 小节即可触发自动发布」而暂缓 bump；`PR-05` 落地后 `RELEASE_READY` 默认 `none`，写小节不再等于放行，故恢复常规 bump 节奏。**G-1 未解前 `RELEASE_READY` 不得置位**；§0 的「不切 v2.0.0、不发布」约束继续优先。

### A.2 八维差距分析

| 维度 | 现状 | 关键证据 | 生产风险 | 目标态 | 优先级 |
|------|------|----------|----------|--------|--------|
| 构建与 CI | 四门禁 job（rust / sm-ui / windows-app / auto-release）已通；**发布对象仍错配** | `build.yml` `windows-app` L253-265 + `release.yml` L118-121 上传 / 构建 `src-tauri` exe；`sm-ui` 独立 job 仅编译+单测、不产出发布物 | 用户拿到的是旧宿主界面（HTML 落地页），10 屏主线从未交付 | 构建 / 上传 / 打包统一指向 `sm-ui` 主线产物 | P0 |
| 测试 | CI 有 `cargo test`（含 `--all-features`），`sm-ui` 已被独立 job 编译+单测 | `build.yml` L82-95（rust）、L207-217（sm-ui） | 无覆盖率阈值、无屏级与 GUI 回归、无 E2E | 覆盖率 ≥80% 门禁 + 10 屏单测 + 启动冒烟 | P1 |
| 代码质量红线 | fmt / clippy `-D warnings`、200 行门禁、版本一致性 10/10 已落地 | `build.yml` L77-95；`scripts/check_large_files.mjs` | 局部漂移（`Cargo.toml` 头注释仍写 v1.8.207）未被门禁覆盖 | 展示位清单扩到全量，头注释纳入校验 | P2 |
| 安全 | 离散 `args()` 无 shell、CSPRNG token、白名单 op、PID 身份复核、回收站软删 | `ping.rs` L28 / L42、`token.rs`、`terminate.rs`、`validate.rs` | `runas` 链未接线；`wait()` 无超时；进程名取空时身份复核跳过（fail-open） | 提权全链路实测 + 超时 / fail-closed 补齐 | P0 / P1 |
| 运行时能力 | 10 屏已在 CI 通过 clippy / build / test；日志写入→读取与空闲调度已接线（第 92 轮） | `logs.rs` / `maintenance.rs`；§0.1 ① | 崩溃无兜底、硬件磁盘与 S.M.A.R.T. 无数据源 | 崩溃捕获与诊断导出（PR-27）+ 硬件字段保持未接入口径 | P1 |
| 数据与契约 | 偏好 / 窗口状态 JSON 读写，缺损坏即回退默认 | `prefs.rs`、`window_state_io.rs` | 非原子写、无 `schema_version`、无锁、无备份与迁移测试 | 原子替换 + schema + 备份 + 并发锁 | P1 |
| 发布与运维 | tag → 构建 → zip + sha256 → GitHub Release | `release.yml` L128-173 | 无签名 / 安装器 / 卸载 / 回滚 / 自动更新；产物为绿色 zip | 签名 + 安装卸载 + 回滚 + 签名校验更新 | P0 / P1 |
| 文档承诺 | 现行文档已对齐纯 Rust 主线，但功能表仍有过度承诺 | `README.md` L26-28、L77、L264；§2 历轮审查 | 用户按文档操作得不到对应能力，构成信任与合规风险 | 逐条核对 ✅/🚧 标注，未实现项统一 🚧 | P1 |

### A.3 优先级定义

| 级别 | 含义 | 处置 |
|------|------|------|
| P0 | 发布阻断：不修复则不得对外发版 | 阻塞 §0 ⑤ 的 v2.0.0 切换与任何 Release |
| P1 | 高：影响生产可用性与数据安全 | 首个可发布版本前必须完成 |
| P2 | 中：影响可运维性、质量基线与体验 | 首个可发布版本后一个迭代内完成 |
| P3 | 低：清理、占位与规模化方向 | 排期复评，不进入发布关键路径 |

### A.4 分阶段完善建议

| 阶段 | 目标 | 范围 | 出口判据 |
|------|------|------|----------|
| 阶段 0 · 止血 | 停止「未就绪版本自动发布」并纠正发布对象 | `PR-01`~`PR-12` | G-1 / G-2 / G-3 转绿；产物为主线 exe 且能启动 |
| 阶段 1 · 可发布 | 具备质量、安全、数据与运维下限 | `PR-13`~`PR-22` | G-4~G-8 转绿；覆盖率 / 签名 / 安装卸载 / 日志闭环可用 |
| 阶段 2 · 可运维 | 支撑长期迭代与线上排障 | `PR-23`~`PR-30` | 性能基线、崩溃诊断、签名更新、i18n 与无障碍门禁进 CI |
| 阶段 3 · 规模化 | 清理过渡资产、SemVer 与路线图收口 | `PR-31`~`PR-34` | v2.0.0 发版；占位路线图逐项定论 |

## B. 最小模块任务总表（唯一执行口径）

### B.0 使用约定

- **最小模块** = 可在**单个 PR** 内完成、有单一职责、有可独立验证的 DoD；一个模块不混搭两个关注点。
- 编号 `PR-01`~`PR-34`（Production Readiness），与既有 `M-xx`（迁移）/ `R-xx`（路线图）/ `N-x` / `F-x` / `SEC-xxx` 命名空间互不冲突。
- `依赖` 列为空表示可立即启动；其余须待依赖模块 DoD 达成。状态沿用 §0 图例，初始均为 🟢 规划中 / ⬜ 门控。
- 模块名前冠 `✅` 表示 DoD 已达成（如 `PR-05` / `PR-12`），完成证据与验证结果见 §2 对应轮次摘要；未冠 ✅ 者一律视为未完成。
- 模块名前冠 `🟡` 表示**代码已落盘、待 CI 验证**（本机无 x64 Windows SDK，不能本地编译 / 跑 `cargo test`）；CI 绿灯并回读后才可转 ✅ 并归档。
- `来源` 列：`G-x` = §A.1 发布准入、`§0`/`§1` = 既有看板、`R-xx`/`F-x` = 路线图 / 功能项、`新增` = 本轮差距分析新识别。
- **所有 §0 七项与 §1 开放项均已映射**（见 B.5），不得在 §B 之外新增活跃任务记录。

### B.1 P0 · 发布阻断（PR-01~PR-12）

> **归档说明（第 84 轮）**：`PR-05`（自动发布显式就绪门）与 `PR-12`（`sm-ui` CI 编译结论回传）的 DoD 已达成，明细已整体迁入 [`tasks-done.md`](./tasks-done.md)「PR-05 / PR-12 · P0 模块完成归档」；本表只保留未完成模块，编号不复用。
> **归档说明（第 87 轮）**：`PR-01`（发布产物契约定版）DoD 已达成，明细迁入 [`tasks-done.md`](./tasks-done.md)「PR-01 · 发布产物契约定版 完成归档」；编号不复用。
> **归档说明（第 91 轮）**：`PR-06`（三方版本一致性）与 `PR-07`（发版 commit 质量强校验）DoD 已达成并迁入 [`tasks-done.md`](./tasks-done.md)「第 91 轮任务治理」；本表仅保留未完成模块，编号不复用。

| 编号 | 最小模块 | 依赖 | 涉及文件 / 模块 | 验收口径（DoD） | 来源 |
|------|----------|------|-----------------|-----------------|------|
| ✅ PR-02 | `sm-ui` 可执行产物可构建 | PR-01 | `crates/sm-ui/Cargo.toml`、`src/main.rs` | 第 98 轮 CI run `53272424589`：`build -p sm-ui --release --locked` 成功且 `smoke_sm_ui.ps1` 启动通过，产物自带托盘 / 单实例 / 窗口状态 | G-1 |
| ✅ PR-03 | CI 构建与 artifact 切换 | PR-02 | `.github/workflows/build.yml` | `target/release/sm-ui.exe`（`sysmaster-ui-<sha>`）已上传，artifact id `18455542645` 可下载，冒烟与 `if-no-files-found: error` 生效 | G-1 |
| 🟡 PR-04 | Release 打包切换 | PR-03 | `.github/workflows/release.yml` | 已切换 `sm-ui.exe`，依赖审计 / 启动冒烟 / 版本资源 / SHA256 保留；`RELEASE_READY=none` 故 release 链路未真正跑过，待置位后验证 | G-1 |
| 🟡 PR-08 | 宿主 `--elevated` 分发入口 | — | `crates/sm-ui/src/{main,elevated_entry}.rs` | 已在 UI 初始化前解析 `--elevated <op> <handshake> <args>`，白名单与参数复核后分发；待 CI | G-3 |
| 🟡 PR-09 | 提权 token 一次性语义 | PR-08 | `crates/sm-elevate/src/{token,handshake}.rs` | CSPRNG token、过期 / 重放拒绝、禁止克隆、Debug 脱敏、跨进程握手原子改名消费已实现；落盘 ACL 依赖用户目录继承，待 CI / 安全复核 | G-3 |
| 🟡 PR-10 | `runas` 拉起与错误映射 | PR-09 | `crates/sm-elevate/src/native.rs` | `ShellExecuteExW(runas)` 已接线，参数数组化，UAC 取消 / Win32 失败区分；待 CI / 实机验证 | G-3 |
| 🟡 PR-11 | 提权端到端回归 | PR-10 | `crates/sm-elevate/tests/`、`crates/sm-ui/src/elevated_entry.rs` | 握手 / 解析回归已补；真实 UAC 与服务修改不得在自动化无人环境执行，仍待人工 / CI 手动作业 | G-3 |

### B.2 P1 · 高（PR-13~PR-22）

> **归档说明（第 89 轮）**：`PR-21`（偏好真原子写 + schema）DoD 已达成并迁入 [`tasks-done.md`](./tasks-done.md)「PR-21 · 偏好真原子写 + schema」；实现为「临时文件 + `sync_all` + rename + `.bak` 回滚」，与 DoD 写明的 `MoveFileEx` REPLACE 属等价机制，偏差已在归档节如实记录。编号不复用。
> **第 92 轮完成归档**：`PR-18` / `PR-19` / `PR-20` / `PR-22` 已由 CI run `46875722714`（`767b3fa6`）四 job 全绿验证，DoD 达标并迁入 [`tasks-done.md`](./tasks-done.md)「第 92 轮任务治理」；本表仅保留未完成模块，编号不复用。偏差（无翻页、目录权限依赖 `%LOCALAPPDATA%` 继承 ACL）已在归档节如实记录。

| 编号 | 最小模块 | 依赖 | 涉及文件 / 模块 | 验收口径（DoD） | 来源 |
|------|----------|------|-----------------|-----------------|------|
| 🟡 PR-13 | 覆盖率门禁落地 | PR-12 | `build.yml`、`docs/testing/` | 已新增必需 `coverage` job（行覆盖率 ≥80%，上传 lcov）；真实覆盖率尚未取得，待 CI | R-08 |
| 🟡 PR-14 | 屏级单测与 GUI 冒烟 | PR-12 | `crates/sm-ui/src/*.rs`、`scripts/smoke_sm_ui.ps1` | 已补 10 屏视图 / 导航单测与窗口启动冒烟；切屏自动化和屏内消息覆盖仍不足，待 CI | §0 ① |
| 🟡 PR-15 | SEC-001~013 回归固化 | PR-12 | `docs/security-regression.md`、`crates/sm-{sys,elevate}/tests/` | 已补 ping / 进程终止 / token / 参数边界回归；13 条尚未逐条映射齐备，待补测 | R-03 |
| PR-16 | 代码签名 | PR-04 | `release.yml`、证书 / CDP | 产物带 Authenticode 签名且 CI 校验有效；无证书时显式标 prerelease 并写入 Release notes | 新增 |
| PR-17 | 安装器 / 卸载器 | PR-04, PR-16 | `installer/`、`release.yml` | 支持静默安装、卸载项与回滚；卸载后无残留服务 / 计划任务 / 自启项 | §0 ⑤ |

### B.3 P2 · 中（PR-23~PR-30）

> **归档说明（第 84 / 89 / 91 轮）**：`PR-25`（README 文档承诺收敛）与 `PR-26`（版本展示位收口）已于第 84 轮迁入 [`tasks-done.md`](./tasks-done.md)；`PR-23`（ping 超时与选项注入防御）与 `PR-24`（进程终止 fail-open 复核）于第 89 轮 CI 全绿后达 DoD 并迁入同文件；`PR-30`（i18n 与无障碍门禁）于第 91 轮落地并迁入同文件「第 91 轮任务治理」（键盘导航仅有逻辑层单测，GUI 冒烟并入 `PR-14`）。本表仅保留未完成模块，编号不复用。

| 编号 | 最小模块 | 依赖 | 涉及文件 / 模块 | 验收口径（DoD） | 来源 |
|------|----------|------|-----------------|-----------------|------|
| 🟡 PR-27 | 崩溃捕获与诊断导出 | PR-18 | `crates/sm-ui/src/main.rs`、`sm-core` | panic 摘要 / 脱敏 / 一键导出 / 空诊断目录处理已实现；待 CI | 新增 |
| PR-28 | 自动更新通道 | PR-16 | `docs/build/ci-cd.md`、更新器 | 增量包 + 签名 / 哈希校验 + 失败回滚，更新失败不破坏现有安装 | R-09 |
| 🟡 PR-29 | 性能基线 | PR-12 | `scripts/`、CI | 大文件扫描已支持条目级取消 / 超时并如实标部分完成；性能基线脚本与阈值尚未落地 | 新增 |

### B.4 P3 · 低（PR-31~PR-34）

> **归档说明（第 87 轮）**：`PR-34`（路线图占位项复评）DoD 已达成，明细迁入 [`tasks-done.md`](./tasks-done.md)「PR-34 · 路线图占位项复评 完成归档」；编号不复用。

| 编号 | 最小模块 | 依赖 | 涉及文件 / 模块 | 验收口径（DoD） | 来源 |
|------|----------|------|-----------------|-----------------|------|
| PR-31 | `src-tauri` 死代码清理 | PR-01, PR-12 | `src-tauri/` | 在可编译环境识别并移除死代码，CI 仍全绿；产物契约同步更新 | §0 ⑥ |
| 🟡 PR-32 | `native` feature 默认化 | PR-12 | `crates/sm-ui/Cargo.toml`、`sm-sys` | 已切 `default = ["native"]` 并移除 UI 重复显式开启；全门禁待 CI | §0 ⑦ |
| PR-33 | v2.0.0 切换与发版 | PR-01~PR-17 | 根 `VERSION` + 全部登记槽位、双 `Cargo.lock`、CHANGELOG | SemVer MAJOR bump 完成，版本门禁 54/54，Release 产物与 G-1~G-8 全部对账通过 | §0 ⑤ |

### B.5 既有看板映射（全覆盖核对）

| 既有项 | 内容 | 映射模块 |
|--------|------|----------|
| §0 ① | 纯 Rust UI 重构 · CI 已绿（`46632328985`），待功能/交互复核 | PR-12、PR-14 |
| §0 ② | 空闲触发调度接入宿主 | PR-20 |
| §0 ③ | 日志写入方与日志文件读取 | PR-18、PR-19 |
| §0 ④ | CI 实跑结论回传 | PR-12 |
| §0 ⑤ | 切 v2.0.0 + 打包 | PR-17、PR-33 |
| §0 ⑥ | N-1 `src-tauri` 死代码清理 | PR-31 |
| §0 ⑦ | N-4 `native` feature 默认化 | PR-32 |
| §1 R-02 | 界面模式交互细化与持久化校验 | PR-21、PR-22 |
| §1 R-03 | SEC-001~013 回归固化 | PR-15 |
| §1 R-05 / R-06 / R-10 / R-11 / R-12 | 暂缓 / 规划占位 | PR-34（复评，不实现） |
| §1 R-07 | 启动项管理增强 | PR-34（复评，不实现） |
| §1 R-08 | 覆盖率 80% 门禁 | PR-13 |
| §1 R-09 | 自动更新通道 | PR-28 |

### B.6 依赖关键路径

- **发布对象主线**：`PR-01 → PR-02 → PR-03 → PR-04 →（PR-16 → PR-17）→ PR-33`。
- **停止误发版**：`PR-05 → PR-06 / PR-07`，且 `PR-05` 应在任何 bump / push main 之前落地。
- **提权闭环**：`PR-08 → PR-09 → PR-10 → PR-11`。
- **数据可靠性**：`PR-21 → PR-22`；**日志闭环**：`PR-18 → PR-19 → PR-27`。
- **全局前置**：`PR-12` 已于第 72 轮确认在 `build.yml` 落地（`sm-ui` 独立 job 编译+单测），故 `PR-13/14/15/20/29/31/32` 的共同前置已满足，可推进。

## C. 文档标准化任务、待验证细节与优化项（第 83 轮建立 · 第 84 轮更新 2026-11-28）

> 本节集中登记用户要求的三类事项：**未完成文档任务（D-xx）**、**待验证技术细节（V-xx）**、**计划实施优化项（O-xx）**。按优先级排序，均给出责任人与计划完成日期。§B 的 `PR-xx` 仍是唯一执行口径，`O-xx` 仅作映射，不新增并行任务编号。
> **责任人约定**：Sut 为当前仓库唯一维护者；标注「Sut + CI」的项需 push 后贴回 GitHub Actions 结论，未取得实证前不得标记完成。**计划完成日期为目标值**，不是已达成承诺；逾期须在本节更新原因。

### C.1 未完成文档任务（D-xx）

> **归档说明（第 84 / 97 轮）**：`D-01`~`D-04` / `D-06` 已完成；第 97 轮 `D-05` 采用「移除无发送点的 `metrics:sample` / `system:notify`」决策，事件面收敛为 0 项（`EVENT_CHANNELS` 移除），`ipc.rs` 契约测试锁定 13 项命令；进度仅通过可选回调传递。明细见 [`tasks-done.md`](./tasks-done.md) 与 [`04-api.md`](current/04-api.md)。

| 编号 | 任务 | 优先级 | 状态 | 责任人 | 计划完成 | 验收口径 / 关联 |
|------|------|--------|------|--------|----------|-----------------|

### C.2 待验证技术细节（V-xx）

> **归档说明（第 84 轮）**：`V-06` 已实测通过并归档（见 [`tasks-done.md`](./tasks-done.md)）；其余保持待验证。
> **归档说明（第 87 轮）**：`V-03`（`openapi.yaml` 标准校验器验证）已实测通过并归档（`swagger-cli validate` + `redocly lint` 双校验，见 [`tasks-done.md`](./tasks-done.md)「V-03 · OpenAPI 标准校验器验证 完成归档」）；其余保持待验证。
> **归档说明（第 92 轮）**：`V-01`（`sm-app` clippy/test 最终 CI 结论）已由第 91 轮 `46862771293`（`a10f23ec`）四 job 全绿证实，明细迁入 [`tasks-done.md`](./tasks-done.md)「V-01 · CI 实跑结论 完成归档」。

| 编号 | 待验证项 | 优先级 | 状态 | 责任人 | 计划完成 | 验证方式与证据要求 |
|------|----------|--------|------|--------|----------|--------------------|
| V-02 | MSVC 环境下 `sm-ui` 编译与启动冒烟 | P0 | ⬜ 门控 | Sut + CI | 2026-11-30 | `cargo build -p sm-ui --release --locked` + 10 屏导航冒烟；本机 VS 2026 有 `link.exe`，但 SDK 仅 arm64 库（缺 x64 `kernel32.lib`，`LNK1181`），不可代跑 |
| V-04 | 行覆盖率与性能基线实测值 | P1 | 🟢 规划中 | Sut + CI | 2026-12-14 | `cargo llvm-cov` 输出；冷启动 / 采样 / 1000 文件扫描耗时写 `reports/`，不编造数值 |
| V-05 | 双实例并发配置写入行为 | P1 | 🟢 规划中 | Sut | 2026-12-14 | 两实例同时改偏好，验证无半截 JSON / 不丢数据；关联 PR-21/22 |
| V-07 | `cargo-deny` 新增许可白名单后的全量审计 | P1 | 🟢 规划中 | Sut + CI | 2026-12-05 | 确认 `BSL-1.0` / `CC0-1.0` 合规依据后重跑 `cargo deny check`，保留输出 |

### C.3 计划实施优化项（O-xx → PR-xx 映射）

> **归档说明（第 84 轮）**：`O-10` / `O-11` 已完成，明细见 [`tasks-done.md`](./tasks-done.md)「D/V/O 完成项归档」；`O-12` 转「部分完成」。

| 编号 | 优化项 | 优先级 | 状态 | 责任人 | 计划完成 | 映射 / 出处 |
|------|--------|--------|------|--------|----------|-------------|
| O-01 | 发布产物统一到 `sm-ui` 主线 | P0 | 🟢 规划中 | Sut | 2026-11-30 | PR-01~04；G-1 |
| O-02 | 提权链路端到端可用 | P0 | 🟢 规划中 | Sut | 2026-12-07 | PR-08~11；G-3 |
| O-08 | 签名、安装器与回滚 | P0 | 🟢 规划中 | Sut | 2026-12-14 | PR-16~17；G-7（证书需 CDP 就绪） |
| O-03 | 配置写入原子化 + schema + 备份 | P1 | 🟢 规划中 | Sut | 2026-12-07 | PR-21~22；G-6 |
| O-04 | 覆盖率门禁与屏级回归 | P1 | 🟢 规划中 | Sut | 2026-12-14 | PR-13~15；G-5 |
| O-07 | 硬件透视与日志闭环 | P1 | 🔵 进行中（日志 / 空闲闭环已上线，硬件磁盘与 S.M.A.R.T. 待数据源） | Sut | 2026-12-21 | PR-18~20；G-8 |
| O-05 | 长任务与采样性能约束（含 ping 超时） | P1 | 🟢 规划中 | Sut | 2026-12-21 | PR-23、PR-29 |
| O-09 | 专家屏可发现性与空态引导 | P2 | 🟢 规划中 | Sut | 2026-12-26 | PR-14、PR-30 |
| O-12 | 门禁覆盖面补强（头注释 / L2 索引 / 语义化标识） | P2 | 🔵 部分完成 | Sut | 2027-01-09 | 头注释已收口（PR-26）、L2 索引已收口（D-04 / `check_docs_contracts.mjs`）、语义化标识扫描已落地（第 86 轮 `check_semantic_ids.mjs`）；无障碍扫描与键盘导航冒烟未落地（PR-30） |

> 第 97 轮：`O-06` 随 `D-05` 完成收敛（事件声明 4→0，命令契约测试锁定）。
> 背景 / 实施方案 / 预期效果 / 优先级的标准化卡片见 [`current/07-optimization.md`](current/07-optimization.md) §2；阶段出口判据见本文 §A.4。所有优化项在未取得 CI / 实测证据前保持「规划中」。

## 📑 状态图例

| 状态 | 含义 |
|------|------|
| 🟢 规划中 (Planned) | 已确认方向，尚未启动开发 |
| 🔵 进行中 (In Progress) | 已在开发中，有可验证进展 |
| 🟡 进行中 / 重构中 | 分阶段推进，部分完成 |
| ⬜ 门控 / 阻塞 | 待外部或决策输入，未启动 |
| ⏸ 暂缓 (Paused) | 因依赖 / 资源原因暂停 |
| ✅ 已完成 (Done) | 已交付（本文件不含，见 `tasks-done.md`） |

## 0. 工程未完成任务（纯 Rust 重构收尾）

> 来源：`tasks.md` 原 §0.3「🔵 剩余未完成任务」（2026-11-03 更新）。逐项细节见 §0.1。

| 任务 | 优先级 | 状态 |
|------|--------|------|
| 纯 Rust UI 重构（Iced · `crates/sm-ui`） | P1 | 🟡 **代码已全落盘**：P0 骨架 + P1 6 屏 + P2 4 屏 + F-1 偏好 + F-4 三语 i18n，全部接真实后端；CI `sm-ui (Iced) gates` 已绿（第 92 轮 run `46875722714`） |
| 切 v2.0.0 + 打包 MSI/NSIS（未签名） | P1 | ⬜ **门控**：SemVer MAJOR 已拍板；执行仍待「全部屏接真实后端可用 + 未签名包可产出」复核 |
| N-1 `src-tauri` 死代码清理 | P3 | ⬜ **门控**：需该 workspace 可编译方可安全识别死代码 |
| N-4 `sm-sys` 的 `native` feature 默认化 | P3 | ⬜ **门控**：改默认值触发全量重编，需具备 MSVC 链接器 |

> **归档说明（第 92 轮）**：§0 ②「空闲触发调度」→ `PR-20`、§0 ③「日志写入方与读取」→ `PR-18/19` 均已由 CI run `46875722714` 验证并迁入 [`tasks-done.md`](./tasks-done.md)「第 92 轮任务治理」；§0 ④「CI 实跑结论回传」（映射 `V-01`）已由第 91 轮 `46862771293` 全绿证实并迁出。

### 0.1 逐项说明

**① 纯 Rust UI 重构（P1 · 🟡）**
- **已落盘**：P2 四屏（进程管理 / 网络连接 / 日志查看 / 定时维护）于 2026-11-05 落地，均专家版屏位、接真实后端；第 92 轮日志文件读取与空闲触发调度均已接线（`PR-18~20`），屏上占位文案已撤下。
- F-1 偏好持久化：核心层 `sm-core::prefs`（JSON 原子写 + fail-closed，零新增依赖）+ `sm-ui` 侧类型化映射（未知键值回退默认）。
- F-4 三语 i18n（v1.8.204）：`crates/sm-ui/src/i18n/` 表格驱动（zh-CN 默认 → zh-TW → en），设置屏语言切换即时生效，`language` 键随 F-1 落盘（旧文件 serde 默认回退 zh-CN）。
- N-3：`crates/sm-ui/Cargo.toml` 改 `version.workspace = true`，消除 `0.1.0` 硬编码；`Cargo.lock` 5 个成员版本自该轮起随权威版本 bump 自动同步（现与工作区一致）。
- 令牌配色：导航当前屏由 `> ` 文本前缀改为 `theme.rs` 语义令牌，亮暗双主题一致。
- 语义化标识：**iced 0.13.4 无通用 `Id`/`id()` API**（仅 `container`/`scrollable`/`text_input` 具备），Rust 侧改用 `Tooltip` 稳定标识（`nav:*` / `btn:*` / `screen:*`），文本进入无障碍树可被 UI 测试定位，与原型侧标识一致。
- **⏳ 本机限制**：本机已装 VS 2026 Community（`VC\Tools\MSVC\14.52.37025\bin\Hostx64\x64\link.exe` 存在），但 Windows SDK 仅含 `arm64` 导入库，`Lib\10.0.26100.0\um\x64\kernel32.lib` 缺失 ⇒ 链接报 `LNK1181`，`sm-ui` **本机不可编译**。CI run `46875722714` 已通过 clippy / build / test；真实窗口的「启动→切屏→退出」冒烟仍归 `PR-14`，未以编译绿灯替代 GUI 验证。

**⑤ 切 v2.0.0 + 打包 MSI/NSIS（P1 · ⬜）**：纯 Rust 重构属破坏性变更，达「全部屏接真实后端可用 + 外壳移植 + 未签名包可产出」里程碑后升 v2.0.0；**SemVer MAJOR 已拍板（方案 A：本次发版即 bump 2.0.0）**；CI 已于 `46875722714` 全绿，执行仍待上述功能里程碑与 §A.1 Gate 达标。

**⑥ N-1 `src-tauri` 死代码清理（P3 · ⬜）**：`src-tauri` 为独立 workspace（过渡宿主，CI 仍构建并交付二进制）；死代码识别需该 workspace 可编译（沙箱缺链接器），须 CI 或开发机验证后处置；本轮不动以免破坏过渡宿主。

**⑦ N-4 `native` feature 默认化（P3 · ⬜）**：改默认值会变更全工作区特性解析 ⇒ 触发全量重建（含需链接器的 build script），**沙箱不可验证**；「唯一显式开启点」在 `sm-ui/Cargo.toml`（已显式 `features = ["native"]`）。建议 CI/windows-latest 具备 MSVC 后切 `default = ["native"]` 并复跑全门禁。

> **阶段出口**：MS-1 / MS-2 / MS-4 已达或基本达到，MS-3 随纯 Rust UI 重构推进；最终以 **CI 实跑绿灯**为准；出口未确认前不切 v2.0.0、不发布。

## 1. 路线图未完成任务（自 ROADMAP 迁入 · R-01~R-13 中的开放项）

> 来源：`tasks.md` 原 §0.6。已完成路线图项（R-01 / R-04 / R-13）见 [`tasks-done.md`](./tasks-done.md)。

| 编号 | 方向 | 状态 | 关联 spec / Issue |
|------|------|------|-------------------|
| R-02 | 界面模式（简单/专家）交互细化与持久化校验 | 🔵 **进行中**：持久化已落盘（`sm-core::prefs` + `sm-ui` 类型化映射，含 F-4 `language` 键），CI `46632328985` 已绿（编译 + 单测通过）；交互侧已实现「简单版切回自动回概览」，其余细化待做 | `design-system`（已归档） |
| R-03 | 安全报告 SEC-001~013 修复回归测试固化 | 🔵 **进行中**：2026-11-05 新增 F-3 ping 目标校验 3 例回归 + `sm-core::prefs` 4 例；目前 `ping/tests.rs` 共 12 例、`prefs.rs` 共 4 例、`sm-ui::i18n` 6 例。逐条现状见 [`security-regression.md`](./security-regression.md)（SEC-001~013）；`cargo test` 已由 CI `Rust gates` / `sm-ui (Iced) gates`（run `46632328985` 全绿）覆盖，本机仍不可跑 | `docs/security-regression.md` |
| R-05 | **AI 优化建议引擎**（本地遥测，无云端） | ⏸ **不做**（PR-34 复评定论，2026-11-30；v2.0.0 发布后一个迭代复评）——缺遥测/硬件数据基础；明细见 [`ROADMAP.md §4.1`](ROADMAP.md) | `ai-recommend`（占位，已归档） |
| R-06 | **远程监控**（同局域网多机看板） | ⏸ **不做**（PR-34 复评定论，2026-11-30）——超单机定位；若 R-12 立项并入其范围评估 | `remote-monitor`（占位，已归档） |
| R-07 | 启动项管理增强：延迟启动、影响评估 | 🔵 **做**（PR-34 复评定论，2026-11-30）：v2.0.0 发版后首个功能迭代排期，先「影响估算」后「延迟启动」 | `startup-manager`（已归档） |
| R-08 | 测试覆盖率提升至 80% 门禁（CI 强制） | 🔵 **进行中**：2026-11-05 新增单测 `sm-core::prefs` 4 例 + `sm-sys` ping 校验 3 例；**沙箱无链接器 ⇒ `cargo test` 本机不可跑**，覆盖率门禁待 CI 实测后落地 | `docs/testing/` |
| R-09 | 自动更新通道（增量更新 + 签名校验） | 🟢 规划中 | `docs/build/ci-cd.md` |
| R-10 | **插件机制**（第三方模块以 OpenSpec 注册） | ⏸ **不做**（PR-34 复评定论，2026-11-30）——单维护者成本收益不匹配；企业版场景出现后再评估 | `plugin-system`（占位，已归档） |
| R-11 | 跨平台支持（Linux/macOS 基础监控） | ⏸ **不做**（PR-34 复评定论，2026-11-30）——列入 [`ROADMAP.md §5`](ROADMAP.md) 非目标 | `project.md` 技术栈扩展 |
| R-12 | 团队协作/集中策略下发（企业版） | ⏸ **暂缓**（PR-34 复评，2026-11-30）——无企业客户需求证据，v2.x 后按需立项 | — |

> **PR-34 复评归档说明（2026-11-30）**：R-05 / R-06 / R-10 / R-11 已定论「不做」（明细见 [`tasks-done.md`](./tasks-done.md) PR-34 条目）；R-07 定论「做（v2.0.0 后首个功能迭代）」、R-12「暂缓（v2.x 后按需）」保留在本表。六项完整结论与理由见 [`ROADMAP.md §4.1`](ROADMAP.md)。

---

## 2. 轮次摘要（保留最近轮次 · 倒序：最新在前）

> **归档说明（第 84 轮）**：第 62~82 轮审查与推进史已整体迁入 [`tasks-done.md`](./tasks-done.md)「第 62~82 轮审查与推进史」；本区只保留最近三轮摘要，避免活跃视图与归档重复。
> **归档说明（第 87 轮）**：第 84 轮摘要已迁入 [`tasks-done.md`](./tasks-done.md)「第 84 轮摘要（自 `tasks.md` §2 迁入）」。
> **归档说明（第 88 轮）**：第 85 轮摘要已迁入 [`tasks-done.md`](./tasks-done.md)「第 85 轮摘要（自 `tasks.md` §2 迁入）」。
> **归档说明（第 89 轮）**：第 86 轮摘要已迁入 [`tasks-done.md`](./tasks-done.md)「第 86 轮摘要（自 `tasks.md` §2 迁入）」。
> **归档说明（第 90 轮）**：第 87 轮摘要已迁入 [`tasks-done.md`](./tasks-done.md)「第 87 轮摘要（自 `tasks.md` §2 迁入）」。
> **归档说明（第 91 轮）**：第 88 轮摘要已迁入 [`tasks-done.md`](./tasks-done.md)「第 88 轮摘要（自 `tasks.md` §2 迁入）」；本区现保留第 91 / 90 / 89 轮。
> **归档说明（第 93 轮）**：第 93 轮摘要已由 CI run `47004159372` 复核并迁入 [`tasks-done.md`](./tasks-done.md)「第 93 轮代码治理」；本区保留第 91 / 90 / 89 轮。
> **归档说明（第 96 轮）**：第 91 / 90 / 89 轮摘要已迁入 [`tasks-done.md`](./tasks-done.md)「第 91~89 轮摘要（自 `tasks.md` §2 迁入 · 第 96 轮）」；本区现保留第 96 / 95 / 94 轮。

### 🆕 第 97 轮（2026-12-21）全量静态审查、安全修复与发布 / 提权接线

- 审查范围：`crates/` 全部 Rust 源码、两套 workflow、`docs/tasks.md` 与安全回归。通用静态脚本不支持 `.rs`（扫描 0 文件），因此**不采纳其 0 问题结果**；采用人工规则扫描、Win32 API 签名核对和可执行门禁，报告见 `reports/code-review-2026-12-21.md`。
- 已修复：`ElevationToken` 的 `Debug` 明文泄露与 `Clone` 分裂消费状态；诊断目录不存在时无法导出；大文件取消 / 超时仍报完整成功；缺失 `PathBuf` 导入；发布 workflow 残留 Tauri 产物说明。
- 已接线：`sm-ui` 发布构建 / 冒烟 / 打包；覆盖率必需 job；`--elevated` 子进程、CSPRNG 文件握手、原子改名消费、`ShellExecuteExW(runas)`、UAC 错误映射、五类白名单操作分发（含原生服务启动类型修改）；`native` 默认开启；诊断导出与并发配置写测试。
- 已验证：`cargo fmt --all --check` 通过；版本一致性 56/56；大文件门禁 118 文件无超限；依赖锁可离线解析。**未通过项 / 未执行项**：本机仅 arm64 SDK，缺 x64 `kernel32.lib`，MSVC 无 `link.exe`；GNU 缺 `dlltool.exe` ⇒ clippy / build / test / 覆盖率 / GUI / UAC 均待 CI，不标记 ✅。
- 仍未完成：PR-11 实机 UAC、PR-13 真实覆盖率、PR-14 切屏冒烟、PR-15 全 13 条映射、PR-16 证书、PR-17 安装器、PR-28 更新器、PR-29 性能阈值、PR-31 宿主清理、PR-33 正式发版。`RELEASE_READY` 必须继续为 `none`。

### 🆕 第 96 轮（2026-12-07）PR-02：`sm-ui` 可执行产物宿主能力（托盘 / 单实例 / 窗口状态 / 版本资源）

**本轮范围**：`crates/sm-ui/Cargo.toml`、`crates/sm-ui/build.rs`（新增）、`crates/sm-ui/src/{main,icons,tray,window_host}.rs`（新增 3 个）、`crates/sm-ui/src/win32.rs`、`win32/{monitor,util}.rs`（新增）、`window_host/{state,persist,tests}.rs`（新增）、`crates/sm-ui/src/{app.rs,app/message.rs,app/update.rs,i18n/table.rs}`、根 `Cargo.lock`、`PROMPT.md`、`docs/STATE.md`（新增）与相关文档。

**依赖与构建（已落盘，Rust 待 CI 验证）**：
- `tray-icon 0.27`（仅 Windows 目标，`default-features = false` 关闭 Linux libappindicator）、`windows 0.62`（`Win32_Foundation` / `Win32_Graphics_Gdi` / `Win32_Security` / `Win32_System_Threading` / `Win32_UI_WindowsAndMessaging`）、构建依赖 `embed-resource 3.0`；根 `Cargo.lock` 经 `cargo metadata --offline` 更新。
- `build.rs`：生成 `sm_ui.rc`（`app.ico` + `VERSIONINFO`），版本仅取 `CARGO_PKG_VERSION`（源自 `VERSION`），`manifest_required()` 保证 rc / 链接失败即断构建；1 例单测。
- `icons.rs`：内嵌 `src-tauri/icons/app.ico`，解析 ICO 32bpp BI_RGB DIB 输出 RGBA，窗口图标与托盘共用；3 例单测。

**宿主能力（对应 `src-tauri` 迁移项）**：
- 单实例：命名互斥锁 `Local\SysMaster-Pro.SingleInstance`；二次启动按主窗口标题 `SysMaster-Pro vX.Y.Z` 定位既有窗口置前并退出（最多 20×100ms），锁创建失败如实记日志后继续（不伪装单实例）。
- 系统托盘：菜单「打开 / 退出」（三语 `tray.open` / `tray.quit` / `tray.tooltip`）、左键单击唤回；托盘事件入全局队列，主线程 150ms 轮询处理；退出前落盘并移除图标。
- 窗口状态：启动按多显示器可见性判定恢复（越界回退主显示器居中）、最大化保留 `last_normal`、移动 / 缩放 500ms 防抖落盘、关闭主窗口先 `save_now` 再隐藏到托盘、退出前同步落盘；`window_host/tests.rs` 4 例。
- 窗口与标题：标题 `SysMaster-Pro v1.8.225`（不写死）、窗口图标 + 最小尺寸 640×400、`exit_on_close_request: false`、发布构建隐藏控制台。

**门禁（本机实测）**：版本一致性 **56/56 = v1.8.225** ✅（新增 `docs/STATE.md` 槽位）；200 行门禁 109 源码文件 0 超限 ✅；文档契约 13/13 + L2 7/7 ✅；i18n 127 词条 / 124 引用 key ✅；语义 ID ✅。`cargo metadata --offline` 成功。**Rust 验证待 CI**：本机 `cargo.exe` 1.99.0 存在但链接阶段 `link: extra operand ...rcgu.o` 失败，fmt / clippy / build / test 与 GUI 冒烟均未执行，不得视为通过。本轮不 bump 产品版本（仍 1.8.225），未打 tag、未发 Release。

### 🆕 第 95 轮（2026-12-07）GitHub 仓库 SEO/GEO 落地与可验证评估

**本轮范围**：`README.md`、`docs/standards/github-seo.md`（新增）、`scripts/check_github_seo.mjs`（新增）、`docs/INDEX.md`、`docs/standards/README.md`、`.github/{SUPPORT,SECURITY,PULL_REQUEST_TEMPLATE,ISSUE_TEMPLATE/config.yml}`、`site/DEPLOY.md`、`docs/current/{03-features,04-api,05-user-guide,06-faq}.md`、`crates/sm-core/src/models/cleaner.rs`、`docs/images/github-social-preview.png`、GitHub About / Topics / Release / Wiki / Social preview。

**关键事实校正（代码优先）**：
1. 实读 `crates/sm-sys/src/cleanup/junk.rs`，垃圾清理只遍历用户 `%TEMP%` 与 `%WINDIR%\Temp` 两个白名单目录，不覆盖浏览器缓存与 Windows Update 下载目录。
2. README、`docs/current/03~06`、`CleanResult.categories` 注释统一改为“用户 `%TEMP%` / `%WINDIR%\Temp` 两类”，不再对外承诺未实现范围。
3. `.github/ISSUE_TEMPLATE/config.yml` 注释写“禁用 blank issues”但值长期为 `true`，已改为 `false`；PR 模板版本门禁 `10/10` 已改为实际 `55/55`。

**GitHub 页面优化（已在线上生效）**：
- About 描述 102 字：覆盖 Windows 10/11、Rust + Iced、CPU/内存/磁盘/网络监控、C 盘临时文件清理、内存释放、启动项与进程管理、开发版状态、GPL-2.0。
- Topics 20 个：新增 `system-cleaner` / `disk-cleanup` / `c-drive-cleaner` / `memory-cleaner` / `process-manager` / `network-monitor` / `performance-monitor` / `pc-optimizer` / `desktop-app` / `native-app` / `open-source` 等检索词。
- 唯一历史 Release `v1.8.11` 改名“v1.8.11（历史 Flutter 版本）”，正文重写并清零旧 `Tanox/SysMaster-Pro` 与旧 compare 链接；未新建 Release、未打新 tag。
- Wiki 已启用：`Home`、`Installation and Build`、`Features`、`FAQ`、`Architecture`、`Contributing` 六页，`_Sidebar` 与 `_Footer` 已生效。
- 社交预览图：1280×640 品牌图 `docs/images/github-social-preview.png`，已通过 Settings → Social preview 上传成功，并嵌入 README 顶部。

**README 重构**：约 250 行，H1 为“SysMaster-Pro — 开源 Windows 系统优化与清理工具（Rust + Iced）”；含项目速览、目录、简介、核心功能表、界面与工作方式、安装与使用、示例、FAQ、Mermaid 架构、文档与社区、许可证、项目引用信息；15 个相对链接已脚本校验存在。

**可验证评估**：`node scripts/check_github_seo.mjs` 对 About、Topics、README、Release、社区入口、Wiki、社交图、官网 8 维加权，2026-12-07 实际运行 **100/100**；优化前后对比与人工核验清单见 `docs/standards/github-seo.md` §9/§10。

**依赖安全补丁**：首次推送 run `47865692684` 在 `Rust gates → Dependency audit` 命中两条 2026-12-07 新公告 `RUSTSEC-2026-0649`（RawValue 校验绕过）与 `RUSTSEC-2026-0650`（栈溢出），受影响包 `serde_json` 1.0.154；根工作区与 `src-tauri` 两个 `Cargo.lock` 同步升至 **1.0.157**，校验和经 crates.io 下载实测一致。

**门禁（本机，2026-12-07）**：版本一致性 **55/55 = v1.8.225** ✅；200 行门禁 99 个源码文件 0 超限 ✅；文档契约 13/13 + L2 7/7 ✅；i18n 124 词条 / 121 引用 key ✅；语义 ID（原型 113 唯一 + 站点唯一 + 导航 11 项 + Rust 10 屏）✅；GitHub SEO 体检 100/100 ✅（含线上 `og:image` 与本地图 SHA256 一致、Wiki `Home.md` 200）。**CI**：补丁提交 `c604df07` 的 run `47868668097` 整体 success；`Auto release` 按 `RELEASE_READY=none` 跳过。首次 run `47865692684` 曾在 `Rust gates → Dependency audit` 因新 advisory 失败，已由依赖补丁修复。**限制**：本机无 `cargo`，Rust 编译 / Clippy / 测试以 CI 为准；本轮为文档与仓库页面治理，运行时仅改一处注释并升级一个补丁依赖，不 bump 产品版本（仍 1.8.225），未发布 Release。

### 🆕 第 94 轮（2026-12-06）单一版本源机制 + 全槽位同步门禁

**本轮范围**：根 `VERSION`、`scripts/{version-core,version-targets,version_sync,check_version_consistency}.mjs`、`.github/workflows/{build,release}.yml`、`CONTRIBUTING.md`、`docs/standards/*`、`docs/{INDEX,ROADMAP,security-regression,docs-changelog,tasks,tasks-done}.md`、`docs/{architecture,build,current,design}/**`、`.codebuddy/{rules,memory}`。

**机制结果**：
1. **唯一权威源**：根 `VERSION` 单行 `X.Y.Z`；`Cargo.toml` / `src-tauri/Cargo.toml` / 双 `Cargo.lock` / README / Tauri 配置 / 站点 / 原型 / 8 个拆分 JS / 现行文档头全部为消费者。
2. **单命令同步**：`node scripts/version_sync.mjs` 把全部漂移槽位拉回 `VERSION`；`--set X.Y.Z` 只允许升版并自动同步，`--dry-run` 可预览，降版被拒绝并要求 `git revert`。
3. **门禁**：`check_version_consistency.mjs` 校验 54 个登记槽位（19 构建/展示 + 35 现行文档）与 `CHANGELOG.md` 当前小节；CI 任一漂移即失败。
4. **边界清晰**：锁文件只改 `sm-app/sm-core/sm-elevate/sm-sys/sm-ui`（宿主为 `sm-app/sm-core/sm-sys/sysmaster-tauri`）的包版本，不碰第三方依赖；历史归档文档（Flutter 时代与评审快照）版本冻结，不同步。
5. **CI 发布链路**：`build.yml` 的 `auto-release` 与 `release.yml` 均从 `VERSION` 读取并强校验 tag / 版本 / exe 资源三方一致。

**验证（本机）**：版本一致性 54/54 = v1.8.225 ✅；200 行门禁 99 文件 0 超限 ✅；文档契约 13/13 + L2 7/7 ✅；i18n 124 词条 / 121 引用 key ✅；语义 ID（原型 113 + 站点唯一 + nav 11 项 + Rust 10 屏）✅；两 workflow YAML 解析通过（PyYAML）。**CI**：run `47631695913`（`ead08f97`）四 job 全 success。**限制**：本机无 `cargo`，Rust fmt / clippy / test / deny 与 GUI 冒烟以 CI 为准；本轮未 bump 产品版本（仍 1.8.225），未发布 Release。
