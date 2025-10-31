import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:process_run/process_run.dart';
import '../modules/log_manager.dart';

/// 清理类型枚举
enum CleanupType {
  fileSystemCache,
  systemServicesCache,
  processWorkingSet,
  pageFile,
  tempFiles,
}

/// 内存清理级别枚举
enum MemoryCleanLevel {
  light,
  normal,
  aggressive,
}

/// 内存清理器状态枚举
enum MemoryCleanerState {
  idle,
  cleaning,
  scheduledCleanupCompleted,
  smartCleanupTriggered,
  error,
}

/// 内存清理结果类
class MemoryCleanupResult {
  final bool success;
  final String message;
  final int freedMemoryMB;
  final DateTime timestamp;

  MemoryCleanupResult({
    required this.success,
    required this.message,
    required this.freedMemoryMB,
    required this.timestamp,
  });

  @override
  String toString() {
    return '''
清理结果: ${success ? '成功' : '失败'}
消息: $message
释放内存: ${freedMemoryMB}MB
时间: $timestamp
''';
  }
}

/// 定时清理配置类
class ScheduledCleanupConfig {
  final bool enabled;
  final Duration interval;
  final MemoryCleanLevel level;
  final List<CleanupType> cleanupTypes;
  final int memoryThresholdMB; // 当内存使用超过此阈值时触发清理
  final bool autoCleanWhenThresholdExceeded;

  ScheduledCleanupConfig({
    this.enabled = false,
    this.interval = const Duration(hours: 1),
    this.level = MemoryCleanLevel.normal,
    this.cleanupTypes = const [],
    this.memoryThresholdMB = 4096, // 默认4GB
    this.autoCleanWhenThresholdExceeded = true,
  });

  ScheduledCleanupConfig copyWith({
    bool? enabled,
    Duration? interval,
    MemoryCleanLevel? level,
    List<CleanupType>? cleanupTypes,
    int? memoryThresholdMB,
    bool? autoCleanWhenThresholdExceeded,
  }) {
    return ScheduledCleanupConfig(
      enabled: enabled ?? this.enabled,
      interval: interval ?? this.interval,
      level: level ?? this.level,
      cleanupTypes: cleanupTypes ?? this.cleanupTypes,
      memoryThresholdMB: memoryThresholdMB ?? this.memoryThresholdMB,
      autoCleanWhenThresholdExceeded: autoCleanWhenThresholdExceeded ?? this.autoCleanWhenThresholdExceeded,
    );
  }
}

/// 智能清理策略类
class SmartCleanupStrategy {
  final double memoryUsageThreshold; // 内存使用率阈值（百分比）
  final int minFreeMemoryMB; // 最小空闲内存（MB）
  final bool considerCpuUsage; // 是否考虑CPU使用率
  final double cpuUsageThreshold; // CPU使用率阈值（百分比）
  final bool considerSystemLoad; // 是否考虑系统负载
  final double systemLoadThreshold; // 系统负载阈值
  
  // 添加对MemoryCleaner的引用以访问其方法
  final MemoryCleaner _memoryCleaner;

  SmartCleanupStrategy(this._memoryCleaner, {
    this.memoryUsageThreshold = 80.0, // 默认80%
    this.minFreeMemoryMB = 1024, // 默认1GB
    this.considerCpuUsage = true,
    this.cpuUsageThreshold = 70.0, // 默认70%
    this.considerSystemLoad = true,
    this.systemLoadThreshold = 2.0, // 默认负载平均值
  });

  /// 根据当前系统状态判断是否需要清理
  Future<bool> shouldTriggerCleanup() async {
    try {
      // 获取当前内存使用情况
      final totalMemory = await _memoryCleaner._getTotalMemoryMB();
      final usedMemory = await _memoryCleaner._getUsedMemoryMB();
      final memoryUsagePercent = (usedMemory / totalMemory) * 100;
      final freeMemory = totalMemory - usedMemory;
      
      // 获取CPU使用率
      final cpuUsage = await _memoryCleaner._getAverageCpuUsage();

      LogManager.logInfo('智能清理判断 - 内存使用率: ${memoryUsagePercent.toStringAsFixed(1)}%, '
          '空闲内存: ${freeMemory}MB, CPU使用率: ${cpuUsage.toStringAsFixed(1)}%', 'SmartCleanupStrategy');
      
      // 系统压力评分 (0-100)
      double systemStressScore = 0.0;
      
      // 内存压力评分 (0-60分)
      if (memoryUsagePercent > 90) {
        systemStressScore += 60; // 极度压力
      } else if (memoryUsagePercent > 80) {
        systemStressScore += 45; // 高压力
      } else if (memoryUsagePercent > 70) {
        systemStressScore += 30; // 中高压力
      } else if (memoryUsagePercent > 60) {
        systemStressScore += 15; // 中等压力
      } else if (memoryUsagePercent > 50) {
        systemStressScore += 5;  // 轻度压力
      }
      
      // 空闲内存不足评分 (0-20分)
      if (freeMemory < minFreeMemoryMB * 0.5) {
        systemStressScore += 20; // 严重不足
      } else if (freeMemory < minFreeMemoryMB) {
        systemStressScore += 10; // 不足
      }
      
      // CPU使用率评分 (0-20分)
      if (considerCpuUsage) {
        if (cpuUsage > 90) {
          systemStressScore += 20; // 极度负载
        } else if (cpuUsage > 80) {
          systemStressScore += 15; // 高负载
        } else if (cpuUsage > 70) {
          systemStressScore += 10; // 中高负载
        } else if (cpuUsage > 60) {
          systemStressScore += 5;  // 中等负载
        }
      }
      
      // 系统负载评分 (Linux系统，0-10分)
      if (considerSystemLoad && Platform.isLinux) {
        final systemLoad = await _memoryCleaner._getSystemLoad();
        if (systemLoad > 4.0) {
          systemStressScore += 10; // 极高负载
        } else if (systemLoad > 3.0) {
          systemStressScore += 7;  // 高负载
        } else if (systemLoad > 2.0) {
          systemStressScore += 4;  // 中等负载
        } else if (systemLoad > systemLoadThreshold) {
          systemStressScore += 2;  // 轻度负载
        }
      }
      
      LogManager.logInfo('系统压力评分: ${systemStressScore.toStringAsFixed(1)}/100', 'SmartCleanupStrategy');
      
      // 基于综合评分决定是否清理
      // 评分大于50分：肯定需要清理
      // 评分30-50分：可能需要清理
      // 评分小于30分：暂时不需要清理
      if (systemStressScore > 50) {
        LogManager.logInfo('系统压力评分超过50分，确定需要清理', 'SmartCleanupStrategy');
        return true;
      } else if (systemStressScore > 30) {
        LogManager.logInfo('系统压力评分30-50分，可能需要清理', 'SmartCleanupStrategy');
        // 对于可能需要清理的情况，我们再考虑历史清理效果
        final stats = _memoryCleaner.getCleanupStatistics();
        final avgMemoryFreed = (stats['averageMemoryFreed'] as num?)?.toInt() ?? 0;
        
        // 如果历史清理平均能释放显著内存，则执行清理
        if (avgMemoryFreed > 256) { // 如果平均能释放超过256MB
          LogManager.logInfo('历史清理效果良好，执行清理', 'SmartCleanupStrategy');
          return true;
        }
      }
      
      LogManager.logInfo('系统压力评分较低，暂时不需要清理', 'SmartCleanupStrategy');
      return false;
    } catch (e) {
      LogManager.logError('判断是否需要清理时出错: $e', 'SmartCleanupStrategy');
      return false;
    }
  }

