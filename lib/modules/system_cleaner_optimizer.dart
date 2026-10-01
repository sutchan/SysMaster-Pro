// 系统清理优化器（瘦壳）：清理逻辑下沉到 system_cleaner_optimizer_clean_mixin.dart，
// 系统优化与磁盘分析逻辑下沉到 system_cleaner_optimizer_optimize_mixin.dart
// （part 共享同一 library，私有字段可见）。共享日志、历史服务、UUID 以及
// 清理历史记录与描述/格式化助手驻留 SystemCleanerOptimizerBase。
import 'dart:async';
import 'dart:io';
import 'package:uuid/uuid.dart';
import 'package:sysmaster_pro/models/system_cleanup.dart';
import 'package:sysmaster_pro/models/optimization_result.dart';
import 'package:sysmaster_pro/models/cleanup_history.dart' as cleanup_history;
import 'package:sysmaster_pro/services/file/cleanup_history_service.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';

part 'system_cleaner_optimizer_clean_mixin.dart';
part 'system_cleaner_optimizer_disk_mixin.dart';
part 'system_cleaner_optimizer_optimize_mixin.dart';

/// 系统清理优化器共享基础：日志管理器、历史服务、UUID 与通用助手。
class SystemCleanerOptimizerBase {
  /// 日志管理器实例。
  final LogManager _logManager;

  /// 清理历史服务。
  final CleanupHistoryService _historyService;

  /// UUID 生成器（用于历史记录 id）。
  final Uuid _uuid = const Uuid();

  SystemCleanerOptimizerBase(this._logManager)
    : _historyService = CleanupHistoryService();

  /// 记录一次清理操作到历史。
  Future<void> _recordCleanupHistory(
    List<JunkFile> files,
    int cleanedCount,
    int cleanedSize,
    List<String> errors,
  ) async {
    try {
      final history = cleanup_history.CleanupHistory(
        id: _uuid.v4(),
        timestamp: DateTime.now(),
        type: cleanup_history.CleanupType.systemJunk,
        level: cleanup_history.CleanupLevel.medium,
        success: errors.isEmpty,
        freedSpace: cleanedSize,
        duration: const Duration(seconds: 0),
        details:
            '清理 $cleanedCount 个文件'
            '${errors.isEmpty ? '' : '，失败 ${errors.length} 项'}',
      );
      await _historyService.saveHistory(history);
    } on Object catch (e) {
      await _logManager.logError(
        'Failed to record cleanup history: $e',
        'SystemCleanerOptimizer',
      );
    }
  }

  /// 获取文件扩展名描述。
  String getExtensionDescription(String extension) {
    final descriptions = {
      '.exe': '可执行文件',
      '.dll': '动态链接库',
      '.txt': '文本文件',
      '.doc': 'Word文档',
      '.docx': 'Word文档',
      '.pdf': 'PDF文件',
      '.jpg': '图片文件',
      '.jpeg': '图片文件',
      '.png': '图片文件',
      '.mp3': '音频文件',
      '.mp4': '视频文件',
      '.zip': '压缩文件',
      '.rar': '压缩文件',
      '.7z': '压缩文件',
      '.sys': '系统文件',
      '.log': '日志文件',
      '.tmp': '临时文件',
      '.cache': '缓存文件',
    };
    return descriptions[extension.toLowerCase()] ?? '其他文件';
  }

  /// 获取垃圾文件类型描述。
  String getJunkTypeDescription(JunkType type) {
    final descriptions = {
      JunkType.temporaryFiles: '临时文件',
      JunkType.cacheFiles: '缓存文件',
      JunkType.logFiles: '日志文件',
      JunkType.browserCache: '浏览器缓存',
      JunkType.windowsUpdateTemp: 'Windows更新临时文件',
      JunkType.appTempFiles: '应用临时文件',
      JunkType.diagnosticLogs: '诊断日志',
      JunkType.eventLogs: '事件日志',
      JunkType.downloadCache: '下载缓存',
      JunkType.recycleBin: '回收站',
    };
    return descriptions[type] ?? '未知类型';
  }

  /// 获取优化类型描述。
  String getOptimizationTypeDescription(OptimizationType type) {
    final descriptions = {
      OptimizationType.defragmentDisk: '磁盘碎片整理',
      OptimizationType.cleanRegistry: '注册表清理',
      OptimizationType.optimizeServices: '服务优化',
      OptimizationType.optimizeStartup: '启动项优化',
    };
    return descriptions[type] ?? '未知优化类型';
  }

  /// 格式化文件大小（B/KB/MB/GB）。
  String formatFileSize(int size) {
    if (size < 1024) {
      return '$size B';
    } else if (size < 1024 * 1024) {
      return '${(size / 1024).toStringAsFixed(2)} KB';
    } else if (size < 1024 * 1024 * 1024) {
      return '${(size / (1024 * 1024)).toStringAsFixed(2)} MB';
    } else {
      return '${(size / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
  }
}

/// 系统清理优化器服务类。
class SystemCleanerOptimizer extends SystemCleanerOptimizerBase
    with SystemCleanerCleanMixin, SystemCleanerDiskMixin, SystemCleanerOptimizeMixin {
  SystemCleanerOptimizer(super.logManager);
}