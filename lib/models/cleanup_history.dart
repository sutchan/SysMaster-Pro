// 文件名: cleanup_history.dart
// 版本: 1.0.8
// 更新日期: 2025-12-12
// 作者: Sut
// 描述: 清理历史记录类型定义，定义清理级别、类型和历史记录数据结构

// 清理级别枚举
enum CleanupLevel {
  // 轻度清理
  light,
  // 中度清理
  medium,
  // 深度清理
  deep,
}

// 清理类型枚举
enum CleanupType {
  // 内存清理
  memory,
  // 系统垃圾清理
  systemJunk,
  // 注册表清理
  registry,
  // 磁盘碎片整理
  diskDefrag,
  // 全面清理
  full,
}

// 清理历史记录类
class CleanupHistory {
  // 历史记录ID
  final String id;
  // 清理时间
  final DateTime timestamp;
  // 清理类型
  final CleanupType type;
  // 清理级别
  final CleanupLevel level;
  // 是否成功
  final bool success;
  // 释放的空间(字节)
  final int freedSpace;
  // 清理耗时
  final Duration duration;
  // 清理详情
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

  // 转换为JSON对象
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

  // 从JSON对象创建CleanupHistory实例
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

// 清理历史统计类
class CleanupHistoryStats {
  // 总清理次数
  final int totalCleanups;
  // 成功清理次数
  final int successfulCleanups;
  // 总释放空间(字节)
  final int totalFreedSpace;
  // 平均清理时间
  final Duration averageDuration;
  // 按类型统计
  final Map<CleanupType, int> countByType;

  CleanupHistoryStats({
    required this.totalCleanups,
    required this.successfulCleanups,
    required this.totalFreedSpace,
    required this.averageDuration,
    required this.countByType,
  });

  // 从历史列表创建统计信息
  static CleanupHistoryStats fromList(List<CleanupHistory> historyList) {
    final totalCleanups = historyList.length;
    final successfulCleanups = historyList.where((h) => h.success).length;
    final totalFreedSpace = historyList.fold(0, (sum, h) => sum + h.freedSpace);

    // 计算平均清理时间
    final totalDuration =
        historyList.fold(Duration.zero, (sum, h) => sum + h.duration);
    final averageDuration = totalCleanups > 0
        ? Duration(microseconds: totalDuration.inMicroseconds ~/ totalCleanups)
        : Duration.zero;

    // 按类型统计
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

  // 从历史列表生成统计信息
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

    // 按类型统计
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