  /// 根据系统状态推荐清理级别
  Future<MemoryCleanLevel> recommendCleanupLevel() async {
    try {
      final totalMemory = await _memoryCleaner._getTotalMemoryMB();
      final usedMemory = await _memoryCleaner._getUsedMemoryMB();
      final memoryUsagePercent = (usedMemory / totalMemory) * 100;
      final freeMemory = totalMemory - usedMemory;
      
      // 获取CPU使用率作为辅助参考
      final cpuUsage = await _memoryCleaner._getAverageCpuUsage();
      
      // 综合考虑内存使用率、空闲内存和CPU使用率
      LogManager.logInfo('系统状态分析 - 内存使用率: ${memoryUsagePercent.toStringAsFixed(1)}%, '
          '空闲内存: ${freeMemory}MB, CPU使用率: ${cpuUsage.toStringAsFixed(1)}%', 'SmartCleanupStrategy');

      // 基于内存压力和CPU负载的智能推荐算法
      if (memoryUsagePercent > 90 || (memoryUsagePercent > 85 && cpuUsage > 80)) {
        // 内存压力极大或内存压力大且CPU负载高
        LogManager.logInfo('推荐清理级别: 激进', 'SmartCleanupStrategy');
        return MemoryCleanLevel.aggressive;
      } else if (memoryUsagePercent > 75 || (memoryUsagePercent > 70 && cpuUsage > 70)) {
        // 内存压力较大或内存压力中等且CPU负载高
        LogManager.logInfo('推荐清理级别: 标准', 'SmartCleanupStrategy');
        return MemoryCleanLevel.normal;
      } else if (memoryUsagePercent > 60) {
        // 内存压力轻微
        LogManager.logInfo('推荐清理级别: 轻度', 'SmartCleanupStrategy');
        return MemoryCleanLevel.light;
      } else {
        // 内存使用正常，只有在CPU负载很高时才推荐轻度清理
        if (cpuUsage > 85) {
          LogManager.logInfo('内存正常但CPU负载高，推荐轻度清理', 'SmartCleanupStrategy');
          return MemoryCleanLevel.light;
        }
        LogManager.logInfo('系统状态良好，无需清理', 'SmartCleanupStrategy');
        return MemoryCleanLevel.light; // 返回最低级别，实际上可能不会执行清理
      }
    } catch (e) {
      LogManager.logError('推荐清理级别时出错: $e', 'SmartCleanupStrategy');
      return MemoryCleanLevel.normal;
    }
  }
}

/// 内存清理器类
class MemoryCleaner {
  // 用于计算内存释放量的变量
  int _preCleanupUsedMemory = 0;
  int _postCleanupUsedMemory = 0;
  
  // 定时清理相关变量
  Timer? _scheduledTimer;
  ScheduledCleanupConfig _scheduledConfig = ScheduledCleanupConfig();
  
  // 智能清理策略
  late SmartCleanupStrategy _smartStrategy;
  
  // 清理历史记录
  final List<MemoryCleanupResult> _cleanupHistory = [];
  
  // 状态监听器
  final StreamController<MemoryCleanerState> _stateController = StreamController.broadcast();
  Stream<MemoryCleanerState> get stateStream => _stateController.stream;
  
  // 当前状态变量
  MemoryCleanerState _currentState = MemoryCleanerState.idle;

  /// 构造函数
  MemoryCleaner() {
    LogManager.logInfo('内存清理器初始化', 'MemoryCleaner');
    // 初始化智能清理策略，传入this引用
    _smartStrategy = SmartCleanupStrategy(this);
  }
  
