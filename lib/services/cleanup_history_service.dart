// cleanup_history_service.dart
// 版本: 1.0.0
// 更新日期: 2025-11-30
// 清理历史服务，负责管理清理历史记录

import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/cleanup_history.dart';
import '../modules/log_manager.dart';

/// 清理历史服务类
class CleanupHistoryService {
  static final CleanupHistoryService _instance = CleanupHistoryService._internal();
  factory CleanupHistoryService() => _instance;
  CleanupHistoryService._internal();

  /// 最大保存的历史记录数量
  static const int _maxHistoryCount = 100;
  
  /// 历史记录文件名
  static const String _historyFileName = 'cleanup_history.json';

  /// 获取历史记录文件路径
  Future<File> _getHistoryFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$_historyFileName');
  }

  /// 保存清理历史记录
  Future<bool> saveHistory(CleanupHistory history) async {
    try {
      final file = await _getHistoryFile();
      List<CleanupHistory> historyList = await getAllHistory();
      
      // 添加新记录到列表开头
      historyList.insert(0, history);
      
      // 限制历史记录数量
      if (historyList.length > _maxHistoryCount) {
        historyList = historyList.sublist(0, _maxHistoryCount);
      }
      
      // 转换为JSON并保存
      final jsonList = historyList.map((h) => h.toJson()).toList();
      await file.writeAsString(json.encode(jsonList));
      return true;
    } catch (e) {
      LogManager().logError('保存清理历史失败: $e', 'CleanupHistoryService');
      return false;
    }
  }

  /// 获取所有清理历史记录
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
      return jsonList.map((json) => CleanupHistory.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      LogManager().logError('获取清理历史失败: $e', 'CleanupHistoryService');
      return [];
    }
  }

  /// 根据清理类型过滤历史记录
  Future<List<CleanupHistory>> getHistoryByType(CleanupType type) async {
    final allHistory = await getAllHistory();
    return allHistory.where((h) => h.type == type).toList();
  }

  /// 根据时间范围过滤历史记录
  Future<List<CleanupHistory>> getHistoryByDateRange(DateTime startDate, DateTime endDate) async {
    final allHistory = await getAllHistory();
    return allHistory.where((h) => 
      h.timestamp.isAfter(startDate) && h.timestamp.isBefore(endDate)
    ).toList();
  }

  /// 删除指定的清理历史记录
  Future<bool> deleteHistory(String id) async {
    try {
      final file = await _getHistoryFile();
      List<CleanupHistory> historyList = await getAllHistory();
      
      historyList.removeWhere((h) => h.id == id);
      
      final jsonList = historyList.map((h) => h.toJson()).toList();
      await file.writeAsString(json.encode(jsonList));
      return true;
    } catch (e) {
      LogManager().logError('删除清理历史失败: $e', 'CleanupHistoryService');
      return false;
    }
  }

  /// 清空所有清理历史记录
  Future<bool> clearAllHistory() async {
    try {
      final file = await _getHistoryFile();
      if (await file.exists()) {
        await file.writeAsString(json.encode([]));
      }
      return true;
    } catch (e) {
      LogManager().logError('清空清理历史失败: $e', 'CleanupHistoryService');
      return false;
    }
  }

  /// 获取清理历史统计信息
  Future<CleanupHistoryStats> getHistoryStats() async {
    final allHistory = await getAllHistory();
    return CleanupHistoryStats.fromHistoryList(allHistory);
  }
}
