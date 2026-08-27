# 发展路线图（Roadmap）

**文档版本**: 1.8.50
**更新日期**: 2026-08-20
**作者**: Sut
**对应应用版本**: 1.8.50

> 本文件是项目未来发展的**单一来源**。所有中长期规划在此追踪，并与 `openspec/specs/` 的需求锚点、GitHub Issue/Project 关联。状态定义见 §1，具体条目见 §2–§4。

## 1. 状态定义

| 状态 | 含义 |
|------|------|
| 🟢 规划中 (Planned) | 已确认方向，尚未启动开发，可能有占位 spec |
| 🔵 进行中 (In Progress) | 已在 feature 分支开发或已有 WIP PR |
| ✅ 已完成 (Done) | 已合入 main 并随发布版本交付 |
| ⏸ 暂缓 (Paused) | 因依赖/资源原因暂停 |
| 🔄 评审中 (Review) | 已实现，等待安全/代码审查或用户验收 |

## 2. 短期规划（下一个 MINOR，目标 v1.9.x）

| 编号 | 方向 | 关联 spec / Issue | 状态 |
|------|------|-------------------|------|
| R-01 | 补齐计划任务独立 Screen（当前复用维护任务 Tab） | `scheduled-tasks` | 🟢 规划中 |
| R-02 | 界面模式（简单/专家）交互细化与持久化校验 | `design-system` / `features/界面模式模块.md` | 🟢 规划中 |
| R-03 | 安全报告 SEC-001~010 修复回归测试固化 | `security_best_practices_report.md` | 🔵 进行中 |
| R-04 | 文档体系版本展示位统一治理（自动化校验脚本） | `docs/CHANGELOG.md` | 🟢 规划中 |

## 3. 中期规划（未来 2–3 个 MINOR，目标 v1.10.x–v2.x）

| 编号 | 方向 | 关联 spec / Issue | 状态 |
|------|------|-------------------|------|
| R-05 | **AI 优化建议引擎**：基于本地遥测给出调优推荐（无云端依赖） | `ai-recommend`（占位） | 🟢 规划中 |
| R-06 | **远程监控**：同局域网多机状态汇总看板 | `remote-monitor`（占位） | 🟢 规划中 |
| R-07 | 启动项管理增强：延迟启动、影响评估 | `startup-manager` | 🟢 规划中 |
| R-08 | 测试覆盖率提升至 80% 门禁（CI 强制） | `docs/testing/` | 🟢 规划中 |
| R-09 | 自动更新通道（增量更新 + 签名校验） | `docs/build/CI_CD.md` | 🟢 规划中 |

## 4. 长期规划（v2.x+，愿景级）

| 编号 | 方向 | 关联 spec / Issue | 状态 |
|------|------|-------------------|------|
| R-10 | **插件机制**：第三方模块以 OpenSpec spec 形式注册 | `plugin-system`（占位） | 🟢 规划中 |
| R-11 | 跨平台支持（Linux/macOS 基础监控） | `project.md` 技术栈扩展 | 🟢 规划中 |
| R-12 | 团队协作/集中策略下发（企业版） | — | 🟢 规划中 |

## 5. 非目标（明确不做）

- 不做云端账号体系与用户数据上传（隐私优先，本地优先架构）。
- 不引入 Riverpod（保持 Provider，见 `docs/project.md`）。
- 不在应用内嵌第三方 AI 大模型推理（AI 仅基于本地规则/遥测）。

## 6. 与 OpenSpec 的关系

- 每条已启动的方向必须有对应 `openspec/specs/<feature>/spec.md` 的 Requirement/Scenario。
- 占位 spec 标记 `status: planned`，仅含目标描述，无实现约束。
- 路线图中标 ✅ 的条目须在对应 spec 的 CHANGELOG 中记录交付版本。

## 7. 相关文档

- [项目架构规范](项目架构规范.md) §10 演进规划（本文件细化来源）
- [OpenSpec 索引](../openspec/README.md)
- [安全审查报告](technical/security_best_practices_report.md)
