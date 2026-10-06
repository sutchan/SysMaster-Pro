# 代码审查体系（Code Review System）

SysMaster-Pro 的代码质量保障机制。把「代码质量参差」转为 **可预期、可度量、可回溯** 的常态化审查。

## 文档地图

| 文件 | 作用 | 受众 |
|------|------|------|
| [`code-review-2026-10-05.md`](code-review-2026-10-05.md) | **最新审查报告**（v1.8.155）：全量代码审查 + 安全性审查，15 项问题（严重 2 / 重要 7 / 一般 6），含实跑验证输出 | 全体 |
| [`ci-cd-workflow-audit-2026-10-05.md`](ci-cd-workflow-audit-2026-10-05.md) | CI/CD 工作流专项审查（v1.8.154）：`ci-cd.md` 落后 16 个版本，含 P0 修复 | 维护者 |
| [`quality-audit-2026-09-14.md`](quality-audit-2026-09-14.md) | 质量体检报告（v1.8.137）：4 条 AI 子代理审查线结论复核，**大部分为虚构** | 评审者 |
| [`encoding-audit-2026-08-26.md`](encoding-audit-2026-08-26.md) | 全仓库编码审计（UTF-8 / CRLF 混用） | 维护者 |
| [`duplicate-type-detection-test-plan.md`](duplicate-type-detection-test-plan.md) | 跨文件重复顶层类型检测方案与测试计划 | 维护者 |
| [`standard.md`](standard.md) | **审查标准**：按优先级 🔴🟡💭 列出审查要点，锚定本仓库真实约定（Provider、设计令牌、SEC-001~010、l10n） | 评审者 / 作者 |
| [`process.md`](process.md) | **审查流程**：角色、触发、5 步流程、CI 门禁、合并规则、分歧处理、质量闭环、落地路线图 | 团队 / 负责人 |
| [`checklist.md`](checklist.md) | **速查清单**：单页勾选表，评审前过一遍 | 评审者（打印友好） |
| [`../analysis_options.yaml`](../analysis_options.yaml) | **自动门禁**：strict 类型检查 + 关键规则升级为 error（ratchet 启用） | CI / 作者 |
| [`../.github/PULL_REQUEST_TEMPLATE.md`](../.github/PULL_REQUEST_TEMPLATE.md) | **PR 模板**：作者自查清单已接入上述标准 | 作者 |
| [`../.github/workflows/build.yml`](../.github/workflows/build.yml) | **CI**：`flutter analyze` + `flutter test` + Windows 构建 | 机器人 |

## ⚠️ 审查工具的适用边界（务必先读）

**`code-reviewer` skill 的自动脚本不能用于本项目的 Dart 代码。** 2026-10-05 实测：

- 脚本只扫描到 19 个 JS 文件（`prototype/` 与 `site/`），**完全未覆盖 `lib/` 的 49 个 Dart 文件**；
- 而当日审查发现的**全部真实缺陷都在 Dart 侧**（PowerShell 转义失效、分隔符冲突、build 期间改State、`firstWhere` 越界、虚假剪贴板提示等）；
- 脚本输出的 3 条"严重问题"（"硬编码敏感信息"实为 localStorage 键名、"SQL 注入"实为静态 mock 的 `innerHTML` 拼接）经复核**全为误报**。

**结论**：Dart 代码必须人工审查；自动脚本的结论即便附"路径:行号"证据，也须独立复核后方可据以改码。


## 如何使用

1. **作者**：提交前按 PR 模板自查 → 跑 `flutter analyze` 与 `flutter test` → 开 PR。
2. **评审者**：打开 [`checklist.md`](checklist.md) 逐项核对，引用 [`standard.md`](standard.md) 给 🔴🟡💭 意见。
3. **批准者**：确认 🔴 全 resolved、CI 绿、安全评审到位后合并。

## 与既有体系的关系

- [`../CONTRIBUTING.md`](../CONTRIBUTING.md)：命名 / 提交 / 分支规范（本体系在其上叠加审查门禁）。
- [`../openspec/README.md`](../openspec/README.md)：需求以「原型屏 ↔ 模块 API ↔ Screen ↔ spec」对齐，评审时可回溯需求来源。
- `lib/theme/sysmaster_theme.dart` + `lib/widgets/`：设计令牌与 `Sys*` 组件库（标准 §2 强制项）。

## 状态

- v1.2（2026-10-05）：新增 `code-review-2026-10-05.md` 全量审查 + 安全审查报告（15 项问题 / 14 项修复）；补入工具适用边界警告。
- v1.1（2026-09-14）：`quality-audit-2026-09-14.md` 质量体检。
- v1.0（2026-08-25）：标准、流程、速查、自动门禁、PR 模板一次性落地。
- 下一步：M1 清理 `analysis_options.yaml` 存量告警；M2 起补关键路径单测与覆盖率门禁（详见 `process.md` §4/§8）。**平台调用层的失败可见性治理（`docs/tasks.md` T-19）为本仓库当前最高优先技术债。**
