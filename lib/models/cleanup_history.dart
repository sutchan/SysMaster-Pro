// cleanup_history.dart
// 版本: 1.0.0
// 更新日期: 2025-11-30
// 清理历史鏁版嵁妯″瀷



/// 娓呯悊绫诲瀷鏋氫妇
enum CleanupType {
  memory,    // 鍐呭瓨娓呯悊
  disk,      // 纾佺洏娓呯悊
  registry,  // 娉ㄥ唽琛ㄦ竻鐞?  all,       // 鍏ㄩ噺娓呯悊
}

/// 娓呯悊绾у埆鏋氫妇
enum CleanupLevel {
  light,     // 杞诲害娓呯悊
  medium,    // 涓害娓呯悊
  deep,      // 娣卞害娓呯悊
}

/// 清理历史璁板綍绫?class CleanupHistory {
  final String id;
  final DateTime timestamp;
  final CleanupType type;
  final CleanupLevel level;
  final bool success;
  final int freedSpace;
  final Duration duration;
  final String? details;

  /// 鏋勯€犲嚱鏁?  CleanupHistory({
    required this.id,
    required this.timestamp,
    required this.type,
    required this.level,
    required this.success,
    required this.freedSpace,
    required this.duration,
    this.details,
  });

  /// 浠嶫SON鏄犲皠鍒涘缓CleanupHistory瀹炰緥
  factory CleanupHistory.fromJson(Map<String, dynamic> json) {
    return CleanupHistory(
      id: json['id'],
      timestamp: DateTime.parse(json['timestamp']),
      type: CleanupType.values.byName(json['type']),
      level: CleanupLevel.values.byName(json['level']),
      success: json['success'],
      freedSpace: json['freedSpace'],
      duration: Duration(milliseconds: json['duration']),
      details: json['details'],
    );
  }

  /// 杞崲涓篔SON鏄犲皠
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'type': type.name,
      'level': level.name,
      'success': success,
      'freedSpace': freedSpace,
      'duration': duration.inMilliseconds,
      'details': details,
    };
  }
}

/// 清理历史缁熻淇℃伅绫?class CleanupHistoryStats {
  final int totalCleanups;
  final int successfulCleanups;
  final int failedCleanups;
  final int totalFreedSpace;
  final Duration averageDuration;

  /// 鏋勯€犲嚱鏁?  CleanupHistoryStats({
    required this.totalCleanups,
    required this.successfulCleanups,
    required this.failedCleanups,
    required this.totalFreedSpace,
    required this.averageDuration,
  });

  /// 浠庢竻鐞嗗巻鍙插垪琛ㄨ绠楃粺璁′俊鎭?  factory CleanupHistoryStats.fromHistoryList(List<CleanupHistory> historyList) {
    if (historyList.isEmpty) {
      return CleanupHistoryStats(
        totalCleanups: 0,
        successfulCleanups: 0,
        failedCleanups: 0,
        totalFreedSpace: 0,
        averageDuration: Duration.zero,
      );
    }

    final totalCleanups = historyList.length;
    final successfulCleanups = historyList.where((h) => h.success).length;
    final failedCleanups = totalCleanups - successfulCleanups;
    final totalFreedSpace = historyList.fold(0, (sum, h) => sum + h.freedSpace);
    final totalDuration = historyList.fold(
        Duration.zero, (sum, h) => sum + h.duration);
    final averageDuration = totalDuration ~/ totalCleanups;

    return CleanupHistoryStats(
      totalCleanups: totalCleanups,
      successfulCleanups: successfulCleanups,
      failedCleanups: failedCleanups,
      totalFreedSpace: totalFreedSpace,
      averageDuration: Duration(microseconds: averageDuration.inMicroseconds),
    );
  }
}

