# SysMaster-Pro 未完成任务清单 (Tasks)

**文档版本**: 1.8.225（与产品版本对齐）
**更新日期**: 2026-12-07
**最新轮次**: 第 95 轮（2026-12-07 · GitHub SEO/GEO 落地 + Wiki 建站 + 社交预览 + 体检 100/100）
**本次评估时间戳**: 2026-12-07 00:30（UTC+8）
**发布准入**: 🔴 未达标（§A.1 八项 Gate 中 G-1 / G-3 / G-5 / G-7 未达标；G-8 已于第 84 轮转 ✅，**G-6 已于第 89 轮复评转 ✅**）

> 本文件**仅记录未完成任务清单**（任务看板的「活跃」视图）。
> 已完成任务明细与第 1~61 轮审查史见 [`tasks-done.md`](./tasks-done.md)；**第 62 轮起**的轮次摘要在本文件 §2 就地累积（不再迁出，便于追溯最近进展）。
> 战略方向 / 非目标 / 状态定义见 [`ROADMAP.md`](./ROADMAP.md)。
> 第 74 轮（2026-11-09）为全量文档↔代码一致性审查，仅订正文档与注释，未改动运行时行为；逐项清单见 `docs/docs-changelog.md` 1.8.210 条目，待人工确认项见该轮审查报告。
> **§B 为唯一执行口径**：§0 工程项与 §1 路线图开放项已全部映射为最小可验收模块（`PR-xx`），后续推进按 §B 验收，§0/§1 保留作来源视图。

## A. 生产就绪差距基线（第 71 轮 · 2026-11-09）

> 本节为**分析结论**，只描述差距与目标态，执行口径见 §B。证据来自本轮实读的 `Cargo.toml`、`CHANGELOG.md`、`.github/workflows/{build,release}.yml`、`crates/` 源码与 `README.md`；本轮**未做编译 / 运行验证**，凡涉及二进制行为的结论均标注为待验证。

### A.1 结论与发布准入

**成熟度判定：不可投入生产（内部验证 / Pre-release 阶段）**。纯 Rust 主线（`crates/` workspace + Iced 0.14 的 10 屏 UI + 三语 i18n）已成形，但发布准入八项中仍有 **4 项未达标（G-1 / G-3 / G-5 / G-7）**；其中 G-2（WIP 误发）已缓解、G-4（发版 commit 过门禁）已基本达成、**G-8（文档承诺）已于第 84 轮核实转 ✅**、**G-6（用户数据原子写 / 备份 / 迁移）已于第 89 轮复评转 ✅**（`prefs` 与 `window_state_io` 均已改走 `fs_atomic::write_replacing`，含 `schema_version` 门与 legacy 迁移，`prefs` 8 例 / `window_state_io` 8 例单测在 CI 通过）。本轮（第 84 轮，2026-11-28）实读 `Cargo.toml` / `build.yml` / `release.yml` / `README.md` / `.github/RELEASE_READY` 后确认：权威版本 `1.8.217`、`RELEASE_READY=none`、发布产物仍为 `src-tauri` 过渡宿主。第 85 轮（2026-11-29）复核实读：本机已装 VS 2026 Community 且 `link.exe` 可用，但 Windows SDK 仅有 `arm64` 导入库、缺 `x64/kernel32.lib`（链接报 `LNK1181`）⇒ `sm-ui` / `sm-app` 本机仍不可编译；`V-01` 已于第 92 轮由 CI 全绿归档，`V-02` 仍门控。

**最致命的错配（G-1，仍未解决）**：`release.yml` L118-121 与 `build.yml` `windows-app` job L253-265 构建 / 打包的始终是过渡宿主 `src-tauri/sysmaster-tauri.exe`——一个 Tauri 2 宿主，其 WebView2 前端是静态 `site/` HTML 落地页（`src-tauri/src/main.rs` L109-124 注册的 13 个 IPC 命令 + L59-89 系统托盘）。而真正的产品 UI（`crates/sm-ui`，Iced 原生 10 屏）是**与之互斥的另一套独立二进制**，从未进入发布链路 ⇒ **用户拿到的永远是过渡宿主的 HTML 落地页，而非 10 屏主线**。这是发布阻断的源头，须先于任何发版解决。

