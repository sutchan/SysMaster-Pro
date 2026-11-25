# SysMaster-Pro 未完成任务清单 (Tasks)

**文档版本**: 1.8.217（与产品版本对齐）
**更新日期**: 2026-11-25
**最新轮次**: 第 83 轮（2026-11-25 · 现行文档集 L2 建立：7 份文档 + 索引登记 + 文档任务/验证项/优化项入表，版本同步至 1.8.217）
**发布准入**: 🔴 未达标（§A.1 的 8 项 Gate 全绿前不得发布）

> 本文件**仅记录未完成任务清单**（任务看板的「活跃」视图）。
> 已完成任务明细与第 1~61 轮审查史见 [`tasks-done.md`](./tasks-done.md)；**第 62 轮起**的轮次摘要在本文件 §2 就地累积（不再迁出，便于追溯最近进展）。
> 战略方向 / 非目标 / 状态定义见 [`ROADMAP.md`](./ROADMAP.md)。
> 第 74 轮（2026-11-09）为全量文档↔代码一致性审查，仅订正文档与注释，未改动运行时行为；逐项清单见 `docs/docs-changelog.md` 1.8.210 条目，待人工确认项见该轮审查报告。
> **§B 为唯一执行口径**：§0 工程项与 §1 路线图开放项已全部映射为最小可验收模块（`PR-xx`），后续推进按 §B 验收，§0/§1 保留作来源视图。

## A. 生产就绪差距基线（第 71 轮 · 2026-11-09）

> 本节为**分析结论**，只描述差距与目标态，执行口径见 §B。证据来自本轮实读的 `Cargo.toml`、`CHANGELOG.md`、`.github/workflows/{build,release}.yml`、`crates/` 源码与 `README.md`；本轮**未做编译 / 运行验证**，凡涉及二进制行为的结论均标注为待验证。

### A.1 结论与发布准入

**成熟度判定：不可投入生产（内部验证 / Pre-release 阶段）**。纯 Rust 主线（`crates/` workspace + Iced 0.14 的 10 屏 UI + 三语 i18n）已成形，但发布准入八项中仍有 **6 项未达标（G-1 / G-3 / G-5 / G-6 / G-7 / G-8）**；其中 G-2（WIP 误发）本轮核实已缓解、G-4（发版 commit 过门禁）已基本达成。本轮（第 72 轮）实读 `build.yml` / `release.yml` / `src-tauri/` 后修正前轮（第 71 轮）两处过时判断：① `build.yml` 已新增 **`sm-ui (Iced) gates` 独立 job**（L189-217：fmt/clippy/build/test 全跑），`sm-ui` **已在 CI 编译并单测**（PR-12 已落地）；② `auto-release` 已落地**显式发布就绪门** `.github/RELEASE_READY`（L315-327，当前值 `none`），WIP 版本**不会被自动推成正式 Release**（PR-05 已落地，G-2 已缓解）。

**最致命的错配（G-1，仍未解决）**：`release.yml` L118-121 与 `build.yml` `windows-app` job L253-265 构建 / 打包的始终是过渡宿主 `src-tauri/sysmaster-tauri.exe`——一个 Tauri 2 宿主，其 WebView2 前端是静态 `site/` HTML 落地页（`src-tauri/src/main.rs` L109-124 注册的 13 个 IPC 命令 + L59-89 系统托盘）。而真正的产品 UI（`crates/sm-ui`，Iced 原生 10 屏）是**与之互斥的另一套独立二进制**，从未进入发布链路 ⇒ **用户拿到的永远是过渡宿主的 HTML 落地页，而非 10 屏主线**。这是发布阻断的源头，须先于任何发版解决。

| Gate | 发布准入条件 | 当前 | 关键证据 |
|------|--------------|------|----------|
| G-1 | 发布产物 = 主线 `sm-ui` 二进制，且可启动 | ❌ | `release.yml` L118-121 `working-directory: src-tauri` + `cargo build --release`；L138 `sysmaster-tauri.exe`；`build.yml` `windows-app` job L253-265 同源；`sm-ui` 从未被打包 |
| G-2 | WIP 状态不会被自动推成正式 Release | ⚠️ 已缓解 | `.github/RELEASE_READY` 存在且值 = `none`；`auto-release` L315-327 仅当该文件首行 = 权威版本才推 tag；置位须经 PR 评审（PR-05 已落地） |
| G-3 | 提权链路端到端可用，且无「虚假成功」 | ❌ | `crates/sm-elevate/src/lib.rs` `run_elevated` 占位返回「宿主尚未实现 `--elevated` 分发模式」（`src-tauri` 侧未接线） |
| G-4 | 发版 commit 已过 fmt / clippy / test / audit | ✅ 基本达成 | `build.yml` rust + sm-ui 双 job 全套门禁，`auto-release` 需 `needs:[rust,sm-ui,windows-app]` 全绿才推 tag；`release.yml` 自带 cargo-deny + 构建（L79-80 复用声明）；tag 取自 Cargo.toml 权威版本 |
| G-5 | 覆盖率与屏级回归达标 | ❌ | 无 coverage 门禁（R-08 进行中）；`sm-ui` 屏模块仅有少量单测，无 GUI 冒烟 / E2E |
| G-6 | 用户数据写入具备原子性 / 备份 / 迁移 | ❌ | `sm-core/src/prefs.rs` L94-96、`window_state_io.rs` L67-69 均为「删旧文件 → `rename`」，中间失败即丢数据 |
| G-7 | 产物可验证、可安装、可卸载、可回滚 | ❌ | 仅 zip + SHA256；无 Authenticode 签名、无安装器 / 卸载项、无版本资源、无崩溃处理 |
| G-8 | 文档承诺与代码现实一致 | ❌ | `README.md` L77「提权代理」、L264「勾选清空回收站」、L28「CPU 频率 / 页面文件 / 实时速率」（L49 自注频率等恒为空） |

**当前版本策略**：权威版本已按 `CONTRIBUTING.md` §11.1 同步至 **v1.8.210**（10 展示位 + 双 `Cargo.lock` + 被改文档头），并新增 `CHANGELOG.md` / `docs/docs-changelog.md` 本版本小节。第 71 / 72 轮因「bump + CHANGELOG 小节即可触发自动发布」而暂缓 bump；`PR-05` 落地后 `RELEASE_READY` 默认 `none`，写小节不再等于放行，故恢复常规 bump 节奏。**G-1 未解前 `RELEASE_READY` 不得置位**；§0 的「不切 v2.0.0、不发布」约束继续优先。

### A.2 八维差距分析

| 维度 | 现状 | 关键证据 | 生产风险 | 目标态 | 优先级 |
|------|------|----------|----------|--------|--------|
| 构建与 CI | 四门禁 job（rust / sm-ui / windows-app / auto-release）已通；**发布对象仍错配** | `build.yml` `windows-app` L253-265 + `release.yml` L118-121 上传 / 构建 `src-tauri` exe；`sm-ui` 独立 job 仅编译+单测、不产出发布物 | 用户拿到的是旧宿主界面（HTML 落地页），10 屏主线从未交付 | 构建 / 上传 / 打包统一指向 `sm-ui` 主线产物 | P0 |
| 测试 | CI 有 `cargo test`（含 `--all-features`），`sm-ui` 已被独立 job 编译+单测 | `build.yml` L82-95（rust）、L207-217（sm-ui） | 无覆盖率阈值、无屏级与 GUI 回归、无 E2E | 覆盖率 ≥80% 门禁 + 10 屏单测 + 启动冒烟 | P1 |
| 代码质量红线 | fmt / clippy `-D warnings`、200 行门禁、版本一致性 10/10 已落地 | `build.yml` L77-95；`scripts/check_large_files.mjs` | 局部漂移（`Cargo.toml` 头注释仍写 v1.8.207）未被门禁覆盖 | 展示位清单扩到全量，头注释纳入校验 | P2 |
| 安全 | 离散 `args()` 无 shell、CSPRNG token、白名单 op、PID 身份复核、回收站软删 | `ping.rs` L28 / L42、`token.rs`、`terminate.rs`、`validate.rs` | `runas` 链未接线；`wait()` 无超时；进程名取空时身份复核跳过（fail-open） | 提权全链路实测 + 超时 / fail-closed 补齐 | P0 / P1 |
| 运行时能力 | 10 屏已落盘未验证；日志读取与空闲调度如实标注「未接入」 | `logs.rs` / `maintenance.rs`；§0.1 ②③ | 关键屏无真实数据，运维排障无日志 | 日志写入→读取闭环 + 调度接线 + panic 兜底 | P1 |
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
- `来源` 列：`G-x` = §A.1 发布准入、`§0`/`§1` = 既有看板、`R-xx`/`F-x` = 路线图 / 功能项、`新增` = 本轮差距分析新识别。
- **所有 §0 七项与 §1 开放项均已映射**（见 B.5），不得在 §B 之外新增活跃任务记录。

### B.1 P0 · 发布阻断（PR-01~PR-12）

| 编号 | 最小模块 | 依赖 | 涉及文件 / 模块 | 验收口径（DoD） | 来源 |
|------|----------|------|-----------------|-----------------|------|
| PR-01 | 发布产物契约定版（决策门控） | — | `docs/ARCHIVE.md`、`README.md`、两份 workflow 注释 | 唯一处写明：**交付二进制 = `sm-ui`（Iced 原生桌面应用）**；产物名 / 版本资源来源；并列出随 `src-tauri` 退役须迁入 `sm-ui` 的能力清单（系统托盘、单实例锁、窗口状态持久化、13 个 IPC 命令注册面）；两 workflow 注释不再自相矛盾 | G-1 |
| PR-02 | `sm-ui` 可执行产物可构建 | PR-01 | `crates/sm-ui/Cargo.toml`、`src/main.rs` | `cargo build -p sm-ui --release --locked` 在 windows-latest 产出可启动 exe，窗口标题 / 版本资源可读；若 PR-01 决议保留托盘 / 单实例 / 窗口状态，产物须自带这些能力 | G-1 |
| PR-03 | CI 构建与 artifact 切换 | PR-02 | `.github/workflows/build.yml` L253-265 | `windows-app` 改为构建并上传 `sm-ui` 主线 exe，artifact 名与 `release.yml` 期望一致，`if-no-files-found: error` 仍生效 | G-1 |
| PR-04 | Release 打包切换 | PR-03 | `.github/workflows/release.yml` L109-173 | zip 内为 `sm-ui` 新 exe（含 `src-tauri` 退役后迁移来的托盘 / 单实例 / 窗口状态），产物清单 / SHA256 / Release notes 同步；解压启动冒烟通过 | G-1 |
| PR-05 | ✅ 自动发布显式就绪门（已落地） | — | `.github/workflows/build.yml` `auto-release`、`.github/RELEASE_READY` | **已实现**：`auto-release` 仅当 `.github/RELEASE_READY` 首个非注释行 = 权威版本才推 tag，当前值 `none` ⇒ WIP 不自动发布；置位须经 PR 评审（G-2 已缓解） | G-2 |
| PR-06 | 发布前三方版本一致性 | PR-05 | `build.yml`、`release.yml` version 步骤 | tag / exe 版本资源 / CHANGELOG 小节三者任一不一致即失败，不进入打包 | G-2 |
| PR-07 | 发版 commit 质量强校验 | PR-05 | `release.yml` | tag 指向 SHA 必须有关联的 build.yml 全绿结论，或发布 job 自带 fmt/clippy/test，否则拒绝发布 | G-4 |
| PR-08 | 宿主 `--elevated` 分发入口 | — | `crates/sm-ui/src/main.rs`、宿主参数解析 | 解析 `--elevated <op> <token> <args>`；非白名单 op / 无 token 立即失败，不残留占位分支（交付二进制 = sm-ui，故入口在 sm-ui） | G-3 |
| PR-09 | 提权 token 一次性语义 | PR-08 | `crates/sm-elevate/src/{token,lib}.rs` | 生成→校验→消费原子化，含过期与重放拒绝、落盘权限；重放 / 过期 / 篡改各有单测 | G-3 |
| PR-10 | `runas` 拉起与错误映射 | PR-09 | `crates/sm-elevate/src/lib.rs` | 真实拉起；UAC 取消 / 超时 / 失败返回可区分错误，删除占位 Err，无「虚假成功」 | G-3 |
| PR-11 | 提权端到端回归 | PR-10 | `crates/sm-elevate/tests/`、CI 手动作业 | 白名单 op 全链路最小权限实测；无提权环境可测握手，runas 路径由 CI 作业覆盖 | G-3 |
| PR-12 | ✅ `sm-ui` CI 编译结论回传（已落地） | — | `build.yml` `sm-ui (Iced) gates` job | **已实现**：`build.yml` 新增 `sm-ui` 独立 job（L189-217：fmt/clippy/build/test 全跑），10 屏进入 CI 验证；本任务转化为屏级单测 / 冒烟（见 PR-14） | §0 ④ |

