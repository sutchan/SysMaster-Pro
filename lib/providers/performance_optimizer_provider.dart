// 鏂囦欢: performance_optimizer_provider.dart
// 鐗堟湰: 1.0.14
// 鏇存柊鏃ユ湡: 2025-12-21
// 浣滆€? Sut
// 鎻忚堪: 鎬ц兘浼樺寲鐘舵€佺鐞哖rovider

import 'dart:async';
import 'package:flutter/material.dart';
import '../services/performance_optimization_service.dart';
import '../modules/log_manager.dart';

// 鎬ц兘浼樺寲鐘舵€佺被
class PerformanceOptimizerState {
  final bool isOptimizing;
  final bool optimizationComplete;
  final double optimizationProgress;
  final String currentOptimizationStep;
  final PerformanceStatistics? latestStatistics;
  final List<PerformanceStatistics> statisticsHistory;
  final MemoryCleanupResult? lastMemoryCleanupResult;
  final SystemOptimizationResult? lastSystemOptimizationResult;
  final List<OptimizationSuggestion> optimizationSuggestions;

  PerformanceOptimizerState({
    this.isOptimizing = false,
    this.optimizationComplete = false,
    this.optimizationProgress = 0.0,
    this.currentOptimizationStep = '',
    this.latestStatistics,
    this.statisticsHistory = const [],
    this.lastMemoryCleanupResult,
    this.lastSystemOptimizationResult,
    this.optimizationSuggestions = const [],
  });

  PerformanceOptimizerState copyWith({
    bool? isOptimizing,
    bool? optimizationComplete,
    double? optimizationProgress,
    String? currentOptimizationStep,
    PerformanceStatistics? latestStatistics,
    List<PerformanceStatistics>? statisticsHistory,
    MemoryCleanupResult? lastMemoryCleanupResult,
    SystemOptimizationResult? lastSystemOptimizationResult,
    List<OptimizationSuggestion>? optimizationSuggestions,
  }) {
    return PerformanceOptimizerState(
      isOptimizing: isOptimizing ?? this.isOptimizing,
      optimizationComplete: optimizationComplete ?? this.optimizationComplete,
      optimizationProgress: optimizationProgress ?? this.optimizationProgress,
      currentOptimizationStep:
          currentOptimizationStep ?? this.currentOptimizationStep,
      latestStatistics: latestStatistics ?? this.latestStatistics,
      statisticsHistory: statisticsHistory ?? this.statisticsHistory,
      lastMemoryCleanupResult:
          lastMemoryCleanupResult ?? this.lastMemoryCleanupResult,
      lastSystemOptimizationResult:
          lastSystemOptimizationResult ?? this.lastSystemOptimizationResult,
      optimizationSuggestions:
          optimizationSuggestions ?? this.optimizationSuggestions,
    );
  }
}

// 浼樺寲寤鸿绫?
class OptimizationSuggestion {
  final String title;
  final String description;
  final String action;
  final int priority;
  final bool isCompleted;

  OptimizationSuggestion({
    required this.title,
    required this.description,
    required this.action,
    this.priority = 0,
    this.isCompleted = false,
  });

  @override
  String toString() {
    return 'OptimizationSuggestion{title: $title, description: $description, action: $action, priority: $priority, isCompleted: $isCompleted}';
  }
}

// 鎬ц兘浼樺寲鐘舵€佺鐞哖rovider
class PerformanceOptimizerProvider extends ChangeNotifier {
  // 鎬ц兘浼樺寲鐘舵€?
  PerformanceOptimizerState _state = PerformanceOptimizerState();

  // 鎬ц兘浼樺寲鏈嶅姟瀹炰緥
  final PerformanceOptimizationService _optimizationService =
      PerformanceOptimizationService();

  // 鏃ュ織绠＄悊鍣ㄥ疄渚?
  final LogManager _logManager = LogManager();

  // 瀹氭椂鏇存柊璁℃椂鍣?
  Timer? _updateTimer;

  // 鏇存柊闂撮殧锛堢锛?
  static const int _updateIntervalSeconds = 5;

  // 鍘嗗彶鏁版嵁鏈€澶ц褰曟暟
  static const int _maxHistoryRecords = 50;

  // 鑾峰彇褰撳墠鐘舵€?
  PerformanceOptimizerState get state => _state;

  // 鍒濆鍖栨€ц兘浼樺寲Provider
  Future<void> initialize() async {
    await _logManager.logInfo('Initializing PerformanceOptimizerProvider...',
        'PerformanceOptimizerProvider');

    // 鍒濆鍖栨€ц兘浼樺寲鏈嶅姟
    await _optimizationService.initialize();

    // 鐢熸垚鍒濆浼樺寲寤鸿
    _generateOptimizationSuggestions();

    // 鑾峰彇鍒濆鎬ц兘缁熻
    await updatePerformanceStatistics();

    // 鍚姩瀹氭椂鏇存柊
    _startPeriodicUpdates();

    await _logManager.logInfo(
        'PerformanceOptimizerProvider initialized successfully',
        'PerformanceOptimizerProvider');
  }