| Gate | 发布准入条件 | 当前 | 关键证据 |
|------|--------------|------|----------|
| G-1 | 发布产物 = 主线 `sm-ui` 二进制，且可启动 | ❌ | `release.yml` L118-121 `working-directory: src-tauri` + `cargo build --release`；L138 `sysmaster-tauri.exe`；`build.yml` `windows-app` job L253-265 同源；`sm-ui` 从未被打包 |
| G-2 | WIP 状态不会被自动推成正式 Release | ⚠️ 已缓解 | `.github/RELEASE_READY` 存在且值 = `none`；`auto-release` L315-327 仅当该文件首行 = 权威版本才推 tag；置位须经 PR 评审（PR-05 已落地） |
| G-3 | 提权链路端到端可用，且无「虚假成功」 | ❌ | `crates/sm-elevate/src/lib.rs` `run_elevated` 占位返回「宿主尚未实现 `--elevated` 分发模式」（`src-tauri` 侧未接线） |
| G-4 | 发版 commit 已过 fmt / clippy / test / audit | ✅ 基本达成 | `build.yml` rust + sm-ui 双 job 全套门禁，`auto-release` 需 `needs:[rust,sm-ui,windows-app]` 全绿才推 tag；`release.yml` 自带 cargo-deny + 构建（L79-80 复用声明）；tag 取自根 `VERSION` 权威版本 |
| G-5 | 覆盖率与屏级回归达标 | ❌ | 无 coverage 门禁（R-08 进行中）；`sm-ui` 屏模块仅有少量单测，无 GUI 冒烟 / E2E |
| G-6 | 用户数据写入具备原子性 / 备份 / 迁移 | ✅ 已达成（第 89 轮复评） | 旧描述（`prefs.rs` L94-96 / `window_state_io.rs` L67-69「删旧文件 → `rename`」）为 **v1.8.218 之前**的状态。现两条写入路径均改走 `crates/sm-core/src/fs_atomic.rs::write_replacing`：临时文件 `write_all` + `sync_all` 落盘 → 旧文件挪为 `.bak` → rename 到目标，替换失败回滚 `.bak`；`schema_version` 门（缺失=v0 兼容 / 非整数=fail-closed / 高于当前=fail-closed）与 legacy 迁移在两条路径统一，主文件损坏回退 `.bak`。单测 `prefs` 8 例 + `window_state_io` 8 例在 CI `Rust gates` 通过。用户数据写入面经全仓核查仅此两处（其余 `fs::write` / `File::create` 均在 `fs_atomic` 内与测试夹具） |
| G-7 | 产物可验证、可安装、可卸载、可回滚 | ❌ | 仅 zip + SHA256；无 Authenticode 签名、无安装器 / 卸载项、无版本资源、无崩溃处理 |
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
| PR-02 | `sm-ui` 可执行产物可构建 | PR-01 | `crates/sm-ui/Cargo.toml`、`src/main.rs` | `cargo build -p sm-ui --release --locked` 在 windows-latest 产出可启动 exe，窗口标题 / 版本资源可读；若 PR-01 决议保留托盘 / 单实例 / 窗口状态，产物须自带这些能力 | G-1 |
| PR-03 | CI 构建与 artifact 切换 | PR-02 | `.github/workflows/build.yml` L253-265 | `windows-app` 改为构建并上传 `sm-ui` 主线 exe，artifact 名与 `release.yml` 期望一致，`if-no-files-found: error` 仍生效 | G-1 |
| PR-04 | Release 打包切换 | PR-03 | `.github/workflows/release.yml` L109-173 | zip 内为 `sm-ui` 新 exe（含 `src-tauri` 退役后迁移来的托盘 / 单实例 / 窗口状态），产物清单 / SHA256 / Release notes 同步；解压启动冒烟通过 | G-1 |
| PR-08 | 宿主 `--elevated` 分发入口 | — | `crates/sm-ui/src/main.rs`、宿主参数解析 | 解析 `--elevated <op> <token> <args>`；非白名单 op / 无 token 立即失败，不残留占位分支（交付二进制 = sm-ui，故入口在 sm-ui） | G-3 |
| PR-09 | 提权 token 一次性语义 | PR-08 | `crates/sm-elevate/src/{token,lib}.rs` | 生成→校验→消费原子化，含过期与重放拒绝、落盘权限；重放 / 过期 / 篡改各有单测 | G-3 |
| PR-10 | `runas` 拉起与错误映射 | PR-09 | `crates/sm-elevate/src/lib.rs` | 真实拉起；UAC 取消 / 超时 / 失败返回可区分错误，删除占位 Err，无「虚假成功」 | G-3 |
| PR-11 | 提权端到端回归 | PR-10 | `crates/sm-elevate/tests/`、CI 手动作业 | 白名单 op 全链路最小权限实测；无提权环境可测握手，runas 路径由 CI 作业覆盖 | G-3 |

### B.2 P1 · 高（PR-13~PR-22）

> **归档说明（第 89 轮）**：`PR-21`（偏好真原子写 + schema）DoD 已达成并迁入 [`tasks-done.md`](./tasks-done.md)「PR-21 · 偏好真原子写 + schema」；实现为「临时文件 + `sync_all` + rename + `.bak` 回滚」，与 DoD 写明的 `MoveFileEx` REPLACE 属等价机制，偏差已在归档节如实记录。编号不复用。
> **第 92 轮完成归档**：`PR-18` / `PR-19` / `PR-20` / `PR-22` 已由 CI run `46875722714`（`767b3fa6`）四 job 全绿验证，DoD 达标并迁入 [`tasks-done.md`](./tasks-done.md)「第 92 轮任务治理」；本表仅保留未完成模块，编号不复用。偏差（无翻页、目录权限依赖 `%LOCALAPPDATA%` 继承 ACL）已在归档节如实记录。