### B.2 P1 · 高（PR-13~PR-22）

| 编号 | 最小模块 | 依赖 | 涉及文件 / 模块 | 验收口径（DoD） | 来源 |
|------|----------|------|-----------------|-----------------|------|
| PR-13 | 覆盖率门禁落地 | PR-12 | `build.yml`、`docs/testing/` | `cargo llvm-cov` 输出行覆盖率 ≥80% 并作为必需 job，低于阈值 CI 红 | R-08 |
| PR-14 | 屏级单测与 GUI 冒烟 | PR-12 | `crates/sm-ui/src/*.rs`、CI | 10 屏各有渲染 / 消息处理单测；新增「启动→切屏→退出」自动化冒烟 | §0 ① |
| PR-15 | SEC-001~013 回归固化 | PR-12 | `docs/security-regression.md`、`crates/sm-sys/tests/` | 13 条各对应可执行回归用例且在 CI 运行，缺一即失败 | R-03 |
| PR-16 | 代码签名 | PR-04 | `release.yml`、证书 / CDP | 产物带 Authenticode 签名且 CI 校验有效；无证书时显式标 prerelease 并写入 Release notes | 新增 |
| PR-17 | 安装器 / 卸载器 | PR-04, PR-16 | `installer/`、`release.yml` | 支持静默安装、卸载项与回滚；卸载后无残留服务 / 计划任务 / 自启项 | §0 ⑤ |
| PR-18 | 日志写入方与落盘 | — | `crates/sm-core/src/maintenance/log.rs`、`sm-app` | 统一写入 API + 目录权限 / 轮转 / 脱敏，重启后可读取历史日志 | §0 ③ |
| PR-19 | 日志查看屏接线 | PR-18 | `crates/sm-ui/src/logs.rs` | 读取真实日志文件、分页 / 筛选可用；无文件时显示空态而非假数据 | §0 ③ |
| PR-20 | 空闲触发调度接线 | PR-12 | `sm-app`、`crates/sm-ui/src/maintenance.rs` | `IdleTrigger` → 维护执行器接通，触发 / 取消 / 节流可测，屏上撤下「未接入」标注 | §0 ② |
| PR-21 | 偏好真原子写 + schema | — | `crates/sm-core/src/{prefs,window_state_io}.rs` | flush 后原子替换（Windows `MoveFileEx` REPLACE），带 `schema_version`、备份与损坏回退，含迁移单测 | R-02 |
| PR-22 | 多实例并发与写锁 | PR-21 | `crates/sm-core/src/prefs.rs`、宿主入口 | 双实例同时写不丢数据、不产生半截 JSON；锁超时返回明确错误 | 新增 |

### B.3 P2 · 中（PR-23~PR-30）

| 编号 | 最小模块 | 依赖 | 涉及文件 / 模块 | 验收口径（DoD） | 来源 |
|------|----------|------|-----------------|-----------------|------|
| PR-23 | ping 超时与选项注入防御 | — | `crates/sm-sys/src/metrics/ping.rs` L28-42 | 拒绝 `-` 开头目标；`wait` 显式超时并终止子进程；挂起与前缀注入各有单测 | 新增 |
| PR-24 | 进程终止 fail-open 复核 | — | `crates/sm-sys/src/process/terminate.rs` | 进程名取不到 / 为空时拒绝终止；PID 复用与竞态用例补齐 | 新增 |
| PR-25 | README 文档承诺收敛 | — | `README.md`、`docs/user-guide/` | 逐条核对「提权代理」「勾选清空回收站」「频率 / 页面文件 / 实时速率」等，未实现项统一 🚧 | G-8 |
| PR-26 | 版本展示位收口 | — | `Cargo.toml` 头注释、`src-tauri/tauri.conf.json` | 头注释与窗口标题随权威版本同步；10 展示位门禁扩到全部展示位 | 新增 |
| PR-27 | 崩溃捕获与诊断导出 | PR-18 | `crates/sm-ui/src/main.rs`、`sm-core` | panic hook 写崩溃摘要（可选 minidump），用户可一键导出诊断包 | 新增 |
| PR-28 | 自动更新通道 | PR-16 | `docs/build/ci-cd.md`、更新器 | 增量包 + 签名 / 哈希校验 + 失败回滚，更新失败不破坏现有安装 | R-09 |
| PR-29 | 性能基线 | PR-12 | `scripts/`、CI | 冷启动 / 大目录扫描耗时 / 内存峰值基线入 CI，超阈值告警；长扫描支持取消 | 新增 |
| PR-30 | i18n 与无障碍门禁 | — | `crates/sm-ui/src/i18n/`、CI | 三语齐全 + 缺键检查进 CI；`Tooltip` 稳定标识覆盖 10 屏并有键盘导航冒烟 | F-4 |

### B.4 P3 · 低（PR-31~PR-34）

| 编号 | 最小模块 | 依赖 | 涉及文件 / 模块 | 验收口径（DoD） | 来源 |
|------|----------|------|-----------------|-----------------|------|
| PR-31 | `src-tauri` 死代码清理 | PR-01, PR-12 | `src-tauri/` | 在可编译环境识别并移除死代码，CI 仍全绿；产物契约同步更新 | §0 ⑥ |
| PR-32 | `native` feature 默认化 | PR-12 | `crates/sm-ui/Cargo.toml`、`sm-sys` | windows-latest 切 `default = ["native"]` 后全门禁复跑通过 | §0 ⑦ |
| PR-33 | v2.0.0 切换与发版 | PR-01~PR-17 | `Cargo.toml`、10 展示位、双 `Cargo.lock`、CHANGELOG | SemVer MAJOR bump 完成，版本门禁 10/10，Release 产物与 G-1~G-8 全部对账通过 | §0 ⑤ |
| PR-34 | 路线图占位项复评 | — | `docs/ROADMAP.md`、§1 | R-05/06/07/10/11/12 逐项给出「做 / 不做 / 何时」结论，暂缓项不计入活跃开发任务 | §1 |

### B.5 既有看板映射（全覆盖核对）

| 既有项 | 内容 | 映射模块 |
|--------|------|----------|
| §0 ① | 纯 Rust UI 重构 · 待 CI 编译验证 | PR-12、PR-14 |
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

## C. 文档标准化任务、待验证细节与优化项（第 83 轮 · 2026-11-25）

> 本节集中登记用户要求的三类事项：**未完成文档任务（D-xx）**、**待验证技术细节（V-xx）**、**计划实施优化项（O-xx）**。按优先级排序，均给出责任人与计划完成日期。§B 的 `PR-xx` 仍是唯一执行口径，`O-xx` 仅作映射，不新增并行任务编号。
> **责任人约定**：Sut 为当前仓库唯一维护者；标注「Sut + CI」的项需 push 后贴回 GitHub Actions 结论，未取得实证前不得标记完成。**计划完成日期为目标值**，不是已达成承诺；逾期须在本节更新原因。

### C.1 未完成文档任务（D-xx）

| 编号 | 任务 | 优先级 | 状态 | 责任人 | 计划完成 | 验收口径 / 关联 |
|------|------|--------|------|--------|----------|-----------------|
| D-01 | L2 现行文档集（7 份）事实核对与评审 | P1 | 🔵 进行中 | Sut | 2026-11-30 | 逐份对照代码/CI 复核；`docs/current/README.md` 索引覆盖 7/7；冲突项登记于本节 |
| D-02 | `README.md` 功能承诺收敛（去过度承诺） | P1 | 🟢 规划中 | Sut | 2026-12-05 | 「提权代理 / 清空回收站 / 频率·页面文件·实时速率」等逐条统一 ✅/🚧；关联 PR-25、O-11 |
| D-03 | OpenAPI 契约与 Rust/TS 常量双向校验 | P2 | 🟢 规划中 | Sut | 2026-12-12 | `openapi.yaml` 13 路径 ≡ `INVOKE_COMMANDS`；载荷字段与 `models/*` 一致；纳入 CI |
| D-04 | L2 索引登记自动检查 | P2 | 🟢 规划中 | Sut | 2026-12-19 | `docs/INDEX.md` 与 `docs/standards/README.md` 覆盖 `docs/current/` 全部文档，缺一即失败；关联 O-12 |
| D-05 | 事件载荷定义与决策记录 | P2 | 🟢 规划中 | Sut | 2026-12-19 | `metrics:sample` / `system:notify` 二选一（接线或移除），契约测试锁定；关联 O-06 |
| D-06 | 文档版本展示位清单扩充 | P2 | 🟢 规划中 | Sut | 2026-12-26 | 新增对外展示位时同步追加 `check_version_consistency.mjs` 的 `positions`；关联 PR-26 |

### C.2 待验证技术细节（V-xx）

