// 鏂囦欢鍚? maintenance_result.dart
// 鐗堟湰: 1.0.9
// 鏇存柊鏃ユ湡: 2025-12-26
// 浣滆€? Sut
// 鎻忚堪: 缁存姢缁撴灉鐩稿叧鏁版嵁绫诲瀷锛屽寘鎷淮鎶ょ姸鎬併€佷换鍔＄粨鏋溿€佹姤鍛婃牸寮忕瓑



// 缁存姢鐘舵€佹灇涓?
enum MaintenanceStatus {
  // 鎴愬姛
  success,
  // 澶辫触
  failed,
  // 閮ㄥ垎鎴愬姛
  partialSuccess,
}

// 浠诲姟鐘舵€佹灇涓?
enum TaskStatus {
  // 鎴愬姛
  success,
  // 澶辫触
  failed,
  // 璺宠繃
  skipped,
  // 璀﹀憡
  warning,
}

// 鎶ュ憡鏍煎紡鏋氫妇
enum ReportFormat {
  // CSV鏍煎紡
  csv,
  // JSON鏍煎紡
  json,
  // PDF鏍煎紡
  pdf,
}

// 浠诲姟缁撴灉绫诲瀷
class TaskResult {
  // 浠诲姟ID
  final String taskId;
  // 浠诲姟鍚嶇О
  final String taskName;
  // 浠诲姟鐘舵€?
  final TaskStatus status;
  // 鎵ц鏃堕暱
  final Duration duration;
  // 浠诲姟缁撴灉鏁版嵁
  final Map<String, dynamic> resultData;
  // 閿欒淇℃伅锛堝鏋滄墽琛屽け璐ワ級
  final String errorMessage;

  TaskResult({
    required this.taskId,
    required this.taskName,
    required this.status,
    required this.duration,
    this.resultData = const {},
    this.errorMessage = '',
  });

  // 鍒涘缓浠诲姟缁撴灉鐨勫壇鏈?
  TaskResult copyWith({
    String? taskId,
    String? taskName,
    TaskStatus? status,
    Duration? duration,
    Map<String, dynamic>? resultData,
    String? errorMessage,
  }) {
    return TaskResult(
      taskId: taskId ?? this.taskId,
      taskName: taskName ?? this.taskName,
      status: status ?? this.status,
      duration: duration ?? this.duration,
      resultData: resultData ?? this.resultData,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  String toString() {
    return 'TaskResult(taskId: $taskId, taskName: $taskName, status: $status, duration: $duration)';
  }
}

// 缁存姢缁撴灉绫诲瀷
class MaintenanceResult {
  // 缁撴灉ID
  final String id;
  // 鎵ц鏃堕棿
  final DateTime timestamp;
  // 缁存姢鐘舵€?
  final MaintenanceStatus status;
  // 浠诲姟缁撴灉鍒楄〃
  final List<TaskResult> taskResults;
  // 鎬ц兘鎸囨爣瀵规瘮
  final Map<String, dynamic> performanceMetrics;
  // 鎶ュ憡璺緞
  final String reportPath;

  MaintenanceResult({
    required this.id,
    required this.timestamp,
    required this.status,
    required this.taskResults,
    required this.performanceMetrics,
    this.reportPath = '',
  });

  // 鍒涘缓缁存姢缁撴灉鐨勫壇鏈?
  MaintenanceResult copyWith({
    String? id,
    DateTime? timestamp,
    MaintenanceStatus? status,
    List<TaskResult>? taskResults,
    Map<String, dynamic>? performanceMetrics,
    String? reportPath,
  }) {
    return MaintenanceResult(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      taskResults: taskResults ?? this.taskResults,
      performanceMetrics: performanceMetrics ?? this.performanceMetrics,
      reportPath: reportPath ?? this.reportPath,
    );
  }

  @override
  String toString() {
    return 'MaintenanceResult(id: $id, timestamp: $timestamp, status: $status, taskResults: ${taskResults.length})';
  }
}



