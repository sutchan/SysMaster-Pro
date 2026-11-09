# 架构规范（Architecture）· Flutter 时代历史归档

**文档版本**: 1.8.205
**更新日期**: 2026-11-07
**作者**: Sut
**对应应用版本**: 1.8.205

> **🟢 纯 Rust 主线（已切换，当前 v1.8.205）**：桌面 UI 为 **纯 Rust（Iced 0.14，`crates/sm-ui`）**，后端为 `crates/` 工作区（`sm-core` / `sm-sys` / `sm-app` / `sm-elevate`，`windows-rs` 原生 API）。**原 Flutter/Dart 与 React/TS/Node 前端已彻底移除**，由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防回流（架构硬约束见 [`AGENTS.md §0`](../openspec/AGENTS.md)）。
> `src-tauri/`（Tauri 2 宿主）为过渡宿主（CI 仍构建并交付二进制，待 P3 移植完成后弃用）；`site/` 仅为纯 HTML 项目介绍页。

> **⚠️ 本文为 R-13 前的 Flutter/Dart 分层契约，已归档、仅供回溯，不再约束现行实现。**
> **现行架构规范 = [`docs/standards/architecture-spec.md`](../standards/architecture-spec.md)**；架构总览 = [`README.md`](README.md)。
> 分层映射（历史 → 现行）：`lib/models/` → `crates/sm-core/src/models/`；`lib/services/` → `crates/sm-sys/src/`；`lib/modules/` → `crates/sm-app/src/`；`lib/providers/` + `lib/screens/` → `crates/sm-ui/src/`（`app.rs` + 各屏模块）。`BaseService` 契约在 Rust 侧不再需要（trait 边界由 crate 公开 API 承担），`close()` 语义由 `Drop` 与显式 `Task` 取消承担。

> 本文件记录 SysMaster-Pro（Flutter 时代）的分层契约、模块边界判定与命名规范。
> 属于架构治理文档，**不随功能 PR 膨胀**，只在架构决策变更时更新。

## 1. 分层与依赖方向

依赖单向：`screens/providers` → `modules` → `services` → `models`。
下层不得反向 import 上层（`models` 不得 import `services`/`modules`/`screens`）。

| 层 | 职责 | 禁止 |
|---|---|---|
| `lib/models/` | 纯数据模型（class/enum），无业务、无系统调用 | 不得 import services / modules / 平台 API |
| `lib/services/` | 业务逻辑 + 系统调用（PowerShell / 进程 / 平台 API），面向 UI 提供能力 | 不得持有 Widget / BuildContext |
| `lib/modules/` | 按功能域编排，组合多个 services | 不得重复实现 services 已具备的能力；不得持有 Widget |
| `lib/providers/`、`lib/screens/` | UI 层，只通过 services/modules 暴露的接口消费数据 | 不得在 UI 内直接 spawn 系统进程 |

## 2. modules ↔ services 边界判定 checklist

新增一段"触达系统"的逻辑时，按顺序判定：

- [ ] 是否**直接调系统命令 / 进程 / 平台 API**？是 → 放 `services/`。
- [ ] 是否**组合多个能力、按功能域聚合**？是 → 放 `modules/`。
- [ ] 该能力是否**已由某个 service 提供**？是 → 复用，勿在 module 重建。
- [ ] 是否**新增了跨文件同名顶层类型**？是 → 立即消歧（见 §4）。
- [ ] 新文件**是否超出体积阈值**（`settings_screen.dart` 曾达 645 行被拆分）？是 → 先行拆分。

## 3. BaseService 最小契约

见 `lib/services/base_service.dart`（Flutter 时代路径，已随 R-13 删除，仅作历史留痕）：仅 `initialize()` / `close()`。

- **新 service 必须 `extends BaseService`**。
- 既有 service：**童子军法则**——仅在被改动时顺势迁移，不做一次性全量迁移（避免大爆炸回归）。
- `close()` 必须释放定时器 / 流订阅 / 文件句柄，否则后台采集循环会泄漏并引发闪退。

## 4. 命名与重复类型

- **禁止跨文件同名顶层类型**（class / enum / mixin / extension），否则任一消费方同时 import 即触发 `ambiguous import`。
- 已发现并处理的碰撞（CI 脚本检测，见 §5）：
  - `disk_info.dart` ↔ `disk_analysis.dart` 的 5 组字段一致真重复 → 收敛到 `disk_analysis.dart`，`disk_info.dart` 改为转发 `export`。
  - `cleanup_core.dart` 的 `CleanupHistory`（嵌 `CleanupResult`）与 `cleanup_history.dart` 的 `CleanupHistory`（持久化记录，含 `toJson/fromJson`）**语义不同** → 前者重命名为 `JunkCleanupRecord`，消除歧义。
  - `NetworkAdapter`（3 份）/ `NetworkSpeed`（2 份）为同名不同义，暂靠 import 方不重叠隔离，待专项重命名。

## 5. 防复发：CI 重名检测

仓库应挂一道脚本，扫描 `lib/` 下顶层类型声明，发现跨文件重名即失败（替代"靠评审"，评审已证明拦不住）。

## 6. 测试覆盖

独立 plan，**不混入**架构重构。目标：

- `services/` 关键路径（命令执行、解析、超时）单测。
- `modules/` 编排层集成测试（采集循环不叠加、资源可释放）。
