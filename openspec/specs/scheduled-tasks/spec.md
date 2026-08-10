# Scheduled Tasks 规范

**feature**: scheduled-tasks
**原型屏幕**: `screen-scheduled-tasks`
**Flutter 文件**: 模块 `lib/modules/scheduled_task_manager.dart`（`ScheduledTaskService`、`TaskSchedulerService`、`TaskTemplateService`）；Screen `lib/screens/scheduled_task_screen.dart`（**待补建**）；当前 UI 复用 `lib/screens/maintenance_task_screen.dart` 中的「计划任务」Tab 承载
**依赖**: `design_system.md` §2、`component_library.md` §3（TaskCard/TriggerConfigForm/ExecutionHistoryRow）、`interaction_standards.md` §1/§3

## Requirements

### Requirement: 任务生命周期管理
系统应支持计划任务的增删改查与执行/暂停/恢复。

#### Scenario: CRUD
- **Given** 用户在计划任务页
- **When** 调用 `getTasks()` / `getTaskDetail(id)` / `createTask(req)` / `updateTask(...)` / `deleteTask(id)`
- **Then** 列表与详情正确同步；删除走二次确认

#### Scenario: 执行控制
- **Given** 用户执行/暂停/恢复任务
- **When** 调用 `executeTask(id)` / `pauseTask(id)` / `resumeTask(id)`
- **Then** 状态经 `TaskStatus` 更新，并写入执行历史；危险操作入审计日志

### Requirement: 触发器校验与下次运行时间
创建/编辑触发配置必须校验合法性并预估下次运行。

#### Scenario: 触发校验
- **Given** 用户配置触发条件
- **When** 调用 `TaskSchedulerService.validateTrigger(config)` / `getTriggerTypes()`
- **Then** 非法触发被拦截并提示；合法时 `calculateNextRunTime(config)` 显示下次运行时间

### Requirement: 执行历史只读
任务执行历史应以只读方式展示。

#### Scenario: 历史查看
- **Given** 用户查看某任务历史
- **When** 调用 `getTaskExecutionHistory(taskId, ...)`
- **Then** 以 `ExecutionHistoryRow` 只读展示（时间/结果/耗时），不可编辑

### Requirement: 模板支持
系统应提供内置与自定义任务模板。

#### Scenario: 模板使用
- **Given** 用户从模板创建任务
- **When** 调用 `TaskTemplateService.getBuiltinTemplates()` / `getCustomTemplates()` / `createTemplate(...)` / `deleteTemplate(id)`
- **Then** 模板列表渲染 `TaskTemplatePicker`，选择后填充 `ScheduledTaskCreateRequest`
