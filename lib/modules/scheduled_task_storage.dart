// lib/modules/scheduled_task_storage.dart v1.7.0
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show debugPrint;
import '../models/scheduled_task_models.dart';

// 定时任务与执行历史的 JSON 持久化层。
// 从 `scheduled_task_service.dart` 抽离，职责单一：仅负责磁盘读写，不含业务逻辑。

/// 从 JSON 文件加载任务列表；文件缺失或损坏时返回空列表。
Future<List<ScheduledTask>> loadTasksFromJson(String path) async {
  try {
    final file = File(path);
    if (!await file.exists()) return [];
    final content = await file.readAsString();
    final List<dynamic> jsonList = json.decode(content);
    return jsonList
        .map((e) => ScheduledTask.fromMap(e as Map<String, dynamic>))
        .toList();
  } catch (e) {
    debugPrint('加载任务失败: $e');
    return [];
  }
}

/// 将任务列表写入 JSON 文件。
Future<void> saveTasksToJson(String path, List<ScheduledTask> tasks) async {
  try {
    final file = File(path);
    await file.create(recursive: true);
    await file.writeAsString(json.encode(tasks.map((t) => t.toMap()).toList()));
  } catch (e) {
    debugPrint('保存任务失败: $e');
  }
}

/// 从 JSON 文件加载指定任务的历史记录；文件缺失或损坏时返回空列表。
Future<List<TaskExecutionHistory>> loadExecutionHistory(
    String path, String taskId) async {
  try {
    final file = File(path);
    if (!await file.exists()) return [];
    final content = await file.readAsString();
    final Map<String, dynamic> historyMap = json.decode(content);
    if (!historyMap.containsKey(taskId)) return [];
    final List<dynamic> historyList = historyMap[taskId] as List<dynamic>;
    return historyList
        .map((e) => TaskExecutionHistory.fromMap(e as Map<String, dynamic>))
        .toList();
  } catch (e) {
    debugPrint('加载执行历史失败: $e');
    return [];
  }
}

/// 将全部任务的执行历史写入 JSON 文件。
Future<void> saveExecutionHistory(
    String path, Map<String, List<TaskExecutionHistory>> history) async {
  try {
    final file = File(path);
    await file.create(recursive: true);
    await file.writeAsString(json.encode(history));
  } catch (e) {
    debugPrint('保存执行历史失败: $e');
  }
}
