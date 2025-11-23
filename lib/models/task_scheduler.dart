/// 文件名: task_scheduler.dart
/// 版本号: 1.0.4
/// 更新日期: 2025-06-17
/// 描述: 任务调度模型，定义任务状态、优先级和任务管理相关数据结构

/// 任务状态枚举
enum TaskStatus {
  /// 等待执行
  pending,
  
  /// 正在执行
  running,
  
  /// 执行完成
  completed,
  
  /// 执行失败
  failed,
  
  /// 已取消
  cancelled,
  
  /// 已暂停
  paused,
  
  /// 已跳过
  skipped
}

/// 任务优先级枚举
enum TaskPriority {
  /// 低优先级
  low,
  
  /// 普通优先级
  normal,
  
  /// 高优先级
  high,
  
  /// 紧急优先级
  urgent
}

/// 任务类
class Task {
  /// 任务ID
  final String id;
  
  /// 任务名称
  final String name;
  
  /// 任务描述
  final String? description;
  
  /// 任务状态
  final TaskStatus status;
  
  /// 任务优先级
  final TaskPriority priority;
  
  /// 创建时间
  final DateTime createdAt;
  
  /// 开始执行时间
  final DateTime? startedAt;
  
  /// 完成时间
  final DateTime? completedAt;
  
  /// 任务进度（0-100）
  final int progress;
  
  /// 错误信息
  final String? errorMessage;
  
  /// 任务参数
  final Map<String, dynamic>? parameters;
  
  /// 任务结果
  final Map<String, dynamic>? result;

  /// 构造函数
  const Task({
    required this.id,
    required this.name,
    this.description,
    this.status = TaskStatus.pending,
    this.priority = TaskPriority.normal,
    required this.createdAt,
    this.startedAt,
    this.completedAt,
    this.progress = 0,
    this.errorMessage,
    this.parameters,
    this.result,
  });