| 编号 | 待验证项 | 优先级 | 状态 | 责任人 | 计划完成 | 验证方式与证据要求 |
|------|----------|--------|------|--------|----------|--------------------|
| V-01 | v1.8.214 后 `sm-app` clippy 与 `cargo test` 最终 CI 结论 | P0 | ⬜ 门控 | Sut + CI | 2026-11-30 | 贴回 Actions 原始结论；未取得前不得声称全绿 |
| V-02 | MSVC 环境下 `sm-ui` 编译与启动冒烟 | P0 | ⬜ 门控 | Sut + CI | 2026-11-30 | `cargo build -p sm-ui --release --locked` + 10 屏导航冒烟；本机缺 `link.exe` 不可代跑 |
| V-03 | `openapi.yaml` 标准校验器验证 | P2 | 🔵 部分完成 | Sut | 2026-11-30 | 结构自检已过：13/13 路径 ≡ `INVOKE_COMMANDS`、26 个 schema 定义、38 处 `$ref` 全部可解析；待跑标准 YAML/OpenAPI 校验器 |
| V-04 | 行覆盖率与性能基线实测值 | P1 | 🟢 规划中 | Sut + CI | 2026-12-14 | `cargo llvm-cov` 输出；冷启动 / 采样 / 1000 文件扫描耗时写 `reports/`，不编造数值 |
| V-05 | 双实例并发配置写入行为 | P1 | 🟢 规划中 | Sut | 2026-12-14 | 两实例同时改偏好，验证无半截 JSON / 不丢数据；关联 PR-21/22 |
| V-06 | 三语词条 key parity 实测 | P2 | 🟢 规划中 | Sut | 2026-12-12 | 脚本比对 zh-CN / zh-TW / en 键集合，输出差异数；关联 PR-30 |
| V-07 | `cargo-deny` 新增许可白名单后的全量审计 | P1 | 🟢 规划中 | Sut + CI | 2026-12-05 | 确认 `BSL-1.0` / `CC0-1.0` 合规依据后重跑 `cargo deny check`，保留输出 |

### C.3 计划实施优化项（O-xx → PR-xx 映射）

| 编号 | 优化项 | 优先级 | 状态 | 责任人 | 计划完成 | 映射 / 出处 |
|------|--------|--------|------|--------|----------|-------------|
| O-01 | 发布产物统一到 `sm-ui` 主线 | P0 | 🟢 规划中 | Sut | 2026-11-30 | PR-01~04；G-1 |
| O-02 | 提权链路端到端可用 | P0 | 🟢 规划中 | Sut | 2026-12-07 | PR-08~11；G-3 |
| O-08 | 签名、安装器与回滚 | P0 | 🟢 规划中 | Sut | 2026-12-14 | PR-16~17；G-7（证书需 CDP 就绪） |
| O-03 | 配置写入原子化 + schema + 备份 | P1 | 🟢 规划中 | Sut | 2026-12-07 | PR-21~22；G-6 |
| O-04 | 覆盖率门禁与屏级回归 | P1 | 🟢 规划中 | Sut | 2026-12-14 | PR-13~15；G-5 |
| O-07 | 硬件透视与日志闭环 | P1 | 🟢 规划中 | Sut | 2026-12-21 | PR-18~20；G-8 |
| O-05 | 长任务与采样性能约束（含 ping 超时） | P1 | 🟢 规划中 | Sut | 2026-12-21 | PR-23、PR-29 |
| O-11 | 文档承诺与代码事实对齐 | P1 | 🟢 规划中 | Sut | 2026-12-05 | PR-25；G-8 |
| O-06 | 事件面契约收敛 | P2 | 🟢 规划中 | Sut | 2026-12-26 | 新增工程项；D-05 |
| O-09 | 专家屏可发现性与空态引导 | P2 | 🟢 规划中 | Sut | 2026-12-26 | PR-14、PR-30 |
| O-10 | 三语词条 parity 门禁 | P2 | 🟢 规划中 | Sut | 2026-12-26 | PR-30 |
| O-12 | 门禁覆盖面补强（头注释 / L2 索引 / 语义化标识） | P2 | 🟢 规划中 | Sut | 2027-01-09 | PR-26、D-04、D-06 |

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
| 纯 Rust UI 重构（Iced · `crates/sm-ui`） | P1 | 🟡 **代码已全落盘**：P0 骨架 + P1 6 屏 + P2 4 屏 + F-1 偏好 + F-4 三语 i18n，全部接真实后端；⏳ 待 CI `sm-ui` job 编译验证 |
| 空闲触发调度接入宿主（`IdleTrigger` → 定时维护屏） | P2 | 🟢 **规划中**：核心层已就绪，宿主侧尚无调度器接线 |
| 日志写入方与日志文件读取（Rust 侧） | P2 | 🟢 **规划中**：仅有脱敏与归档索引结构，无写入方 ⇒ 无可读日志 |
| CI 实跑结论回传 | P0 | ⬜ **门控**：需用户 push 后贴回私有仓库 Actions 结论 |
| 切 v2.0.0 + 打包 MSI/NSIS（未签名） | P1 | ⬜ **门控**：SemVer MAJOR 已拍板，执行待 CI 全绿 |
| N-1 `src-tauri` 死代码清理 | P3 | ⬜ **门控**：需该 workspace 可编译方可安全识别死代码 |
| N-4 `sm-sys` 的 `native` feature 默认化 | P3 | ⬜ **门控**：改默认值触发全量重编，需具备 MSVC 链接器 |

### 0.1 逐项说明

**① 纯 Rust UI 重构（P1 · 🟡）**
- **已落盘**：P2 四屏（进程管理 / 网络连接 / 日志查看 / 定时维护）于 2026-11-05 落地，均专家版屏位、接真实后端；**日志文件读取**与**空闲触发调度**在 UI 上**如实标注「未接入」**，不展示虚假数据。
- F-1 偏好持久化：核心层 `sm-core::prefs`（JSON 原子写 + fail-closed，零新增依赖）+ `sm-ui` 侧类型化映射（未知键值回退默认）。
- F-4 三语 i18n（v1.8.204）：`crates/sm-ui/src/i18n/` 表格驱动（zh-CN 默认 → zh-TW → en），设置屏语言切换即时生效，`language` 键随 F-1 落盘（旧文件 serde 默认回退 zh-CN）。
- N-3：`crates/sm-ui/Cargo.toml` 改 `version.workspace = true`，消除 `0.1.0` 硬编码；`Cargo.lock` 5 个成员版本自该轮起随权威版本 bump 自动同步（现与工作区一致）。
- 令牌配色：导航当前屏由 `> ` 文本前缀改为 `theme.rs` 语义令牌，亮暗双主题一致。
- 语义化标识：**iced 0.13.4 无通用 `Id`/`id()` API**（仅 `container`/`scrollable`/`text_input` 具备），Rust 侧改用 `Tooltip` 稳定标识（`nav:*` / `btn:*` / `screen:*`），文本进入无障碍树可被 UI 测试定位，与原型侧标识一致。
- **⏳ 未验证**：沙箱无 `link.exe` 与 Windows SDK 导入库，iced/wgpu 依赖的 host 构建脚本已清理 ⇒ `sm-ui` **本机不可编译**；`sm-core` / `sm-sys` / `sm-app` / `sm-elevate` 已 `cargo check --locked --offline` 实编译通过。P2 四屏在 CI 绿灯前按「已落盘未验证」计，**不宣称可用**。

**② 空闲触发调度接入宿主（P2 · 🟢）**：核心层 `IdleTrigger` / `MaintenanceExecutor` 已就绪，宿主侧尚无调度器接线（故定时维护屏如实标注「未接入」）；待 `sm-ui` 编译验证通过后接入。

**③ 日志写入方与日志文件读取（P2 · 🟢）**：现仅有脱敏（`LogManager::sanitize_line`）与归档索引结构（`LogArchive`），**无写入方 ⇒ 无可读日志文件**；日志查看屏据此如实标注，不虚构日志列表。

**④ CI 实跑结论回传（P0 · ⬜）**：Node-free + CI 隔离 `sm-ui` 已完成并归档；仅剩「用户 push + 私有仓库 Actions 结论回传」（用户此前已 push 锁修复 `54d632de` 触发 CI，结论需用户贴回）。私有仓库 API 查 runs 返回 404，无法自取。

**⑤ 切 v2.0.0 + 打包 MSI/NSIS（P1 · ⬜）**：纯 Rust 重构属破坏性变更，达「全部屏接真实后端可用 + 外壳移植 + 未签名包可产出」里程碑后升 v2.0.0；**SemVer MAJOR 已拍板（方案 A：本次发版即 bump 2.0.0）**，执行仍待 CI 全绿。

**⑥ N-1 `src-tauri` 死代码清理（P3 · ⬜）**：`src-tauri` 为独立 workspace（过渡宿主，CI 仍构建并交付二进制）；死代码识别需该 workspace 可编译（沙箱缺链接器），须 CI 或开发机验证后处置；本轮不动以免破坏过渡宿主。

**⑦ N-4 `native` feature 默认化（P3 · ⬜）**：改默认值会变更全工作区特性解析 ⇒ 触发全量重建（含需链接器的 build script），**沙箱不可验证**；「唯一显式开启点」在 `sm-ui/Cargo.toml`（已显式 `features = ["native"]`）。建议 CI/windows-latest 具备 MSVC 后切 `default = ["native"]` 并复跑全门禁。

> **阶段出口**：MS-1 / MS-2 / MS-4 已达或基本达到，MS-3 随纯 Rust UI 重构推进；最终以 **CI 实跑绿灯**为准；出口未确认前不切 v2.0.0、不发布。

## 1. 路线图未完成任务（自 ROADMAP 迁入 · R-01~R-13 中的开放项）

> 来源：`tasks.md` 原 §0.6。已完成路线图项（R-01 / R-04 / R-13）见 [`tasks-done.md`](./tasks-done.md)。

| 编号 | 方向 | 状态 | 关联 spec / Issue |
|------|------|------|-------------------|
| R-02 | 界面模式（简单/专家）交互细化与持久化校验 | 🔵 **进行中**：持久化已落盘（`sm-core::prefs` + `sm-ui` 类型化映射，含 F-4 `language` 键），待 CI 编译验证；交互侧已实现「简单版切回自动回概览」，其余细化待做 | `design-system`（已归档） |
| R-03 | 安全报告 SEC-001~013 修复回归测试固化 | 🔵 **进行中**：2026-11-05 新增 F-3 ping 目标校验 3 例回归 + `sm-core::prefs` 4 例；目前 `ping/tests.rs` 共 12 例、`prefs.rs` 共 4 例、`sm-ui::i18n` 6 例。逐条现状见 [`security-regression.md`](./security-regression.md)（SEC-001~013）；全量动态验证待 CI/开发机（`cargo test` 需链接 ⇒ 沙箱不可跑） | `docs/security-regression.md` |
| R-05 | **AI 优化建议引擎**（本地遥测，无云端） | ⏸ 暂缓（占位 spec，本轮不实现） | `ai-recommend`（占位，已归档） |
| R-06 | **远程监控**（同局域网多机看板） | ⏸ 暂缓（占位 spec） | `remote-monitor`（占位，已归档） |
| R-07 | 启动项管理增强：延迟启动、影响评估 | 🟢 规划中 | `startup-manager`（已归档） |
| R-08 | 测试覆盖率提升至 80% 门禁（CI 强制） | 🔵 **进行中**：2026-11-05 新增单测 `sm-core::prefs` 4 例 + `sm-sys` ping 校验 3 例；**沙箱无链接器 ⇒ `cargo test` 本机不可跑**，覆盖率门禁待 CI 实测后落地 | `docs/testing/` |
| R-09 | 自动更新通道（增量更新 + 签名校验） | 🟢 规划中 | `docs/build/ci-cd.md` |
| R-10 | **插件机制**（第三方模块以 OpenSpec 注册） | ⏸ 暂缓（占位 spec） | `plugin-system`（占位，已归档） |
| R-11 | 跨平台支持（Linux/macOS 基础监控） | ⏸ 暂缓（产品仍仅 Windows；R-13 完成后未升 2.0，再评估） | `project.md` 技术栈扩展 |
| R-12 | 团队协作/集中策略下发（企业版） | 🟢 规划中 | — |

