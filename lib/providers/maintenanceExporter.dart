/// 文件名: maintenanceExporter.dart
import 'systemMaintenanceProvider.dart';

/// 系统维护结果导出器
class MaintenanceExporter {
  /// 将系统维护状态导出为CSV格式
  static String exportToCsv(SystemMaintenanceState state) {
    final StringBuffer buffer = StringBuffer();

    // 写入CSV表头
    buffer.writeln('任务名称,状态,进度,清理大小(MB),错误信息');

    // 写入维护任务结果
    for (final result in state.taskResults) {
      final displayName = _getTaskDisplayName(result.type);
      final statusText = _getTaskStatusText(result.status);
      final cleanedSizeMB =
          (result.cleanedSize / (1024 * 1024)).toStringAsFixed(2);
      final errorMessage = result.errorMessage ?? '';

      // 转义CSV字段中的特殊字符
      final escapedDisplayName = _escapeCsvField(displayName);
      final escapedErrorMessage = _escapeCsvField(errorMessage);

      buffer.writeln(
          '$escapedDisplayName,$statusText,${result.progress},$cleanedSizeMB,$escapedErrorMessage');
    }

    return buffer.toString();
  }

  /// 获取任务显示名称
  static String _getTaskDisplayName(MaintenanceTaskType type) {
    switch (type) {
      case MaintenanceTaskType.systemFileCheck:
        return '系统文件检查';
      case MaintenanceTaskType.diskDefragmentation:
        return '磁盘碎片整理';
      case MaintenanceTaskType.systemFileCleanup:
        return '系统文件清理';
      case MaintenanceTaskType.serviceOptimization:
        return '系统服务优化';
      case MaintenanceTaskType.registryCleanup:
        return '注册表清理';
      case MaintenanceTaskType.startupOptimization:
        return '启动项优化';
      case MaintenanceTaskType.systemCacheCleanup:
        return '系统缓存清理';
      case MaintenanceTaskType.malwareScan:
        return '恶意软件扫描';
      default:
        return '未知任务';
    }
  }

  /// 获取任务状态文本
  static String _getTaskStatusText(MaintenanceTaskStatus status) {
    switch (status) {
      case MaintenanceTaskStatus.pending:
        return '等待中';
      case MaintenanceTaskStatus.inProgress:
        return '进行中';
      case MaintenanceTaskStatus.completed:
        return '已完成';
      case MaintenanceTaskStatus.failed:
        return '失败';
      case MaintenanceTaskStatus.skipped:
        return '已跳过';
      default:
        return '未知状态';
    }
  }

  /// 转义CSV字段中的特殊字符
  static String _escapeCsvField(String field) {
    if (field.contains(',') || field.contains('"') || field.contains('\n')) {
      // 转义双引号
      final escaped = field.replaceAll('"', '""');
      // 用双引号包裹整个字段
      return '"$escaped"';
    }
    return field;
  }
}
