// lib/utils/task_scheduler_utils.dart v1.6.1
// 定时任务触发配置校验与下次运行时间计算的纯函数模块。
// 从 scheduled_task_manager.dart 的 TaskSchedulerService 中抽离。
import '../models/scheduled_task_models.dart';

// 校验触发配置是否合法
bool validateTriggerConfig(TriggerConfig config) {
  switch (config.type) {
    case TriggerType.oneTime:
      return config.parameters.containsKey('date') &&
          (config.parameters.containsKey('hour') &&
                  config.parameters.containsKey('minute') ||
              config.parameters.containsKey('timeOfDay'));
    case TriggerType.daily:
      return config.parameters.containsKey('hour') &&
              config.parameters.containsKey('minute') ||
          config.parameters.containsKey('timeOfDay');
    case TriggerType.weekly:
      return (config.parameters.containsKey('hour') &&
                  config.parameters.containsKey('minute') ||
              config.parameters.containsKey('timeOfWeek')) &&
          config.parameters.containsKey('dayOfWeek');
    case TriggerType.monthly:
      return config.parameters.containsKey('dayOfMonth') &&
          (config.parameters.containsKey('hour') &&
                  config.parameters.containsKey('minute') ||
              config.parameters.containsKey('timeOfDay'));
    case TriggerType.interval:
      return config.parameters.containsKey('intervalMinutes') &&
          (config.parameters['intervalMinutes'] as int) > 0;
    case TriggerType.systemStartup:
    case TriggerType.userLogin:
    case TriggerType.fileChange:
    case TriggerType.cpuUsage:
    case TriggerType.memoryUsage:
    case TriggerType.diskSpace:
      return true;
  }
}

// 计算下一次运行时间
DateTime? calculateNextRun(TriggerConfig config) {
  final now = DateTime.now();
  switch (config.type) {
    case TriggerType.oneTime:
      final dateStr = config.parameters['date'] as String?;
      final hour = config.parameters['hour'] as int? ?? 9;
      final minute = config.parameters['minute'] as int? ?? 0;
      if (dateStr != null) {
        final date = DateTime.parse(dateStr);
        return DateTime(date.year, date.month, date.day, hour, minute);
      }
      return null;
    case TriggerType.daily:
      final hour = config.parameters['hour'] as int? ?? 9;
      final minute = config.parameters['minute'] as int? ?? 0;
      final interval = config.parameters['interval'] as int? ?? 1;
      var nextRun = DateTime(now.year, now.month, now.day, hour, minute);
      if (nextRun.isBefore(now) || nextRun.isAtSameMomentAs(now)) {
        nextRun = nextRun.add(Duration(days: interval));
      }
      return nextRun;
    case TriggerType.weekly:
      final hour = config.parameters['hour'] as int? ?? 9;
      final minute = config.parameters['minute'] as int? ?? 0;
      final dayOfWeek = config.parameters['dayOfWeek'] as int? ?? 1;
      var nextRun = _getNextWeeklyRun(now, dayOfWeek, hour, minute);
      if (nextRun.isBefore(now)) {
        nextRun = nextRun.add(const Duration(days: 7));
      }
      return nextRun;
    case TriggerType.monthly:
      final hour = config.parameters['hour'] as int? ?? 9;
      final minute = config.parameters['minute'] as int? ?? 0;
      final dayOfMonth = config.parameters['dayOfMonth'] as int? ?? 1;
      var nextRun = DateTime(now.year, now.month, dayOfMonth, hour, minute);
      if (nextRun.isBefore(now) || now.day >= dayOfMonth) {
        nextRun = DateTime(now.year, now.month + 1, dayOfMonth, hour, minute);
      }
      return nextRun;
    case TriggerType.interval:
      final minutes = config.parameters['intervalMinutes'] as int? ?? 60;
      return now.add(Duration(minutes: minutes));
    case TriggerType.systemStartup:
      return null;
    case TriggerType.userLogin:
      return null;
    case TriggerType.fileChange:
      return null;
    case TriggerType.cpuUsage:
      return null;
    case TriggerType.memoryUsage:
      return null;
    case TriggerType.diskSpace:
      return null;
  }
}

// 计算本周/下周指定星期几的首次运行时间
DateTime _getNextWeeklyRun(
    DateTime now, int targetDayOfWeek, int hour, int minute) {
  final currentDayOfWeek = now.weekday;
  var daysUntilTarget = targetDayOfWeek - currentDayOfWeek;
  if (daysUntilTarget < 0) {
    daysUntilTarget += 7;
  }
  return now
      .add(Duration(days: daysUntilTarget))
      .copyWith(hour: hour, minute: minute, second: 0);
}
