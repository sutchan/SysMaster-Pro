// lib/screens/log_viewer/log_viewer_utils.dart v1.7.3
// 日志查看器的展示映射纯函数（从 log_viewer_screen.dart 抽离）。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/screens/log_viewer/log_models.dart';

/// 日志级别对应的颜色
Color levelColor(LogLevel level) {
  switch (level) {
    case LogLevel.info:
      return Colors.blue;
    case LogLevel.warning:
      return Colors.orange;
    case LogLevel.error:
      return Colors.red;
    case LogLevel.debug:
      return Colors.grey;
    case LogLevel.critical:
      return Colors.purple;
    case LogLevel.all:
      return Colors.blue;
  }
}

/// 日志级别对应的图标
IconData levelIcon(LogLevel level) {
  switch (level) {
    case LogLevel.info:
      return Icons.info;
    case LogLevel.warning:
      return Icons.warning;
    case LogLevel.error:
      return Icons.error;
    case LogLevel.debug:
      return Icons.bug_report;
    case LogLevel.critical:
      return Icons.priority_high;
    case LogLevel.all:
      return Icons.list;
  }
}

/// 格式化日志时间戳为相对时间
String formatTimestamp(DateTime timestamp) {
  final now = DateTime.now();
  final diff = now.difference(timestamp);

  if (diff.inSeconds < 60) {
    return '刚刚';
  } else if (diff.inMinutes < 60) {
    return '${diff.inMinutes}分钟前';
  } else if (diff.inHours < 24) {
    return '${diff.inHours}小时前';
  } else {
    return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
  }
}