---

## 2. 轮次摘要（第 62 轮起就地累积 · 倒序：最新在前）

> **§2 通用验证口径（每轮例行，不再逐轮复述全量）**：① 本机门禁 `scripts/check_version_consistency.mjs` 10/10、`scripts/check_large_files.mjs` 0 超限、`code-reviewer` 扫 `site/` 0 严重 / 0 一般 / 57 优化（长行·零依赖落地页设计例外，不 churn）；② 标准安全 sink 复核——0 命中 `shell:true` / `exec` / `eval` / `innerHTML` / `todo!` / `unimplemented!` / `unreachable!` / 裸 `panic!`，`unsafe` 仅合法 FFI。各轮仅记录相对上轮的增量发现与版本 / 文件数信号。

### 🆕 第 83 轮（2026-11-25）文档标准化：L2 现行文档集建立并纳入任务单一来源

**本轮范围**：仅 `docs/`、10 个版本展示位、双 `Cargo.lock` 与两份 CHANGELOG；**未改动任何 `.rs` / `.ts` 运行时代码** ⇒ 安全契约与 CI 行为未被本轮改变。

**交付**：`docs/current/` 建立 7 份现行文档（README 索引 / 01 概述 / 02 安装部署 / 03 功能模块 / 04 API + `openapi.yaml` / 05 用户指南 / 06 FAQ / 07 优化建议）；`docs/INDEX.md §2.0` 与 `docs/standards/README.md` 登记 L2 入口；本文新增 §C，登记 6 项文档任务（D-01~D-06）、7 项待验证细节（V-01~V-07）、12 项优化映射（O-01~O-12），均含优先级 / 责任人 / 计划完成日期。

**版本与边界**：权威版本由 v1.8.216 bump 至 v1.8.217；10 展示位与双 lock 同步，`CHANGELOG.md` / `docs/docs-changelog.md` 追加本版本小节。§2 历史轮次中的旧版本字面量属历史记录，不追溯改写。V-01/V-02 需 CI / MSVC 实证；V-03 `openapi.yaml` 结构自检已过（13/13 路径、38 处 `$ref` 可解析），标准校验器仍待跑（本机无 YAML 解析器）。

### 第 82 轮（2026-11-21）code-reviewer 自动化第 22 次：全仓静态审查 + 安全专项 + 门禁全绿（基线稳定）

**承接**：HEAD 仍 `97cde456`（与 round81 相同，无新提交）；`e474f2b3..HEAD` 18 文件全为 docs/配置/落地页脚本，0 `.rs`/`.ts` 运行时改动 ⇒ 安全契约（SEC-012/013、PID、提权空参）无回归。版本权威 v1.8.216，文档头一致，无漂移。

**本机门禁（全绿）**：`check_version_consistency.mjs` **10/10 = v1.8.216** exit 0；`check_large_files.mjs` 扫描 85 文件 **0 超限** exit 0；`code-reviewer` 技能扫 `site/` → 1 文件 / 0 严重 / 0 一般 / **62** 优化（长行·设计例外，不 churn）。

**全仓静态审查 + 安全专项**：人工 sink 复核当前源码——唯一 `Command::new("ping.exe")`（`ping.rs:29`）离散 `.args()` + `validate_ping_target` fail-closed；`sm-elevate::run_elevated`（`lib.rs:36-64`）校验后 native 仍占位 `Err`（G-3 未解但无虚假成功）；`token` CSPRNG；`validate::ensure_whitelisted_path` 分隔符/.. 拒、`expand_env` 缺变量 `None`（SEC-013）；`junk.rs` 白名单 + 回收站软删 + 符号链接不递归；`site/app.js:49` `innerHTML` 取静态 `ICONS`；危险宏/函数（`shell:true`/`exec`/`eval`/`new Function`/`todo!`/`unimplemented!`/`unreachable!`/裸 `panic!`）生产代码 **0 命中**，`unsafe` 全为合法 FFI。**无新增严重/一般缺陷；0 高危/中危未修复漏洞**。

**问题清单**：F-9（`junk.rs:74` `expand_env` 缺变量回退字面量，与 `sm-elevate::validate::expand_env` 的 `Option` 硬化不一致）仍开放，受固定白名单 + `dir.exists()` 短路保护无利用面，建议改 `Option` + 缺失跳过，因无 cargo/MSVC 验证依「未验证不提交」未落盘；W-1（`log/tests.rs` 工作树删除态与 HEAD 矛盾）须用户核实。

**未完成项判定**：§B 34 项仅 PR-05/PR-12 ✅，其余 32 项 + §0 七项 + §1 十项均为决策/工具链/证书/CI 门控，非本自动化可独立执行直至完成；不伪称完成、不代提交、不代发声。

**自动修复（已落盘）**：本文件头部日期/轮次订正 + §2 本块；`docs/code_review/README.md` 指针 round81→round82；`code_review_report.md` 本轮 `site/` 扫描重生成（0/0/62）；归档 `review_results-2026-11-21-round82.json`；项目 `MEMORY.md` + 自动化记忆第 22 次摘要。Rust 改动依「未验证不提交」不落盘。

**交付物**：[`code-review-2026-11-21-round82.md`](./code_review/code-review-2026-11-21-round82.md) · [`code_review_report.md`](./code_review/code_review_report.md) · `review_results-2026-11-21-round82.json`。

---

### 第 81 轮（2026-11-20）code-reviewer 自动化第 21 次：全仓静态审查 + 安全专项 + 版本漂移订正

**承接**：HEAD `97cde456`（父提交 `e0aae15a` 将版本 bump 至 **v1.8.216**）；`e474f2b3..HEAD` 共 18 文件变更，**0 个 `.rs`/`.ts` 运行时改动** ⇒ 安全契约无回归。本文件头部 v1.8.215 属文档漂移，已订正。

**本机门禁（全绿）**：`scripts/check_version_consistency.mjs` **10/10 = v1.8.216** exit 0；`scripts/check_large_files.mjs` 扫描 85 文件 **0 超限** exit 0；`code-reviewer` 技能扫 `site/` → 1 文件 / 0 严重 / 0 一般 / **62** 优化（长行·零依赖落地页设计例外，不 churn）。

**全仓静态审查 + 安全专项**：唯一 `Command::new("ping.exe")`（`ping.rs:29`）离散 `.args()` + spawn 前 `validate_ping_target` fail-closed；`terminate.rs:35-80` 受保护 PID 前置拒 + 身份复核空名/不一致 fail-closed；`sm-elevate::run_elevated`（`lib.rs:36-64`）校验后 native 仍占位 `Err`（G-3 未解但无虚假成功）；token CSPRNG + 空 token 拒（SEC-012）；`junk.rs` 白名单 + 回收站软删；`site/app.js:49` `innerHTML` 取静态 `ICONS` 且有守卫；`todo!/unimplemented!/unreachable!/裸 panic!/shell:true/eval/exec/new Function` 生产代码 **0 命中**，`unsafe` 全为合法 FFI。**无新增严重/一般缺陷；0 高危/中危未修复漏洞**。

**问题清单**：D-1（低·文档漂移 v1.8.215→v1.8.216）**已订正**；F-9（`junk.rs:74` `expand_env` 缺变量回退字面量，SEC-013 一致性缺口）沿用建议 `Option` + 缺失跳过，因无 cargo/MSVC 验证 + 工作树用户并行改动**未落盘**；W-1（`crates/sm-core/src/maintenance/log/tests.rs` 工作树删除态与 HEAD 矛盾）须用户核实。

**自动修复（已落盘并验证）**：本文件头部版本/日期/轮次订正 + §2 本块；`docs/code_review/README.md` 版本/日期/指针 round80→round81；`code_review_report.md` 本轮 `site/` 扫描重生成（0/0/62）；归档 `review_results-2026-11-20-round81.json`；项目 `MEMORY.md` + 自动化记忆第 21 次摘要。Rust 改动依「未验证不提交」不落盘。

**交付物**：[`code-review-2026-11-20-round81.md`](./code_review/code-review-2026-11-20-round81.md) · [`code_review_report.md`](./code_review/code_review_report.md) · `review_results-2026-11-20-round81.json`。

**未完成项不变**：§B 32/34 项 PR 模块（PR-05/PR-12 ✅，其余 32 项未完成）+ §0 七项 + §1 十项路线图；逐项阻塞判定见本报告 §3，均非本沙箱可独立完成（决策级 G-1 / 缺 MSVC / 待 CI 回传 / 待用户拍板 v2.0.0）；如实标注，不伪称完成、不代提交、不代发声。

---

### 🆕 第 80 轮（2026-11-15）code-reviewer 自动化第 20 次：全仓静态审查 + 安全专项 + 版本一致性确认

**承接**：第 79 轮（HEAD `e474f2b3`，v1.8.215）后无新提交；权威版本仍为 v1.8.215。

**本机门禁（全绿，与 round79 一致）**：`scripts/check_version_consistency.mjs` **10/10 = v1.8.215** exit 0（无版本漂移）；`scripts/check_large_files.mjs` 扫描 85 文件 **0 超限** exit 0；`code-reviewer` 技能扫 `site/` → 1 文件 / 0 严重 / 0 一般 / **62** 优化（长行·零依赖落地页设计例外，不 churn）。

**全仓静态审查 + 安全专项（针对当前代码，人工 sink 复核 + 逐文件实证）**：唯一 `Command::new("ping.exe")`（`ping.rs:29`）离散 `.args(["-n","1","-w","1000",&target])` 无 shell，spawn 前 `validate_ping_target` fail-closed（L28/67-84）；`sm-elevate::run_elevated`（`lib.rs:36-64`）先 `validate_args` 再分发，native 分支仍占位 `Err("宿主尚未实现 --elevated 分发模式")`（`runas` 仍未接线 ⇒ G-3 未解）；`token.rs` getrandom OS CSPRNG(SEC-012) fail-closed（空 token `verify` 恒 false）；`validate.rs::ensure_whitelisted_path` 分隔符边界+`..`拒、`expand_env` 缺变量 `None`(SEC-013)；`junk.rs` 回收站软删可还原（FOF_ALLOWUNDO）；`src-tauri` 仅 `window_state_io.rs:119` `std::thread::spawn` 防抖线程；**0 命中** `shell:true`/`exec`/`eval`/`innerHTML`/`new Function`/`todo!`/`unimplemented!`/`unreachable!`/裸 `panic!`；`unsafe` 全为合法 FFI。**无新增严重/一般缺陷；0 高危/中危未修复漏洞**。