| 编号 | 最小模块 | 依赖 | 涉及文件 / 模块 | 验收口径（DoD） | 来源 |
|------|----------|------|-----------------|-----------------|------|
| PR-13 | 覆盖率门禁落地 | PR-12 | `build.yml`、`docs/testing/` | `cargo llvm-cov` 输出行覆盖率 ≥80% 并作为必需 job，低于阈值 CI 红 | R-08 |
| PR-14 | 屏级单测与 GUI 冒烟 | PR-12 | `crates/sm-ui/src/*.rs`、CI | 10 屏各有渲染 / 消息处理单测；新增「启动→切屏→退出」自动化冒烟 | §0 ① |
| PR-15 | SEC-001~013 回归固化 | PR-12 | `docs/security-regression.md`、`crates/sm-sys/tests/` | 13 条各对应可执行回归用例且在 CI 运行，缺一即失败 | R-03 |
| PR-16 | 代码签名 | PR-04 | `release.yml`、证书 / CDP | 产物带 Authenticode 签名且 CI 校验有效；无证书时显式标 prerelease 并写入 Release notes | 新增 |
| PR-17 | 安装器 / 卸载器 | PR-04, PR-16 | `installer/`、`release.yml` | 支持静默安装、卸载项与回滚；卸载后无残留服务 / 计划任务 / 自启项 | §0 ⑤ |

### B.3 P2 · 中（PR-23~PR-30）

> **归档说明（第 84 / 89 / 91 轮）**：`PR-25`（README 文档承诺收敛）与 `PR-26`（版本展示位收口）已于第 84 轮迁入 [`tasks-done.md`](./tasks-done.md)；`PR-23`（ping 超时与选项注入防御）与 `PR-24`（进程终止 fail-open 复核）于第 89 轮 CI 全绿后达 DoD 并迁入同文件；`PR-30`（i18n 与无障碍门禁）于第 91 轮落地并迁入同文件「第 91 轮任务治理」（键盘导航仅有逻辑层单测，GUI 冒烟并入 `PR-14`）。本表仅保留未完成模块，编号不复用。

| 编号 | 最小模块 | 依赖 | 涉及文件 / 模块 | 验收口径（DoD） | 来源 |
|------|----------|------|-----------------|-----------------|------|
| PR-27 | 崩溃捕获与诊断导出 | PR-18 | `crates/sm-ui/src/main.rs`、`sm-core` | panic hook 写崩溃摘要（可选 minidump），用户可一键导出诊断包 | 新增 |
| PR-28 | 自动更新通道 | PR-16 | `docs/build/ci-cd.md`、更新器 | 增量包 + 签名 / 哈希校验 + 失败回滚，更新失败不破坏现有安装 | R-09 |
| PR-29 | 性能基线 | PR-12 | `scripts/`、CI | 冷启动 / 大目录扫描耗时 / 内存峰值基线入 CI，超阈值告警；长扫描支持取消 | 新增 |

### B.4 P3 · 低（PR-31~PR-34）

> **归档说明（第 87 轮）**：`PR-34`（路线图占位项复评）DoD 已达成，明细迁入 [`tasks-done.md`](./tasks-done.md)「PR-34 · 路线图占位项复评 完成归档」；编号不复用。

| 编号 | 最小模块 | 依赖 | 涉及文件 / 模块 | 验收口径（DoD） | 来源 |
|------|----------|------|-----------------|-----------------|------|
| PR-31 | `src-tauri` 死代码清理 | PR-01, PR-12 | `src-tauri/` | 在可编译环境识别并移除死代码，CI 仍全绿；产物契约同步更新 | §0 ⑥ |
| PR-32 | `native` feature 默认化 | PR-12 | `crates/sm-ui/Cargo.toml`、`sm-sys` | windows-latest 切 `default = ["native"]` 后全门禁复跑通过 | §0 ⑦ |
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

> **归档说明（第 84 轮）**：`D-01` / `D-02` / `D-03` / `D-04` / `D-06` 已完成，明细见 [`tasks-done.md`](./tasks-done.md)「D/V/O 完成项归档」。本表仅列未完成项。

| 编号 | 任务 | 优先级 | 状态 | 责任人 | 计划完成 | 验收口径 / 关联 |
|------|------|--------|------|--------|----------|-----------------|
| D-05 | 事件载荷定义与决策记录 | P2 | ⬜ 门控 | Sut | 2026-12-19 | `metrics:sample` / `system:notify` 二选一（接线或移除），契约测试锁定；关联 O-06 |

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
| O-06 | 事件面契约收敛 | P2 | ⬜ 门控 | Sut | 2026-12-26 | 新增工程项；D-05 |
| O-09 | 专家屏可发现性与空态引导 | P2 | 🟢 规划中 | Sut | 2026-12-26 | PR-14、PR-30 |
| O-12 | 门禁覆盖面补强（头注释 / L2 索引 / 语义化标识） | P2 | 🔵 部分完成 | Sut | 2027-01-09 | 头注释已收口（PR-26）、L2 索引已收口（D-04 / `check_docs_contracts.mjs`）、语义化标识扫描已落地（第 86 轮 `check_semantic_ids.mjs`）；无障碍扫描与键盘导航冒烟未落地（PR-30） |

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