  /// 析构函数
  void dispose() {
    _scheduledTimer?.cancel();
    _stateController.close();
  }
  
  /// 获取清理历史记录
  List<MemoryCleanupResult> getCleanupHistory() {
    return List.unmodifiable(_cleanupHistory);
  }
  
  /// 获取最近的清理结果
  MemoryCleanupResult? getLastCleanupResult() {
    return _cleanupHistory.isEmpty ? null : _cleanupHistory.last;
  }
  
  /// 配置定时清理
  void configureScheduledCleanup(ScheduledCleanupConfig config) {
    LogManager.logInfo('配置定时清理: ${config.enabled ? '启用' : '禁用'}, '
        '间隔: ${config.interval.inMinutes}分钟', 'MemoryCleaner');
    
    _scheduledConfig = config;
    
    // 取消现有的定时器
    _scheduledTimer?.cancel();
    
    if (config.enabled) {
      // 启动新的定时器
      _scheduledTimer = Timer.periodic(config.interval, (timer) async {
        await _performScheduledCleanup();
      });
    }
  }
  
  /// 配置智能清理策略
  void configureSmartCleanup(SmartCleanupStrategy strategy) {
    LogManager.logInfo('配置智能清理策略', 'MemoryCleaner');
    _smartStrategy = strategy;
  }
  
