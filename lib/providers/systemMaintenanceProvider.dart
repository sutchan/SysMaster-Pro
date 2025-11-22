/// 文件名: systemMaintenanceProvider.dart
import 'package:flutter/material.dart';
import '../config/appConfig.dart';
import '../modules/systemCleanupWeb.dart';

/// 维护任务类型枚举
enum MaintenanceTaskType {
  /// 系统文件检查
  systemFileCheck,

  /// 磁盘碎片整理
  diskDefragmentation,

  /// 系统文件清理
  systemFileCleanup,

  /// 系统服务优化
  serviceOptimization,

  /// 注册表清理
  registryCleanup,

  /// 启动项优化
  startupOptimization,

  /// 系统缓存清理
  systemCacheCleanup,

  /// 恶意软件扫描
  malwareScan,
}

/// 维护任务状态枚举
enum MaintenanceTaskStatus {
  /// 待处理
  pending,

  /// 进行中
  inProgress,

  /// 已完成
  completed,

  /// 失败
  failed,

  /// 已跳过
  skipped,
}

/// 维护任务结果类
class MaintenanceTaskResult {
  /// 任务类型
  final MaintenanceTaskType type;

  /// 任务状态
  final MaintenanceTaskStatus status;

  /// 任务进度
  final int progress;

  /// 清理大小(字节)
  final int cleanedSize;

  /// 错误信息
  final String? errorMessage;

  /// 持续时间(毫秒)
  final int durationMs;

  /// 构造函数
  const MaintenanceTaskResult({
    required this.type,
    this.status = MaintenanceTaskStatus.pending,
    this.progress = 0,
    this.cleanedSize = 0,
    this.errorMessage,
    this.durationMs = 0,
  });

  /// 从现有MaintenanceTaskResult创建新实例，可选择性覆盖属性
  MaintenanceTaskResult copyWith({
    MaintenanceTaskType? type,
    MaintenanceTaskStatus? status,
    int? progress,
    int? cleanedSize,
    String? errorMessage,
    int? durationMs,
  }) {
    return MaintenanceTaskResult(
      type: type ?? this.type,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      cleanedSize: cleanedSize ?? this.cleanedSize,
      errorMessage: errorMessage ?? this.errorMessage,
      durationMs: durationMs ?? this.durationMs,
    );
  }
}

/// 系统维护状态类
class SystemMaintenanceState {
  /// 是否正在进行维护
  final bool isRunning;

  /// 当前执行的任务
  final MaintenanceTaskType? currentTask;

  /// 任务结果列表
  final List<MaintenanceTaskResult> taskResults;

  /// 总体进度
  final int overallProgress;

  /// 是否启用自动维护
  final bool autoMaintenanceEnabled;

  /// 自动维护清理频率
  final CleanupTaskFrequency maintenanceFrequency;

  /// 上次维护时间
  final DateTime? lastMaintenanceTime;

  /// 总共清理的大小(字节)
  final int totalCleanedSize;

  /// 构造函数
  const SystemMaintenanceState({
    this.isRunning = false,
    this.currentTask = null,
    this.taskResults = const [],
    this.overallProgress = 0,
    this.autoMaintenanceEnabled = false,
    this.maintenanceFrequency = CleanupTaskFrequency.weekly,
    this.lastMaintenanceTime = null,
    this.totalCleanedSize = 0,
  });

  /// 从现有SystemMaintenanceState创建新实例，可选择性覆盖属性
  SystemMaintenanceState copyWith({
    bool? isRunning,
    MaintenanceTaskType? currentTask,
    List<MaintenanceTaskResult>? taskResults,
    int? overallProgress,
    bool? autoMaintenanceEnabled,
    CleanupTaskFrequency? maintenanceFrequency,
    DateTime? lastMaintenanceTime,
    int? totalCleanedSize,
  }) {
    return SystemMaintenanceState(
      isRunning: isRunning ?? this.isRunning,
      currentTask: currentTask ?? this.currentTask,
      taskResults: taskResults ?? this.taskResults,
      overallProgress: overallProgress ?? this.overallProgress,
      autoMaintenanceEnabled:
          autoMaintenanceEnabled ?? this.autoMaintenanceEnabled,
      maintenanceFrequency: maintenanceFrequency ?? this.maintenanceFrequency,
      lastMaintenanceTime: lastMaintenanceTime ?? this.lastMaintenanceTime,
      totalCleanedSize: totalCleanedSize ?? this.totalCleanedSize,
    );
  }
}