### 🆕 第 91 轮（2026-12-02）构建工作流审计 + 发版门（PR-06/07）+ 键盘导航（PR-30）+ 版本 1.8.223

**本轮范围**：`.github/workflows/{build,release}.yml`、`crates/sm-ui/src/{app,app/keyboard,app/navigation,app/message,app/update,main,screen}.rs`、`scripts/{check_i18n_parity,check_semantic_ids}.mjs`、`docs/build/ci-cd.md`、版本 10 展示位与双 `Cargo.lock`。

**构建工作流审计（5 项真实缺陷，逐条已修）**：
1. **自动发布永不出产物（P0）**：`auto-release` 用 `GITHUB_TOKEN` 推 tag，GitHub 反递归规则抑制该 token 产生事件所触发的工作流 ⇒ `release.yml` 的 `push.tags` 不会启动，自动发布只打 tag。修法：推 tag 后显式 `gh workflow run release.yml -f tag=<tag>`（`workflow_dispatch` 为官方例外），并给 job 补 `actions: write`。
2. **手动发布构建错版本（P1）**：`workflow_dispatch` 下 `github.ref` 是 `main`，原 checkout 未指定 ref ⇒ 用主干 HEAD 构建、却发布旧 tag。修法：`ref: ${{ github.event.inputs.tag || github.ref }}`。
3. **版本解析跨小节（P2）**：`[workspace\.package\].*?\nversion` 的 `.*?` 可越过小节边界取到别处 `version`，伪装成校验通过；改为 `[^\[]*?` 限定范围。
4. **兜底 artifact 空跑**：版本解析失败时 `Upload release artifact (fallback)` 仍执行；加 `steps.version.outputs.version != ''` 条件。
5. **发版缺质量门**：`release.yml` 原先只校验 tag ≡ Cargo 版本，未校验 commit 是否过 CI、CHANGELOG 是否有小节、exe 版本资源是否一致。本轮落地 `PR-06` / `PR-07`（见下）。

**任务闭合（3 项）**：
- **PR-07** ✅：新增「Verify tagged commit passed Windows Build」步骤，先 `git rev-parse HEAD` 取 checkout 的真实提交（不用 `github.sha`——手动 dispatch 时它是 main 的 HEAD），再 REST `actions/runs?head_sha=<sha>` 轮询同 SHA 的 `Windows Build`（自动发布时该运行尚在 in_progress，需等待收敛，最多 10 分钟），无 success 即拒绝发布；job 增加 `actions: read`。
- **PR-06** ✅：`release.yml` 校验 ① tag ≡ `Cargo.toml [workspace.package].version`；② `CHANGELOG.md` 含 `## [<ver>]`；③ 产物 exe 的 `ProductVersion` / `FileVersion` 等于权威版本（容忍 `x.y.z.0`）。任一不满足即失败，不进入打包。
- **PR-30** ✅（逻辑层）：新增 `app/keyboard.rs`，`iced::keyboard::listen()` 订阅 `Ctrl+Tab` / `Ctrl+Shift+Tab` / `Ctrl+←` / `Ctrl+→` → `Message::Navigate(±1)`；`navigation::cycle()` 按模式在 6 / 10 屏间首尾环绕；3 例纯逻辑单测（不构造 `App`）。i18n 门禁新增「代码引用 key 必须已登记」检查（117 key）；语义门禁新增「每屏必须有 `screen:<id>` 容器 + 10 屏均出现在侧栏 `nav:<id>`」。**偏差**：键盘只做逻辑单测，未做真实窗口按键注入（CI 无交互桌面），GUI 冒烟仍属 `PR-14`。
- **标识统一**：`Screen::id()` 的 `DiskCleanup` 由 `disk-cleanup` 改为 `disk_cleanup`，与 `screen:disk_cleanup` / `screen-root:*` / `nav:*` / i18n key 同源；`docs/current/03-features.md` 同步。

**版本**：权威版本 `1.8.222` → **`1.8.223`**（10 展示位 + 双 `Cargo.lock` + `CHANGELOG.md` / `docs/docs-changelog.md` 新小节 + `docs/build/ci-cd.md` 版本头）。

**门禁结果（本机，2026-12-02）**：版本一致性 10/10 = v1.8.223 ✅；200 行门禁 93 文件 0 超限 ✅（新增 `app/keyboard.rs` 41 行、`navigation.rs` 105 行）；文档契约 13/13 + 7/7 ✅；i18n 120 词条 / 117 引用 key ✅；语义 id（原型 113 / Rust 10 屏 + `screen:<id>` + nav 覆盖）✅；两 workflow YAML 解析通过（PyYAML）。

