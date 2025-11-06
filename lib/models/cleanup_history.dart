import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:path_provider/path_provider.dart';
import '../modules/log_manager.dart' as log;

/// 清理历史记录项
class CleanupHistoryItem {
  final String id;              // 唯一标识符
  final DateTime timestamp;      // 清理时间戳
  final int junkFileCount;       // 清理的垃圾文件数量
  final int registryKeyCount;    // 清理的注册表项数量
  final int startupItemCount;    // 优化的启动项数量
  final int serviceOptimizationCount; // 优化的服务数量
  final int memoryFreed;         // 释放的内存（字节）
  final int diskSpaceFreed;      // 释放的磁盘空间（字节）
  final String cleanupType;      // 清理类型 ("quick", "deep", "custom")
  final Map<String, dynamic> details; // 详细信息

  CleanupHistoryItem({
    required this.id,
    required this.timestamp,
    required this.junkFileCount,
    required this.registryKeyCount,
    required this.startupItemCount,
    required this.serviceOptimizationCount,
    required this.memoryFreed,
    required this.diskSpaceFreed,
    required this.cleanupType,
    required this.details,
  });

  /// 从JSON创建CleanupHistoryItem
  factory CleanupHistoryItem.fromJson(Map<String, dynamic> json) {
    return CleanupHistoryItem(
      id: json['id'] ?? '',
      timestamp: DateTime.parse(json['timestamp']),
      junkFileCount: json['junkFileCount'] ?? 0,
      registryKeyCount: json['registryKeyCount'] ?? 0,
      startupItemCount: json['startupItemCount'] ?? 0,
      serviceOptimizationCount: json['serviceOptimizationCount'] ?? 0,
      memoryFreed: json['memoryFreed'] ?? 0,
      diskSpaceFreed: json['diskSpaceFreed'] ?? 0,
      cleanupType: json['cleanupType'] ?? 'custom',
      details: json['details'] ?? {},
    );
  }

  /// 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'junkFileCount': junkFileCount,
      'registryKeyCount': registryKeyCount,
      'startupItemCount': startupItemCount,
      'serviceOptimizationCount': serviceOptimizationCount,
      'memoryFreed': memoryFreed,
      'diskSpaceFreed': diskSpaceFreed,
      'cleanupType': cleanupType,
      'details': details,
    };
  }

  /// 获取清理类型的显示名称
  String getCleanupTypeDisplayName() {
    switch (cleanupType) {
      case 'quick':
        return '快速清理';
      case 'deep':
        return '深度清理';
      case 'custom':
        return '自定义清理';
      default:
        return '其他清理';
    }
  }

  /// 格式化日期时间
  String formatDateTime() {
    return '${timestamp.year}-${_twoDigits(timestamp.month)}-${_twoDigits(timestamp.day)} ${_twoDigits(timestamp.hour)}:${_twoDigits(timestamp.minute)}';
  }

  /// 格式化字节数
  String formatBytes(int bytes) {
    if (bytes == 0) return '0 B';
    final k = 1024;
    final sizes = ['B', 'KB', 'MB', 'GB', 'TB'];
    final i = (bytes.toString().length / 3).floor();
    return '${(bytes / math.pow(k, i)).toStringAsFixed(2)} ${sizes[i]}';
  }

  String _twoDigits(int n) {
    return n.toString().padLeft(2, '0');
  }
}

/// 清理历史记录管理器
class CleanupHistoryManager {
  static final CleanupHistoryManager _instance = CleanupHistoryManager._private();
  static const String _fileName = 'cleanup_history.json';
  List<CleanupHistoryItem> _historyItems = [];
  bool _isInitialized = false;

  factory CleanupHistoryManager() {
    return _instance;
  }

  CleanupHistoryManager._private();