/// 系统维护提供者类，用于管理系统维护任务
class SystemMaintenanceProvider extends ChangeNotifier {
  /// 当前状态
  SystemMaintenanceState state = const SystemMaintenanceState(
    autoMaintenanceEnabled: false,
    maintenanceFrequency: CleanupTaskFrequency.weekly,
    lastMaintenanceTime: null,
  );

  /// 构造函数
  SystemMaintenanceProvider() {
    _initTaskResults();
  }

  /// 初始化任务结果列表
  void _initTaskResults() {
    final tasks = getAllMaintenanceTasks();
    final initialResults =
        tasks.map((task) => MaintenanceTaskResult(type: task)).toList();
    _updateState(state.copyWith(taskResults: initialResults));
  }

  /// 更新状态
  void _updateState(SystemMaintenanceState newState) {
    state = newState;
    notifyListeners();
  }

  /// 更新自动维护配置
  void updateAutoMaintenanceConfig({
    required bool enabled,
    required CleanupTaskFrequency frequency,
  }) {
    _updateState(state.copyWith(
      autoMaintenanceEnabled: enabled,
      maintenanceFrequency: frequency,
    ));
  }

  /// 开始维护任务
  Future<void> startMaintenance(List<MaintenanceTaskType> tasks) async {
    if (state.isRunning) return;

    // 初始化任务结果列表
    final List<MaintenanceTaskResult> initialResults =
        tasks.map((task) => MaintenanceTaskResult(type: task)).toList();

    // 更新状态为运行中
    _updateState(state.copyWith(
      isRunning: true,
      taskResults: initialResults,
      overallProgress: 0,
      totalCleanedSize: 0,
    ));

    try {
      // 遍历执行每个任务
      for (int i = 0; i < tasks.length; i++) {
        final task = tasks[i];
        _updateCurrentTask(task);

        // 更新任务进度
        for (int progress = 0; progress <= 100; progress += 20) {
          _updateTaskProgress(task, progress);
          // 模拟任务执行延迟
          await Future.delayed(const Duration(milliseconds: 100));
        }

        // 完成当前任务
        _completeTask(task, cleanedSize: 1024 * 1024 * (i + 1)); // 模拟清理大小
        // 计算总体进度
        final newOverallProgress = ((i + 1) / tasks.length * 100).round();
        _updateState(state.copyWith(overallProgress: newOverallProgress));
      }

      // 完成所有维护任务
      _updateState(state.copyWith(
        isRunning: false,
        currentTask: null,
        lastMaintenanceTime: DateTime.now(),
      ));
    } catch (error) {
      // 处理执行错误
      if (state.currentTask != null) {
        _failTask(state.currentTask!, errorMessage: error.toString());
      }
      _updateState(state.copyWith(
        isRunning: false,
        currentTask: null,
      ));
    }
  }

  /// 取消维护任务
  void cancelMaintenance() {
    if (state.currentTask != null) {
      _skipTask(state.currentTask!);
    }
    _updateState(state.copyWith(
      isRunning: false,
      currentTask: null,
    ));
  }

  /// 更新当前执行的任务
  void _updateCurrentTask(MaintenanceTaskType task) {
    _updateState(state.copyWith(currentTask: task));
  }

  /// 更新任务进度
  void _updateTaskProgress(MaintenanceTaskType task, int progress) {
    final updatedResults = state.taskResults.map((result) {
      if (result.type == task) {
        return result.copyWith(
          progress: progress,
          status: progress == 0
              ? MaintenanceTaskStatus.pending
              : MaintenanceTaskStatus.inProgress,
        );
      }
      return result;
    }).toList();

    _updateState(state.copyWith(taskResults: updatedResults));
  }

  /// 完成任务
  void _completeTask(MaintenanceTaskType task, {required int cleanedSize}) {
    final updatedResults = state.taskResults.map((result) {
      if (result.type == task) {
        return result.copyWith(
          status: MaintenanceTaskStatus.completed,
          progress: 100,
          cleanedSize: cleanedSize,
        );
      }
      return result;
    }).toList();

    // 计算总清理大小
    final totalCleanedSize =
        updatedResults.fold<int>(0, (sum, result) => sum + result.cleanedSize);

    _updateState(state.copyWith(
      taskResults: updatedResults,
      totalCleanedSize: totalCleanedSize,
    ));
  }

  /// 任务执行失败
  void _failTask(MaintenanceTaskType task, {required String errorMessage}) {
    final updatedResults = state.taskResults.map((result) {
      if (result.type == task) {
        return result.copyWith(
          status: MaintenanceTaskStatus.failed,
          errorMessage: errorMessage,
        );
      }
      return result;
    }).toList();

    _updateState(state.copyWith(taskResults: updatedResults));
  }

