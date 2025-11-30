/// 文件名: cleanup_history_service.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-30
/// 描述: 清理历史服务，负责清理历史记录的保存、加载和管理
/// 作者: Sut

import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/cleanup_history.dart';
import '../modules/log_manager.dart' as log;

class CleanupHistoryService {
  /// 清理历史文件名
  static const String _historyFileName = 'cleanup_history.json';
  
  /// 最大历史记录数量
  static const int _maxHistoryCount = 100;
  
  /// 获取应用文档目录
  Future<Directory> _getAppDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    return directory;
  }
  
  /// 获取清理历史文件路径
  Future<String> _getHistoryFilePath() async {
    final directory = await _getAppDirectory();
    return '${directory.path}/$_historyFileName';
  }
  
  /// 保存清理历史记录
  /// 
  /// 将清理历史记录保存到本地存储，自动管理记录数量
  Future<bool> saveHistory(CleanupHistory history) async {
    try {
      final filePath = await _getHistoryFilePath();
      final file = File(filePath);
      
      List<CleanupHistory> historyList = [];
      
      // 如果文件存在，加载现有历史记录
      if (await file.exists()) {
        final content = await file.readAsString();
        final jsonList = jsonDecode(content) as List<dynamic>;
        historyList = jsonList.map((json) => CleanupHistory.fromJson(json)).toList();
      }
      
      // 添加新记录到开头
      historyList.insert(0, history);
      
      // 限制历史记录数量
      if (historyList.length > _maxHistoryCount) {
        historyList = historyList.sublist(0, _maxHistoryCount);
      }
      
      // 保存到文件
      final jsonList = historyList.map((item) => item.toJson()).toList();
      final content = jsonEncode(jsonList);
      await file.writeAsString(content);
      
      log.LogManager.logInfo('清理历史记录保存成功', 'CleanupHistoryService');
      return true;
    } catch (e) {
      log.LogManager.logError('保存清理历史记录失败: $e', 'CleanupHistoryService');
      return false;
    }
  }
  
  /// 获取所有清理历史记录
  /// 
  /// 从本地存储加载所有清理历史记录，按时间倒序排列
  Future<List<CleanupHistory>> getAllHistory() async {
    try {
      final filePath = await _getHistoryFilePath();
      final file = File(filePath);
      
      if (await file.exists()) {
        final content = await file.readAsString();
        final jsonList = jsonDecode(content) as List<dynamic>;
        final historyList = jsonList.map((json) => CleanupHistory.fromJson(json)).toList();
        log.LogManager.logInfo('清理历史记录加载成功，共 ${historyList.length} 条', 'CleanupHistoryService');
        return historyList;
      } else {
        log.LogManager.logInfo('清理历史文件不存在，返回空列表', 'CleanupHistoryService');
        return [];
      }
    } catch (e) {
      log.LogManager.logError('加载清理历史记录失败: $e', 'CleanupHistoryService');
      return [];
    }
  }
  
  /// 按类型获取清理历史记录
  /// 
  /// 根据清理类型过滤历史记录
  Future<List<CleanupHistory>> getHistoryByType(CleanupType type) async {
    final allHistory = await getAllHistory();
    return allHistory.where((history) => history.type == type).toList();
  }
  
  /// 按时间范围获取清理历史记录
  /// 
  /// 根据时间范围过滤历史记录
  Future<List<CleanupHistory>> getHistoryByTimeRange({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final allHistory = await getAllHistory();
    return allHistory.where((history) {
      if (startDate != null && history.timestamp.isBefore(startDate)) {
        return false;
      }
      if (endDate != null && history.timestamp.isAfter(endDate)) {
        return false;
      }
      return true;
    }).toList();
  }
  
  /// 删除指定的清理历史记录
  /// 
  /// 根据ID删除特定的清理历史记录
  Future<bool> deleteHistory(String id) async {
    try {
      final filePath = await _getHistoryFilePath();
      final file = File(filePath);
      
      if (await file.exists()) {
        final content = await file.readAsString();
        final jsonList = jsonDecode(content) as List<dynamic>;
        final historyList = jsonList.map((json) => CleanupHistory.fromJson(json)).toList();
        
        // 过滤掉要删除的记录
        final updatedList = historyList.where((history) => history.id != id).toList();
        
        // 保存更新后的列表
        final updatedJsonList = updatedList.map((item) => item.toJson()).toList();
        final updatedContent = jsonEncode(updatedJsonList);
        await file.writeAsString(updatedContent);
        
        log.LogManager.logInfo('清理历史记录删除成功', 'CleanupHistoryService');
        return true;
      }
      return false;
    } catch (e) {
      log.LogManager.logError('删除清理历史记录失败: $e', 'CleanupHistoryService');
      return false;
    }
  }
  
  /// 清空所有清理历史记录
  /// 
  /// 删除所有清理历史记录
  Future<bool> clearAllHistory() async {
    try {
      final filePath = await _getHistoryFilePath();
      final file = File(filePath);
      
      if (await file.exists()) {
        await file.writeAsString(jsonEncode([]));
        log.LogManager.logInfo('所有清理历史记录已清空', 'CleanupHistoryService');
        return true;
      }
      return true;
    } catch (e) {
      log.LogManager.logError('清空清理历史记录失败: $e', 'CleanupHistoryService');
      return false;
    }
  }
  
  /// 获取清理历史统计信息
  /// 
  /// 返回清理历史的统计数据，包括总记录数、成功记录数、释放的总空间等
  Future<CleanupHistoryStats> getHistoryStats() async {
    final allHistory = await getAllHistory();
    
    final totalCount = allHistory.length;
    final successCount = allHistory.where((h) => h.success).length;
    final totalFreedSpace = allHistory.fold(0, (sum, h) => sum + h.freedSpace);
    
    // 按类型统计
    final typeStats = <CleanupType, int>{};
    for (final type in CleanupType.values) {
      typeStats[type] = allHistory.where((h) => h.type == type).length;
    }
    
    return CleanupHistoryStats(
      totalCount: totalCount,
      successCount: successCount,
      totalFreedSpace: totalFreedSpace,
      typeStats: typeStats,
    );
  }
}

/// 清理历史统计信息类
class CleanupHistoryStats {
  /// 总记录数
  final int totalCount;
  
  /// 成功记录数
  final int successCount;
  
  /// 释放的总空间（字节）
  final int totalFreedSpace;
  
  /// 按类型统计的记录数
  final Map<CleanupType, int> typeStats;
  
  /// 构造函数
  CleanupHistoryStats({
    required this.totalCount,
    required this.successCount,
    required this.totalFreedSpace,
    required this.typeStats,
  });
  
  /// 格式化释放的总空间
  String get formattedTotalFreedSpace {
    if (totalFreedSpace == 0) return '0 B';
    
    final units = ['B', 'KB', 'MB', 'GB', 'TB'];
    int i = 0;
    double size = totalFreedSpace.toDouble();
    
    while (size >= 1024 && i < units.length - 1) {
      size /= 1024;
      i++;
    }
    
    return '${size.toStringAsFixed(1)} ${units[i]}';
  }
  
  /// 成功率
  double get successRate {
    if (totalCount == 0) return 0.0;
    return (successCount / totalCount) * 100;
  }
  
  @override
  String toString() {
    return 'CleanupHistoryStats{totalCount: $totalCount, successCount: $successCount, totalFreedSpace: $totalFreedSpace, typeStats: $typeStats}';
  }
}
