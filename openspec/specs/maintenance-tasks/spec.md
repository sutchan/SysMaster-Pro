# Maintenance Tasks 规范

**feature**: maintenance-tasks
**原型屏幕**: `screen-maintenance`
**Flutter 文件**: 模块 `lib/modules/maintenance_task_manager.dart`（`MaintenanceTaskManager`）、`maintenance_result.dart`（`MaintenanceResultManager`）；Screen `lib/screens/maintenance_task_screen.dart`（模板/任务主界面）+ `lib/screens/maintenance_result_screen.dart`（结果页）
**依赖**: `design_system.md` §2、`component_library.md` §3（MaintenanceTemplateCard/RunResultSummary/OptimizationSuggestionList）、`interaction_standards.md` §1

## Requirements

### Requirement: 维护模板管理
系统应提供内置与自定义维护模板。

#### Scenario: 模板列举
- **Given** 维护页打开
- **When** 调用 `getBuiltinTemplates()` / `getCustomTemplates()`
- **Then** 以 `MaintenanceTemplateCard` 网格展示

#### Scenario: 模板增删
- **Given** 用户创建/删除自定义模板
- **When** 调用 `createTemplate(...)` / `deleteTemplate(id)`
- **Then** 列表同步；删除走二次确认

### Requirement: 执行与结果持久化
维护任务执行后结果应被保存并摘要展示。

#### Scenario: 保存结果
- **Given** 某维护任务执行完成
- **When** 调用 `saveResult(MaintenanceResult)`
- **Then** 结果持久化，状态/任务状态以 `MaintenanceStatus`/`TaskStatus` 着色（≤3 强语义色）

#### Scenario: 结果摘要
- **Given** 用户在结果页查看
- **When** 渲染执行摘要
- **Then** 以 `RunResultSummary` 展示成功/失败项与耗时

### Requirement: 报告导出
系统应支持将维护结果导出为多格式报告。

#### Scenario: 导出报告
- **Given** 用户导出报告
- **When** 调用 `exportReport(...)`（内部 `_generatePdf/Csv/JsonReport`）
- **Then** 生成 PDF/CSV/JSON；目标路径经扩展名白名单校验（SEC-007），位于系统目录时提示改用文档目录

### Requirement: 优化建议
系统应基于维护结果给出后续优化建议。

#### Scenario: 建议列表
- **Given** 维护完成
- **When** 调用 `getOptimizationSuggestions(...)`
- **Then** 以 `OptimizationSuggestionList` 展示可操作建议
