// cleanup_history.dart
// : 1.0.0
// : 2025-11-30
// 



/// 
enum CleanupType {
  memory,    // 
  disk,      // 
  registry,  //   all,       // 
}

/// 
enum CleanupLevel {
  light,     // 
  medium,    // 
  deep,      // 
}

/// class CleanupHistory {
  final String id;
  final DateTime timestamp;
  final CleanupType type;
  final CleanupLevel level;
  final bool success;
  final int freedSpace;
  final Duration duration;
  final String? details;

  ///   CleanupHistory({
    required this.id,
    required this.timestamp,
    required this.type,
    required this.level,
    required this.success,
    required this.freedSpace,
    required this.duration,
    this.details,
  });

  /// JSONCleanupHistory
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

  /// JSON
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

/// class CleanupHistoryStats {
  final int totalCleanups;
  final int successfulCleanups;
  final int failedCleanups;
  final int totalFreedSpace;
  final Duration averageDuration;

  ///   CleanupHistoryStats({
    required this.totalCleanups,
    required this.successfulCleanups,
    required this.failedCleanups,
    required this.totalFreedSpace,
    required this.averageDuration,
  });

  ///   factory CleanupHistoryStats.fromHistoryList(List<CleanupHistory> historyList) {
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

