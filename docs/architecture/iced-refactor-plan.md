# SysMaster-Pro 纯 Rust 桌面应用重构规格（Iced）

> 文档类型：重构规格 / 架构决策记录（ADR）+ 分阶段实施计划
> 创建：2026-10-24 · 基线产品版本 v1.8.198（权威源 `Cargo.toml` `[workspace.package].version`）
> 状态：**已定框架（Iced），待 P0 实现**。本文档为进入编码前的设计基线；实现期间随进展更新。

---

## 1. 目标与范围（用户 2026-10-24 明确决定）

- **`site/` = 项目介绍页**：保持纯 HTML/JS/CSS 单页（`index.html`/`app.js`/`styles.css`/`DEPLOY.md`），**独立保留、不再作为应用 UI**、不引入构建。
- **桌面应用代码完全用 Rust 构建**：彻底移除 React/TS/Node 前端角色；应用 UI 与逻辑全部 Rust。
- **完全重构**：当前 Tauri+webview 只是把 `site/` 介绍页当窗口内容，**无任何功能 UI**；本次以原生 Rust GUI 重建全部功能界面。

### 范围内
- 保留 `sm-core` / `sm-sys` / `sm-app` 三个后端 crate（纯 Rust、已完成、**不改其对外契约**）。
- 新增**纯 Rust UI 层**（新 crate `crates/sm-ui`，Iced），消费 `sm-app` 门面，重绘 openspec 既定 15 屏。
- 外壳能力（系统托盘 / 窗口状态持久化 / 单实例 / 打包分发）随原生框架重接。

### 范围外（本期不做，记录在案）
- `sm-elevate` 的 `run_elevated` 当前为占位未接线（`--elevated` 分发模式）——P3 再评估。
- openspec 3 个占位 spec（`ai-recommend` / `remote-monitor` / `plugin-system`）不实现。
- 签名分发（代码签名证书）不做；打包仅产出未签名安装包。

---

## 2. 现状基线（2026-10-24 实查）

- 架构：**Tauri 2 + wry webview**；`src-tauri/tauri.conf.json` `build.frontendDist = "../site"` ⇒ 窗口仅显示 `site/` 介绍页，**13 个 IPC 命令无 UI 可调**。
- 后端能力面（`crates/sm-app/src/collection.rs`，返回 `sm_app::PlatformCall<T>` 三态 Ok/Fallback/Failed）：
  `collect_metrics`、`list_processes`、`query_process_name(pid)`、`end_process(pid, expected_name)`、
  `list_connections`、`list_startup_items`、`toggle_startup_item(id, enabled)`、`clean_junk`、`trim_memory`、
  `list_large_files(progress)`、`probe_network_latency(target)`、`collect_hardware`、`run_maintenance(action)`。
- 数据契约红线：模型字段大量 `Option<T>`，**缺测必须渲染「未接入」，禁止以 0/默认值兜底**（见 `sm-core/src/models/metric.rs` 注释与测试）。
- GUI 依赖：全仓 `egui/iced/dioxus/slint/tao/wry` **0 命中**（仅 `src-tauri` 的 `tauri 2` 内部走 wry）。
- `sm-core` 硬约束：**零 UI 依赖**（`crates/sm-core/src/lib.rs` 注释明令不得引入 egui/React/Tauri）⇒ UI 框架只能进 `sm-ui`，不得进 sm-core。
- UI/功能面权威参考：`docs/openspec/specs/*`（13 spec）与 `docs/design/prototype/prototype.html`（15 screen、10 路由 = 简单 6 + 专家 4、simple/expert 模式、设计令牌）。
- 网络：crates.io 可达，可拉取 iced 依赖树（含 winit/wgpu/softbuffer 等）。

---

## 3. 架构决策

