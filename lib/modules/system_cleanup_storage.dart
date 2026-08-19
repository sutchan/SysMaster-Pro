// lib/modules/system_cleanup_storage.dart v1.7.1
// 清理历史的 JSON 持久化层。从 `system_cleanup_impl.dart` 抽离，职责单一。
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show debugPrint;
import '../models/system_cleanup.dart';

/// 从 JSON 文件加载清理历史；文件缺失或损坏时返回空列表。
Future<List<CleanupHistory>> loadCleanupHistory(String storagePath) async {
  try {
    final historyFile = File('$storagePath/history.json');
    if (!historyFile.existsSync()) return [];
    final content = await historyFile.readAsString();
    final jsonList = json.decode(content) as List<dynamic>;
    final history = <CleanupHistory>[];
    for (final json in jsonList) {
      final map = json as Map<String, dynamic>;
      history.add(CleanupHistory(
        id: map['id'] as String,
        timestamp: DateTime.parse(map['timestamp'] as String),
        result: CleanupResult(
          fileCount: map['fileCount'] as int,
          freedSpace: map['freedSpace'] as int,
          successCount: map['successCount'] as int,
          failedCount: map['failedCount'] as int,
          cleanedTypes: parseCleanedTypes(map['cleanedTypes'] as List<dynamic>),
          startTime: DateTime.now(),
          endTime: DateTime.now(),
          errors: [],
        ),
        mode: map['mode'] as String? ?? 'manual',
        isManual: map['isManual'] as bool? ?? true,
      ));
    }
    return history;
  } catch (e) {
    debugPrint('加载清理历史失败: $e');
    return [];
  }
}

/// 将清理历史列表写入 JSON 文件。
Future<void> saveCleanupHistory(
    String storagePath, List<CleanupHistory> history) async {
  try {
    final historyFile = File('$storagePath/history.json');
    final jsonList = history.map((item) {
      return {
        'id': item.id,
        'timestamp': item.timestamp.toIso8601String(),
        'mode': item.mode,
        'isManual': item.isManual,
        'fileCount': item.result.fileCount,
        'freedSpace': item.result.freedSpace,
        'successCount': item.result.successCount,
        'failedCount': item.result.failedCount,
        'cleanedTypes': item.result.cleanedTypes
            .map((t) => t.toString().split('.').last)
            .toList(),
      };
    }).toList();
    await historyFile.writeAsString(json.encode(jsonList));
  } catch (e) {
    debugPrint('保存清理历史失败: $e');
  }
}

/// 将字符串类型列表解析为 [JunkType] 列表。
List<JunkType> parseCleanedTypes(List<dynamic> types) {
  return types.map((t) {
    switch (t as String) {
      case 'temporaryFiles':
        return JunkType.temporaryFiles;
      case 'cacheFiles':
        return JunkType.cacheFiles;
      case 'logFiles':
        return JunkType.logFiles;
      case 'browserCache':
        return JunkType.browserCache;
      case 'windowsUpdateTemp':
        return JunkType.windowsUpdateTemp;
      case 'appTempFiles':
        return JunkType.appTempFiles;
      case 'diagnosticLogs':
        return JunkType.diagnosticLogs;
      case 'eventLogs':
        return JunkType.eventLogs;
      case 'downloadCache':
        return JunkType.downloadCache;
      default:
        return JunkType.temporaryFiles;
    }
  }).toList();
}