**本轮新发现（F-9 · 低危/一致性）**：`crates/sm-sys/src/cleanup/junk.rs:74` `expand_env` 仍用 SEC-013 硬化前的「回退字面量」写法（变量缺失返 `raw.to_string()` 而非 `None`→拒），与 `sm-elevate/src/validate.rs:113` 已落地硬化不一致；当前受固定 `JUNK_DIRS` 白名单 + `dir.exists()` 短路保护，无删除面利用，属纵深防御缺口。修复=改 `Option`+缺失跳过（行为等价），因无 cargo 验证 + 须 CI/用户决策**未落盘**。

**新提交核验**：HEAD 仍为 `e474f2b3`，自 round79 起无 `.rs`/`.ts` 运行时改动 ⇒ 安全契约（SEC-012/013/PID 越界/提权空参）无回归。

**工作树状态（诚实记录）**：同 round78/79——`D .workbuddy`、`M Cargo.lock`、`D crates/sm-core/src/maintenance/log/tests.rs`（与 HEAD 含该文件矛盾，须用户核实）、`M docs/build/{BUILD_INSTRUCTIONS,ci-cd}.md`、`M src-tauri/Cargo.lock`。自动化不代提交、不代还原。

**自动修复（已落盘并验证）**：文档层——本文件头部日期/轮次 → 2026-11-15/第 80 轮；`docs/code_review/README.md` 指针 round79→round80 + 日期；`code_review_report.md` 本轮 `site/` 扫描重生成（0/0/62）；归档 `review_results-2026-11-15-round80.json`；项目 `MEMORY.md` 第 20 次条目；自动化记忆第 20 次块。Rust 改动依「未验证不提交」不落盘（无 cargo/MSVC）。

**交付物**：[`code-review-2026-11-15-round80.md`](./code_review/code-review-2026-11-15-round80.md) · [`code_review_report.md`](./code_review/code_review_report.md) · `review_results-2026-11-15-round80.json`。

**未完成项不变**：§B 32/34 项 PR 模块（PR-05/PR-12 ✅，其余 32 项未完成）+ §0 七项（5 门控）+ §1 十项路线图；均非代码缺陷、非本沙箱可独立完成（决策级 G-1 / 缺 MSVC / 待 CI 回传 / 待用户拍板 v2.0.0）；自动化如实标注，不伪称完成、不代提交、不代发声。

---

### 🆕 第 79 轮（2026-11-14）code-reviewer 自动化第 19 次：全仓静态审查 + 安全专项 + 版本一致性确认

**承接**：第 78 轮（HEAD `e474f2b3`，v1.8.215）后无新提交；权威版本仍为 v1.8.215。

**本机门禁（全绿，与 round78 一致）**：`scripts/check_version_consistency.mjs` **10/10 = v1.8.215** exit 0（无版本漂移）；`scripts/check_large_files.mjs` 扫描 85 文件 **0 超限** exit 0；`code-reviewer` 技能扫 `site/` → 1 文件 / 0 严重 / 0 一般 / **62** 优化（长行·零依赖落地页设计例外，不 churn）。

**全仓静态审查 + 安全专项（针对当前代码，人工 sink 复核）**：grep 复核 `crates/`+`src-tauri/src`——唯一 `Command::new("ping.exe")`（`ping.rs:29`）离散 `.args(["-n","1","-w","1000",&target])`，spawn 前 `validate_ping_target` fail-closed（L28）；`sm-elevate::run_elevated`（`lib.rs:36-64`）校验后占位 Err（`runas` 仍未接线 ⇒ G-3 未解）；`src-tauri` 仅 `window_state_io.rs:119` `std::thread::spawn` 防抖线程；**0 命中** `shell:true`/`exec`/`eval`/`innerHTML`/`new Function`/`todo!`/`unimplemented!`/`unreachable!`/裸 `panic!`；`unsafe` 18 文件全为合法 FFI。**无新增严重/一般缺陷；0 高危/中危未修复漏洞**。

**新提交核验**：HEAD 仍为 `e474f2b3`，自 round78 起无 `.rs`/`.ts` 运行时改动 ⇒ 安全契约（SEC-012/013/PID 越界/提权空参）无回归。

**工作树状态（诚实记录）**：同 round78——`Cargo.lock`×2 改、`docs/build/*` 改、`crates/sm-core/src/maintenance/log/tests.rs` **仍删（须用户核实）**、`.workbuddy` git 删（物理仍在）、新增未跟踪 `.nvmdrc`。

**自动修复（已落盘并验证）**：文档层——本文件头部日期/轮次 → 2026-11-14/第 79 轮；`docs/code_review/README.md` 指针 round78→round79 + 日期；`code_review_report.md` 本轮 site/ 扫描重生成（0/0/62）；归档 `review_results-2026-11-14-round79.json`；项目 `MEMORY.md` 合并瘦身 + 自动化段补第 19 次。Rust 改动依「未验证不提交」不落盘（无 cargo/MSVC）。

**交付物**：[`code-review-2026-11-14-round79.md`](./code_review/code-review-2026-11-14-round79.md) · [`code_review_report.md`](./code_review/code_review_report.md) · `review_results-2026-11-14-round79.json`。

**未完成项不变**：§B 32/34 项 PR 模块（PR-05/PR-12 ✅，其余 32 项未完成）+ §0 七项（5 门控）+ §1 十项路线图；均非代码缺陷、非本沙箱可独立完成（决策级 G-1 / 缺 MSVC / 待 CI 回传 / 待用户拍板 v2.0.0）；自动化如实标注，不伪称完成、不代提交、不代发声。

---

### 🆕 第 77 轮（2026-11-12）code-reviewer 自动化第 17 次：全仓审查 + 安全专项 + 新提交安全修复核验

**承接**：第 76 轮后，HEAD 推进至 `3895820e`，落地 PID 越界/白名单绕过/提权空参/日志脱敏等安全修复（round 76 时尚未提交）。

**本机门禁与标准安全扫描**：同 §2 顶部「通用口径」（本轮 10/10 = v1.8.214、85 文件 0 超限、`site/` 0/0/57）。

**新提交安全修复核验（读源码，非信 commit）**：`validate.rs` `ensure_whitelisted_path` 分隔符边界+`..`+精确目录拒、`expand_env` 缺变量 fail-closed ⇒ **SEC-013 白名单绕过真正闭环**；`process.rs`/`terminate.rs` `pid>u32::MAX` 越界守卫 + 空名复核 fail-closed ⇒ **PID 越界截断/复核 fail-open 真正闭环**；`lib.rs` `validate_args` 拒空/控制字符（提权空参闭环）。**但 `run_elevated` 的 `runas` 拉起仍占位「未接线」⇒ G-3 端到端未解**。

**全仓静态审查 + 安全专项（针对当前代码）**：唯一 `Command::new("ping.exe")` 离散 args 无 shell；`terminate` TOCTOU fail-closed；`token` CSPRNG(SEC-012) fail-closed；`validate` 白名单+env 缺失 None(SEC-013)；`src-tauri` 仅 `thread::spawn`；**0 命中** `shell:true`/`exec`/`eval`/`innerHTML`/`todo!`/`unimplemented!`/`unreachable!`/裸 `panic!`；`unsafe` 全为合法 FFI。**0 严重/一般缺陷新增；0 高危/中危未修复漏洞**。

**工作树状态（诚实记录）**：`git status` 未提交——`Cargo.lock`×2 改、`docs/build/*` 改、`crates/sm-core/src/maintenance/log/tests.rs` **删（与 HEAD `3895820e` 新增矛盾，须用户核实）**、`.workbuddy` git 删（物理仍在）。

**自动修复（已落盘并验证）**：文档层——本文件第 77 轮块 + 头部轮次/日期；`code_review_report.md` 本轮 site 扫描重生成（0/0/57）+ 归档 `review_results-2026-11-12-round77.json`；`code_review/README.md` 指针 round75→round77；项目 `MEMORY.md` 自动化段补第 16/17 次 + 并行工作态更新。N-1/N-4/PR-18~24/08~11 因无 cargo+MSVC 验证未动（依「未验证不提交」）。

**交付物**：[`code-review-2026-11-12-round77.md`](./code_review/code-review-2026-11-12-round77.md) · [`code_review_report.md`](./code_review/code_review_report.md) · `review_results-2026-11-12-round77.json`。

**未完成项不变**：§B 32/34 项 PR 模块（PR-05/PR-12 ✅）+ §0 七项（5 门控）+ §1 十项路线图均非代码缺陷、非本沙箱可独立完成；自动化如实标注，不伪称完成。

---

### 🆕 第 78 轮（2026-11-13）code-reviewer 自动化第 18 次：全仓静态审查 + 安全专项 + 版本漂移订正

**承接**：第 77 轮（HEAD `3895820e`）后，HEAD 推进至 `e474f2b3`（docs 提交「固化临时文件统一存放约定（.tmp/），同步至 v1.8.215」），权威版本 **v1.8.214 → v1.8.215**；本文件头部仍停留 v1.8.214/第 77 轮（版本漂移，本轮订正）。

**本机门禁（全绿）**：`scripts/check_version_consistency.mjs` **10/10 = v1.8.215** exit 0（较 round77 的 v1.8.214 再 bump 1）；`scripts/check_large_files.mjs` 扫描 85 文件 **0 超限** exit 0；`code-reviewer` 技能扫 `site/` → 1 文件 / 0 严重 / 0 一般 / **62** 优化（长行·零依赖落地页设计例外，不 churn）。

**全仓静态审查 + 安全专项（针对当前代码）**：grep sink 复核 `crates/`+`src-tauri/src`——唯一 `Command::new("ping.exe")`（`ping.rs:29`）离散 `.args(["-n","1","-w","1000",&target])`，spawn 前 `validate_ping_target` fail-closed（L28）；`sm-elevate::run_elevated`（`lib.rs:36-64`）校验后占位 Err（`runas` 仍未接线）；**0 命中** `shell:true`/`exec`/`eval`/`innerHTML`/`new Function`/`todo!`/`unimplemented!`/`unreachable!`/裸 `panic!`；`unsafe` 全为合法 FFI。**无新增严重/一般缺陷；0 高危/中危未修复漏洞**。

**新提交核验（读源码，非信 commit）**：`e474f2b3` 仅触达 `.gitignore`/`CHANGELOG`/`CONTRIBUTING`/`Cargo.*`/`README`/`docs`/`site`/`src-tauri` 配置，**无任何 `.rs`/`.ts` 运行时改动** ⇒ 自 round77 以来 Rust 安全契约（SEC-012 CSPRNG / SEC-013 白名单 / PID 越界 / 提权空参）无回归。

**工作树状态（诚实记录）**：`git status` 未提交——`Cargo.lock`×2 改、`docs/build/{BUILD_INSTRUCTIONS,ci-cd}.md` 改、`crates/sm-core/src/maintenance/log/tests.rs` **仍删（自 round77 起持续、与 HEAD 新增矛盾，须用户核实）**、`.workbuddy` git 删（物理仍在）、新增未跟踪 `.nvmdrc`。

