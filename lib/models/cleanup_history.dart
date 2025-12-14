/ 文件鍚? cleanup_history.dart
// 版本: 1.0.8
// 更新日期: 2025-12-12
// 作者? Sut
// 描述: 清理历史璁板綍类型绫伙紝瀹氫箟清理绾у埆銆佺被鍨嬪拰历史璁板綍数据缁撴瀯

// 清理绾у埆鏋氫妇
enum CleanupLevel {
  // 杞诲害清理
  light,
  // 涓害清理
  medium,
  // 娣卞害清理
  deep,
}

// 清理绫诲瀷鏋氫妇
enum CleanupType {
  // 内存清理
  memory,
  // 系统鍨冨溇清理
  systemJunk,
  // 娉ㄥ唽琛ㄦ竻鐞?
  registry,
  // 磁盘纰庣墖鏁寸悊
  diskDefrag,
  // 鍏ㄩ潰清理
  full,
}

// 清理历史璁板綍类
class CleanupHistory {
  // 历史璁板綍ID
  final String id;
  // 清理时间
  final DateTime timestamp;
  // 清理绫诲瀷
  final CleanupType type;
  // 清理绾у埆
  final CleanupLevel level;
  // 鏄惁鎴愬姛
  final bool success;
  // 释放鐨勭┖闂达紙瀛楄妭锛?
  final int freedSpace;
  // 清理鑰楁椂
  final Duration duration;
  // 清理璇︽儏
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

  // 浠嶫SON瀵硅薄创建CleanupHistory实例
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

// 清理历史缁熻类
class CleanupHistoryStats {
  // 鎬绘竻鐞嗘鏁?
  final int totalCleanups;
  // 鎴愬姛清理娆℃暟
  final int successfulCleanups;
  // 鎬婚噴鏀剧┖闂达紙瀛楄妭锛?
  final int totalFreedSpace;
  // 骞冲潎清理时间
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

  // 浠庡巻鍙茶褰曞垪琛ㄥ垱寤虹粺璁′俊鎭?
  static CleanupHistoryStats fromList(List<CleanupHistory> historyList) {
    final totalCleanups = historyList.length;
    final successfulCleanups = historyList.where((h) => h.success).length;
    final totalFreedSpace = historyList.fold(0, (sum, h) => sum + h.freedSpace);
    
    // 璁＄畻骞冲潎清理时间
    final totalDuration = historyList.fold(
      Duration.zero, 
      (sum, h) => sum + h.duration
    );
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

  // 浠庡巻鍙茶褰曞垪琛ㄧ敓鎴愮粺璁′俊鎭?
  factory CleanupHistoryStats.fromHistoryList(List<CleanupHistory> historyList) {
    final totalCleanups = historyList.length;
    final successfulCleanups = historyList.where((h) => h.success).length;
    final totalFreedSpace = historyList.fold(0, (sum, h) => sum + h.freedSpace);
    final totalDuration = historyList.fold(Duration.zero, (sum, h) => sum + h.duration);
    final averageDuration = totalCleanups > 0 ? Duration(milliseconds: totalDuration.inMilliseconds ~/ totalCleanups) : Duration.zero;
    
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