| 决策点 | 结论 | 理由 |
|---|---|---|
| UI 框架 | **Iced**（Elm 架构，原生渲染） | 纯 Rust、无 webview 依赖、适合数据密集型仪表盘/表格/图表、Windows 原生观感 |
| 新增 crate | `crates/sm-ui`（加入根 workspace `members`） | 复用 sm-app 门面；与后端同 workspace，`cargo build/clippy/test --workspace` 天然覆盖 |
| 后端 crate | sm-core/sm-sys/sm-app **不动**（保契约） | 已完成且纯 Rust；sm-core 禁 UI 依赖 |
| 旧 Tauri 宿主 `src-tauri/` | **本期搁置为 legacy**（不删文件、暂不参与应用发布） | 保留托盘/窗口状态/单实例实现作参考；应用发布改由 `sm-ui` 二进制产出。CI 的 `src-tauri` 门禁短期保留，P3 再决定去留 |
| 外壳能力 | 用 winit（iced 内置窗口）+ `tray-icon` + 自实现窗口状态/单实例 | 原生框架自带窗口；托盘等需重接 |
| 版本策略 | 过渡期开发用 patch 递增；**完全重构落地属破坏性变更，建议升 v2.0.0（需用户拍板）** | SemVer：破坏性变更 → major；`切 v2.0.0` 本是 tasks.md 决策门控项 |

---

## 4. 能力 → 屏幕映射（openspec 10 已交付 feature + prototype 15 screen）

| 屏幕（prototype `data-testid`） | 模式 | 主要调用的 sm-app 门面 |
|---|---|---|
| `screen:dashboard` 系统概览 | 简单 | `collect_metrics`（2s/60s 刷新，卡片级降级） |
| `screen:monitoring` 性能监控 | 专家 | `collect_metrics`（五类实时 + 有界历史 + 启停/间隔） |
| `screen:memory` 内存清理 | 简单 | `trim_memory` / `run_maintenance` |
| `screen:system-clean` C盘瘦身与清理 | 简单 | `clean_junk`（进度/可取消） |
| `screen:optimize` 系统深度优化 | 简单 | （视觉效果/电源/还原点；启动项联动 `toggle_startup_item`） |
| `screen:startup` 启动项管理 | 简单 | `list_startup_items` / `toggle_startup_item` |
| `screen:process` 进程管理 | 专家 | `list_processes` / `end_process` / `query_process_name` |
| `screen:network` 网络监控 | 专家 | `list_connections` / `probe_network_latency` |
| `screen:large-file` 大文件 | 简单/专家 | `list_large_files` |
| `screen:logs` 审计日志 | 专家 | 本地日志读取（`sm_core::maintenance::log::LogManager`） |
| `screen:scheduled-tasks` 定时维护任务 | 专家 | `run_maintenance` + `IdleTrigger` |
| `screen:maintenance` 维护 | 专家 | `run_maintenance` |
| `screen:disk` 磁盘 | 简单/专家 | `collect_hardware` |
| `screen:system-info` 关于与架构 | 简单 | `collect_hardware` + 静态架构信息 |
| `screen:settings` 系统设置 | 简单 | 简单/专家切换 + 持久化 + 外观/主题 |
| `screen:components` 组件自检 | 专家 | 设计系统自检 |

> 路由/模式权威以 `prototype.html` 导航（`docs/design/prototype/prototype.html:161-233`）与 `settings/spec.md`、`design-system/spec.md` 为准；上表为实现期对照起点，落地时逐屏核对 spec。

---

## 5. 设计系统落地

- 令牌来源：`docs/design/prototype/css/tokens.css` + `docs/design/design_system.md`（原型 `:root` 1:1）。
- `sm-ui` 建 `theme.rs`：把令牌映射为 Iced `Theme`/`palette`（亮/暗/跟随系统、高对比度可选）；集中管理，禁止散落硬编码色值。
- 简单/专家模式：容器级约束（整组导航隐藏、切回自动回退到仪表盘、双入口状态一致），复刻 `settings/spec.md` 与 `design-system/spec.md`。
- 缺测统一渲染「未接入」占位（对齐数据契约红线）。

---

## 6. 分阶段路线图

