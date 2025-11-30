// cleanup_history.dart
// 版本: 1.0.0
// 更新日期: 2025-11-30
// 清理历史数据模型



/// 清理类型枚举
enum CleanupType {
  memory,    // 内存清理
  disk,      // 磁盘清理
  registry,  // 注册表清理
  all,       // 全量清理
}

/// 清理级别枚举
enum CleanupLevel {
  light,     // 轻度清理
  medium,    // 中度清理
  deep,      // 深度清理
}

/// 清理历史记录类
class CleanupHistory {
  final String id;
  final DateTime timestamp;
  final CleanupType type;
  final CleanupLevel level;
  final bool success;
  final int freedSpace;
  final Duration duration;
  final String? details;

  /// 构造函数
  CleanupHistory({
    required this.id,
    required this.timestamp,
    required this.type,
    required this.level,
    required this.success,
    required this.freedSpace,
    required this.duration,
    this.details,
  });

  /// 从JSON映射创建CleanupHistory实例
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

  /// 转换为JSON映射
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

/// 清理历史统计信息类
class CleanupHistoryStats {
  final int totalCleanups;
  final int successfulCleanups;
  final int failedCleanups;
  final int totalFreedSpace;
  final Duration averageDuration;

  /// 构造函数
  CleanupHistoryStats({
    required this.totalCleanups,
    required this.successfulCleanups,
    required this.failedCleanups,
    required this.totalFreedSpace,
    required this.averageDuration,
  });

  /// 从清理历史列表计算统计信息
  factory CleanupHistoryStats.fromHistoryList(List<CleanupHistory> historyList) {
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
