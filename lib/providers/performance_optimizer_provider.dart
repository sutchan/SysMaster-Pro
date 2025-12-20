// 文件: performance_optimizer_provider.dart
// 版本: 1.0.14
// 更新日期: 2025-12-21
// 作者: Sut
// 描述: 性能优化状态管理Provider

import 'package:flutter/material.dart';
import '../services/performance_optimization_service.dart';
import '../modules/log_manager.dart';

// 性能优化状态类
class PerformanceOptimizerState {
  final bool isOptimizing;
  final bool optimizationComplete;
  final double optimizationProgress;
  final String currentOptimizationStep;
  final PerformanceStatistics? latestStatistics;
  final MemoryCleanupResult? lastMemoryCleanupResult;
  final SystemOptimizationResult? lastSystemOptimizationResult;

  PerformanceOptimizerState({
    this.isOptimizing = false,
    this.optimizationComplete = false,
    this.optimizationProgress = 0.0,
    this.currentOptimizationStep = '',
    this.latestStatistics,
    this.lastMemoryCleanupResult,
    this.lastSystemOptimizationResult,
  });

  PerformanceOptimizerState copyWith({
    bool? isOptimizing,
    bool? optimizationComplete,
    double? optimizationProgress,
    String? currentOptimizationStep,
    PerformanceStatistics? latestStatistics,
    MemoryCleanupResult? lastMemoryCleanupResult,
    SystemOptimizationResult? lastSystemOptimizationResult,
  }) {
    return PerformanceOptimizerState(
      isOptimizing: isOptimizing ?? this.isOptimizing,
      optimizationComplete: optimizationComplete ?? this.optimizationComplete,
      optimizationProgress: optimizationProgress ?? this.optimizationProgress,
      currentOptimizationStep: currentOptimizationStep ?? this.currentOptimizationStep,
      latestStatistics: latestStatistics ?? this.latestStatistics,
      lastMemoryCleanupResult: lastMemoryCleanupResult ?? this.lastMemoryCleanupResult,
      lastSystemOptimizationResult: lastSystemOptimizationResult ?? this.lastSystemOptimizationResult,
    );
  }
}

// 性能优化状态管理Provider
class PerformanceOptimizerProvider extends ChangeNotifier {
  // 性能优化状态
  PerformanceOptimizerState _state = PerformanceOptimizerState();
  
  // 性能优化服务实例
  final PerformanceOptimizationService _optimizationService = PerformanceOptimizationService();
  
  // 日志管理器实例
  final LogManager _logManager = LogManager();
  
  // 获取当前状态
  PerformanceOptimizerState get state => _state;
  
  // 初始化性能优化Provider
  Future<void> initialize() async {
    await _logManager.logInfo(
        'Initializing PerformanceOptimizerProvider...', 
        'PerformanceOptimizerProvider');
    
    // 初始化性能优化服务
    await _optimizationService.initialize();
    
    // 获取初始性能统计
    await updatePerformanceStatistics();
    
    await _logManager.logInfo(
        'PerformanceOptimizerProvider initialized successfully', 
        'PerformanceOptimizerProvider');
  }
  
  // 更新性能统计信息
  Future<void> updatePerformanceStatistics() async {
    await _logManager.logInfo(
        'Updating performance statistics...', 
        'PerformanceOptimizerProvider');
    
    try {
      final statistics = await _optimizationService.getPerformanceStatistics();
      
      _state = _state.copyWith(
        latestStatistics: statistics,
      );
      
      notifyListeners();
      
      await _logManager.logInfo(
          'Performance statistics updated successfully', 
          'PerformanceOptimizerProvider');
    } catch (e) {
      await _logManager.logError(
          'Failed to update performance statistics: $e', 
          'PerformanceOptimizerProvider');
    }
  }
  
  // 执行内存清理
  Future<void> cleanupMemory() async {
    await _logManager.logInfo(
        'Starting memory cleanup...', 
        'PerformanceOptimizerProvider');
    
    try {
      // 更新状态为正在优化
      _state = _state.copyWith(
        isOptimizing: true,
        currentOptimizationStep: '清理内存',
        optimizationProgress: 0.3,
        optimizationComplete: false,
      );
      notifyListeners();
      
      // 执行内存清理
      final result = await _optimizationService.cleanupMemory();
      
      // 更新状态
      _state = _state.copyWith(
        isOptimizing: false,
        currentOptimizationStep: '',
        optimizationProgress: 1.0,
        optimizationComplete: true,
        lastMemoryCleanupResult: result,
      );
      
      // 更新性能统计
      await updatePerformanceStatistics();
      
      notifyListeners();
      
      await _logManager.logInfo(
          'Memory cleanup completed successfully', 
          'PerformanceOptimizerProvider');
    } catch (e) {
      await _logManager.logError(
          'Failed to cleanup memory: $e', 
          'PerformanceOptimizerProvider');
      
      // 更新状态为优化失败
      _state = _state.copyWith(
        isOptimizing: false,
        currentOptimizationStep: '',
        optimizationProgress: 0.0,
        optimizationComplete: false,
      );
      
      notifyListeners();
    }
  }
  
  // 执行系统优化
  Future<void> optimizeSystem() async {
    await _logManager.logInfo(
        'Starting system optimization...', 
        'PerformanceOptimizerProvider');
    
    try {
      // 更新状态为正在优化
      _state = _state.copyWith(
        isOptimizing: true,
        currentOptimizationStep: '开始系统优化',
        optimizationProgress: 0.1,
        optimizationComplete: false,
      );
      notifyListeners();
      
      // 执行系统优化
      final result = await _optimizationService.optimizeSystem();
      
      // 更新状态
      _state = _state.copyWith(
        isOptimizing: false,
        currentOptimizationStep: '',
        optimizationProgress: 1.0,
        optimizationComplete: true,
        lastSystemOptimizationResult: result,
      );
      
      // 更新性能统计
      await updatePerformanceStatistics();
      
      notifyListeners();
      
      await _logManager.logInfo(
          'System optimization completed successfully', 
          'PerformanceOptimizerProvider');
    } catch (e) {
      await _logManager.logError(
          'Failed to optimize system: $e', 
          'PerformanceOptimizerProvider');
      
      // 更新状态为优化失败
      _state = _state.copyWith(
        isOptimizing: false,
        currentOptimizationStep: '',
        optimizationProgress: 0.0,
        optimizationComplete: false,
      );
      
      notifyListeners();
    }
  }
  
  // 重置优化状态
  void resetOptimizationState() {
    _state = _state.copyWith(
      isOptimizing: false,
      optimizationComplete: false,
      optimizationProgress: 0.0,
      currentOptimizationStep: '',
    );
    notifyListeners();
  }
  
  // 关闭性能优化服务
  Future<void> dispose() async {
    await _logManager.logInfo(
        'Disposing PerformanceOptimizerProvider...', 
        'PerformanceOptimizerProvider');
    
    // 关闭性能优化服务
    await _optimizationService.close();
    
    await _logManager.logInfo(
        'PerformanceOptimizerProvider disposed successfully', 
        'PerformanceOptimizerProvider');
    
    super.dispose();
  }
}