  // 鍚姩瀹氭椂鏇存柊
  void _startPeriodicUpdates() {
    _updateTimer = Timer.periodic(
      Duration(seconds: _updateIntervalSeconds),
      (timer) async {
        await updatePerformanceStatistics();
      },
    );
  }

  // 鍋滄瀹氭椂鏇存柊
  void _stopPeriodicUpdates() {
    _updateTimer?.cancel();
    _updateTimer = null;
  }

  // 鏇存柊鎬ц兘缁熻淇℃伅
  Future<void> updatePerformanceStatistics() async {
    await _logManager.logInfo(
        'Updating performance statistics...', 'PerformanceOptimizerProvider');

    try {
      final statistics = await _optimizationService.getPerformanceStatistics();

      // 鏇存柊鍘嗗彶鏁版嵁
      final updatedHistory =
          List<PerformanceStatistics>.from(_state.statisticsHistory);
      updatedHistory.add(statistics);

      // 闄愬埗鍘嗗彶璁板綍鏁伴噺
      if (updatedHistory.length > _maxHistoryRecords) {
        updatedHistory.removeAt(0);
      }

      _state = _state.copyWith(
        latestStatistics: statistics,
        statisticsHistory: updatedHistory,
      );

      notifyListeners();

      await _logManager.logInfo('Performance statistics updated successfully',
          'PerformanceOptimizerProvider');
    } catch (e) {
      await _logManager.logError('Failed to update performance statistics: $e',
          'PerformanceOptimizerProvider');
    }
  }

  // 鐢熸垚浼樺寲寤鸿
  void _generateOptimizationSuggestions() {
    final suggestions = <OptimizationSuggestion>[];

    // 鏍规嵁褰撳墠鎬ц兘鐘舵€佺敓鎴愬缓璁?
    if (_state.latestStatistics != null) {
      final stats = _state.latestStatistics!;

      // CPU浣跨敤鐜囬珮鐨勫缓璁?
      if (stats.cpuUsage > 80) {
        suggestions.add(OptimizationSuggestion(
          title: 'CPU浣跨敤鐜囪繃楂?',
          description: '褰撳墠CPU浣跨敤鐜囪秴杩?0%锛屽缓璁叧闂笉蹇呰鐨勭▼搴忔垨杩涚▼銆?',
          action: 'cleanup_processes',
          priority: 1,
        ));
      }

      // 鍐呭瓨浣跨敤鐜囬珮鐨勫缓璁?
      if (stats.memoryUsage.usagePercentage > 70) {
        suggestions.add(OptimizationSuggestion(
          title: '鍐呭瓨浣跨敤鐜囪繃楂?',
          description: '褰撳墠鍐呭瓨浣跨敤鐜囪秴杩?0%锛屽缓璁墽琛屽唴瀛樻竻鐞嗘垨鍏抽棴涓嶅繀瑕佺殑绋嬪簭銆?',
          action: 'cleanup_memory',
          priority: 1,
        ));
      }

      // 纾佺洏浣跨敤鐜囬珮鐨勫缓璁?
      if (stats.diskUsage > 85) {
        suggestions.add(OptimizationSuggestion(
          title: '纾佺洏浣跨敤鐜囪繃楂?',
          description: '褰撳墠纾佺洏浣跨敤鐜囪秴杩?5%锛屽缓璁竻鐞嗙鐩樼┖闂存垨鎵╁睍瀛樺偍銆?',
          action: 'cleanup_disk',
          priority: 1,
        ));
      }
    }

    // 娣诲姞甯歌寤鸿
    suggestions.addAll([
      OptimizationSuggestion(
        title: '鎵ц绯荤粺浼樺寲',
        description: '瀹氭湡鎵ц绯荤粺浼樺寲鍙互鎻愰珮绯荤粺鎬ц兘鍜岀ǔ瀹氭€с€?',
        action: 'optimize_system',
        priority: 2,
      ),
      OptimizationSuggestion(
        title: '鏇存柊绯荤粺椹卞姩',
        description: '淇濇寔绯荤粺椹卞姩绋嬪簭鏇存柊鍙互鎻愰珮纭欢鎬ц兘鍜屽吋瀹规€с€?',
        action: 'update_drivers',
        priority: 3,
      ),
      OptimizationSuggestion(
        title: '妫€鏌ョ郴缁熷畨鍏?',
        description: '瀹氭湡鎵弿绯荤粺鍙互闃叉鎭舵剰杞欢褰卞搷鎬ц兘銆?',
        action: 'scan_security',
        priority: 3,
      ),
    ]);

    _state = _state.copyWith(optimizationSuggestions: suggestions);
    notifyListeners();
  }

