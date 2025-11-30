/// 文件名: task_scheduler.dart
/// 版本号: 1.0.5
/// 更新日期: 2025-06-17
/// 作者: Sut
/// 描述: 任务调度模型，用于管理和执行系统优化任务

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

/// 任务模型
/// 表示系统需要执行的单个任务，包含任务信息和状态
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
  
  /// 任务进度 (0-100%)
  final int progress;
  
  /// 错误信息
  final String? errorMessage;
  
  /// 任务参数
  final Map<String, dynamic>? parameters;
  
  /// 任务结果
  final Map<String, dynamic>? result;

  /// 构造函数
  /// - [id]: 任务唯一标识符
  /// - [name]: 任务名称
  /// - [description]: 任务描述（可选）
  /// - [status]: 任务状态，默认为pending
  /// - [priority]: 任务优先级，默认为normal
  /// - [createdAt]: 创建时间
  /// - [startedAt]: 开始执行时间（可选）
  /// - [completedAt]: 完成时间（可选）
  /// - [progress]: 任务进度 (0-100%)，默认为0
  /// - [errorMessage]: 错误信息（可选）
  /// - [parameters]: 任务参数（可选）
  /// - [result]: 任务结果（可选）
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
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description'] as String?,
      status: _parseTaskStatus(json['status']?.toString()),
      priority: _parseTaskPriority(json['priority']?.toString()),
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt'].toString()) 
          : DateTime.now(),
      startedAt: json['startedAt'] != null 
          ? DateTime.parse(json['startedAt'].toString()) 
          : null,
      completedAt: json['completedAt'] != null 
          ? DateTime.parse(json['completedAt'].toString()) 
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

  /// 创建任务的副本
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

  /// 获取任务执行时间
  Duration? get executionDuration {
    if (startedAt == null) return null;
    final endTime = completedAt ?? DateTime.now();
    return endTime.difference(startedAt!);
  }

  /// 判断任务是否已完成
  bool get isFinished {
    return status == TaskStatus.completed ||
           status == TaskStatus.failed ||
           status == TaskStatus.cancelled ||
           status == TaskStatus.skipped;
  }

  /// 判断任务是否正在运行
  bool get isRunning => status == TaskStatus.running;

  /// 判断任务是否等待执行
  bool get isPending => status == TaskStatus.pending;

  /// 判断任务是否已暂停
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

/// 解析任务状态枚举
TaskStatus _parseTaskStatus(String? statusString) {
  if (statusString == null) return TaskStatus.pending;
  
  try {
    return TaskStatus.values.firstWhere(
      (e) => e.toString().split('.').last == statusString,
      orElse: () => TaskStatus.pending,
    );
  } catch (e) {
    return TaskStatus.pending;
  }
}

/// 解析任务优先级枚举
TaskPriority _parseTaskPriority(String? priorityString) {
  if (priorityString == null) return TaskPriority.normal;
  
  try {
    return TaskPriority.values.firstWhere(
      (e) => e.toString().split('.').last == priorityString,
      orElse: () => TaskPriority.normal,
    );
  } catch (e) {
    return TaskPriority.normal;
  }
}

/// 任务调度器
/// 用于管理系统中的任务，提供任务的添加、查询、更新和删除功能
class TaskScheduler {
  /// 任务列表
  final List<Task> _tasks = [];

  /// 获取任务列表
  List<Task> get tasks => List.unmodifiable(_tasks);

  /// 添加任务
  void addTask(Task task) {
    _tasks.add(task);
    _tasks.sort((a, b) => _comparePriority(a.priority, b.priority));
  }

  /// 获取指定状态的任务列表
  List<Task> getTasksByStatus(TaskStatus status) {
    return _tasks.where((task) => task.status == status).toList();
  }

  /// 获取待执行任务
  List<Task> get pendingTasks => getTasksByStatus(TaskStatus.pending);

  /// 获取正在执行的任务
  List<Task> get runningTasks => getTasksByStatus(TaskStatus.running);

  /// 获取已完成任务
  List<Task> get completedTasks => getTasksByStatus(TaskStatus.completed);

  /// 获取失败任务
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
      // 已完成任务不能再修改状态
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
    if (task == null) return false;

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
      // 正在执行的任务不能删除
      return false;
    }

    _tasks.remove(task);
    return true;
  }

  /// 清除已完成任务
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