- **P0 骨架（本规格首个实现目标）**
  - 新增 `crates/sm-ui`：`Cargo.toml`（`iced` 固定版本 + `sm-app`/`sm-core` 依赖）、`src/main.rs`（Elm：`Model`/`Message`/`update`/`view`/`subscription`）。
  - 外壳：窗口（winit，1440×900、min 1024×720）、应用标题、主题（亮/暗）。
  - 布局：侧边导航（三组：概览/优化工具/管理&设置）+ 顶栏（模式切换、主题切换、通知占位）。
  - `Dashboard` 屏接真实 `collect_metrics`：≤4 指标卡（CPU/内存/磁盘/网络）+ 健康度；`Option` 缺测渲染「未接入」；2s 轻量刷新（subscription）。
  - 其余屏幕先占位（"即将接入"空态），保证可运行、可导航。
  - 验收：`cargo build -p sm-ui` 通过、`cargo run -p sm-ui` 弹出可导航窗口、Dashboard 显示真实指标。
- **P1 简单版 6 屏**：概览完善、C盘清理、内存清理、启动项、系统优化、设置（含模式持久化）。
- **P2 专家版 4 屏 + 其余**：进程管理、网络监控、审计日志、定时维护；大文件、磁盘、关于、组件自检。
- **P3 收尾**：sm-elevate 接线评估、外壳（托盘/单实例/窗口状态）重接、打包（MSI/NSIS 未签名）、CI 门禁对齐（clippy/test 覆盖 sm-ui）、决定 `src-tauri` 去留、版本升 v2.0.0（决策）。

---

## 7. 工程约束（须遵守）

- **单文件 ≤200 行**：`sm-ui` 的 `.rs` 超 200 行按职责拆（`theme.rs`、`screens/*.rs`、`widgets/*.rs`、`models.rs` 等）。文档（.md）不拆。
- **sm-core 零 UI 依赖**：UI 框架只进 `sm-ui`。
- **版本单一来源** 根 `VERSION`（本计划历史基线为 `Cargo.toml`）；每次改动 bump 最小版本，由 `scripts/version_sync.mjs` 同步全部槽位 + CHANGELOG（现行规则见 `docs/standards/versioning.md`）。
- **数据契约红线**：缺测渲染「未接入」，禁 0 兜底。
- **提交**：不自动提交；完成一个可验证增量后询问「提交 or 交并行流程」。
- **验证诚实**：本机 cargo 编译/运行可能因审批/环境受限，不能把「计划」当「已验证」；涉及运行结论如实标注。

---

## 8. 风险与未决

| 项 | 状态 / 应对 |
|---|---|
| iced 版本与 API | 固定 `iced` 次版本号；P0 先用最小 API 面（`Sandbox`/`Model`/`Element`）降低跨版本漂移；写正式视图前确认解析到的版本 API |
| 本机编译 iced（wgpu 等重依赖） | 网络可用可拉取；但沙箱内 `cargo build` 可能因审批/时长受限，必要时交由用户本机 `cargo run -p sm-ui` 验证 |
| SemVer | 完全重构属破坏性变更，落地建议 v2.0.0（决策门控，待用户拍板）；过渡开发用 patch |
| `src-tauri` legacy | 暂保留；CI 短期仍含其门禁与 `Build Windows app` job，P3 统一收敛到 sm-ui 产物 |
| sm-elevate 占位 | P3 评估接线 |
| 3 个占位 spec | 不实现 |

---

## 9. P0 文件清单（下一步实现）

```
crates/sm-ui/
  Cargo.toml            # [package] name=sm-ui; deps: iced(固定版本), sm-app, sm-core, serde? ; workspace 成员
  src/main.rs           # Elm 入口：Model/Message/update/view/subscription；窗口 Settings
  src/theme.rs          # 设计令牌 → Iced Theme（亮/暗）
  src/app.rs            # 外壳：侧导 + 顶栏 + 模式切换 + 屏幕路由（>200 行则拆）
  src/screens/mod.rs    # 屏幕枚举与占位空态
  src/screens/dashboard.rs  # 接 collect_metrics，指标卡 + 健康度 + 缺测占位
```
根 `Cargo.toml`：`members` 增加 `"crates/sm-ui"`。
