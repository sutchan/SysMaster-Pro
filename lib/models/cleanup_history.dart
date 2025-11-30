/// 文件名: cleanup_history.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-30
/// 描述: 清理历史数据模型
/// 作者: Sut

/// 清理类型枚举
enum CleanupType {
  memory,    // 内存清理
  disk,      // 磁盘清理
  registry,  // 注册表清理
  privacy,   // 隐私清理
  system,    // 系统清理
}

/// 清理级别枚举
enum CleanupLevel {
  quick,  // 快速清理
  deep,   // 深度清理
}

/// 清理历史记录类
class CleanupHistory {
  /// 记录ID
  final String id;
  
  /// 清理时间
  final DateTime timestamp;
  
  /// 清理类型
  final CleanupType type;
  
  /// 清理级别
  final CleanupLevel level;
  
  /// 清理结果
  final bool success;
  
  /// 释放的空间/内存（字节）
  final int freedSpace;
  
  /// 清理持续时间
  final Duration duration;
  
  /// 详细信息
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
  
  /// 从JSON创建清理历史记录
  factory CleanupHistory.fromJson(Map<String, dynamic> json) {
    return CleanupHistory(
      id: json['id'],
      timestamp: DateTime.parse(json['timestamp']),
      type: CleanupType.values.byName(json['type']),
      level: CleanupLevel.values.byName(json['level']),
      success: json['success'],
      freedSpace: json['freedSpace'],
      duration: Duration(milliseconds: json['durationMs']),
      details: json['details'],
    );
  }
  
  /// 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'type': type.name,
      'level': level.name,
      'success': success,
      'freedSpace': freedSpace,
      'durationMs': duration.inMilliseconds,
      'details': details,
    };
  }
  
  /// 获取清理类型的中文名称
  String get typeName {
    switch (type) {
      case CleanupType.memory:
        return '内存清理';
      case CleanupType.disk:
        return '磁盘清理';
      case CleanupType.registry:
        return '注册表清理';
      case CleanupType.privacy:
        return '隐私清理';
      case CleanupType.system:
        return '系统清理';
    }
  }
  
  /// 获取清理级别的中文名称
  String get levelName {
    switch (level) {
      case CleanupLevel.quick:
        return '快速清理';
      case CleanupLevel.deep:
        return '深度清理';
    }
  }
  
  /// 格式化时间
  String get formattedTime {
    return '${timestamp.year}-${timestamp.month.toString().padLeft(2, '0')}-${timestamp.day.toString().padLeft(2, '0')} ${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}:${timestamp.second.toString().padLeft(2, '0')}';
  }
  
  /// 格式化释放的空间
  String get formattedFreedSpace {
    if (freedSpace == 0) return '0 B';
    
    final units = ['B', 'KB', 'MB', 'GB', 'TB'];
    int i = 0;
    double size = freedSpace.toDouble();
    
    while (size >= 1024 && i < units.length - 1) {
      size /= 1024;
      i++;
    }
    
    return '${size.toStringAsFixed(1)} ${units[i]}';
  }
  
  /// 格式化持续时间
  String get formattedDuration {
    if (duration.inSeconds < 60) {
      return '${duration.inSeconds}秒';
    } else {
      final minutes = duration.inMinutes;
      final seconds = duration.inSeconds % 60;
      return '$minutes分$seconds秒';
    }
  }
  
  @override
  String toString() {
    return 'CleanupHistory{id: $id, timestamp: $timestamp, type: $type, level: $level, success: $success, freedSpace: $freedSpace, duration: $duration, details: $details}';
  }
}
