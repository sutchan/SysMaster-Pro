// cleanup_history_service.dart
// : 1.0.0
// : 2025-11-30
// ?
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/cleanup_history.dart';
import '../modules/log_manager.dart';

/// ?class CleanupHistoryService {
  static final CleanupHistoryService _instance = CleanupHistoryService._internal();
  factory CleanupHistoryService() => _instance;
  CleanupHistoryService._internal();

  /// 
  static const int _maxHistoryCount = 100;
  
  /// :?  static const String _historyFileName = 'cleanup_history.json';

  /// :
  Future<File> _getHistoryFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$_historyFileName');
  }

  /// 
  Future<bool> saveHistory(CleanupHistory history) async {
    try {
      final file = await _getHistoryFile();
      List<CleanupHistory> historyList = await getAllHistory();
      
      // ?      historyList.insert(0, history);
      
      // 
      if (historyList.length > _maxHistoryCount) {
        historyList = historyList.sublist(0, _maxHistoryCount);
      }
      
      // SON?      final jsonList = historyList.map((h) => h.toJson()).toList();
      await file.writeAsString(json.encode(jsonList));
      return true;
    } catch (e) {
      LogManager().logError(': $e', 'CleanupHistoryService');
      return false;
    }
  }

  /// ?  Future<List<CleanupHistory>> getAllHistory() async {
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
      return jsonList.map((json) => CleanupHistory.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      LogManager().logError(': $e', 'CleanupHistoryService');
      return [];
    }
  }

  /// 
  Future<List<CleanupHistory>> getHistoryByType(CleanupType type) async {
    final allHistory = await getAllHistory();
    return allHistory.where((h) => h.type == type).toList();
  }

  /// 
  Future<List<CleanupHistory>> getHistoryByDateRange(DateTime startDate, DateTime endDate) async {
    final allHistory = await getAllHistory();
    return allHistory.where((h) => 
      h.timestamp.isAfter(startDate) && h.timestamp.isBefore(endDate)
    ).toList();
  }

  /// ?  Future<bool> deleteHistory(String id) async {
    try {
      final file = await _getHistoryFile();
      List<CleanupHistory> historyList = await getAllHistory();
      
      historyList.removeWhere((h) => h.id == id);
      
      final jsonList = historyList.map((h) => h.toJson()).toList();
      await file.writeAsString(json.encode(jsonList));
      return true;
    } catch (e) {
      LogManager().logError(': $e', 'CleanupHistoryService');
      return false;
    }
  }

  /// ?  Future<bool> clearAllHistory() async {
    try {
      final file = await _getHistoryFile();
      if (await file.exists()) {
        await file.writeAsString(json.encode([]));
      }
      return true;
    } catch (e) {
      LogManager().logError(': $e', 'CleanupHistoryService');
      return false;
    }
  }

  /// 
  Future<CleanupHistoryStats> getHistoryStats() async {
    final allHistory = await getAllHistory();
    return CleanupHistoryStats.fromHistoryList(allHistory);
  }
}

