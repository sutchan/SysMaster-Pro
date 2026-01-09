// 鏂囦欢鍚? cleanup_history.dart
// 鐗堟湰: 1.0.8
// 鏇存柊鏃ユ湡: 2025-12-12
// 浣滆€? Sut
// 鎻忚堪: 娓呯悊鍘嗗彶璁板綍绫诲瀷瀹氫箟锛屽畾涔夋竻鐞嗙骇鍒€佺被鍨嬪拰鍘嗗彶璁板綍鏁版嵁缁撴瀯

// 娓呯悊绾у埆鏋氫妇
enum CleanupLevel {
  // 杞诲害娓呯悊
  light,
  // 涓害娓呯悊
  medium,
  // 娣卞害娓呯悊
  deep,
}

// 娓呯悊绫诲瀷鏋氫妇
enum CleanupType {
  // 鍐呭瓨娓呯悊
  memory,
  // 绯荤粺鍨冨溇娓呯悊
  systemJunk,
  // 娉ㄥ唽琛ㄦ竻鐞?
  registry,
  // 纾佺洏纰庣墖鏁寸悊
  diskDefrag,
  // 鍏ㄩ潰娓呯悊
  full,
}

// 娓呯悊鍘嗗彶璁板綍绫?
class CleanupHistory {
  // 鍘嗗彶璁板綍ID
  final String id;
  // 娓呯悊鏃堕棿
  final DateTime timestamp;
  // 娓呯悊绫诲瀷
  final CleanupType type;
  // 娓呯悊绾у埆
  final CleanupLevel level;
  // 鏄惁鎴愬姛
  final bool success;
  // 閲婃斁鐨勭┖闂?瀛楄妭)
  final int freedSpace;
  // 娓呯悊鑰楁椂
  final Duration duration;
  // 娓呯悊璇︽儏
  final String details;

  CleanupHistory({
    required this.id,
    required this.timestamp,
    required this.type,
    required this.level,
    required this.success,
    required this.freedSpace,
    required this.duration,
    required this.details,
  });

  // 杞崲涓篔SON瀵硅薄
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'type': type.toString().split('.').last,
      'level': level.toString().split('.').last,
      'success': success,
      'freedSpace': freedSpace,
      'duration': duration.inMilliseconds,
      'details': details,
    };
  }

  // 浠嶫SON瀵硅薄鍒涘缓CleanupHistory瀹炰緥
  factory CleanupHistory.fromJson(Map<String, dynamic> json) {
    return CleanupHistory(
      id: json['id'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      type: CleanupType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
      ),
      level: CleanupLevel.values.firstWhere(
        (e) => e.toString().split('.').last == json['level'],
      ),
      success: json['success'] as bool,
      freedSpace: json['freedSpace'] as int,
      duration: Duration(milliseconds: json['duration'] as int),
      details: json['details'] as String,
    );
  }

  @override
  String toString() {
    return 'CleanupHistory{id: $id, timestamp: $timestamp, type: $type, level: $level, success: $success, freedSpace: $freedSpace, duration: $duration}';
  }
}

// 娓呯悊鍘嗗彶缁熻绫?
class CleanupHistoryStats {
  // 鎬绘竻鐞嗘鏁?
  final int totalCleanups;
  // 鎴愬姛娓呯悊娆℃暟
  final int successfulCleanups;
  // 鎬婚噴鏀剧┖闂?瀛楄妭)
  final int totalFreedSpace;
  // 骞冲潎娓呯悊鏃堕棿
  final Duration averageDuration;
  // 鎸夌被鍨嬬粺璁?
  final Map<CleanupType, int> countByType;

  CleanupHistoryStats({
    required this.totalCleanups,
    required this.successfulCleanups,
    required this.totalFreedSpace,
    required this.averageDuration,
    required this.countByType,
  });

  // 浠庡巻鍙插垪琛ㄥ垱寤虹粺璁′俊鎭?
  static CleanupHistoryStats fromList(List<CleanupHistory> historyList) {
    final totalCleanups = historyList.length;
    final successfulCleanups = historyList.where((h) => h.success).length;
    final totalFreedSpace = historyList.fold(0, (sum, h) => sum + h.freedSpace);

    // 璁＄畻骞冲潎娓呯悊鏃堕棿
    final totalDuration =
        historyList.fold(Duration.zero, (sum, h) => sum + h.duration);
    final averageDuration = totalCleanups > 0
        ? Duration(microseconds: totalDuration.inMicroseconds ~/ totalCleanups)
        : Duration.zero;

    // 鎸夌被鍨嬬粺璁?
    final countByType = <CleanupType, int>{};
    for (final type in CleanupType.values) {
      countByType[type] = historyList.where((h) => h.type == type).length;
    }

    return CleanupHistoryStats(
      totalCleanups: totalCleanups,
      successfulCleanups: successfulCleanups,
      totalFreedSpace: totalFreedSpace,
      averageDuration: averageDuration,
      countByType: countByType,
    );
  }

  @override
  String toString() {
    return 'CleanupHistoryStats{totalCleanups: $totalCleanups, successfulCleanups: $successfulCleanups, totalFreedSpace: $totalFreedSpace, averageDuration: $averageDuration}';
  }

  // 浠庡巻鍙插垪琛ㄧ敓鎴愮粺璁′俊鎭?
  factory CleanupHistoryStats.fromHistoryList(
      List<CleanupHistory> historyList) {
    final totalCleanups = historyList.length;
    final successfulCleanups = historyList.where((h) => h.success).length;
    final totalFreedSpace = historyList.fold(0, (sum, h) => sum + h.freedSpace);
    final totalDuration =
        historyList.fold(Duration.zero, (sum, h) => sum + h.duration);
    final averageDuration = totalCleanups > 0
        ? Duration(milliseconds: totalDuration.inMilliseconds ~/ totalCleanups)
        : Duration.zero;

    // 鎸夌被鍨嬬粺璁?
    final countByType = <CleanupType, int>{};
    for (final type in CleanupType.values) {
      countByType[type] = historyList.where((h) => h.type == type).length;
    }

    return CleanupHistoryStats(
      totalCleanups: totalCleanups,
      successfulCleanups: successfulCleanups,
      totalFreedSpace: totalFreedSpace,
      averageDuration: averageDuration,
      countByType: countByType,
    );
  }
}