  /// 初始化历史记录管理器
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      await _loadHistory();
      _isInitialized = true;
    } catch (e) {
      log.LogManager.logError('初始化清理历史记录失败: $e', 'CleanupHistoryManager');
    }
  }

  /// 获取所有历史记录
  Future<List<CleanupHistoryItem>> getHistory() async {
    if (!_isInitialized) {
      await initialize();
    }
    return _historyItems.toList();
  }

  /// 添加新的清理记录
  Future<void> addHistoryItem(CleanupHistoryItem item) async {
    try {
      if (!_isInitialized) {
        await initialize();
      }
      
      _historyItems.add(item);
      // 保持历史记录不超过100条
      if (_historyItems.length > 100) {
        _historyItems = _historyItems.sublist(_historyItems.length - 100);
      }
      
      await _saveHistory();
      log.LogManager.logInfo('添加清理历史记录成功: ${item.id}', 'CleanupHistoryManager');
    } catch (e) {
      log.LogManager.logError('添加清理历史记录失败: $e', 'CleanupHistoryManager');
    }
  }

  /// 删除历史记录
  Future<void> deleteHistoryItem(String id) async {
    try {
      if (!_isInitialized) {
        await initialize();
      }
      
      _historyItems.removeWhere((item) => item.id == id);
      await _saveHistory();
      log.LogManager.logInfo('删除清理历史记录成功: $id', 'CleanupHistoryManager');
    } catch (e) {
      log.LogManager.logError('删除清理历史记录失败: $e', 'CleanupHistoryManager');
    }
  }

  /// 清空所有历史记录
  Future<void> clearAllHistory() async {
    try {
      if (!_isInitialized) {
        await initialize();
      }
      
      _historyItems.clear();
      await _saveHistory();
      log.LogManager.logInfo('清空所有清理历史记录成功', 'CleanupHistoryManager');
    } catch (e) {
      log.LogManager.logError('清空清理历史记录失败: $e', 'CleanupHistoryManager');
    }
  }

  /// 获取指定日期范围的历史记录
  Future<List<CleanupHistoryItem>> getHistoryByDateRange(DateTime start, DateTime end) async {
    if (!_isInitialized) {
      await initialize();
    }
    
    return _historyItems.where((item) {
      final itemDate = DateTime(item.timestamp.year, item.timestamp.month, item.timestamp.day);
      final startDate = DateTime(start.year, start.month, start.day);
      final endDate = DateTime(end.year, end.month, end.day);
      return itemDate.isAfter(startDate.subtract(Duration(days: 1))) && 
             itemDate.isBefore(endDate.add(Duration(days: 1)));
    }).toList();
  }

  /// 统计总清理信息
  Future<Map<String, dynamic>> getStatistics() async {
    if (!_isInitialized) {
      await initialize();
    }
    
    int totalJunkFiles = 0;
    int totalRegistryKeys = 0;
    int totalStartupItems = 0;
    int totalServiceOptimizations = 0;
    int totalMemoryFreed = 0;
    int totalDiskSpaceFreed = 0;
    
    for (var item in _historyItems) {
      totalJunkFiles += item.junkFileCount;
      totalRegistryKeys += item.registryKeyCount;
      totalStartupItems += item.startupItemCount;
      totalServiceOptimizations += item.serviceOptimizationCount;
      totalMemoryFreed += item.memoryFreed;
      totalDiskSpaceFreed += item.diskSpaceFreed;
    }
    
    return {
      'totalCleanups': _historyItems.length,
      'totalJunkFiles': totalJunkFiles,
      'totalRegistryKeys': totalRegistryKeys,
      'totalStartupItems': totalStartupItems,
      'totalServiceOptimizations': totalServiceOptimizations,
      'totalMemoryFreed': totalMemoryFreed,
      'totalDiskSpaceFreed': totalDiskSpaceFreed,
    };
  }

  /// 从文件加载历史记录
  Future<void> _loadHistory() async {
    try {
      final file = await _getHistoryFile();
      if (await file.exists()) {
        final contents = await file.readAsString();
        final List<dynamic> jsonList = jsonDecode(contents);
        _historyItems = jsonList.map((json) => CleanupHistoryItem.fromJson(json)).toList();
        // 按时间戳降序排序
        _historyItems.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      }
    } catch (e) {
      log.LogManager.logError('加载清理历史记录失败: $e', 'CleanupHistoryManager');
      _historyItems = [];
    }
  }

  /// 保存历史记录到文件
  Future<void> _saveHistory() async {
    try {
      final file = await _getHistoryFile();
      final jsonList = _historyItems.map((item) => item.toJson()).toList();
      await file.writeAsString(jsonEncode(jsonList));
    } catch (e) {
      log.LogManager.logError('保存清理历史记录失败: $e', 'CleanupHistoryManager');
    }
  }

  /// 获取历史记录文件
  Future<File> _getHistoryFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$_fileName');
  }
}