  /// 跳过任务
  void _skipTask(MaintenanceTaskType task) {
    final updatedResults = state.taskResults.map((result) {
      if (result.type == task) {
        return result.copyWith(
          status: MaintenanceTaskStatus.skipped,
        );
      }
      return result;
    }).toList();

    _updateState(state.copyWith(taskResults: updatedResults));
  }

  /// 重置维护状态
  void resetMaintenanceState() {
    _updateState(const SystemMaintenanceState(
      autoMaintenanceEnabled: false,
      maintenanceFrequency: CleanupTaskFrequency.weekly,
      lastMaintenanceTime: null,
    ));
  }

  /// 检查是否应该运行自动维护
  bool shouldRunAutoMaintenance() {
    if (!state.autoMaintenanceEnabled || state.lastMaintenanceTime == null) {
      return false;
    }

    final now = DateTime.now();
    final lastMaintenance = state.lastMaintenanceTime!;
    final difference = now.difference(lastMaintenance);

    switch (state.maintenanceFrequency) {
      case CleanupTaskFrequency.daily:
        return difference.inDays >= 1;
      case CleanupTaskFrequency.weekly:
        return difference.inDays >= 7;
      case CleanupTaskFrequency.monthly:
        return difference.inDays >= 30;
      case CleanupTaskFrequency.never:
      default:
        return false;
    }
  }

  /// 获取任务显示名称
  String getTaskDisplayName(MaintenanceTaskType type) {
    switch (type) {
      case MaintenanceTaskType.systemFileCheck:
        return '系统文件检查';
      case MaintenanceTaskType.diskDefragmentation:
        return '磁盘碎片整理';
      case MaintenanceTaskType.systemFileCleanup:
        return '系统文件清理';
      case MaintenanceTaskType.serviceOptimization:
        return '系统服务优化';
      case MaintenanceTaskType.registryCleanup:
        return '注册表清理';
      case MaintenanceTaskType.startupOptimization:
        return '启动项优化';
      case MaintenanceTaskType.systemCacheCleanup:
        return '系统缓存清理';
      case MaintenanceTaskType.malwareScan:
        return '恶意软件扫描';
      default:
        return '未知任务';
    }
  }

  /// 获取任务图标
  IconData getTaskIcon(MaintenanceTaskType type) {
    switch (type) {
      case MaintenanceTaskType.systemFileCheck:
        return Icons.system_update;
      case MaintenanceTaskType.diskDefragmentation:
        return Icons.storage;
      case MaintenanceTaskType.systemFileCleanup:
        return Icons.cleaning_services;
      case MaintenanceTaskType.serviceOptimization:
        return Icons.tune;
      case MaintenanceTaskType.registryCleanup:
        return Icons.settings_system_daydream;
      case MaintenanceTaskType.startupOptimization:
        return Icons.start;
      case MaintenanceTaskType.systemCacheCleanup:
        return Icons.cloud_off;
      case MaintenanceTaskType.malwareScan:
        return Icons.security;
      default:
        return Icons.help;
    }
  }

  /// 获取所有维护任务列表
  List<MaintenanceTaskType> getAllMaintenanceTasks() {
    return [
      MaintenanceTaskType.systemFileCheck,
      MaintenanceTaskType.diskDefragmentation,
      MaintenanceTaskType.systemFileCleanup,
      MaintenanceTaskType.serviceOptimization,
      MaintenanceTaskType.registryCleanup,
      MaintenanceTaskType.startupOptimization,
      MaintenanceTaskType.systemCacheCleanup,
      MaintenanceTaskType.malwareScan,
    ];
  }

  /// 获取任务状态文本
  String getTaskStatusText(MaintenanceTaskStatus status) {
    switch (status) {
      case MaintenanceTaskStatus.pending:
        return '待处理';
      case MaintenanceTaskStatus.inProgress:
        return '进行中';
      case MaintenanceTaskStatus.completed:
        return '已完成';
      case MaintenanceTaskStatus.failed:
        return '执行失败';
      case MaintenanceTaskStatus.skipped:
        return '已跳过';
      default:
        return '未知状态';
    }
  }

  /// 获取任务状态颜色
  Color getTaskStatusColor(MaintenanceTaskStatus status) {
    switch (status) {
      case MaintenanceTaskStatus.pending:
        return Colors.grey;
      case MaintenanceTaskStatus.inProgress:
        return Colors.blue;
      case MaintenanceTaskStatus.completed:
        return Colors.green;
      case MaintenanceTaskStatus.failed:
        return Colors.red;
      case MaintenanceTaskStatus.skipped:
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}

