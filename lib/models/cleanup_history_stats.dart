// 清理历史·统计模型：历史记录统计。
part of 'cleanup_history.dart';

class CleanupHistoryStats with ValueEquality {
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

  @override
  List<Object?> get props => [
    totalCleanups,
    successfulCleanups,
    totalFreedSpace,
    averageDuration,
    countByType,
  ];

  // 从历史列表创建统计信息
  static CleanupHistoryStats fromList(List<CleanupHistory> historyList) {
    final totalCleanups = historyList.length;
    final successfulCleanups = historyList.where((h) => h.success).length;
    final totalFreedSpace = historyList.fold(0, (sum, h) => sum + h.freedSpace);

    // 计算平均清理时间
    final totalDuration = historyList.fold(
      Duration.zero,
      (sum, h) => sum + h.duration,
    );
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
    List<CleanupHistory> historyList,
  ) {
    final totalCleanups = historyList.length;
    final successfulCleanups = historyList.where((h) => h.success).length;
    final totalFreedSpace = historyList.fold(0, (sum, h) => sum + h.freedSpace);
    final totalDuration = historyList.fold(
      Duration.zero,
      (sum, h) => sum + h.duration,
    );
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