**自动修复（已落盘并验证）**：文档层——本文件头部版本漂移 v1.8.214→**v1.8.215** + 轮次/日期 → 第 78 轮/2026-11-13；`docs/code_review/README.md` 指针 round77→round78 + 版本 1.8.214→1.8.215；`code_review_report.md` 本轮 `site/` 扫描重生成（0/0/62）；归档 `review_results-2026-11-13-round78.json`；项目 `MEMORY.md` 自动化段补第 18 次。Rust 改动依「未验证不提交」不落盘（无 cargo/MSVC）。

**交付物**：[`code-review-2026-11-13-round78.md`](./code_review/code-review-2026-11-13-round78.md) · [`code_review_report.md`](./code_review/code_review_report.md) · `review_results-2026-11-13-round78.json`。

**未完成项不变**：§B 32/34 项 PR 模块（PR-05/PR-12 ✅，其余 32 项未完成）+ §0 七项（5 门控）+ §1 十项路线图；均非代码缺陷、非本沙箱可独立完成（决策级 G-1 / 缺 MSVC / 待 CI 回传 / 待用户拍板 v2.0.0）；自动化如实标注，不伪称完成、不代提交、不代发声。

---

### 🆕 第 76 轮（2026-11-11）code-reviewer 自动化第 16 次：全仓审查 + 安全专项 + §A 差距再核验

**承接**：第 75 轮后，权威版本仍 v1.8.214，文档头一致无漂移。

**本机门禁与标准安全扫描**：同 §2 顶部「通用口径」（本轮 10/10 = v1.8.214、82 文件 0 超限、`site/` 0/0/57）。

**全仓静态审查 + 安全专项（针对当前代码，非复读）**：grep sink 复核 `crates/`+`src-tauri/src`——唯一 `Command::new("ping.exe")` 离散 `.args(["-n","1","-w","1000",&target])` 无 shell（L29-33，spawn 前 `validate_ping_target` fail-closed）；`sm-elevate` `run_elevated` 校验后占位 Err（无 `runas`）；`src-tauri` 仅 `std::thread::spawn` 防抖线程；**0 命中** `shell:true`/`exec`/`eval`/`innerHTML`/`todo!`/`unimplemented!`/`unreachable!`/裸 `panic!`；`unsafe` 全为合法 FFI。**无新增严重/一般缺陷；0 高危/中危未修复漏洞**。

**§A 差距断言再核验（本轮新增价值）**：G-1（发布对象错配）确认成立——`release.yml` L120-138 与 `build.yml windows-app` L255-263 均构建/打包 `sysmaster-tauri.exe`，`sm-ui` job 仅编译+单测不产出分发二进制；G-3（提权占位）确认成立（`sm-elevate/src/lib.rs:36-64`）；**G-6 表述订正**——`prefs.rs:94 remove_file`→`L96 rename`，Windows `rename` 原子，真正缺口是冗余 `remove_file`+缺 `schema_version`/备份/锁；**G-8 已大部缓解**——`README.md` L28/L49/L77 已加显式免责，残留由 PR-25 收口。

**自动修复评估**：无安全可落盘代码修复项（门禁全绿、无新缺陷、无版本漂移；cargo 不可用 ⇒ 依「未验证不提交」不落盘任何 Rust 改动）；已落盘文档层——本文件第 76 轮块 + 头部轮次 + `docs/code_review/` 本轮报告与归档 JSON。

**交付物**：[`docs/code_review/code-review-2026-11-11-round76.md`](./code_review/code-review-2026-11-11-round76.md) · [`code_review_report.md`](./code_review/code_review_report.md) · `review_results-2026-11-11-round76.json`。

**未完成项不变**：§B 32/34 项 PR 模块（PR-05/PR-12 ✅）+ §0 七项（5 门控）+ §1 十项路线图均非代码缺陷、非本沙箱可独立完成；自动化如实标注，不伪称完成。

---

### 🆕 第 75 轮（2026-11-11）code-reviewer 自动化第 15 次：全仓审查 + 安全专项 + 文档同步

**承接**：第 74 轮（全量文档↔代码一致性审查）后，权威版本已 bump 至 **v1.8.214**（HEAD 经门禁实跑确认），但 `docs/tasks.md` 头部仍停留在 v1.8.210/第 74 轮（跨越 4 次 bump 未同步）。

**本机门禁与标准安全扫描**：同 §2 顶部「通用口径」（本轮 10/10 = v1.8.214、82 文件 0 超限、`site/` 0/0/57）。

**全仓静态审查 + 安全专项**：Rust 因技能 `LANGUAGE_MAP` 缺 `.rs` 返回 0 分析（方法论局限，与历轮同口径）→ 改人工 sink 复核 `crates/`+`src-tauri/`：唯一 `Command::new("ping.exe")` 离散 `.args(["-n","1","-w","1000",&target])` 无 shell；`validate_ping_target` fail-closed 预拒非法目标；`terminate.rs` TOCTOU 进程身份复核 fail-closed；`token.rs` getrandom OS CSPRNG(SEC-012) fail-closed；`validate.rs::ensure_whitelisted_path`/`expand_env` 白名单+分隔符边界+env 缺失即 None(SEC-013)；`site/app.js:49` 唯一 `innerHTML` 取自硬编码 `ICONS` 字典（`if(!p)return` 守卫，无 XSS）；**0 命中** `shell:true`/`exec`/`eval`/`innerHTML(生产)`/`new Function`/`todo!`/`unimplemented!`/`unreachable!`/裸 `panic!`；`unsafe` 18 文件全为合法 FFI。**无新增严重/一般缺陷；0 高危/中危未修复漏洞**。

**自动修复（已落盘并验证）**：文档层——`docs/tasks.md` 头部版本漂移订正 v1.8.210→v1.8.214 + 日期/轮次；`Cargo.toml:1` 头注释 v1.8.209→v1.8.214（纯注释，不触编译）；`docs/code_review/code_review_report.md` 本轮 `site/` 扫描重生成（0/0/57）；归档 `docs/code_review/review_results-2026-11-11-round75.json`。N-1/N-3/N-4/PR-18~24/08~11 因无 cargo + MSVC 验证未动（依「未验证不提交」）。

**交付物**：[`docs/code_review/code-review-2026-11-11-round75.md`](./code_review/code-review-2026-11-11-round75.md) · [`code_review_report.md`](./code_review/code_review_report.md) · `review_results-2026-11-11-round75.json`。

**未完成项不变**：§B 32/34 项 PR 模块 + §0 七项（5 项门控）+ §1 十项路线图均非代码缺陷、非本沙箱可独立完成；自动化如实标注，不伪称完成。

---

### 🆕 第 73 轮（2026-11-09）PR-05 落地与版本同步

**本轮时间戳**：2026-11-09（UTC+8）· 类型：CI 护栏实现 + 现行文档同步 + 版本 bump。

**承接**：第 71 / 72 轮将 `PR-05`（显式发布就绪门）列为「任何 bump / push main 之前」的阻断项；本轮实现并验证。

**落盘改动**：
- 新增 `.github/RELEASE_READY`（默认 `none`，含置位流程注释）；`build.yml` `auto-release` 在 CHANGELOG 护栏与 tag push 之前新增就绪门：以 `awk` 取文件首个「去注释、去空白」非空行，文件缺失 / 全注释 / `none` / 与权威版本不等一律 `exit 0` 跳过并写 Job Summary；护栏注释块重排为 5 条。
- 现行文档同步：`README.md`（工作流表）、`CONTRIBUTING.md` §10 / §11.4（发布 SSOT）、`docs/build/ci-cd.md` §1 / §2.4、`docs/architecture/tech-stack.md`；统一明确「仅有 CHANGELOG 本版本小节不足以触发发布」「手工 tag 不经就绪门，由 `PR-07` 收口」。
- `.gitignore` 补 `.tmp/` / `.tmp-*` / `*_tmp*`；`Cargo.toml` 头注释 v1.8.207 漂移订正（`PR-26` 部分）。
- 按 §11.1 bump 至 **v1.8.209**：10 展示位 + 双 `Cargo.lock`（根 5 处 / src-tauri 3 处）+ 被改文档头；`CHANGELOG.md` 新增 `## [1.8.209]`、`docs/docs-changelog.md` 新增 `## 1.8.209`，历史小节与 §2 历史摘要原貌保留。

**验证（本机实跑）**：
- Git Bash `bash -n` 校验提取出的 `auto-release` run 块 → exit 0；真实 `awk` 解析 `.github/RELEASE_READY` → `none`（与 node 复现一致）。
- 护栏顺序断言：`ready_file` 位于 CHANGELOG 校验与 `git push origin` 之前；`parsed_ready=none` ≠ `authoritative_version=1.8.209` ⇒ `guard_would_skip=true`。
- `node scripts/check_version_consistency.mjs` → **10/10 = v1.8.209**，exit 0；`node scripts/check_large_files.mjs` → 80 文件 0 超限，exit 0。
- `cargo check -p sm-core --locked --offline` → exit 0（`Checking sm-core v1.8.209`，确认根 `Cargo.lock` 同步）。
- 未运行 `sm-ui` / release 构建（本机无 MSVC 链接器，CI 覆盖）。

**与第 71 / 72 轮的差异说明**：两轮摘要中「不 bump、不改 CHANGELOG」「10/10 = v1.8.208」为当时快照；`PR-05` 落地后误发条件已封堵，故本轮按 §11.1 补 bump 并补写发版小节。历史摘要不改写。

**发布状态**：`RELEASE_READY` 仍为 `none`；G-1 / G-3 / G-5 / G-6 / G-7 / G-8 未解 ⇒ 发布准入仍为 🔴，不置位、不发版。

---

### 🆕 第 72 轮（2026-11-09）生产就绪重核验与门禁订正

**本轮时间戳**：2026-11-09（UTC+8）· 类型：文档层核验 + 门禁状态订正，**无代码改动、无版本 bump**。

**触发**：用户要求「分析项目成熟度并拆解最小开发模块写入 `docs/tasks.md`」。

**本轮实读证据**（修正第 71 轮两处过时判断）：
- `build.yml` L189-217 已新增 **`sm-ui (Iced) gates` 独立 job**：`fmt -p sm-ui` / `clippy -p sm-ui` / `build -p sm-ui --locked` / `test -p sm-ui --locked` ⇒ **`sm-ui` 已在 CI 编译并单测** ⇒ **PR-12 已落地**；G-4「发版 commit 已过门禁」基本达成。
- `build.yml` L287-353 `auto-release` 已落地**显式发布就绪门**：读 `.github/RELEASE_READY` 首个非注释非空行，须精确等于权威版本才推 tag；该文件当前值 = `none` ⇒ **WIP 版本不会被自动推成正式 Release** ⇒ **PR-05 已落地、G-2 已缓解**。
- `release.yml` L118-121 与 `build.yml` `windows-app` L253-265 仍构建 / 打包 `src-tauri/sysmaster-tauri.exe`；`src-tauri/src/main.rs` L38-126 为 Tauri 2 宿主（WebView2 前端 = 嵌入的 `site/` HTML 落地页 + 系统托盘 + 13 个 IPC 命令）。**`sm-ui`（Iced 原生 10 屏）是与之互斥的独立二进制，从未进入发布链路** ⇒ **G-1 仍是发布阻断的致命源头**。
- `crates/sm-elevate/src/lib.rs` `run_elevated` 仍为占位 Err（`src-tauri` 未接线 `--elevated` 分发）⇒ G-3 未解。

