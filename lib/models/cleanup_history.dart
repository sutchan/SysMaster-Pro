import 'dart:convert';
import 'dart:io';
import 'dart:core';
import 'package:path_provider/path_provider.dart';
import '../modules/log_manager.dart' as log;

/// 娓呯悊閸樺棗褰剁拋鏉跨秿妞?class CleanupHistoryItem {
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

  /// 娴犲东SON閸掓稑缂揅leanupHistoryItem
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

  /// 鏉烆剚宕叉稉绡擲ON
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

  /// 閺嶇厧绱￠崠鏍с亣鐏忓繑妯夌粈?  String formatBytes() {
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

/// 娓呯悊閸樺棗褰剁拋鏉跨秿缁狅紕鎮婄猾?class CleanupHistoryManager {
  static final CleanupHistoryManager _instance =
      CleanupHistoryManager._internal();
  final String _fileName = 'cleanup_history.json';
  List<CleanupHistoryItem>? _history;
  static bool _isInitialized = false;

  /// 缁変焦婀侀弸鍕偓鐘插毐閺?  CleanupHistoryManager._internal();

  /// 閼惧嘲褰囬崡鏇氱伐鐎圭偘绶?  factory CleanupHistoryManager() {
    return _instance;
  }

  /// 閸掓繂顫愰崠鏍у坊閸欒尪顔囪ぐ?  Future<void> initialize() async {
    if (_isInitialized) return;
    await _loadHistory();
    _isInitialized = true;
  }

  /// 閼惧嘲褰囬幍鈧張澶婂坊閸欒尪顔囪ぐ?  Future<List<CleanupHistoryItem>> getHistory() async {
    if (!_isInitialized) {
      await initialize();
    }
    return _history ?? [];
  }

  /// 濞ｈ濮為崢鍡楀蕉鐠佹澘缍嶆い?  Future<void> addHistoryItem(CleanupHistoryItem item) async {
    if (!_isInitialized) {
      await initialize();
    }
    _history ??= [];
    _history!.add(item);

    // 娣囨繃瀵旈崢鍡楀蕉鐠佹澘缍嶆稉宥堢Т鏉?00閺?    if (_history!.length > 100) {
      _history!.removeRange(0, _history!.length - 100);
    }

    await _saveHistory();
  }

  /// 閸掔娀娅庨崢鍡楀蕉鐠佹澘缍嶆い?  Future<void> deleteHistoryItem(String id) async {
    if (!_isInitialized) {
      await initialize();
    }
    _history?.removeWhere((item) => item.id == id);
    await _saveHistory();
  }

  /// 濞撳懐鈹栭幍鈧張澶婂坊閸欒尪顔囪ぐ?  Future<void> clearAllHistory() async {
    if (!_isInitialized) {
      await initialize();
    }
    _history?.clear();
    await _saveHistory();
  }

  /// 閹稿妫╅張鐔诲瘱閸ョ骞忛崣鏍у坊閸欒尪顔囪ぐ?  Future<List<CleanupHistoryItem>> getHistoryByDateRange(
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

  /// 閼惧嘲褰囨竻鐞嗙紒鐔活吀娣団剝浼?  Future<Map<String, dynamic>> getStatistics() async {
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

  /// 閸旂姾娴囬崢鍡楀蕉鐠佹澘缍?  Future<void> _loadHistory() async {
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
      log.LogManager.logError('閸旂姾娴囨竻鐞嗛崢鍡楀蕉鐠佹澘缍嶉敊璇? $e', 'CleanupHistoryManager');
      _history = [];
    }
  }

  /// 娣囨繂鐡ㄩ崢鍡楀蕉鐠佹澘缍?  Future<void> _saveHistory() async {
    if (_history == null) return;

    try {
      final file = await _getHistoryFile();
      final jsonList = _history!.map((item) => item.toJson()).toList();
      await file.writeAsString(jsonEncode(jsonList));
    } catch (e) {
      log.LogManager.logError('娣囨繂鐡ㄦ竻鐞嗛崢鍡楀蕉鐠佹澘缍嶉敊璇? $e', 'CleanupHistoryManager');
    }
  }

  /// 閼惧嘲褰囬崢鍡楀蕉鐠佹澘缍嶆枃浠?  Future<File> _getHistoryFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$_fileName');
  }
}

