// lib/modules/task_scheduler_service.dart v1.7.0
import 'dart:async';
import '../models/scheduled_task_models.dart';
import '../utils/task_scheduler_utils.dart';

// 任务调度服务
class TaskSchedulerService {
  bool _isRunning = false;
  Timer? _schedulerTimer;

  Future<List<TriggerType>> getTriggerTypes() async {
    return TriggerType.values;
  }

  // 校验触发配置是否合法
  Future<bool> validateTrigger(TriggerConfig config) async {
    return validateTriggerConfig(config);
  }

  // 计算下一次运行时间（纯函数逻辑见 task_scheduler_utils.dart）
  Future<DateTime?> calculateNextRunTime(TriggerConfig config) async {
    return calculateNextRun(config);
  }

  Future<bool> startScheduler() async {
    if (_isRunning) return true;
    _isRunning = true;
    _schedulerTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      _checkScheduledTasks();
    });
    return true;
  }

  Future<bool> stopScheduler() async {
    _isRunning = false;
    _schedulerTimer?.cancel();
    _schedulerTimer = null;
    return true;
  }

  // 通用的资源释放方法
  Future<void> dispose() async {
    await stopScheduler();
  }

  void _checkScheduledTasks() {
    if (!_isRunning) return;
  }
}