**CI 结论（已回填）**：run [`46854171978`](https://github.com/sutchan/SysMaster-Pro/actions/runs/46854171978)（commit `c4acc5ce`）四 job 全 success：`Rust gates` / `sm-ui (Iced) gates` / `Build Windows app` / `Auto release`（`RELEASE_READY=none`，按设计跳过发布）。首轮 run `46852637701`（`19479d1d`）`sm-ui` Clippy 因 `keyboard.rs` 文档列表缺空行触发 `doc_lazy_continuation`（`-D warnings` 下为 error）而失败，已补空行并复推。**边界**：CI 全绿只证明编译、Clippy、单测与 Workflow 语法/执行通过；`release.yml` 的 PR-06/07 与打包步骤尚未真实触发（未打 tag），GUI 键盘行为未做真实按键注入。

**同日补充（第 91 轮续）**：
- **README 精简**（`95c628d0`）：17.7KB / 299 行 → 4.4KB / 约 100 行，合并四处重复能力清单，删 FAQ / 界面语言 / 版本历史等重复章节；保留版本位、10 屏状态、过渡宿主与 MSRV 事实。
- **windows-app 权限收紧**（`99dceaa0`）：`upload-artifact` 走 Actions 运行时令牌，不需要 `actions: write`，job 权限降为 `contents: read`；同时订正 `auto-release` 注释中的旧「tag push 触发 release.yml」表述。
- **Windows 产物实测**：run [`46861577799`](https://github.com/sutchan/SysMaster-Pro/actions/runs/46861577799)（`99dceaa0`）四 job 全 success；下载 artifact 校验 `sysmaster-tauri.exe`：PE machine `0x8664`（x64）、9.55MB、`ProductVersion` / `FileVersion` = `1.8.223`、`ProductName` = `SysMaster-Pro`。**未做启动冒烟**（本机缺 x64 SDK，且 GUI 需交互桌面）。

**未完成 / 限制**：
- 本机仍缺 x64 Windows SDK 导入库，Rust 编译 / 单测只能由 CI 判定；键盘按键注入未做。
- `release.yml` 的发版门只在本轮 YAML 解析层面验证，未实际触发一次发布（`RELEASE_READY=none`，且 G-1 未解）；exe 版本资源检查依赖 Tauri `tauri-build` 写入，首次真实发版时才会被执行到。
- 其余 PR（02~04 / 08~11 / 13~29 / 31~33）未完成，原因见 §B 各行 DoD 与依赖（产物切换需迁移托盘 / 单实例 / 窗口状态，提权需真实 UAC 环境，覆盖率 / GUI / 签名 / 安装器需外部条件）。

### 🆕 第 90 轮（2026-12-02）性能与规范对齐：采集异步化 + 屏根语义 Id 补齐 + 版本 1.8.222

**本轮范围**：`crates/sm-ui`（`app.rs` / `app/update.rs` / `dashboard.rs` / `network.rs` / `network/rows.rs` / `startup.rs` / `disk_cleanup.rs` / `memory.rs` / `optimize.rs` / `settings.rs`）；版本 10 展示位与双 `Cargo.lock`。审查基线取 `docs/standards/` 的 `ui-component-spec.md` §5.2、`naming-conventions.md` §4、`error-handling.md` §2、`module-design-spec.md` §4。

**审查发现（4 项，按性质分级）**：
1. **UI 线程阻塞（真实性能缺陷）**：`dashboard::update` 与 `network::update` 在 Iced 主循环内同步调用 `collection::{collect_metrics, list_connections, probe_network_latency}`。`collect_metrics` 内部要枚举进程 / 网络 / 磁盘，`probe_network_latency` 的等待上限是 1500ms ⇒ 刷新期间窗口完全无响应。与 `ui-component-spec.md` §5.2「view 内禁止 IO / 重计算」、`naming-conventions.md` §4「禁止在 UI 线程阻塞」直接冲突。
2. **屏根语义 Id 覆盖缺口**：`screen:<name>` 容器 Id 原本只有 4 屏（process / network / logs / maintenance）；dashboard / startup / disk_cleanup / memory / optimize / settings 六屏缺失，只能靠 `app.rs` 外层 `screen-root:<id>` 定位，屏内元素层级不可寻址。
3. **`network.rs` 203 行**：异步化后触达 200 行门禁。
4. **同类阻塞仍存于 7 屏**：process / startup / disk_cleanup / memory / optimize / maintenance / logs 的重度操作仍是同步调用；其中 `process.rs` 已 199 行，必须先拆模块才能加 `Task` 返回类型。本轮不强行落盘，登记为 `PR-25`。

**修复（3 项，已落盘待 CI）**：
1. **两个屏改为异步采集**：`dashboard` 与 `network` 的 `update` 返回 `Task<Message>`，刷新走 `Task::perform(async { collection::… }, Message::Loaded / ProbeLoaded)`，结果回填后不再阻塞主循环。空目标测速仍即时返回 `Task::none()` + 本地失败提示（保持原语义）。
2. **根分发拆分**：新增 `crates/sm-ui/src/app/update.rs`（`app.rs` 已贴 200 行上限），承接原 `update` 全部分支；异步屏经 `Task::map` 映射回根消息，同步屏以 `Task::none()` 收口，根返回类型统一。
3. **network 行渲染外移 + 六屏 Id 补齐**：`connection_row` 迁至 `network/rows.rs`（原文件回落到 182 行）；`screen:dashboard` / `screen:startup` / `screen:disk_cleanup` / `screen:memory` / `screen:optimize` / `screen:settings` 全部补上，与既有 `nav:*` / `btn:<screen>:<action>` Tooltip 标识构成完整定位体系。

**版本**：权威版本 `1.8.221` → **`1.8.222`**（10 展示位 + 双 `Cargo.lock` 成员版本 + `CHANGELOG.md` / `docs/docs-changelog.md` 新小节）。

**门禁结果（本机，2026-12-02）**：版本一致性 10/10 = v1.8.222 ✅；200 行门禁 92 文件 0 超限 ✅；文档契约 13/13 + 7/7 ✅；i18n 120 词条 ✅；语义 id 门禁 ✅；`cargo fmt --all` ✅（格式化本身即证明语法可解析）。

**CI 结论（事实）**：`Windows Build` run `46818390833`（commit `657ab14a`）四个 job 全 success —— `sm-ui (Iced) gates`（clippy / build / test）、`Rust gates`、`Build Windows app`、`Auto release`（`RELEASE_READY=none` 正常跳过）。首次推送 `de1d8187`（run `46817637563`）在 `sm-ui` clippy 报 `large_enum_variant`（`dashboard::Message::Loaded(PlatformCall<SystemMetric>)` ≥ 320 字节 vs 无载荷变体），改为 `Box<PlatformCall<SystemMetric>>` 后复跑转绿。

**未完成 / 限制**：
- 本机仍缺 x64 Windows SDK 导入库（`LNK1181`），`cargo check` / `test` / `clippy` 与 GUI 冒烟均不可执行 ⇒ 本轮「功能完整性 / 鲁棒性」结论只能由 CI（`Rust gates` / `sm-ui (Iced) gates`）判定，未声称已验证。
- 其余 7 屏同步阻塞（`PR-25`）与原型 JS / HTML 超 200 行（`interactions.js` 605 行等，属设计稿、`check_large_files` 明确豁免、拆 ES Module 会破坏 `file://` 预览）本轮未动。
- `RELEASE_READY` 仍为 `none`；G-1 / G-3 / G-5 / G-7 未解，发布准入维持 🔴。


> **§2 通用验证口径（每轮例行，不再逐轮复述全量）**：① 本机门禁 `scripts/check_version_consistency.mjs` 10/10、`scripts/check_large_files.mjs` 0 超限、`code-reviewer` 扫 `site/` 0 严重 / 0 一般 / 57 优化（长行·零依赖落地页设计例外，不 churn）；② 标准安全 sink 复核（范围：`crates/` + `site/` + `scripts/`）——0 命中 `shell:true` / `exec` / `eval` / `innerHTML` / `document.write` / `todo!` / `unimplemented!` / `unreachable!` / 裸 `panic!`（生产路径；`#[cfg(test)]` 内的 `unwrap`/`expect` 不计），`unsafe` 仅合法 FFI；`docs/design/prototype/` 为高保真设计稿，其中静态表格 / 图示构造的 `innerHTML` 为已知例外（非交付运行时代码）。各轮仅记录相对上轮的增量发现与版本 / 文件数信号。

### 🆕 第 89 轮（2026-12-01）宿主依赖升版：消除 glib 非健全公告（Dependabot #12）+ 版本 1.8.221

**本轮范围**：第 88 轮遗留的唯一 open 安全告警（`/security/dependabot/12`，moderate）。改动面仅 `src-tauri/Cargo.lock`（宿主过渡层锁文件），`crates/` 主线源码零改动。

**告警事实（GitHub REST 实查）**：`alert 12` / `GHSA-wrw7-89jp-8q8g` / RustSec `RUSTSEC-2024-0429` / severity `medium` / package `glib` / manifest `src-tauri/Cargo.lock`；漏洞范围 `>= 0.15.0, < 0.20.0`，修复版 `0.20.0`。缺陷为 `glib::VariantStrIter` 的 `Iterator` / `DoubleEndedIterator` 实现把 `&p`（`*mut c_char` 的不可变引用）交给会就地改写指针的 C 函数，`CStr::from_ptr` 可能收到 NULL ⇒ 优化构建下 UB / 崩溃。

**根因与死路取证**：锁内 `glib 0.18.5` 由 `gtk ^0.18`（`tauri 2.12.5` 的 **Linux 专属 target 依赖**，`cfg(any(target_os="linux", dragonfly, freebsd, openbsd, netbsd))`）钉住。实测 `cargo update -p glib --precise 0.20.0` 失败：`failed to select a version for the requirement glib = "^0.18" ... required by package gtk v0.18.2 ... of package tauri v2.12.5`，锁文件未被改动。

**处置（真实升版，非 dismiss）**：crates.io 依赖链取证 `tauri 2.13.0 → gtk ^0.19 → glib ^0.22`，故 `cargo update -p tauri --precise 2.13.0` 成功：`tauri 2.12.5 → 2.13.0`、`tao 0.37.2 → 0.38.0`、`wry 0.57.1 → 0.58.2`、`tray-icon 0.25.1 → 0.27.0`、`tauri-build 2.7.4 → 2.8.0`、`webkit2gtk 2.0.2 → 3.0.0`、`gtk 0.18.2 → 0.19.0`、**`glib 0.18.5 → 0.22.11`**（已越过修复线 0.20.0）；`src-tauri/Cargo.toml` 仍为 `tauri = "2"`，无清单变更；diff 规模 `+221 / −348`。

**二次验证（与生成路径不同的通道）**：把 `HEAD` 与当前 `src-tauri/Cargo.lock` 解析为 `name@version` 集合求差，得 73 个新增 / 变更包，提交 OSV `POST /v1/querybatch` 批量查询 ⇒ **0 命中**，升级未引入新公告。MSRV 核验（crates.io `rust_version`）：`tauri 2.13.0` / `wry 0.58.2` / `tao 0.38.0` / `gtk 0.19.0` / `glib 0.22.11` / `tray-icon 0.27.0` / `tauri-build 2.8.0` 均为 **1.92** ≤ 工作区 `rust-version = "1.99"`，无冲突。

**版本**：权威版本 `1.8.220` → **`1.8.221`**（10 展示位 + 双 `Cargo.lock` 成员版本 + `docs/current/` 版本头 + `CHANGELOG.md` / `docs/docs-changelog.md` 新小节；本轮无 `.rs` 改动，故无源码头注释变更）。

**门禁结果（本机，2026-12-01）**：版本一致性 10/10 = v1.8.221 ✅；200 行门禁 0 超限 ✅；文档契约 13/13 + 7/7 ✅；i18n 120 词条 ✅；语义 id 门禁 ✅；`cargo fmt --all -- --check` ✅（rustc 1.99.0）。

**未完成 / 限制**：
- 宿主 `cargo check` 在本机仍不可执行（`link.exe` 不在 PATH 且 Windows SDK 缺 x64 `kernel32.lib`，历史 `LNK1181`）⇒ `tauri 2.12 → 2.13` 是否触及 `src-tauri/src/` 的 API 变更**只能由 CI「Tauri host gates」判定**，本轮不声称已验证。
- 告警关闭依赖 Dependabot 在推送后对默认分支重新评估；本轮**未在 GitHub 上做 dismiss 等任何安全状态写入**。
- 产品为 Windows-only（ROADMAP §5 明确跨平台非目标，`sm-sys` 全量 Win32 FFI）且 `src-tauri` 按 `docs/ARCHIVE.md §5.1` 属退役过渡宿主 ⇒ 该漏洞在现行发布产物中实际不可达，升版是纵深防御与清账，不改变发布准入结论。

**补充（第 89 轮 · CI 红灯修复，版本不变）**：推送后查 GitHub Actions 日志，`c8a67c77` 之后 `Windows Build` 的 `Rust gates` / `sm-ui (Iced) gates` / `Build Windows app` 三 job 连续失败（第 87 / 88 轮同为红），根因两处、均与依赖升级无关：
1. `crates/sm-sys/src/metrics.rs` L47-48：`thread::scope` 并发采样把 `cpu::sample_cpu()` / `network::sample_network()` 的**调用结果**当闭包传入 `s.spawn` ⇒ `E0277 expected an FnOnce() closure, found Result<(Option<f64>, Vec<f64>), String>`；改为传函数项 `s.spawn(cpu::sample_cpu)` / `s.spawn(network::sample_network)`。
2. `crates/sm-sys/src/metrics/ping.rs` L14：`pub use probe::{probe_network_latency, validate_ping_target}` 中 `validate_ping_target` 在私有模块内无外部使用者 ⇒ `-D warnings` 下 `unused_imports` 报错；收敛为只再导出 `probe_network_latency`，`ping/tests.rs` 改 `use super::probe::validate_ping_target;`。
本机仍无法编译（VS 18 Community 的 `link.exe` 已定位，但全盘 `kernel32.lib` 0 命中，x64 SDK 导入库缺失）⇒ 修复结论以重新推送后的 CI 复跑为准；版本维持 1.8.221。

**补充（第 89 轮 · CI 红灯修复收尾，2026-12-01 19:12）**：按 CI 日志逐轮推进，共 6 次修复推送（`7a5df5e5` → `7b88d439` → `fc0a2991` → `44a70103` → `09f2da72` → `0581dd23` → `603812b6`），每轮修完即复跑本机五项门禁 + `cargo fmt --check` 并回读 CI 日志的下一条错误：
1. `sm-app/src/collection.rs`：`PlatformCall::failed(&str.into())` 的 `E0283`（实参已是 `impl Into<String>`，多余 `.into()` 让推断无解）。
2. `sm-ui/` 43 处 `iced 0.14` API 对齐（14 文件）：`Space::with_width/height` → `Space::new().width/height`（34 处）；`container::Id::new` → `.id(..)`（6 处）；10 屏 `scrollable` 未转 `Element`（`E0308`）收敛为**单个** `scrollable(match self.screen {..}).into()`（顺带让 `app.rs` 从 203 行回到 200 行门禁内）；`button(<String>)` → `button(text(label))`。
3. `sm-ui` clippy `-D warnings` 5 项：`needless_lifetimes`（`i18n::t`）、`doc_lazy_continuation`（`maintenance.rs` 文档续行）、`derivable_impls` ×2（`AppMode` / `AppTheme` 改 `derive(Default)` + `#[default]`）、`enum_variant_names`（`settings::Message` 的 `Set*` 前缀局部豁免并写理由）。
4. `sm-core` 单测 `window_state_io::tests::save_carries_schema_version_and_legacy_file_loads`：测试自身夹具缺陷（写回的历史文件坐标 `(1,2)` 与断言基线 `(10,20)` 不符），CI 首次真正执行测试即暴露；改为同值仅缺 `schema_version` 字段。
5. `cargo-deny` 新公告（`Tauri host dependency audit`）：`cookie 0.18.2 → 0.18.3`（RUSTSEC-2026-0594）、`url 2.5.8 → 2.5.9`（RUSTSEC-2026-0592，带 `form_urlencoded 1.2.3`）——均为升版后才发布的新公告，只落在宿主过渡层锁。
6. 门禁转绿后暴露的发布 job 缺陷：`build.yml` 版本解析 `awk` 的 `gsub(/.*"|"$/)` 贪婪吞整行 ⇒ 报「无法解析 `[workspace.package].version`」；改 `awk -F'"'` 取第 2 列。同时清掉 `.gitattributes` 首行的 UTF-8 BOM（git 报 `is not a valid attribute name`）。**未触碰** `.github/RELEASE_READY`（值仍为 `none`），自动发布按设计跳过。

**CI 结论（事实）**：`Windows Build` run `46632328985`（commit `603812b6`，2026-12-01 19:01 → 19:11 UTC+8）**四个 job 全 success** —— `Rust gates`、`sm-ui (Iced) gates`、`Build Windows app`、`Auto release (all gates green)`（就绪门未置位 → 正常 skip + `exit 0`）。这是第 87 轮以来首次全绿；`tauri 2.13.0` 宿主编译与产物上传均通过，故上文「宿主 API 变更待 CI 判定」的限制解除。

**补充（第 89 轮 · DoD 复核与归档，2026-12-01 19:45）**：CI 全绿解锁了第 87 轮起标记为 🟡「代码已落盘、待 CI 验证」的三张卡，逐项对 DoD 复核后归档（明细见 [`tasks-done.md`](./tasks-done.md)「第 89 轮任务治理」）：
- **PR-21**（原子写 + schema）✅：`fs_atomic` 的「临时文件 + `sync_all` + rename + `.bak` 回滚」+ `CONFIG_SCHEMA_VERSION` 门 + 主文件损坏回退 `.bak`；单测 `prefs` 8 例 / `window_state_io` 8 例全过。**偏差已如实记录**：未用 `MoveFileEx(MOVEFILE_REPLACE_EXISTING)`，机制等价但两次 rename 间有极短窗口（靠 `.bak` 回退覆盖）。
- **PR-23**（ping 防御）✅，本轮补齐 DoD 最后一项：把截止时间等待抽为 `probe::wait_with_deadline(&mut Child, Duration)`，新增 `wait_with_deadline_kills_hanging_child`（`ping -t 127.0.0.1` 造稳定挂起，断言 400ms 后返回 `None` 且子进程已回收）；前缀注入由既有 2 例覆盖，`ping/tests.rs` 现 13 例。
- **PR-24**（终止身份复核）✅：`verify_identity` 空名 ⇒ `Unknown`、名字不符 ⇒ `Reused`，均拒绝终止；3 例覆盖含大小写等价断言。

版本仍维持 **1.8.221**（按「CI 全绿 + 功能完整」双条件才切版本的口径，功能侧仍有 G-1/G-3/G-5/G-6/G-7 门控）。

**补充（第 89 轮 · 发布准入 G-6 复评转 ✅，2026-12-01 20:05）**：`PR-21` 归档后回到 §A.1 逐条对账，发现 **G-6 的关键证据已过时**——表中原引 `prefs.rs` L94-96 / `window_state_io.rs` L67-69「删旧文件 → `rename`」是 **v1.8.218 之前**的写法；现行两条写入路径均已走 `fs_atomic::write_replacing`（临时文件 + `sync_all` → 旧文件挪 `.bak` → rename，失败回滚），并统一过 `schema_version` 门与 legacy 迁移，主文件损坏回退 `.bak`（CI 已验证 `prefs` 8 例 + `window_state_io` 8 例）。
- **全仓核查范围**：`crates/*/src/**` 与 `src-tauri/src/*.rs` 的 `fs::write` / `File::create` 命中点全部落在 `fs_atomic.rs` 内部与测试夹具，**不存在第二处绕过原子写的用户数据落盘**。
- **结论**：G-6 判 ✅；八项 Gate 未达标数 **5 → 4**（余 G-1 / G-3 / G-5 / G-7）。本次仅订正准入判定与证据，未新增功能代码。
- **不随之改动的口径**：`RELEASE_READY` 仍为 `none`；G-1（发布产物仍是 `src-tauri` 过渡宿主）未解前不得置位。
