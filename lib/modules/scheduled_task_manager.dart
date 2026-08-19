// lib/modules/scheduled_task_manager.dart v1.7.0
// 定时任务模块 barrel 导出：聚合三个独立服务类，保持既有 import 路径兼容。
//
// - `ScheduledTaskService`  任务 CRUD 与执行历史（见 scheduled_task_service.dart）
// - `TaskSchedulerService`  触发校验与调度器（见 task_scheduler_service.dart）
// - `TaskTemplateService`   内置/自定义模板（见 task_template_service.dart）
export 'scheduled_task_service.dart';
export 'task_scheduler_service.dart';
export 'task_template_service.dart';
