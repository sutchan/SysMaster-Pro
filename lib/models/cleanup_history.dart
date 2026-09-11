// 清理级别枚举
import 'package:sysmaster_pro/utils/value_equality.dart';

part 'cleanup_history_stats.dart';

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
class CleanupHistory with ValueEquality {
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

  @override
  List<Object?> get props => [
    id,
    timestamp,
    type,
    level,
    success,
    freedSpace,
    duration,
    details,
  ];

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
