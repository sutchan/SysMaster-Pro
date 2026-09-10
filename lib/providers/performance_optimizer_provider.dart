// 性能优化状态管理 Provider（瘦壳）：状态模型下沉到 performance_optimizer_models.dart，
// 生命周期与操作逻辑按职责拆分为两个 part mixin 分片（part 共享同一 library，
// 私有字段可见）。共享私有状态、依赖注入、统计更新、建议生成与定时器管理驻留
// PerformanceOptimizerProviderBase，供各分片调用；具体类仅负责组合与构造透传。
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:sysmaster_pro/services/system/performance_optimization_service.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/utils/performance_messages.dart';
import 'performance_optimizer_models.dart';

export 'performance_optimizer_models.dart';

part 'performance_optimizer_lifecycle_mixin.dart';
part 'performance_optimizer_actions_mixin.dart';

/// 性能优化 Provider 基类：共享私有状态、依赖注入、统计更新与建议生成逻辑。
class PerformanceOptimizerProviderBase extends ChangeNotifier {
  /// 性能优化状态。
  PerformanceOptimizerState _state = PerformanceOptimizerState();

  /// 性能优化服务端口（依赖注入，默认取单例）。
  final PerformanceOptimizationServicePort _optimizationService;

  /// 日志管理器（依赖注入，默认取单例）。
  final LogManager _logManager;

  /// 定时更新定时器。
  Timer? _updateTimer;

  /// 更新间隔（秒）（实例常量，mixin 分片通过 `on` 约束访问）。
  final int _updateIntervalSeconds = 5;

  /// 历史数据最大保存数。
  static const int _maxHistoryRecords = 50;

  PerformanceOptimizerProviderBase({
    PerformanceOptimizationServicePort? service,
    LogManager? logManager,
  }) : _optimizationService = service ?? PerformanceOptimizationService(),
       _logManager = logManager ?? LogManager();

  /// 获取当前状态。
  PerformanceOptimizerState get state => _state;

  /// 更新性能统计信息，并追加到历史列表（限制最多 [_maxHistoryRecords] 条）。
  Future<void> updatePerformanceStatistics() async {
    await _logManager.logInfo(
      'Updating performance statistics...',
      'PerformanceOptimizerProvider',
    );

    try {
      final statistics = await _optimizationService.getPerformanceStatistics();

      // 更新历史数据
      final updatedHistory = List<PerformanceStatistics>.from(
        _state.statisticsHistory,
      );
      updatedHistory.add(statistics);

      // 限制历史记录数量
      if (updatedHistory.length > _maxHistoryRecords) {
        updatedHistory.removeAt(0);
      }

      _state = _state.copyWith(
        latestStatistics: statistics,
        statisticsHistory: updatedHistory,
      );

      notifyListeners();

      await _logManager.logInfo(
        'Performance statistics updated successfully',
        'PerformanceOptimizerProvider',
      );
    } on Object catch (_) {
      await _logManager.logError(
        PerformanceMessages.loadStatsFailed,
        'PerformanceOptimizerProvider',
      );
    }
  }

  /// 根据当前性能状态生成优化建议（CPU/内存/磁盘阈值 + 常规建议）。
  void _generateOptimizationSuggestions() {
    final suggestions = <OptimizationSuggestion>[];

    // 根据当前性能状态生成建议
    if (_state.latestStatistics != null) {
      final stats = _state.latestStatistics!;

      // CPU使用率高的建议
      if (stats.cpuUsage > 80) {
        suggestions.add(
          OptimizationSuggestion(
            title: 'CPU使用率过高',
            description: '当前CPU使用率超过80%，建议关闭不需要的程序或进程。',
            action: 'cleanup_processes',
            priority: 1,
          ),
        );
      }

      // 内存使用率高的建议
      if (stats.memoryUsage.usagePercentage > 70) {
        suggestions.add(
          OptimizationSuggestion(
            title: '内存使用率过高',
            description: '当前内存使用率超过70%，建议执行内存清理或关闭不需要的程序。',
            action: 'cleanup_memory',
            priority: 1,
          ),
        );
      }

      // 磁盘使用率高的建议
      if (stats.diskUsage > 85) {
        suggestions.add(
          OptimizationSuggestion(
            title: '磁盘使用率过高',
            description: '当前磁盘使用率超过85%，建议清理垃圾文件或扩展存储。',
            action: 'cleanup_disk',
            priority: 1,
          ),
        );
      }
    }

    // 添加常规建议
    suggestions.addAll([
      OptimizationSuggestion(
        title: '执行系统优化',
        description: '定期执行系统优化可以提高系统性能和稳定性。',
        action: 'optimize_system',
        priority: 2,
      ),
      OptimizationSuggestion(
        title: '更新系统驱动',
        description: '保持系统驱动程序更新可以提高硬件性能和稳定性。',
        action: 'update_drivers',
        priority: 3,
      ),
      OptimizationSuggestion(
        title: '检查系统安全',
        description: '定期扫描系统可以防止恶意软件影响性能。',
        action: 'scan_security',
        priority: 3,
      ),
    ]);

    _state = _state.copyWith(optimizationSuggestions: suggestions);
    notifyListeners();
  }

  /// 停止定时更新。
  void _stopPeriodicUpdates() {
    _updateTimer?.cancel();
    _updateTimer = null;
  }

  /// 关闭性能优化服务。
  @override
  void dispose() {
    // 停止定时更新
    _stopPeriodicUpdates();

    // 异步关闭性能优化服务（不await以匹配dispose签名）
    _optimizationService.close().ignore();

    super.dispose();
  }
}

/// 性能优化状态管理 Provider。
class PerformanceOptimizerProvider extends PerformanceOptimizerProviderBase
    with PerformanceOptimizerLifecycleMixin,
        PerformanceOptimizerActionsMixin {
  PerformanceOptimizerProvider({super.service, super.logManager});
}