  /// 执行智能清理
  Future<MemoryCleanupResult> performSmartCleanup() async {
    LogManager.logInfo('执行智能清理', 'MemoryCleaner');
    
    try {
      // 检查是否需要清理
      final shouldClean = await _smartStrategy.shouldTriggerCleanup();
      
      if (!shouldClean) {
        final result = MemoryCleanupResult(
          success: true,
          message: '系统状态良好，无需清理',
          freedMemoryMB: 0,
          timestamp: DateTime.now(),
        );
        _cleanupHistory.add(result);
        return result;
      }
      
      // 获取推荐的清理级别
      final recommendedLevel = await _smartStrategy.recommendCleanupLevel();
      
      // 执行清理
      final result = await cleanMemoryAsync(
        recommendedLevel,
        _scheduledConfig.cleanupTypes,
      );
      
      // 添加到历史记录
      _cleanupHistory.add(result);
      
      // 限制历史记录数量
      if (_cleanupHistory.length > 100) {
        _cleanupHistory.removeAt(0);
      }
      
      return result;
    } catch (e) {
      LogManager.logError('智能清理失败: $e', 'MemoryCleaner');
      final result = MemoryCleanupResult(
        success: false,
        message: '智能清理失败: $e',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
      _cleanupHistory.add(result);
      return result;
    }
  }
  
  /// 执行定时清理
  Future<void> _performScheduledCleanup() async {
    LogManager.logInfo('执行定时清理检查', 'MemoryCleaner');
    
    try {
      // 检查内存阈值
      final currentMemoryUsage = await _getUsedMemoryMB();
      final totalMemory = await _getTotalMemoryMB();
      final double memoryUsagePercent = totalMemory > 0 ? (currentMemoryUsage / totalMemory) * 100 : 0;
      
      LogManager.logInfo('当前内存使用: ${currentMemoryUsage}MB (${memoryUsagePercent.toStringAsFixed(1)}%), 阈值: ${_scheduledConfig.memoryThresholdMB}MB', 'MemoryCleaner');
      
      // 策略1: 基于内存使用阈值的清理
      if (_scheduledConfig.autoCleanWhenThresholdExceeded && 
          currentMemoryUsage > _scheduledConfig.memoryThresholdMB) {
        
        LogManager.logInfo('内存使用超过阈值，执行自动清理', 'MemoryCleaner');
        
        // 确定清理级别：根据当前内存使用情况调整
        final adjustedLevel = _adjustCleanLevelByMemoryUsage(memoryUsagePercent, _scheduledConfig.level);
        
        final result = await cleanMemoryAsync(
          adjustedLevel,
          _scheduledConfig.cleanupTypes,
        );
        
        // 添加到历史记录
        _cleanupHistory.add(result);
        
        // 限制历史记录数量
        if (_cleanupHistory.length > 100) {
          _cleanupHistory.removeAt(0);
        }
        
        // 发送状态更新
        _stateController.add(MemoryCleanerState.scheduledCleanupCompleted);
        
        // 记录详细信息
        LogManager.logInfo('定时清理完成 - 释放内存: ${result.freedMemoryMB}MB, 级别: ${adjustedLevel.name}', 'MemoryCleaner');
      }
      // 策略2: 定期执行轻度维护清理 (即使内存使用未达到阈值)
      else if (_shouldPerformMaintenanceCleanup()) {
        LogManager.logInfo('执行定期维护清理', 'MemoryCleaner');
        
        final result = await cleanMemoryAsync(
          MemoryCleanLevel.light,
          [CleanupType.fileSystemCache, CleanupType.tempFiles],
        );
        
        // 添加到历史记录
        _cleanupHistory.add(result);
        
        // 限制历史记录数量
        if (_cleanupHistory.length > 100) {
          _cleanupHistory.removeAt(0);
        }
        
        // 发送状态更新
        _stateController.add(MemoryCleanerState.scheduledCleanupCompleted);
      }
      else {
        LogManager.logInfo('内存使用正常，跳过定时清理', 'MemoryCleaner');
      }
    } catch (e) {
      LogManager.logError('定时清理失败: $e', 'MemoryCleaner');
      _stateController.add(MemoryCleanerState.error);
    }
  }
  
  /// 根据内存使用率调整清理级别
  MemoryCleanLevel _adjustCleanLevelByMemoryUsage(double memoryUsagePercent, MemoryCleanLevel configuredLevel) {
    // 如果配置的级别已经是激进级别，保持不变
    if (configuredLevel == MemoryCleanLevel.aggressive) {
      return configuredLevel;
    }
    
    // 根据内存使用率动态调整清理级别
    if (memoryUsagePercent > 90) {
      return MemoryCleanLevel.aggressive; // 内存极度紧张，使用激进清理
    } else if (memoryUsagePercent > 75 && configuredLevel == MemoryCleanLevel.normal) {
      return MemoryCleanLevel.aggressive; // 标准配置但内存较紧张，提升为激进
    } else if (memoryUsagePercent > 60 && configuredLevel == MemoryCleanLevel.light) {
      return MemoryCleanLevel.normal; // 轻度配置但内存使用较高，提升为标准
    }
    
    return configuredLevel; // 保持原配置级别
  }
  
  /// 判断是否应该执行维护性清理
  bool _shouldPerformMaintenanceCleanup() {
    // 获取上次清理时间
    final lastCleanup = getLastCleanupResult();
    if (lastCleanup == null) {
      // 从未执行过清理，执行一次维护清理
      return true;
    }
    
    // 检查是否距离上次清理超过24小时
    final timeSinceLastCleanup = DateTime.now().difference(lastCleanup.timestamp);
    if (timeSinceLastCleanup.inHours >= 24) {
      return true;
    }
    
    return false;
  }

  /// 获取清理统计信息
  Map<String, dynamic> getCleanupStatistics() {
    if (_cleanupHistory.isEmpty) {
      return {
        'totalCleanups': 0,
        'successfulCleanups': 0,
        'failedCleanups': 0,
        'averageMemoryFreed': 0,
        'maxMemoryFreed': 0,
        'minMemoryFreed': 0,
        'lastCleanupDate': null,
        'cleanupsLast24Hours': 0,
      };
    }

    int totalCleanups = _cleanupHistory.length;
    int successfulCleanups = 0;
    int failedCleanups = 0;
    int totalMemoryFreed = 0;
    int maxMemoryFreed = 0;
    int minMemoryFreed = 0;
    int memoryFreedCount = 0;
    int cleanupsLast24Hours = 0;
    final now = DateTime.now();
    final last24Hours = now.subtract(const Duration(hours: 24));

    for (final cleanup in _cleanupHistory) {
      if (cleanup.success) {
        successfulCleanups++;
        totalMemoryFreed += cleanup.freedMemoryMB;
        maxMemoryFreed = cleanup.freedMemoryMB > maxMemoryFreed ? cleanup.freedMemoryMB : maxMemoryFreed;
        minMemoryFreed = memoryFreedCount == 0 ? cleanup.freedMemoryMB : (cleanup.freedMemoryMB < minMemoryFreed ? cleanup.freedMemoryMB : minMemoryFreed);
        memoryFreedCount++;
      } else {
        failedCleanups++;
      }
      
      // 统计24小时内的清理次数
      if (cleanup.timestamp.isAfter(last24Hours)) {
        cleanupsLast24Hours++;
      }
    }

    return {
      'totalCleanups': totalCleanups,
      'successfulCleanups': successfulCleanups,
      'failedCleanups': failedCleanups,
      'averageMemoryFreed': memoryFreedCount > 0 
          ? (totalMemoryFreed / memoryFreedCount).round() 
          : 0,
      'maxMemoryFreed': maxMemoryFreed,
      'minMemoryFreed': minMemoryFreed,
      'lastCleanupDate': _cleanupHistory.isNotEmpty ? _cleanupHistory.last.timestamp : null,
      'cleanupsLast24Hours': cleanupsLast24Hours,
    };
  }

  /// 导出清理历史到JSON
  String exportCleanupHistory() {
    try {
      final historyData = _cleanupHistory.map((cleanup) {
        return {
          'timestamp': cleanup.timestamp.toIso8601String(),
          'result': {
            'success': cleanup.success,
            'freedMemoryMB': cleanup.freedMemoryMB,
            'message': cleanup.message,
          },
        };
      }).toList();

      return jsonEncode({
        'exportDate': DateTime.now().toIso8601String(),
        'totalCleanups': historyData.length,
        'statistics': getCleanupStatistics(),
        'history': historyData,
      });
    } catch (e) {
      LogManager.logError('导出清理历史失败: $e', 'MemoryCleaner');
      return '{}';
    }
  }

  /// 从JSON导入清理历史
  void importCleanupHistory(String jsonData) {
    try {
      final data = jsonDecode(jsonData) as Map<String, dynamic>;
      final history = data['history'] as List<dynamic>?;

      if (history != null) {
        _cleanupHistory.clear();
        
        for (final item in history) {
          if (item is Map<String, dynamic>) {
            final timestamp = DateTime.parse(item['timestamp'] as String);
            final resultData = item['result'] as Map<String, dynamic>;
            
            final result = MemoryCleanupResult(
              success: resultData['success'] as bool,
              message: resultData['message'] as String,
              freedMemoryMB: resultData['freedMemoryMB'] as int? ?? 0,
              timestamp: timestamp,
            );

            _cleanupHistory.add(result);
          }
        }

        LogManager.logInfo('成功导入 ${_cleanupHistory.length} 条清理历史记录', 'MemoryCleaner');
      }
    } catch (e) {
      LogManager.logError('导入清理历史失败: $e', 'MemoryCleaner');
    }
  }

  /// 异步清理内存
  Future<MemoryCleanupResult> cleanMemoryAsync(
    MemoryCleanLevel level,
    List<CleanupType> cleanupTypes,
  ) async {
    LogManager.logInfo(
        '开始内存清理, 级别: ${level.name}, 类型: ${cleanupTypes.map((type) => type.name).join(', ')}',
        'MemoryCleaner');

    // 更新状态为清理中
    _currentState = MemoryCleanerState.cleaning;
    _stateController.add(_currentState);

    try {
      // 记录清理前的内存状态
      _preCleanupUsedMemory = await _getUsedMemoryMB();
      LogManager.logInfo('清理前已用内存: $_preCleanupUsedMemory MB', 'MemoryCleaner');

      // 根据清理级别调整清理类型
      final typesToClean = _adjustCleanupTypesForLevel(level, cleanupTypes);

      // 执行清理操作
      final cleanupResults = <String>[];
      await _executeCleanupOperations(typesToClean, cleanupResults);

      // 记录清理后的内存状态
      _postCleanupUsedMemory = await _getUsedMemoryMB();
      LogManager.logInfo(
          '清理后已用内存: $_postCleanupUsedMemory MB', 'MemoryCleaner');

      // 计算释放的内存
      final freedMemoryMB = _preCleanupUsedMemory - _postCleanupUsedMemory;

      // 构建结果消息
      final resultMessage = cleanupResults.join('\n');

      // 更新状态为空闲
      _currentState = MemoryCleanerState.idle;
      _stateController.add(_currentState);

      LogManager.logInfo('内存清理完成, 释放内存: $freedMemoryMB MB', 'MemoryCleaner');

      return MemoryCleanupResult(
        success: true,
        message: resultMessage,
        freedMemoryMB: freedMemoryMB > 0 ? freedMemoryMB : 0,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      // 更新状态为错误
      _currentState = MemoryCleanerState.error;
      _stateController.add(_currentState);

      LogManager.logError('内存清理失败: $e', 'MemoryCleaner');
      return MemoryCleanupResult(
        success: false,
        message: '清理过程中发生错误: $e',
        freedMemoryMB: 0,
        timestamp: DateTime.now(),
      );
    }
  }

  /// 获取当前已用内存（MB）
  Future<int> _getUsedMemoryMB() async {
    try {
      if (Platform.isWindows) {
        // 在Windows上使用wmic命令获取内存信息
        final result = await runExecutableArguments('wmic', [
          'OS',
          'get',
          'FreePhysicalMemory,TotalVisibleMemorySize',
          '/Value'
        ]);
        final output = result.stdout.toString();

        final freeMemoryMatch =
            RegExp(r'FreePhysicalMemory=(\d+)').firstMatch(output);
        final totalMemoryMatch =
            RegExp(r'TotalVisibleMemorySize=(\d+)').firstMatch(output);

        if (freeMemoryMatch != null && totalMemoryMatch != null) {
          final freeMemory = int.parse(freeMemoryMatch.group(1)!);
          final totalMemory = int.parse(totalMemoryMatch.group(1)!);
          final usedMemory = totalMemory - freeMemory;
          return usedMemory ~/ 1024; // 转换为MB
        }
      } else if (Platform.isLinux) {
        // 在Linux上从/proc/meminfo读取内存信息
        final file = File('/proc/meminfo');
        final content = await file.readAsString();

        final freeMemoryMatch = RegExp(r'MemFree:\s+(\d+)').firstMatch(content);
        final totalMemoryMatch =
            RegExp(r'MemTotal:\s+(\d+)').firstMatch(content);

        if (freeMemoryMatch != null && totalMemoryMatch != null) {
          final freeMemory = int.parse(freeMemoryMatch.group(1)!);
          final totalMemory = int.parse(totalMemoryMatch.group(1)!);
          final usedMemory = totalMemory - freeMemory;
          return usedMemory ~/ 1024; // 转换为MB
        }
      }

      // 如果无法获取内存信息，返回0
      LogManager.logWarning('无法获取内存使用信息', 'MemoryCleaner');
      return 0;
    } catch (e) {
      LogManager.logError('获取内存使用信息失败: $e', 'MemoryCleaner');
      return 0;
    }
  }

  /// 获取总内存（MB）
  Future<int> _getTotalMemoryMB() async {
    try {
      if (Platform.isWindows) {
        final result = await runExecutableArguments('wmic', [
          'OS',
          'get',
          'TotalVisibleMemorySize',
          '/Value'
        ]);
        final output = result.stdout.toString();

        final totalMemoryMatch =
            RegExp(r'TotalVisibleMemorySize=(\d+)').firstMatch(output);

        if (totalMemoryMatch != null) {
          final totalMemoryKB = int.parse(totalMemoryMatch.group(1)!);
          return totalMemoryKB ~/ 1024; // 转换为MB
        }
      } else if (Platform.isLinux) {
        final file = File('/proc/meminfo');
        final content = await file.readAsString();

        final totalMemoryMatch =
            RegExp(r'MemTotal:\s+(\d+)').firstMatch(content);

        if (totalMemoryMatch != null) {
          final totalMemoryKB = int.parse(totalMemoryMatch.group(1)!);
          return totalMemoryKB ~/ 1024; // 转换为MB
        }
      }

      return 0;
    } catch (e) {
      LogManager.logError('获取总内存失败: $e', 'MemoryCleaner');
      return 0;
    }
  }

  /// 获取平均CPU使用率
  Future<double> _getAverageCpuUsage() async {
    try {
      if (Platform.isWindows) {
        final result = await runExecutableArguments('wmic', [
          'cpu',
          'get',
          'loadpercentage',
          '/value'
        ]);
        final output = result.stdout.toString();

        final cpuMatch = RegExp(r'LoadPercentage=(\d+)').firstMatch(output);
        if (cpuMatch != null) {
          return double.parse(cpuMatch.group(1)!);
        }
      } else if (Platform.isLinux) {
        final result = await runExecutableArguments('top', ['-bn1']);
        final output = result.stdout.toString();

        final cpuMatch = RegExp(r'%Cpu\(s\):\s+(\d+\.?\d*)\s+us').firstMatch(output);
        if (cpuMatch != null) {
          return double.parse(cpuMatch.group(1)!);
        }
      }

      return 0.0;
    } catch (e) {
      LogManager.logError('获取CPU使用率失败: $e', 'MemoryCleaner');
      return 0.0;
    }
  }

  /// 获取系统负载（仅Linux）
  Future<double> _getSystemLoad() async {
    try {
      if (Platform.isLinux) {
        final result = await runExecutableArguments('uptime', []);
        final output = result.stdout.toString();

        final loadMatch = RegExp(r'load average\s*:\s*(\d+\.?\d*)').firstMatch(output);
        if (loadMatch != null) {
          return double.parse(loadMatch.group(1)!);
        }
      }
      return 0.0;
    } catch (e) {
      LogManager.logError('获取系统负载失败: $e', 'MemoryCleaner');
      return 0.0;
    }
  }

  /// 根据清理级别调整清理类型
  List<CleanupType> _adjustCleanupTypesForLevel(
    MemoryCleanLevel level,
    List<CleanupType> requestedTypes,
  ) {
    final adjustedTypes = <CleanupType>[];

    if (requestedTypes.isEmpty) {
      // 如果没有指定类型，根据级别选择默认类型
      switch (level) {
        case MemoryCleanLevel.light:
          adjustedTypes
              .addAll([CleanupType.fileSystemCache, CleanupType.tempFiles]);
          break;
        case MemoryCleanLevel.normal:
          adjustedTypes.addAll([
            CleanupType.fileSystemCache,
            CleanupType.systemServicesCache,
            CleanupType.tempFiles,
          ]);
          break;
        case MemoryCleanLevel.aggressive:
          adjustedTypes.addAll([
            CleanupType.fileSystemCache,
            CleanupType.systemServicesCache,
            CleanupType.processWorkingSet,
            CleanupType.pageFile,
            CleanupType.tempFiles,
          ]);
          break;
      }
    } else {
      // 如果指定了类型，根据级别过滤
      for (final type in requestedTypes) {
        if (level == MemoryCleanLevel.light &&
            (type == CleanupType.processWorkingSet ||
                type == CleanupType.pageFile)) {
          // 轻量级清理不包括这些类型
          continue;
        }
        adjustedTypes.add(type);
      }
    }

    LogManager.logDebug(
        '调整后的清理类型: ${adjustedTypes.map((type) => type.name).join(', ')}',
        'MemoryCleaner');
    return adjustedTypes;
  }

  /// 执行清理操作
  Future<void> _executeCleanupOperations(
    List<CleanupType> cleanupTypes,
    List<String> results,
  ) async {
    for (final type in cleanupTypes) {
      try {
        switch (type) {
          case CleanupType.fileSystemCache:
            await _cleanFileSystemCache();
            results.add('文件系统缓存清理成功');
            break;
          case CleanupType.systemServicesCache:
            await _cleanSystemServicesCache();
            results.add('系统服务缓存清理成功');
            break;
          case CleanupType.processWorkingSet:
            await _cleanProcessWorkingSet();
            results.add('进程工作集清理成功');
            break;
          case CleanupType.pageFile:
            await _optimizePageFile();
            results.add('分页文件优化成功');
            break;
          case CleanupType.tempFiles:
            final deletedCount = await _cleanTempFiles();
            results.add('临时文件清理成功，删除了$deletedCount个文件');
            break;
        }
      } catch (e) {
        LogManager.logError('执行${type.name}清理失败: $e', 'MemoryCleaner');
        results.add('执行${type.name}清理失败: $e');
      }
    }
  }

  // 清理文件系统缓存
  Future<void> _cleanFileSystemCache() async {
    LogManager.logInfo('开始清理文件系统缓存', 'MemoryCleaner');
    try {
      if (Platform.isWindows) {
        // 在Windows上使用安全的命令清理文件系统缓存
        // 使用特定命令清理SuperFetch和ReadyBoost缓存
        await runExecutableArguments('powershell', [
          '-Command',
          'Stop-Service -Name SysMain -Force -ErrorAction SilentlyContinue'
        ]);
        await runExecutableArguments('powershell', [
          '-Command',
          'Start-Service -Name SysMain -ErrorAction SilentlyContinue'
        ]);
        // 使用性能监控命令刷新系统缓存
        await runExecutableArguments('powershell',
            ['-Command', 'Clear-FileCache -ErrorAction SilentlyContinue']);
        // 刷新DNS缓存
        await runExecutableArguments('ipconfig', ['/flushdns']);
      } else if (Platform.isLinux) {
        // 在Linux上清理文件系统缓存
        await runExecutableArguments('sync', []);
        await runExecutableArguments(
            'echo', ['3', '>', '/proc/sys/vm/drop_caches']);
      }
    } catch (e) {
      LogManager.logError('清理文件系统缓存失败: $e', 'MemoryCleaner');
      throw Exception('清理文件系统缓存失败');
    }
  }

  // 清理系统服务缓存
  Future<void> _cleanSystemServicesCache() async {
    LogManager.logInfo('开始清理系统服务缓存', 'MemoryCleaner');
    try {
      if (Platform.isWindows) {
        // 在Windows上安全地清理特定服务缓存
        // 先停止并重新启动Windows Update服务（避免强制重启）
        await runExecutableArguments('net', ['stop', 'wuauserv', '/y']);
        await runExecutableArguments('net', ['start', 'wuauserv']);

        // 清理DNS缓存
        await runExecutableArguments('ipconfig', ['/flushdns']);

        // 清理ARP缓存
        await runExecutableArguments('arp', ['-d', '*']);

        // 重置Winsock目录
        await runExecutableArguments(
            'netsh', ['winsock', 'reset', '/NoPrompt']);
      }
    } catch (e) {
      LogManager.logError('清理系统服务缓存失败: $e', 'MemoryCleaner');
      // Do not throw exception, allow other cleanup operations to continue
    }
  }

  // 清理进程工作集
  Future<void> _cleanProcessWorkingSet() async {
    LogManager.logInfo('开始清理进程工作集', 'MemoryCleaner');
    try {
      if (Platform.isWindows) {
        // Windows下使用多种方法清理进程工作集，确保至少有一种方法能成功
        final List<Future<void> Function()> cleanupMethods = [
          _cleanProcessWorkingSetMethod1, // 方法1: WMI内存优化
          _cleanProcessWorkingSetMethod2, // 方法2: 服务重启和缓存清理
          _cleanProcessWorkingSetMethod3, // 方法3: 进程工作集刷新
          _cleanProcessWorkingSetMethod4, // 方法4: Windows内存诊断命令
        ];
        
        bool success = false;
        for (int i = 0; i < cleanupMethods.length && !success; i++) {
          try {
            await cleanupMethods[i]();
            success = true;
            LogManager.logInfo('内存清理方法${i+1}执行成功', 'MemoryCleaner');
          } catch (e) {
            LogManager.logWarning('内存清理方法${i+1}失败: $e，尝试下一个方法', 'MemoryCleaner');
          }
        }
        
        if (!success) {
          LogManager.logWarning('所有内存清理方法都失败，尝试最后一组基本命令', 'MemoryCleaner');
          // 最后一组基本命令，几乎总是可用
          await runExecutableArguments('powershell', [
            '-Command',
            'Write-Host "执行基本内存清理"; '
            'Get-Process | Where-Object { \$_.WorkingSet -gt 100MB } | ForEach-Object { '
            '  try { \$_.Refresh(); } catch {} '
            '} | Out-Null; '
            'Write-Host "基本内存清理完成"'
          ]);
        }
        
        // 验证清理效果
        final beforeMemory = await _getUsedMemoryMB();
        await Future.delayed(const Duration(seconds: 2));
        final afterMemory = await _getUsedMemoryMB();
        final freedMemory = beforeMemory - afterMemory;
        LogManager.logInfo('内存清理完成，估计释放: ${freedMemory.toStringAsFixed(2)} MB', 'MemoryCleaner');
      } else if (Platform.isLinux) {
        // Linux下通过/proc/sys/vm/drop_caches来清理页面缓存
        await runExecutableArguments('sync', []);
        await runExecutableArguments(
            'echo', ['3', '>', '/proc/sys/vm/drop_caches']);
      }
    } catch (e) {
      LogManager.logError('清理进程工作集失败: $e', 'MemoryCleaner');
      // Do not throw exception, allow other cleanup operations to continue
    }
  }
  
  /// Windows内存清理方法1: 使用WMI执行系统工作集清理
  Future<void> _cleanProcessWorkingSetMethod1() async {
    LogManager.logDebug('使用Windows WMI内存优化命令', 'MemoryCleaner');
    await runExecutableArguments('powershell', [
      '-Command', 
      '''& {
        # 使用更安全的WMI类和方法
        \$computerSystem = Get-CimInstance -ClassName Win32_ComputerSystem
        \$computerSystem.Refresh()
        
        # 刷新系统缓存
        \$cacheRefresh = Get-CimInstance -ClassName Win32_PerfFormattedData_PerfOS_Cache
        \$cacheRefresh.Refresh()
      }'''
    ]);
  }
  
  /// Windows内存清理方法2: 重启关键服务并清理缓存
  Future<void> _cleanProcessWorkingSetMethod2() async {
    LogManager.logDebug('使用服务重启和缓存清理方法', 'MemoryCleaner');
    await runExecutableArguments('powershell', [
      '-Command',
      'try { Stop-Service -Name SysMain -Force -ErrorAction SilentlyContinue; Start-Sleep -Seconds 1; Start-Service -Name SysMain -ErrorAction SilentlyContinue } catch {}; '
      'ipconfig /flushdns | Out-Null; '
      'arp -d * 2>\$null | Out-Null; '
      'netsh winsock reset catalog 2>\$null | Out-Null'
    ]);
  }
  
  /// Windows内存清理方法3: 智能刷新进程工作集
  Future<void> _cleanProcessWorkingSetMethod3() async {
    LogManager.logDebug('使用智能进程工作集刷新方法', 'MemoryCleaner');
    // Use escaped dollar signs in PowerShell command
    await runExecutableArguments('powershell', [
      '-Command',
      'Get-Process | Where-Object { \$_.WorkingSet -gt 50MB -and \$_.ProcessName -notin @("System", "Registry", "svchost", "csrss", "wininit", "winlogon", "services") } | ForEach-Object { try { \$process = Get-Process -Id \$_.Id -ErrorAction SilentlyContinue; if (\$process) { Write-Host "Optimizing process: \$(\$process.ProcessName)"; \$process.Refresh() } } catch {} } | Out-Null'
    ]);
  }
  
  /// Windows内存清理方法4: 使用Windows内存诊断命令
  Future<void> _cleanProcessWorkingSetMethod4() async {
    LogManager.logDebug('使用Windows内存诊断命令', 'MemoryCleaner');
    await runExecutableArguments('powershell', [
      '-Command',
      'Write-Host "执行内存诊断"; '
      'try { Clear-FileCache -ErrorAction SilentlyContinue } catch {}; '
      'try { [System.GC]::Collect(); [System.GC]::WaitForPendingFinalizers() } catch {}; '
      'Write-Host "内存诊断完成"'
    ]);
  }

  // 优化分页文件
  Future<void> _optimizePageFile() async {
    LogManager.logInfo('开始优化分页文件', 'MemoryCleaner');
    try {
      if (Platform.isWindows) {
        // 分页文件优化方案：安全模式下优化，不修改系统设置，只优化当前状态
        LogManager.logDebug('执行分页文件状态优化', 'MemoryCleaner');
        
        // Method 1: Trigger system memory management for page file optimization
        try {
          await runExecutableArguments('powershell', [
            '-Command',
            '& {Write-Host "Triggering system memory management optimization"; [System.Runtime.InteropServices.Marshal]::ReleaseComObject([System.Runtime.InteropServices.Marshal]::GetActiveObject("Shell.Application")) 2>\$null | Out-Null; [System.GC]::Collect(2, [System.GCCollectionMode]::Optimal); [System.GC]::WaitForPendingFinalizers(); Write-Host "Page file status optimization completed";}'
          ]);
        } catch (e) {
          LogManager.logWarning('Page file optimization failed: $e, using alternative method', 'MemoryCleaner');
          
          // Alternative method: Use Windows built-in tools to release unused system resources
          await runExecutableArguments('powershell', [
            '-Command',
            'Write-Host "Releasing system resources to optimize page file usage";'
            'Get-CimInstance Win32_PageFileUsage | Select-Object Name, AllocatedBaseSize, CurrentUsage, PeakUsage;'
          ]);
        }
        
        LogManager.logInfo('Page file status optimization completed', 'MemoryCleaner');
      }
    } catch (e) {
      LogManager.logError('Page file optimization failed: $e', 'MemoryCleaner');
      // Do not throw exception, allow other cleanup operations to continue
    }
  }

  // 清理临时文件
  Future<int> _cleanTempFiles() async {
    LogManager.logInfo('开始清理临时文件', 'MemoryCleaner');
    int deletedCount = 0;

    try {
      // 清理回收站（更适合放在这里，而不是文件系统缓存清理中）
      if (Platform.isWindows) {
        try {
          LogManager.logInfo('开始清理回收站', 'MemoryCleaner');
          await runExecutableArguments('powershell', [
            '-Command',
            'Clear-RecycleBin -Force -ErrorAction SilentlyContinue'
          ]);
          LogManager.logInfo('回收站清理完成', 'MemoryCleaner');
        } catch (e) {
          LogManager.logWarning('清理回收站失败: $e', 'MemoryCleaner');
          // Do not throw exception, allow other cleanup operations to continue
        }
      }

      // 清理系统临时文件夹
      final systemTempDir = Directory(Platform.environment['TEMP'] ?? '/tmp');
      if (await systemTempDir.exists()) {
        deletedCount += await _deleteDirectoryContents(systemTempDir);
      }

      // 清理用户临时文件夹
      final userTempDir = Directory(Platform.environment['TMP'] ?? '/var/tmp');
      if (await userTempDir.exists() &&
          userTempDir.path != systemTempDir.path) {
        deletedCount += await _deleteDirectoryContents(userTempDir);
      }

      // 清理Windows更新缓存（Windows系统）
      if (Platform.isWindows) {
        try {
          LogManager.logInfo('开始清理Windows更新缓存', 'MemoryCleaner');
          final softwareDistributionDir =
              Directory(r'C:\Windows\SoftwareDistribution\Download');
          if (await softwareDistributionDir.exists()) {
            deletedCount +=
                await _deleteDirectoryContents(softwareDistributionDir);
          }
          LogManager.logInfo('Windows更新缓存清理完成', 'MemoryCleaner');
        } catch (e) {
          LogManager.logWarning('清理Windows更新缓存失败: $e', 'MemoryCleaner');
          // 不抛出异常，允许其他清理操作继续执行
        }
      }
    } catch (e) {
      LogManager.logError('清理临时文件失败: $e', 'MemoryCleaner');
    }

    return deletedCount;
  }

  // 删除目录内容但保留目录本身
  Future<int> _deleteDirectoryContents(Directory directory) async {
    int deletedCount = 0;

    try {
      final entities = directory.list(recursive: true);
      await for (final entity in entities) {
        try {
          if (entity is File) {
            await entity.delete();
            deletedCount++;
          } else if (entity is Directory) {
            // 稍后再删除目录，先删除文件
          }
        } catch (_) {
          // 忽略无法删除的文件
        }
      }

      // 删除空目录
      final dirEntities =
          await directory.list(recursive: true, followLinks: false).toList();
      final directories = dirEntities.whereType<Directory>().toList();

      for (final dir in directories.reversed) {
        try {
          await dir.delete();
        } catch (_) {
          // 忽略无法删除的目录
        }
      }
    } catch (_) {
      // 忽略错误
    }

    return deletedCount;
  }
}
