// lib/screens/cleanup_history/cleanup_history_utils.dart v1.7.1
// 清理历史的展示映射纯函数（从 cleanup_history_screen.dart 抽离）。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/models/cleanup_history.dart';

/// 格式化字节数
String formatBytes(int bytes) {
  if (bytes <= 0) return '0 B';
  const k = 1024;
  final units = ['B', 'KB', 'MB', 'GB', 'TB'];
  int i = 0;
  double dBytes = bytes.toDouble();
  while (dBytes >= k && i < units.length - 1) {
    dBytes /= k;
    i++;
  }
  return '${dBytes.toStringAsFixed(1)} ${units[i]}';
}

/// 格式化时长
String formatDuration(Duration duration) {
  final minutes = duration.inMinutes;
  final seconds = duration.inSeconds % 60;
  if (minutes > 0) {
    return '$minutes分$seconds秒';
  }
  return '$seconds秒';
}

/// 清理类型对应颜色
Color cleanupTypeColor(CleanupType type) {
  switch (type) {
    case CleanupType.memory:
      return Colors.blue;
    case CleanupType.systemJunk:
      return Colors.green;
    case CleanupType.registry:
      return Colors.orange;
    case CleanupType.diskDefrag:
      return Colors.indigo;
    case CleanupType.full:
      return Colors.red;
  }
}

/// 清理类型对应图标
IconData cleanupTypeIcon(CleanupType type) {
  switch (type) {
    case CleanupType.memory:
      return Icons.memory;
    case CleanupType.systemJunk:
      return Icons.cleaning_services;
    case CleanupType.registry:
      return Icons.build;
    case CleanupType.diskDefrag:
      return Icons.storage;
    case CleanupType.full:
      return Icons.cleaning_services;
  }
}

/// 清理类型标题
String cleanupTitle(CleanupType type) {
  switch (type) {
    case CleanupType.memory:
      return '内存清理';
    case CleanupType.systemJunk:
      return '系统垃圾清理';
    case CleanupType.registry:
      return '注册表清理';
    case CleanupType.diskDefrag:
      return '磁盘碎片整理';
    case CleanupType.full:
      return '全面清理';
  }
}

/// 清理描述（含等级）
String cleanupDescription(CleanupType type, CleanupLevel level) {
  String levelDesc = '';
  switch (level) {
    case CleanupLevel.light:
      levelDesc = '轻度';
      break;
    case CleanupLevel.medium:
      levelDesc = '中度';
      break;
    case CleanupLevel.deep:
      levelDesc = '深度';
      break;
  }
  switch (type) {
    case CleanupType.memory:
      return '释放系统内存资源';
    case CleanupType.systemJunk:
      return '$levelDesc清理系统垃圾文件';
    case CleanupType.registry:
      return '清理无效注册表项';
    case CleanupType.diskDefrag:
      return '整理磁盘碎片';
    case CleanupType.full:
      return '$levelDesc全面系统清理';
  }
}

/// 格式化时间戳为相对时间
String formatTimestamp(DateTime timestamp) {
  final now = DateTime.now();
  final diff = now.difference(timestamp);

  if (diff.inMinutes < 1) {
    return '刚刚';
  } else if (diff.inMinutes < 60) {
    return '${diff.inMinutes}分钟前';
  } else if (diff.inHours < 24) {
    return '${diff.inHours}小时前';
  } else if (diff.inDays < 7) {
    return '${diff.inDays}天前';
  } else {
    return '${timestamp.year}-${timestamp.month.toString().padLeft(2, '0')}-${timestamp.day.toString().padLeft(2, '0')}';
  }
}