  // 鎵ц寤鸿鎿嶄綔
  Future<void> executeSuggestionAction(String action) async {
    await _logManager.logInfo(
        'Executing suggestion action: $action', 'PerformanceOptimizerProvider');

    try {
      switch (action) {
        case 'cleanup_memory':
          await cleanupMemory();
          break;
        case 'optimize_system':
          await optimizeSystem();
          break;
        case 'cleanup_processes':
          // 杩欓噷鍙互娣诲姞杩涚▼娓呯悊閫昏緫
          await _logManager.logInfo('Process cleanup action executed',
              'PerformanceOptimizerProvider');
          break;
        case 'cleanup_disk':
          // 杩欓噷鍙互娣诲姞纾佺洏娓呯悊閫昏緫
          await _logManager.logInfo(
              'Disk cleanup action executed', 'PerformanceOptimizerProvider');
          break;
        case 'update_drivers':
          // 杩欓噷鍙互娣诲姞椹卞姩鏇存柊鎻愮ず
          await _logManager.logInfo(
              'Driver update action executed', 'PerformanceOptimizerProvider');
          break;
        case 'scan_security':
          // 杩欓噷鍙互娣诲姞瀹夊叏鎵弿鎻愮ず
          await _logManager.logInfo(
              'Security scan action executed', 'PerformanceOptimizerProvider');
          break;
      }

      // 閲嶆柊鐢熸垚浼樺寲寤鸿
      _generateOptimizationSuggestions();
    } catch (e) {
      await _logManager.logError(
          'Failed to execute suggestion action $action: $e',
          'PerformanceOptimizerProvider');
    }
  }

  // 鎵ц鍐呭瓨娓呯悊
  Future<void> cleanupMemory() async {
    await _logManager.logInfo(
        'Starting memory cleanup...', 'PerformanceOptimizerProvider');

    try {
      // 鏇存柊鐘舵€佷负姝ｅ湪浼樺寲
      _state = _state.copyWith(
        isOptimizing: true,
        currentOptimizationStep: '娓呯悊鍐呭瓨',
        optimizationProgress: 0.3,
        optimizationComplete: false,
      );
      notifyListeners();

      // 鎵ц鍐呭瓨娓呯悊
      final result = await _optimizationService.cleanupMemory();

      // 鏇存柊鐘舵€?
      _state = _state.copyWith(
        isOptimizing: false,
        currentOptimizationStep: '',
        optimizationProgress: 1.0,
        optimizationComplete: true,
        lastMemoryCleanupResult: result,
      );

      // 鏇存柊鎬ц兘缁熻
      await updatePerformanceStatistics();

      notifyListeners();

      await _logManager.logInfo('Memory cleanup completed successfully',
          'PerformanceOptimizerProvider');
    } catch (e) {
      await _logManager.logError(
          'Failed to cleanup memory: $e', 'PerformanceOptimizerProvider');

      // 鏇存柊鐘舵€佷负浼樺寲澶辫触
      _state = _state.copyWith(
        isOptimizing: false,
        currentOptimizationStep: '',
        optimizationProgress: 0.0,
        optimizationComplete: false,
      );

      notifyListeners();
    }
  }

  // 鎵ц绯荤粺浼樺寲
  Future<void> optimizeSystem() async {
    await _logManager.logInfo(
        'Starting system optimization...', 'PerformanceOptimizerProvider');

    try {
      // 鏇存柊鐘舵€佷负姝ｅ湪浼樺寲
      _state = _state.copyWith(
        isOptimizing: true,
        currentOptimizationStep: '寮€濮嬬郴缁熶紭鍖?',
        optimizationProgress: 0.1,
        optimizationComplete: false,
      );
      notifyListeners();

      // 鎵ц绯荤粺浼樺寲
      final result = await _optimizationService.optimizeSystem();

      // 鏇存柊鐘舵€?
      _state = _state.copyWith(
        isOptimizing: false,
        currentOptimizationStep: '',
        optimizationProgress: 1.0,
        optimizationComplete: true,
        lastSystemOptimizationResult: result,
      );

      // 鏇存柊鎬ц兘缁熻
      await updatePerformanceStatistics();

      notifyListeners();

      await _logManager.logInfo('System optimization completed successfully',
          'PerformanceOptimizerProvider');
    } catch (e) {
      await _logManager.logError(
          'Failed to optimize system: $e', 'PerformanceOptimizerProvider');

      // 鏇存柊鐘舵€佷负浼樺寲澶辫触
      _state = _state.copyWith(
        isOptimizing: false,
        currentOptimizationStep: '',
        optimizationProgress: 0.0,
        optimizationComplete: false,
      );

      notifyListeners();
    }
  }

  // 閲嶇疆浼樺寲鐘舵€?
  void resetOptimizationState() {
    _state = _state.copyWith(
      isOptimizing: false,
      optimizationComplete: false,
      optimizationProgress: 0.0,
      currentOptimizationStep: '',
    );
    notifyListeners();
  }

  // 鍏抽棴鎬ц兘浼樺寲鏈嶅姟
  Future<void> dispose() async {
    await _logManager.logInfo('Disposing PerformanceOptimizerProvider...',
        'PerformanceOptimizerProvider');

    // 鍋滄瀹氭椂鏇存柊
    _stopPeriodicUpdates();

    // 鍏抽棴鎬ц兘浼樺寲鏈嶅姟
    await _optimizationService.close();

    await _logManager.logInfo(
        'PerformanceOptimizerProvider disposed successfully',
        'PerformanceOptimizerProvider');

    super.dispose();
  }
}

