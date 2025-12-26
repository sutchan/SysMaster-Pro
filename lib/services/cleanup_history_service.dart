// 文件?cleanup_history_service.dart
// 版本: 1.0.8
// 更新日期: 2025-12-01
// 作? Sut
// 描述: 清理历史绠悊服务锛岀敤浜庣鐞嗙郴缁熸竻鐞嗘搷浣滅殑历史记?
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/cleanup_history.dart';
import '../modules/log_manager.dart';

// 清理历史绠悊服务锛岀敤浜庣鐞嗙郴缁熸竻鐞嗘搷浣滅殑历史记?
class CleanupHistoryService {
  static final CleanupHistoryService _instance =
      CleanupHistoryService._internal();
  factory CleanupHistoryService() => _instance;
  CleanupHistoryService._internal();
  // Maximum number of history records to keep
  static const int _maxHistoryCount = 100;
  // Name of the history file
  static const String _historyFileName = 'cleanup_history.json';
  // Get the history file path
  Future<File> _getHistoryFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$_historyFileName');
  }

  // Save cleanup history record
  Future<bool> saveHistory(CleanupHistory history) async {
    try {
      final file = await _getHistoryFile();
      List<CleanupHistory> historyList = await getAllHistory();
      // Add new history to the beginning
      historyList.insert(0, history);
      // Keep only the most recent records
      if (historyList.length > _maxHistoryCount) {
        historyList = historyList.sublist(0, _maxHistoryCount);
      }
      // Convert to JSON and write to file
      final jsonList = historyList.map((h) => h.toJson()).toList();
      await file.writeAsString(json.encode(jsonList));
      return true;
    } catch (e) {
      LogManager().logError(
          'Failed to save cleanup history: $e', 'CleanupHistoryService');
      return false;
    }
  }

  // Get all cleanup history records
  Future<List<CleanupHistory>> getAllHistory() async {
    try {
      final file = await _getHistoryFile();
      if (!await file.exists()) {
        return [];
      }
      final jsonString = await file.readAsString();
      if (jsonString.isEmpty) {
        return [];
      }
      final jsonList = json.decode(jsonString) as List<dynamic>;
      return jsonList
          .map((json) => CleanupHistory.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      LogManager().logError(
          'Failed to get cleanup history: $e', 'CleanupHistoryService');
      return [];
    }
  }

  // Get cleanup history by type
  Future<List<CleanupHistory>> getHistoryByType(CleanupType type) async {
    final allHistory = await getAllHistory();
    return allHistory.where((h) => h.type == type).toList();
  }

  // Get cleanup history by date range
  Future<List<CleanupHistory>> getHistoryByDateRange(
      DateTime startDate, DateTime endDate) async {
    final allHistory = await getAllHistory();
    return allHistory
        .where((h) =>
            h.timestamp.isAfter(startDate) && h.timestamp.isBefore(endDate))
        .toList();
  }

  // Delete a specific cleanup history record
  Future<bool> deleteHistory(String id) async {
    try {
      final file = await _getHistoryFile();
      List<CleanupHistory> historyList = await getAllHistory();
      historyList.removeWhere((h) => h.id == id);
      final jsonList = historyList.map((h) => h.toJson()).toList();
      await file.writeAsString(json.encode(jsonList));
      return true;
    } catch (e) {
      LogManager().logError(
          'Failed to delete cleanup history: $e', 'CleanupHistoryService');
      return false;
    }
  }

  // Clear all cleanup history records
  Future<bool> clearAllHistory() async {
    try {
      final file = await _getHistoryFile();
      if (await file.exists()) {
        await file.writeAsString(json.encode([]));
      }
      return true;
    } catch (e) {
      LogManager().logError(
          'Failed to clear cleanup history: $e', 'CleanupHistoryService');
      return false;
    }
  }

  // Get cleanup history statistics
  Future<CleanupHistoryStats> getHistoryStats() async {
    final allHistory = await getAllHistory();
    return CleanupHistoryStats.fromList(allHistory);
  }
}
