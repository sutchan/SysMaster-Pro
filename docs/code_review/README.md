# 代码审查体系（Code Review System）

SysMaster-Pro 的代码质量保障机制。把「代码质量参差」转为 **可预期、可度量、可回溯** 的常态化审查。

## 文档地图

| 文件 | 作用 | 受众 |
|------|------|------|
| [`standard.md`](standard.md) | **审查标准**：按优先级 🔴🟡💭 列出审查要点，锚定本仓库真实约定（Provider、设计令牌、SEC-001~010、l10n） | 评审者 / 作者 |
| [`process.md`](process.md) | **审查流程**：角色、触发、5 步流程、CI 门禁、合并规则、分歧处理、质量闭环、落地路线图 | 团队 / 负责人 |
| [`checklist.md`](checklist.md) | **速查清单**：单页勾选表，评审前过一遍 | 评审者（打印友好） |
| [`../analysis_options.yaml`](../analysis_options.yaml) | **自动门禁**：strict 类型检查 + 关键规则升级为 error（ratchet 启用） | CI / 作者 |
| [`../.github/PULL_REQUEST_TEMPLATE.md`](../.github/PULL_REQUEST_TEMPLATE.md) | **PR 模板**：作者自查清单已接入上述标准 | 作者 |
| [`../.github/workflows/build.yml`](../.github/workflows/build.yml) | **CI**：`flutter analyze` + `flutter test` + Windows 构建 | 机器人 |

## 如何使用

1. **作者**：提交前按 PR 模板自查 → 跑 `flutter analyze` 与 `flutter test` → 开 PR。
2. **评审者**：打开 [`checklist.md`](checklist.md) 逐项核对，引用 [`standard.md`](standard.md) 给 🔴🟡💭 意见。
3. **批准者**：确认 🔴 全 resolved、CI 绿、安全评审到位后合并。

## 与既有体系的关系

- [`../CONTRIBUTING.md`](../CONTRIBUTING.md)：命名 / 提交 / 分支规范（本体系在其上叠加审查门禁）。
- [`../openspec/README.md`](../openspec/README.md)：需求以「原型屏 ↔ 模块 API ↔ Screen ↔ spec」对齐，评审时可回溯需求来源。
- `lib/theme/sysmaster_theme.dart` + `lib/widgets/`：设计令牌与 `Sys*` 组件库（标准 §2 强制项）。

## 状态

- v1.0（2026-08-25）：标准、流程、速查、自动门禁、PR 模板一次性落地。
- 下一步：M1 清理 `analysis_options.yaml` 存量告警；M2 起补关键路径单测与覆盖率门禁（详见 `process.md` §4/§8）。