  /// 从JSON创建任务实例
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      status: TaskStatus.values.firstWhere(
        (e) => e.toString() == 'TaskStatus.${json['status']}',
        orElse: () => TaskStatus.pending,
      ),
      priority: TaskPriority.values.firstWhere(
        (e) => e.toString() == 'TaskPriority.${json['priority']}',
        orElse: () => TaskPriority.normal,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      startedAt: json['startedAt'] != null 
          ? DateTime.parse(json['startedAt'] as String) 
          : null,
      completedAt: json['completedAt'] != null 
          ? DateTime.parse(json['completedAt'] as String) 
          : null,
      progress: json['progress'] as int? ?? 0,
      errorMessage: json['errorMessage'] as String?,
      parameters: json['parameters'] as Map<String, dynamic>?,
      result: json['result'] as Map<String, dynamic>?,
    );
  }

  /// 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'status': status.toString().split('.').last,
      'priority': priority.toString().split('.').last,
      'createdAt': createdAt.toIso8601String(),
      'startedAt': startedAt?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'progress': progress,
      'errorMessage': errorMessage,
      'parameters': parameters,
      'result': result,
    };
  }

  /// 复制并修改部分属性
  Task copyWith({
    String? id,
    String? name,
    String? description,
    TaskStatus? status,
    TaskPriority? priority,
    DateTime? createdAt,
    DateTime? startedAt,
    DateTime? completedAt,
    int? progress,
    String? errorMessage,
    Map<String, dynamic>? parameters,
    Map<String, dynamic>? result,
  }) {
    return Task(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      progress: progress ?? this.progress,
      errorMessage: errorMessage ?? this.errorMessage,
      parameters: parameters ?? this.parameters,
      result: result ?? this.result,
    );
  }

  /// 获取任务执行时长
  Duration? get executionDuration {
    if (startedAt == null) return null;
    final endTime = completedAt ?? DateTime.now();
    return endTime.difference(startedAt!);
  }

  /// 任务是否已完成（成功、失败、取消或跳过）
  bool get isFinished {
    return status == TaskStatus.completed ||
           status == TaskStatus.failed ||
           status == TaskStatus.cancelled ||
           status == TaskStatus.skipped;
  }

  /// 任务是否正在运行
  bool get isRunning => status == TaskStatus.running;

  /// 任务是否等待执行
  bool get isPending => status == TaskStatus.pending;

  /// 任务是否已暂停
  bool get isPaused => status == TaskStatus.paused;

  @override
  String toString() {
    return 'Task(id: $id, name: $name, status: $status, progress: $progress%)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Task && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

/// 任务调度器类
class TaskScheduler {
  /// 任务列表
  final List<Task> _tasks = [];

  /// 获取所有任务
  List<Task> get tasks => List.unmodifiable(_tasks);

  /// 添加任务
  void addTask(Task task) {
    _tasks.add(task);
    _tasks.sort((a, b) => _comparePriority(a.priority, b.priority));
  }

  /// 获取指定状态的任务
  List<Task> getTasksByStatus(TaskStatus status) {
    return _tasks.where((task) => task.status == status).toList();
  }

  /// 获取待执行的任务
  List<Task> get pendingTasks => getTasksByStatus(TaskStatus.pending);

  /// 获取正在运行的任务
  List<Task> get runningTasks => getTasksByStatus(TaskStatus.running);

  /// 获取已完成的任务
  List<Task> get completedTasks => getTasksByStatus(TaskStatus.completed);

  /// 获取失败的任务
  List<Task> get failedTasks => getTasksByStatus(TaskStatus.failed);

  /// 根据ID获取任务
  Task? getTaskById(String id) {
    try {
      return _tasks.firstWhere((task) => task.id == id);
    } catch (e) {
      return null;
    }
  }

  /// 更新任务状态
  bool updateTaskStatus(String taskId, TaskStatus newStatus, {String? errorMessage}) {
    final task = getTaskById(taskId);
    if (task == null) return false;

    final index = _tasks.indexOf(task);
    final now = DateTime.now();

    Task updatedTask;
    if (newStatus == TaskStatus.running && task.status != TaskStatus.running) {
      updatedTask = task.copyWith(
        status: newStatus,
        startedAt: now,
        errorMessage: errorMessage,
      );
    } else if (task.isFinished) {
      // 任务已结束，不再更新
      return false;
    } else if (newStatus == TaskStatus.completed || 
               newStatus == TaskStatus.failed || 
               newStatus == TaskStatus.cancelled ||
               newStatus == TaskStatus.skipped) {
      updatedTask = task.copyWith(
        status: newStatus,
        completedAt: now,
        errorMessage: errorMessage,
      );
    } else {
      updatedTask = task.copyWith(
        status: newStatus,
        errorMessage: errorMessage,
      );
    }

    _tasks[index] = updatedTask;
    return true;
  }

  /// 更新任务进度
  bool updateTaskProgress(String taskId, int progress) {
    final task = getTaskById(taskId);
    if (task == null || task.isFinished) return false;

    final index = _tasks.indexOf(task);
    final updatedTask = task.copyWith(progress: progress);
    _tasks[index] = updatedTask;
    return true;
  }

  /// 更新任务结果
  bool updateTaskResult(String taskId, Map<String, dynamic> result) {
    final task = getTaskById(taskId);
    if (task == null || task.isFinished) return false;

    final index = _tasks.indexOf(task);
    final updatedTask = task.copyWith(result: result);
    _tasks[index] = updatedTask;
    return true;
  }

  /// 取消任务
  bool cancelTask(String taskId) {
    return updateTaskStatus(taskId, TaskStatus.cancelled);
  }

  /// 暂停任务
  bool pauseTask(String taskId) {
    return updateTaskStatus(taskId, TaskStatus.paused);
  }

  /// 恢复任务
  bool resumeTask(String taskId) {
    return updateTaskStatus(taskId, TaskStatus.pending);
  }

  /// 删除任务
  bool removeTask(String taskId) {
    final task = getTaskById(taskId);
    if (task == null) return false;

    if (task.isRunning) {
      // 正在运行的任务不能删除
      return false;
    }

    _tasks.remove(task);
    return true;
  }

  /// 清除已完成的任务
  void clearCompletedTasks() {
    _tasks.removeWhere((task) => task.isFinished);
  }

  /// 清除所有任务
  void clearAllTasks() {
    _tasks.clear();
  }

  /// 比较任务优先级
  int _comparePriority(TaskPriority a, TaskPriority b) {
    const priorityOrder = [
      TaskPriority.urgent,
      TaskPriority.high,
      TaskPriority.normal,
      TaskPriority.low,
    ];
    
    final aIndex = priorityOrder.indexOf(a);
    final bIndex = priorityOrder.indexOf(b);
    
    return aIndex.compareTo(bIndex);
  }
}