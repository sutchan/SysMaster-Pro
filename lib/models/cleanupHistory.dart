/// 文件名: cleanupHistory.dart
/// 版本号: 1.0.4
/// 更新日期: 2025-06-17
/// 描述: 清理历史记录模型，管理清理操作的历史记录和统计信息
import 'dart:convert';
import 'dart:io';
import 'dart:core';
import 'package:path_provider/path_provider.dart';
import '../modules/logManager.dart' as log;

/// Cleanup history item class
class CleanupHistoryItem {
  final String id;
  final String name;
  final DateTime timestamp;
  final int filesCleaned;
  final int bytesFreed;
  final String category;
  final String details;

  CleanupHistoryItem({
    required this.id,
    required this.name,
    required this.timestamp,
    this.filesCleaned = 0,
    this.bytesFreed = 0,
    this.category = 'system',
    this.details = '',
  });

  /// Create CleanupHistoryItem from JSON
  factory CleanupHistoryItem.fromJson(Map<String, dynamic> json) {
    return CleanupHistoryItem(
      id: json['id'],
      name: json['name'],
      timestamp: DateTime.parse(json['timestamp']),
      filesCleaned: json['filesCleaned'] ?? 0,
      bytesFreed: json['bytesFreed'] ?? 0,
      category: json['category'] ?? 'system',
      details: json['details'] ?? '',
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'timestamp': timestamp.toIso8601String(),
      'filesCleaned': filesCleaned,
      'bytesFreed': bytesFreed,
      'category': category,
      'details': details,
    };
  }

  /// Format bytes to human readable string
  String formatBytes() {
    if (bytesFreed < 1024) {
      return '$bytesFreed B';
    } else if (bytesFreed < 1024 * 1024) {
      return '${(bytesFreed / 1024).toStringAsFixed(2)} KB';
    } else if (bytesFreed < 1024 * 1024 * 1024) {
      return '${(bytesFreed / (1024 * 1024)).toStringAsFixed(2)} MB';
    } else {
      return '${(bytesFreed / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
  }
}

/// Cleanup history manager class
class CleanupHistoryManager {
  static final CleanupHistoryManager _instance =
      CleanupHistoryManager._internal();
  final String _fileName = 'cleanup_history.json';
  List<CleanupHistoryItem>? _history;
  static bool _isInitialized = false;

  /// Private constructor
  CleanupHistoryManager._internal();

  /// Factory constructor
  factory CleanupHistoryManager() {
    return _instance;
  }

  /// Initialize the history manager
  Future<void> initialize() async {
    if (_isInitialized) return;
    await _loadHistory();
    _isInitialized = true;
  }

  /// Get cleanup history
  Future<List<CleanupHistoryItem>> getHistory() async {
    if (!_isInitialized) {
      await initialize();
    }
    return _history ?? [];
  }

  /// Add a history item
  Future<void> addHistoryItem(CleanupHistoryItem item) async {
    if (!_isInitialized) {
      await initialize();
    }
    _history ??= [];
    _history!.add(item);

    // Limit history to 100 items
    if (_history!.length > 100) {
      _history!.removeRange(0, _history!.length - 100);
    }

    await _saveHistory();
  }

  /// Delete a history item by ID
  Future<void> deleteHistoryItem(String id) async {
    if (!_isInitialized) {
      await initialize();
    }
    _history?.removeWhere((item) => item.id == id);
    await _saveHistory();
  }

  /// Clear all history
  Future<void> clearAllHistory() async {
    if (!_isInitialized) {
      await initialize();
    }
    _history?.clear();
    await _saveHistory();
  }

  /// Get history by date range
  Future<List<CleanupHistoryItem>> getHistoryByDateRange(
      DateTime startDate, DateTime endDate) async {
    if (!_isInitialized) {
      await initialize();
    }
    if (_history == null) return [];

    return _history!.where((item) {
      final itemDate = DateTime(
          item.timestamp.year, item.timestamp.month, item.timestamp.day);
      final start = DateTime(startDate.year, startDate.month, startDate.day);
      final end = DateTime(endDate.year, endDate.month, endDate.day);
      return itemDate.isAfter(start.subtract(Duration(days: 1))) &&
          itemDate.isBefore(end.add(Duration(days: 1)));
    }).toList();
  }

  /// Get cleanup statistics
  Future<Map<String, dynamic>> getStatistics() async {
    if (!_isInitialized) {
      await initialize();
    }
    if (_history == null || _history!.isEmpty) {
      return {
        'totalCleanups': 0,
        'totalFilesCleaned': 0,
        'totalBytesFreed': 0,
        'averageCleanupSize': 0,
      };
    }

    final totalFilesCleaned =
        _history!.fold(0, (int sum, item) => sum + item.filesCleaned);
    final totalBytesFreed =
        _history!.fold(0, (int sum, item) => sum + item.bytesFreed);

    return {
      'totalCleanups': _history!.length,
      'totalFilesCleaned': totalFilesCleaned,
      'totalBytesFreed': totalBytesFreed,
      'averageCleanupSize': totalBytesFreed / _history!.length,
    };
  }

  /// Load history from file
  Future<void> _loadHistory() async {
    try {
      final file = await _getHistoryFile();
      if (!file.existsSync()) {
        _history = [];
        return;
      }

      final jsonString = await file.readAsString();
      if (jsonString.isEmpty) {
        _history = [];
        return;
      }

      final jsonList = jsonDecode(jsonString) as List<dynamic>;
      _history = jsonList
          .map((json) =>
              CleanupHistoryItem.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      log.LogManager.logError(
          'Error loading cleanup history: $e', 'CleanupHistoryManager');
      _history = [];
    }
  }

  /// Save history to file
  Future<void> _saveHistory() async {
    if (_history == null) return;

    try {
      final file = await _getHistoryFile();
      final jsonList = _history!.map((item) => item.toJson()).toList();
      await file.writeAsString(jsonEncode(jsonList));
    } catch (e) {
      log.LogManager.logError(
          'Error saving cleanup history: $e', 'CleanupHistoryManager');
    }
  }

  /// Get history file
  Future<File> _getHistoryFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$_fileName');
  }
}
