/// 鏂囦欢鍚? maintenance_task.dart
/// 鐗堟湰: 1.0.6
/// 鏇存柊鏃ユ湡: 2025-11-29
/// 浣滆€? Sut
/// 鎻忚堪: 缁存姢浠诲姟鏈嶅姟锛屾彁渚涚淮鎶や换鍔＄殑瀹氫箟鍜岀鐞嗗姛鑳?
/// 缁存姢浠诲姟绫诲瀷鏋氫妇
enum MaintenanceTaskType {
  systemCleanup,
  memoryOptimization,
  diskDefragmentation,
  startupOptimization,
  networkOptimization,
  privacyProtection,
  softwareManagement,
  driverManagement,
  registryCleanup,
  securityScan,
  other,
}

/// 缁存姢浠诲姟鐘舵€佹灇涓?enum MaintenanceTaskStatus {
  pending,
  running,
  completed,
  failed,
  canceled,
}

/// 缁存姢浠诲姟浼樺厛绾ф灇涓?enum MaintenanceTaskPriority {
  low,
  normal,
  high,
}

/// 缁存姢浠诲姟妯″瀷
class MaintenanceTask {
  final String id;
  final String name;
  final MaintenanceTaskType type;
  final MaintenanceTaskStatus status;
  final MaintenanceTaskPriority priority;
  final DateTime scheduledTime;
  final DateTime? startTime;
  final DateTime? endTime;
  final String? description;
  final String? errorMessage;

  /// 鏋勯€犲嚱鏁?  /// [id]: 浠诲姟ID
  /// [name]: 浠诲姟鍚嶇О
  /// [type]: 浠诲姟绫诲瀷
  /// [status]: 浠诲姟鐘舵€?  /// [priority]: 浠诲姟浼樺厛绾?  /// [scheduledTime]: 璁″垝鎵ц鏃堕棿
  /// [startTime]: 瀹為檯寮€濮嬫椂闂?  /// [endTime]: 瀹為檯缁撴潫鏃堕棿
  /// [description]: 浠诲姟鎻忚堪
  /// [errorMessage]: 閿欒淇℃伅
  MaintenanceTask({
    required this.id,
    required this.name,
    required this.type,
    this.status = MaintenanceTaskStatus.pending,
    this.priority = MaintenanceTaskPriority.normal,
    required this.scheduledTime,
    this.startTime,
    this.endTime,
    this.description,
    this.errorMessage,
  });

  /// 鍒涘缓浠诲姟鍓湰
  MaintenanceTask copyWith({
    String? id,
    String? name,
    MaintenanceTaskType? type,
    MaintenanceTaskStatus? status,
    MaintenanceTaskPriority? priority,
    DateTime? scheduledTime,
    DateTime? startTime,
    DateTime? endTime,
    String? description,
    String? errorMessage,
  }) {
    return MaintenanceTask(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      description: description ?? this.description,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  String toString() {
    return 'MaintenanceTask(id: $id, name: $name, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MaintenanceTask && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

