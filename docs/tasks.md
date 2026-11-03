# SysMaster-Pro 未完成任务清单 (Tasks)

**文档版本**: 1.8.200（与产品版本对齐）
**更新日期**: 2026-11-03
**最新轮次**: 第 61 轮（2026-11-03）

> 本文件**仅记录未完成任务清单**（任务看板的「活跃」视图）。
> 已完成任务明细与第 1~61 轮审查史见 [`tasks-done.md`](./tasks-done.md)（含 2026-11-03 自本文件迁入的完整存档）。
> 战略方向 / 非目标 / 状态定义见 [`ROADMAP.md`](./ROADMAP.md)。

## 📑 状态图例

| 状态 | 含义 |
|------|------|
| 🟢 规划中 (Planned) | 已确认方向，尚未启动开发 |
| 🔵 进行中 (In Progress) | 已在开发中 |
| 🟡 进行中 / 重构中 | 分阶段推进，部分完成 |
| ⬜ 门控 / 阻塞 | 待外部或决策输入，未启动 |
| ⏸ 暂缓 (Paused) | 因依赖 / 资源原因暂停 |
| ✅ 已完成 (Done) | 已交付（本文件不含，见 `tasks-done.md`） |

## 0. 工程未完成任务（纯 Rust 重构收尾）

> 来源：`tasks.md` 原 §0.3「🔵 剩余未完成任务」（2026-11-03 更新）。

| 任务 | 优先级 | 状态 |
|------|--------|------|
| 纯 Rust UI 重构（Iced · `crates/sm-ui`） | P1 | 🟡 **进行中**：**iced 0.13→0.14 升级完成（清除 lru 传递漏洞：lru 0.16.4 经 `iced_wgpu 0.14`/`cryoglyph` 引入，Dependabot `security_update_not_possible` 已解）**；`main.rs` 已迁移至 `iced::application()` 构建器（取代废弃的 `Sandbox` trait）+ 全 widget 尺寸/间距/内边距改 f32（`.size(Nu16)`/`.spacing(Nu16)`/`.padding(Nu16)` 等预存类型错已修）；`cargo fmt --all` 语法绿、`cargo tree -p sm-ui` 解析正常。**真实编译仍待 CI/本机（沙箱无 MSVC 链接器）**。P0 骨架 + **P1 全部 6 屏已接**（待 CI `sm-ui` job 编译验证，沙箱无 MSVC 链接器）：「系统概览/概览完善」（`dashboard.rs`）、「启动项管理」（`startup.rs` 三态+二次确认+写回）、「设置」（`settings.rs` 模式+主题）、「C盘清理」（`disk_cleanup.rs` 调 `clean_junk`）、「内存清理」（`memory.rs` 调 `trim_memory`）、「系统优化」（`optimize.rs` 指标快照+清理/整理快捷动作）；不漂移基础已立（守卫测试 + AGENTS.md 硬约束 + CI 隔离 sm-ui）。**P2 4 屏待推进**（进程管理 / 网络连接 / 日志查看 / 定时维护，均专家版屏位）；F-1 偏好未持久化待 P2；版本已 bump 至 v1.8.199（10 展示位+CHANGELOG 一致性校验通过）；**2026-11-03 语义化 ID 原型侧补齐**（导航 10 处 `nav:*` + 仪表盘 5 处 `btn:dashboard:*`，Rust 侧 `.id()` 待 CI 编译验证后补）；其余屏元素级 ID 纳入 P2 推进 |
| CI 实跑结论回传 | P0 | ⬜ **门控**：Node-free + CI 隔离 sm-ui 已完成并归档；仅剩「用户 push + 私有仓库 Actions 结论回传」（用户此前已 push 锁修复 `54d632de` 触发 CI，结论需用户贴回） |
| 切 v2.0.0 + 打包 MSI/NSIS（未签名） | P1 | ⬜ **门控**：纯 Rust 重构属破坏性变更，达「全部屏接真实后端可用 + 外壳移植 + 未签名包可产出」里程碑后升 v2.0.0；**SemVer MAJOR 已拍板（A：本次发版即 bump 2.0.0），执行待 CI 全绿后（仍门控，未达里程碑）** |

> **阶段出口**：MS-1/MS-2/MS-4 已达或基本达到，MS-3 随纯 Rust UI 重构推进；最终以 **CI 实跑绿灯**为准；出口未确认前不切 v2.0.0、不发布。

## 1. 路线图未完成任务（自 ROADMAP 迁入 · R-01~R-13 中的开放项）

> 来源：`tasks.md` 原 §0.6。已完成路线图项（R-01 / R-04 / R-13）见 [`tasks-done.md`](./tasks-done.md)。

| 编号 | 方向 | 状态 | 关联 spec / Issue |
|------|------|------|-------------------|
| R-02 | 界面模式（简单/专家）交互细化与持久化校验 | 🟢 规划中（R-13 后在 Rust/Tauri 下重新评估） | `design-system`（已归档） |
| R-03 | 安全报告 SEC-001~010 修复回归测试固化 | 🔵 进行中 | `security_best_practices_report.md` |
| R-05 | **AI 优化建议引擎**（本地遥测，无云端） | ⏸ 暂缓（占位 spec，本轮不实现） | `ai-recommend`（占位，已归档） |
| R-06 | **远程监控**（同局域网多机看板） | ⏸ 暂缓（占位 spec） | `remote-monitor`（占位，已归档） |
| R-07 | 启动项管理增强：延迟启动、影响评估 | 🟢 规划中 | `startup-manager`（已归档） |
| R-08 | 测试覆盖率提升至 80% 门禁（CI 强制） | 🔵 进行中（优先补齐 Rust 核心模块单测） | `docs/testing/` |
| R-09 | 自动更新通道（增量更新 + 签名校验） | 🟢 规划中 | `docs/build/ci-cd.md` |
| R-10 | **插件机制**（第三方模块以 OpenSpec 注册） | ⏸ 暂缓（占位 spec） | `plugin-system`（占位，已归档） |
| R-11 | 跨平台支持（Linux/macOS 基础监控） | ⏸ 暂缓（R-13 后技术上更可行，但产品仍仅 Windows；R-13 完成后未升 2.0，再评估） | `project.md` 技术栈扩展 |
| R-12 | 团队协作/集中策略下发（企业版） | 🟢 规划中 | — |