**门禁订正（已写入 §A.1 / §B.1）**：
- G-1 维持 ❌（致命，须先于发版解决）；G-2 由 ❌ 改为 ⚠️ 已缓解；G-4 由 ⚠️ 改为 ✅ 基本达成。
- PR-01 扩充：交付二进制 = `sm-ui`，并列出随 `src-tauri` 退役须迁入 `sm-ui` 的能力清单（系统托盘 / 单实例锁 / 窗口状态持久化 / 13 个 IPC 命令注册面）。
- PR-05、PR-12 标记 ✅ 已实现（已落地于 `build.yml` / `.github/RELEASE_READY`）。

**版本策略**：本轮**不 bump、不改 CHANGELOG**（自动发布护栏仍凭「RELEASE_READY 置位 + CHANGELOG 含当前版本小节」触发；G-1 未解前不得置位 RELEASE_READY）。

**验证（本机实跑）**：
- `node scripts/check_version_consistency.mjs` → 10/10 = v1.8.208，exit 0
- `node scripts/check_large_files.mjs` → 80 文件 0 超限，exit 0
- 未运行 Rust 编译（`sm-ui` 本机无 MSVC 链接器不可跑，但 CI 已覆盖，见 PR-12）。

**结论**：发布阻断收敛为 **G-1（发布对象错配）/ G-3（提权占位）/ G-5（覆盖率与屏级回归）/ G-6（数据原子写）/ G-7（签名安装回滚）/ G-8（文档承诺）** 六项；其中 G-1 为决策级首要事项，须先拍板「交付二进制 = `sm-ui`」并迁移宿主能力，再走 PR-02~04 切换发布链路。

---

### 🆕 第 71 轮（2026-11-09）生产就绪差距分析与最小模块拆解

**本轮时间戳**：2026-11-09（UTC+8）· 类型：文档层分析与任务拆解，**无代码改动、无版本 bump**。

**触发**：用户要求「分析项目，给出完善建议，需达到投入生产阶段的成熟度；把所有开发任务拆分成最小模块，写入 `docs/tasks.md`」。

**开工实查（多会话并行防漂移）**：`Cargo.toml [workspace.package].version = 1.8.208`（头注释仍写 v1.8.207，属漂移，登记 `PR-26`）；`CHANGELOG.md` 顶部 `## [1.8.208] - 2026-11-08`；本文件原头部为第 70 轮 / 2026-11-09。

**核实的关键证据**（均实读，未编译）：
- `build.yml` L253-265 与 `release.yml` L109-173：构建 / 打包对象均为 `src-tauri/target/release/sysmaster-tauri.exe`；`sm-ui` job 只跑 fmt / clippy / test，从不产出可分发二进制 ⇒ **发布对象与主线错配**。
- `build.yml` L283-328：`auto-release` 三门禁全绿 + `CHANGELOG` 含当前版本小节即自动推 tag；当前版本小节已存在 ⇒ **WIP 具备误发条件**。
- `crates/sm-elevate/src/lib.rs` L59-63：`run_elevated` 占位 Err，`--elevated` 分发未接线，而 `README.md` L77 宣称提权代理可用。
- `crates/sm-core/src/{prefs,window_state_io}.rs`：先删后 `rename` 的非原子写，无 schema / 备份 / 锁。
- `crates/sm-sys/src/metrics/ping.rs` L42 `child.wait()` 无超时；`process/terminate.rs` 进程名取空时跳过身份复核（fail-open）。
- `README.md` L77 / L264 / L28 的功能承诺与代码现实不符（L49 已自注频率等字段恒为空）。

**交付物**：本文件新增 **§A**（生产就绪差距基线：8 项发布 Gate、八维差距表、P0~P3 定义、四阶段完善建议）与 **§B**（最小模块任务总表：`PR-01`~`PR-34`，逐条含依赖 / 涉及文件 / DoD / 来源，附 §0/§1 全覆盖映射与依赖关键路径）；原 §0 / §1 / §2 历史摘要**原文保留**。

**版本策略**：本轮**不 bump、不改 CHANGELOG**。因自动发布护栏仅凭「CHANGELOG 含当前版本小节 + CI 全绿」触发，若 bump 至 1.8.209 并补小节，等于主动触发一次未就绪版本发布；常规 bump 待 `PR-05` 落地后恢复。

**验证（本机实跑）**：
- `node scripts/check_version_consistency.mjs` → **10/10 = v1.8.208**，exit 0
- `node scripts/check_large_files.mjs` → 80 个源码文件 **0 超限**，exit 0
- 未运行任何 Rust 编译 / 测试（本轮无代码改动；沙箱链接器限制见 §0.1 ①）。

**未完成项**：§B 全部 34 个模块初始为 🟢 规划中 / ⬜ 门控；§0 七项、§1 十项状态不变，均已映射至 §B，不再在 §B 之外新增活跃任务。

---

### 🆕 第 70 轮（2026-11-09）代码审查摘要（code-reviewer 自动化 · 第 14 次）

**环境（决定性）**：沙箱 `cargo`/`rustc` 不在 PATH（常态）、无 MSVC `link.exe`（仅 Git Bash coreutils 版）⇒ 无法编译验证任何 Rust；`node v22.22.2` + `Python 3.13.14` 可用。遵循「未验证不提交」，**不落盘任何 Rust 改动**。

**本机门禁与标准安全扫描**：同 §2 顶部「通用口径」（本轮 10/10 = v1.8.208、80 文件 0 超限、`site/` 0/0/57）。

**全仓静态审查 + 安全专项**：Rust 因技能 `LANGUAGE_MAP` 缺 `.rs` 返回 0 分析（方法论局限，与历轮同口径）→ 改人工 sink 复核 `crates/`+`src-tauri/`：唯一 `Command::new("ping.exe")` 离散 `.args()` 无 shell；`validate_ping_target` fail-closed 预拒非法目标；`terminate.rs` TOCTOU 身份复核 fail-closed；`token.rs` getrandom OS CSPRNG(SEC-012) fail-closed；`validate::ensure_whitelisted_path`/`expand_env` 白名单+env 缺失即 None(SEC-013)；`junk.rs` 回收站软删可还原；`src-tauri` 仅 `std::thread::spawn`（防抖，非命令）；**0 命中** `shell:true`/`exec`/`eval`/`innerHTML`/`new Function`/`todo!`/`unimplemented!`/`unreachable!`/裸 `panic!`；`unsafe` 全为合法 FFI。**无新增严重/一般缺陷；0 高危/中危未修复漏洞**。

**自动修复评估**：无安全可落盘代码修复项（代码健康、无新缺陷；cargo 不可用 ⇒ 依「未验证不提交」不落盘）；已落盘文档层——`docs/tasks.md` 头部日期/轮次订正、`docs/code_review/README.md` 最新报告指针 round68→round70、`code_review_report.md` 本轮 `site/` 扫描重生成、归档 `rr70_site.json`。

**交付物**：[`docs/code_review/code-review-2026-11-09-round70.md`](./code_review/code-review-2026-11-09-round70.md) · [`code_review_report.md`](./code_review/code_review_report.md) · `rr70_site.json`。

**未完成项不变**：§0 七项（5 项门控）+ §1 十项路线图；均非代码缺陷，自动化无权代为决策/发声。

---

### 🆕 第 69 轮（2026-11-08）文档审查与看板订正摘要

**本轮时间戳**：2026-11-08（UTC+8）· 类型：文档层订正，无代码逻辑变更。

**审查范围**：`docs/` 全量（HEAD 仍 `45ffe7cf`；工作树已含第 66~68 轮与外部 1.8.204~207 文档对齐成果），按 `docs/ARCHIVE.md` 三层模型分层核对。

**发现并订正**：
- `tasks.md` §0.1 ⑥ 括号嵌套重复；N-3 条目硬编码历史版本号 ⇒ 改「lock 成员版本随 bump 自动同步」；§1 R-03 覆盖 **SEC-001~010 → SEC-001~013**（对齐 `security-regression.md`），关联指向改为该文件，补记 `sm-ui::i18n` 6 例单测。
- `code_review/README.md`「最新审查报告」仍指第 63 轮 ⇒ 指向第 68 轮；状态节补 v1.8.203~207 治理演进。`process.md` 横幅措辞对齐 ARCHIVE §5、§4 去陈旧版本硬编码。
- `build/ci-cd.md` 头部版本停在 1.8.206 ⇒ 回补。
- 历史记录类（round 报告、CHANGELOG 历史小节、tasks-done、`ROADMAP.md` §7 Flutter 成就史、`technical/安全设计.md` §2.3 提权史）中的旧版本号与 `requireAdministrator` 表述**属历史事实，不改**。

**验证（本机实跑）**：
- `node scripts/check_version_consistency.mjs` → **10/10 = v1.8.208**，exit 0
- `node scripts/check_large_files.mjs` → 0 超限，exit 0
- `cargo check --workspace --exclude sm-ui --locked --offline` → **exit 0**（v1.8.208 下 sm-core/sm-sys/sm-app/sm-elevate 实编译通过）
- 文档相对链接全量扫描：0 失效（`/CONTRIBUTING.md` 等 4 处为模板代码块内仓库根绝对路径示例，GitHub 下有效）

**未完成项不变**：§0 七项（5 门控）+ §1 十项路线图。

---

### 🆕 第 68 轮（2026-11-08）代码审查摘要（code-reviewer 自动化 · 第 13 次）

**环境（决定性）**：沙箱 `cargo`/`rustc` **不在 PATH**（`command not found`）、无 MSVC `link.exe`（仅 Git Bash coreutils 版）⇒ 无法编译验证任何 Rust；`node v22.22.2` + `Python 3.13.14` 可用。遵循「未验证不提交」，**不落盘任何 Rust 改动**。

**本机门禁与标准安全扫描**：同 §2 顶部「通用口径」（本轮 10/10 = v1.8.207、80 文件 0 超限、`site/` 0/0/57）。

**全仓静态审查 + 安全专项**：Rust 因技能 `LANGUAGE_MAP` 缺 `.rs` 返回 0 分析（方法论局限，与历轮同口径）→ 改人工 sink 复核 `crates/`：唯一 `Command::new("ping.exe")` 离散 `.args(["-n","1","-w","1000",&target])` 无 shell；`validate_ping_target` fail-closed 预拒非法目标；`spawn_elevated_native` 先 `validate_args` 再占位 fail-closed（M-12 待 CI）；`token.rs` getrandom OS CSPRNG(SEC-012) fail-closed；**0 命中** `todo!`/`unimplemented!`/`unreachable!`/裸 `panic!`/`shell:true`/`exec`/`innerHTML`/`eval`；`unsafe` 80 处全为合法 FFI。**无新增严重/一般缺陷；0 高危/中危未修复漏洞**。

