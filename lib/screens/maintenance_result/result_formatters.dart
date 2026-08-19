// lib/screens/maintenance_result/result_formatters.dart v1.6.7
import 'package:flutter/material.dart';
import '../../models/maintenance_result.dart';

/// 维护结果页的纯展示辅助函数集合。
///
/// 从 `maintenance_result_screen.dart` 抽离，保持单一职责：
/// 只负责「枚举 → 颜色 / 名称」与「时间 → 字符串」的映射，不含任何 UI 构建或副作用。
class ResultFormatters {
  const ResultFormatters._();

  /// 将 [Duration] 格式化为 `1h 2m 3s` 形式，自动省略高位为 0 的单位。
  static String formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m ${seconds}s';
    } else if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    }
    return '${seconds}s';
  }

  /// 将 [DateTime] 格式化为 `yyyy-MM-dd HH:mm`。
  static String formatDateTime(DateTime dateTime) {
    final y = dateTime.year.toString().padLeft(4, '0');
    final mo = dateTime.month.toString().padLeft(2, '0');
    final d = dateTime.day.toString().padLeft(2, '0');
    final h = dateTime.hour.toString().padLeft(2, '0');
    final mi = dateTime.minute.toString().padLeft(2, '0');
    return '$y-$mo-$d $h:$mi';
  }

  /// 整体维护状态对应的强调色。
  static Color statusColor(MaintenanceStatus status) {
    switch (status) {
      case MaintenanceStatus.success:
        return Colors.green;
      case MaintenanceStatus.partialSuccess:
        return Colors.orange;
      case MaintenanceStatus.failed:
        return Colors.red;
    }
  }

  /// 单个任务状态对应的强调色。
  static Color taskStatusColor(TaskStatus status) {
    switch (status) {
      case TaskStatus.success:
        return Colors.green;
      case TaskStatus.warning:
        return Colors.orange;
      case TaskStatus.skipped:
        return Colors.grey;
      case TaskStatus.failed:
        return Colors.red;
    }
  }

  /// 整体维护状态的中文名称。
  static String statusName(MaintenanceStatus status) {
    switch (status) {
      case MaintenanceStatus.success:
        return '成功';
      case MaintenanceStatus.partialSuccess:
        return '部分成功';
      case MaintenanceStatus.failed:
        return '失败';
    }
  }

  /// 单个任务状态的中文名称。
  static String taskStatusName(TaskStatus status) {
    switch (status) {
      case TaskStatus.success:
        return '成功';
      case TaskStatus.warning:
        return '警告';
      case TaskStatus.skipped:
        return '跳过';
      case TaskStatus.failed:
        return '失败';
    }
  }

  /// 任务状态对应的图标。
  static IconData taskStatusIcon(TaskStatus status) {
    switch (status) {
      case TaskStatus.success:
        return Icons.check_circle;
      case TaskStatus.warning:
        return Icons.warning;
      case TaskStatus.skipped:
        return Icons.remove_circle_outline;
      case TaskStatus.failed:
        return Icons.error;
    }
  }

  /// 历史列表头像使用的图标。
  static IconData historyAvatarIcon(MaintenanceStatus status) {
    switch (status) {
      case MaintenanceStatus.success:
        return Icons.check;
      case MaintenanceStatus.partialSuccess:
        return Icons.warning;
      case MaintenanceStatus.failed:
        return Icons.close;
    }
  }
}
