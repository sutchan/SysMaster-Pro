// 文件: maintenance_task.dart
// 版本: 1.0.10
// 更新日期: 2025-12-20
// 作者: Sut
// 描述: 维护任务相关数据模型，包含任务类型、状态、参数等

// 任务类型枚举
enum MaintenanceTaskType {
  // 系统优化
  systemOptimization,
  // 内存清理
  memoryCleanup,
  // 磁盘清理
  diskCleanup,
  // 注册表清理
  registryCleanup,
  // 磁盘碎片整理
  diskDefragmentation,
  // 系统更新
  systemUpdate,
  // 安全扫描
  securityScan,
  // 备份创建
  backupCreation,
  // 系统恢复
  systemRestore,
}

// 任务状态枚举
enum MaintenanceTaskStatus {
  // 待执行
  pending,
  // 执行中
  running,
  // 已完成
  completed,
  // 已取消
  cancelled,
  // 失败
  failed,
}

// 任务优先级枚举
enum TaskPriority {
  // 低优先级
  low,
  // 中优先级
  medium,
  // 高优先级
  high,
  // 紧急优先级
  critical,
}

// 执行状态枚举
enum ExecutionStatus {
  // 成功
  succeeded,
  // 失败
  failed,
  // 取消
  canceled,
  // 超时
  timedOut,
  // 运行中
  running,
}

// 任务执行结果类
class TaskExecutionResult {
  // 执行状态
  final ExecutionStatus status;
  // 执行时长
  final Duration duration;
  // 结果数据
  final Map<String, dynamic> resultData;
  // 错误信息
  final String? errorMessage;

  TaskExecutionResult({
    required this.status,
    required this.duration,
    this.resultData = const {},
    this.errorMessage,
  });

  // 转换为Map
  Map<String, dynamic> toMap() {
    return {
      'status': status.toString().split('.').last,
      'duration': duration.inMilliseconds,
      'resultData': resultData,
      'errorMessage': errorMessage,
    };
  }

  // 从Map创建TaskExecutionResult实例
  factory TaskExecutionResult.fromMap(Map<String, dynamic> map) {
    return TaskExecutionResult(
      status: ExecutionStatus.values.firstWhere(
        (e) => e.toString().split('.').last == map['status'],
      ),
      duration: Duration(milliseconds: map['duration'] as int),
      resultData: Map<String, dynamic>.from(map['resultData'] as Map),
      errorMessage: map['errorMessage'] as String?,
    );
  }

  @override
  String toString() {
    return 'TaskExecutionResult{status: $status, duration: $duration}';
  }
}

// 维护任务类
class MaintenanceTask {
  // 任务ID
  final String id;
  // 任务名称
  final String name;
  // 任务描述
  final String description;
  // 任务类型
  final MaintenanceTaskType type;
  // 任务状态
  final MaintenanceTaskStatus status;
  // 任务优先级
  final TaskPriority priority;
  // 创建时间
  final DateTime createdAt;
  // 开始执行时间
  final DateTime? startTime;
  // 完成时间
  final DateTime? completedAt;
  // 执行时长
  final Duration? duration;
  // 任务参数
  final Map<String, dynamic> parameters;
  // 依赖任务ID列表
  final List<String> dependencies;
  // 执行结果
  final Map<String, dynamic>? result;
  // 错误信息
  final String? errorMessage;
  // 是否为模板
  final bool isTemplate;
  // 最后修改时间
  final DateTime lastModified;

  MaintenanceTask({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.status,
    required this.priority,
    required this.createdAt,
    this.startTime,
    this.completedAt,
    this.duration,
    this.parameters = const {},
    this.dependencies = const [],
    this.result,
    this.errorMessage,
    this.isTemplate = false,
    required this.lastModified,
  });

  // 转换为Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'type': type.toString().split('.').last,
      'status': status.toString().split('.').last,
      'priority': priority.toString().split('.').last,
      'createdAt': createdAt.toIso8601String(),
      'startTime': startTime?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'duration': duration?.inMilliseconds,
      'parameters': parameters,
      'dependencies': dependencies,
      'result': result,
      'errorMessage': errorMessage,
      'isTemplate': isTemplate,
      'lastModified': lastModified.toIso8601String(),
    };
  }

  // 从Map创建MaintenanceTask实例
  factory MaintenanceTask.fromMap(Map<String, dynamic> map) {
    return MaintenanceTask(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String,
      type: MaintenanceTaskType.values.firstWhere(
        (e) => e.toString().split('.').last == map['type'],
      ),
      status: MaintenanceTaskStatus.values.firstWhere(
        (e) => e.toString().split('.').last == map['status'],
      ),
      priority: TaskPriority.values.firstWhere(
        (e) => e.toString().split('.').last == map['priority'],
      ),
      createdAt: DateTime.parse(map['createdAt'] as String),
      startTime: map['startTime'] != null
          ? DateTime.parse(map['startTime'] as String)
          : null,
      completedAt: map['completedAt'] != null
          ? DateTime.parse(map['completedAt'] as String)
          : null,
      duration: map['duration'] != null
          ? Duration(milliseconds: map['duration'] as int)
          : null,
      parameters: Map<String, dynamic>.from(map['parameters'] as Map),
      dependencies: List<String>.from(map['dependencies'] as List),
      result: map['result'] as Map<String, dynamic>?,
      errorMessage: map['errorMessage'] as String?,
      isTemplate: map['isTemplate'] as bool,
      lastModified: DateTime.parse(map['lastModified'] as String),
    );
  }

  // 创建副本
  MaintenanceTask copyWith({
    String? id,
    String? name,
    String? description,
    MaintenanceTaskType? type,
    MaintenanceTaskStatus? status,
    TaskPriority? priority,
    DateTime? createdAt,
    DateTime? startTime,
    DateTime? completedAt,
    Duration? duration,
    Map<String, dynamic>? parameters,
    List<String>? dependencies,
    Map<String, dynamic>? result,
    String? errorMessage,
    bool? isTemplate,
    DateTime? lastModified,
  }) {
    return MaintenanceTask(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      type: type ?? this.type,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
      startTime: startTime ?? this.startTime,
      completedAt: completedAt ?? this.completedAt,
      duration: duration ?? this.duration,
      parameters: parameters ?? this.parameters,
      dependencies: dependencies ?? this.dependencies,
      result: result ?? this.result,
      errorMessage: errorMessage ?? this.errorMessage,
      isTemplate: isTemplate ?? this.isTemplate,
      lastModified: lastModified ?? this.lastModified,
    );
  }

  @override
  String toString() {
    return 'MaintenanceTask{id: $id, name: $name, type: $type, status: $status}';
  }
}