**安全误报澄清**：`sm-core/src/maintenance/log.rs:136` 的 base64 串位于 `#[cfg(test)]` 脱敏单测夹具（RFC 2617 经典示例），非生产密钥泄露。

**自动修复评估**：无安全可落盘代码修复项（代码健康、无新缺陷；cargo 不可用 ⇒ 依「未验证不提交」不落盘）；已落盘文档层——`docs/tasks.md` 头部版本漂移订正 `1.8.205 → 1.8.207` + 日期/轮次。

**交付物**：[`docs/code_review/code-review-2026-11-08-round68.md`](./code_review/code-review-2026-11-08-round68.md) · [`code_review_report.md`](./code_review/code_review_report.md) · `review_results-2026-11-08-round68.json`。

**未完成项不变**：§0 七项（5 项门控）+ §1 十项路线图；均非代码缺陷，自动化无权代为决策/发声。

---

### 🆕 第 67 轮（2026-11-06）代码审查摘要

**环境（决定性变化）**：沙箱 `cargo`/`rustc` **再不可用**（不在 PATH，`command not found`），`link.exe` 仍仅 Git Bash coreutils 版（缺 MSVC 链接器）⇒ 与 round-39~64 一致；`node v22.22.2` + `Python 3.13.14` 可用。round-65 的「cargo 恢复」为瞬时状态，本轮已回退。

**本机门禁与标准安全扫描**：同 §2 顶部「通用口径」（本轮 10/10 = v1.8.203、78 文件 0 超限、`site/` 0/0/57）。

**全仓静态审查 + 安全专项**：Rust 因技能 `LANGUAGE_MAP` 缺 `.rs` 返回 0 分析（方法论局限，与历轮同口径）→ 改人工 sink 复核 `crates/`：`Command::new("ping.exe")` 唯一且离散 `.args()` 无 shell；`validate_ping_target` fail-closed 预拒非法目标；`terminate.rs` TOCTOU 身份复核 fail-closed；`token.rs` getrandom CSPRNG(SEC-012) fail-closed；`validate::ensure_whitelisted_path` 白名单+遍历拒绝(SEC-013)；`junk.rs` 回收站软删可还原；**0 命中** `shell:true`/`exec`/`eval`/`innerHTML`/`todo!`/`panic!`/`unreachable!`/`unimplemented!`；`unsafe` 全为合法 FFI。**无新增严重/一般缺陷；0 高危/中危未修复漏洞**。

**重要状态发现**：第 65/66 轮所称「已落盘」的 `sm-ui` P1/P2 屏、`sm-core::prefs`、`process/` 拆分等以 `??` 未跟踪 / modified 状态存在于工作树，**不在 HEAD `45ffe7cf`**——CI 无法覆盖、回滚无据。建议用户在开发机 `cargo check --workspace --locked` + `cargo test` 全绿后统一提交。

**自动修复评估**：无安全可落盘代码修复项（无本机可验证缺陷；cargo 不可用 ⇒ 依「未验证不提交」不落盘任何 Rust 改动）。⇒ 未应用任何代码改动。

**交付物**：[`docs/code_review/code-review-2026-11-06-round67.md`](./code_review/code-review-2026-11-06-round67.md) · [`code_review_report.md`](./code_review/code_review_report.md)。

**未完成项不变**：§0 七项（5 项门控）+ §1 十项路线图；均非代码缺陷，自动化无权代为决策/发声。

---

### 🆕 第 66 轮（2026-11-05）文档全量同步摘要

**本轮时间戳**：2026-11-05（UTC+8）· 看板更新时间同此。

**范围**：`docs/` 全量治理，不含代码逻辑变更。
- **过期技术栈横幅清理**：`docs/**` 中 66 篇文档仍带「项目正全面转用 **Rust + Tauri 2 + React/TS**」的 R-13 前横幅（与事实不符：UI 早已是**纯 Rust Iced**，React/TS/Node 已移除并被 `no_frontend_drift.rs` 守卫）⇒ 统一替换为「纯 Rust 主线（当前 v1.8.203）」现状横幅，并注明正文若描述 Flutter 实现属历史归档。
- **版本/日期元信息同步**：非历史文档的「文档版本 / 对应应用版本 / 更新日期」统一为 `1.8.203` / `2026-11-05`；历史归档类（`code-review-YYYY-MM-DD-*`、`docs-changelog.md`、`tasks-done.md`、`rust-migration-plan.md`、各类 audit 报告）**不改**，保持历史原貌。
- **索引与导航订正**：`INDEX.md`（失效链接 `[用户指南总览(...)`、`[CHANGELOG.md(...)` 修复；P2 四屏状态改为已落地；`../openspec/AGENTS.md` 路径修正）、`ROADMAP.md`（失效链接 `项目架构规范.md` → `standards/architecture-spec.md`、`technical/security_best_practices_report.md` → `technical/安全设计.md` + `security-regression.md`；CI 门禁描述补 `check_large_files.mjs`）。
- **`docs/tasks.md` 重构**：§0 表格超长单元格下沉为 §0.1 逐项说明；补「第 62 轮起摘要在本文件 §2」的分工说明；状态列精炼为「结论 + 门控条件」。

**验证**：`scripts/check_version_consistency.mjs` 10/10、`scripts/check_large_files.mjs` 0 超限、文档内相对链接抽样可达。

**未完成项不变**：仍为 §0 七项（其中 5 项门控）+ §1 十项路线图；无伪称完成。

**下一轮前提**：CI `sm-ui` job 编译结论回传（`cargo check -p sm-ui` + `cargo test --workspace`）⇒ 方可处置 N-1/N-4、推进空闲调度接入与日志写入方、并将覆盖率门禁落地。

---

### 🆕 第 65 轮（2026-11-05）任务推进摘要

**本轮时间戳**：2026-11-05（UTC+8）。

**环境变化（关键）**：沙箱**已恢复 Rust 工具链** `cargo 1.99.0` / `rustc 1.99.0`（此前各轮的「无 cargo」前提失效）；但**仍缺 MSVC 链接器**（无 `link.exe`、无 Windows SDK 导入库），且 iced/wgpu 依赖的 host 构建脚本缓存已被清理 ⇒ **`cargo build`/`cargo test`/`cargo check -p sm-ui` 本机不可行**，`sm-core` / `sm-sys` / `sm-app` / `sm-elevate` 可校验。

**本机门禁与标准安全扫描**：同 §2 顶部「通用口径」（本轮 10/10 = v1.8.203、 文件 0 超限、`site/` 0/0/57）。

**本轮完成（已迁入 `tasks-done.md`）**：P2 专家屏 4 屏 + `screen.rs`/`nav.rs` + `main.rs` 接线 10 屏；F-1 偏好跨重启持久化；F-3 ping 目标语义校验（fail-closed，3 例单测）；N-3 `sm-ui` 版本继承工作区；导航令牌配色；语义化标识改用 `Tooltip` 稳定标识（iced 0.13.4 无通用 `Id` API，已核对源码实证）；`main.rs`/`process.rs` 拆分以守 200 行门禁。

**未完成项与判定**：见上方 §0 表格与 §0.1（七项中 5 项为门控）。

---

### 🆕 第 64 轮（2026-11-05）审查摘要

**环境**：沙箱无 `cargo`/`rustc`/`link.exe`(MSVC) → 无法 Rust 编译验证，遵循「未验证不提交」未落盘 Rust 改动；`node v22.22.2` + `Python 3.13.14` 可用。

**本机门禁与标准安全扫描**：同 §2 顶部「通用口径」（本轮 10/10 = v1.8.202、 文件 0 超限、`site/` 0/0/57）。

**全仓静态审查 + 安全专项**：Rust sink 复核——唯一 `ping.exe` 离散 args 无 shell；`terminate` TOCTOU 身份复核 fail-closed；`token` CSPRNG(SEC-012) fail-closed；`cleanup`/`validate::expand_env` 白名单 env 缺失即 None(SEC-013)；0 命中 `shell:true`/`exec`/`eval`/`innerHTML`/`todo!`/`panic!`；`unsafe` 全为合法 FFI。**无新增严重/一般缺陷；无高危/中危未修复漏洞**。

**关键发现**：①版本 bump v1.8.201→v1.8.202（HEAD `45ffe7cf`），文档头 drift 已同步；②F-5 锁漂移闭环——`Cargo.lock` 4 crate 已随 bump 自愈合为 `1.8.202`，仅 `sm-ui=0.1.0` 残留（属 N-3 硬编码版本）；③N-3 确认存在，修复=`version.workspace=true`，因无 cargo 验证未落盘（已于第 65 轮落地）。

**交付物**：[`docs/code_review/code-review-2026-11-05-round64.md`](./code_review/code-review-2026-11-05-round64.md) · [`code_review_report.md`](./code_review/code_review_report.md) · `review_results-2026-11-05-round64.json`。

---

### 🆕 第 63 轮（2026-11-04）审查摘要

**环境**：沙箱无 `cargo`/`rustc`/`link.exe`(MSVC)；`node v22.22.2` + `Python 3.13.14` 可用。

**本机真实验证门禁（全绿）**：`check_version_consistency.mjs` **10/10 = v1.8.201**；`check_large_files.mjs` 68 文件 0 超限。

**审查结论**：**0 一般工程债新增，无严重/重要缺陷；0 高危/中危未修复漏洞**。`ping.rs::find_subslice` v1.8.201 新增长度守卫消除潜在 panic（正向加固）。

**自动修复（评估）**：无安全可落盘代码修复项；`site/app.js` 57 优化级为零依赖落地页设计例外不 churn；N-1/N-3/N-4 因无 cargo 验证 + 须用户/CI 决策，未动。

**交付物**：[`code-review-2026-11-04-round63.md`](./code_review/code-review-2026-11-04-round63.md) · `review_results-2026-11-04-round63.json`。

---

### 🆕 第 62 轮（2026-11-04）审查摘要

**环境**：沙箱无 `cargo`/`rustc`/`link.exe`(MSVC)；`node v22.22.2` + `Python 3.13.14` 可用。

**本机真实验证门禁（全绿）**：`check_version_consistency.mjs` **10/10 = v1.8.201**；`check_large_files.mjs` 68 文件 0 超限；`code-reviewer` 技能扫 `site/` → 1 文件 / 0 严重 / 0 一般 / 57 优化（长行·设计例外，不 churn）。

**全仓静态审查 + 安全专项**：**4 一般工程债（N-1~N-4），无严重/重要缺陷；0 高危/中危未修复漏洞**。安全 sink 扫描同第 63/64 轮。

**自动修复（已落盘并验证）**：N-2 `scripts/check_version_consistency.mjs` 补「为什么是 10 个展示位」注释块，重跑门禁仍 10/10 通过 ✅。

**交付物**：[`code-review-2026-11-04-round62.md`](./code_review/code-review-2026-11-04-round62.md) · `review_results-2026-11-04-round62.json`。
