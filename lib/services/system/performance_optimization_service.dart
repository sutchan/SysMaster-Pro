// 性能优化服务（瘦壳）：按职责拆分为模型文件与多个 part mixin 分片
// （part 共享同一 library，私有字段可见）。共享日志/系统优化器下沉到
// PerformanceOptimizationServiceBase。模型类在 performance_optimization_models.dart。
import 'package:sysmaster_pro/models/system_optimization.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/modules/system_optimizer.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';
import 'performance_optimization_models.dart';

export 'performance_optimization_models.dart';

part 'performance_optimization_lifecycle_mixin.dart';
part 'performance_optimization_stats_mixin.dart';
part 'performance_optimization_fetchers_mixin.dart';
part 'performance_optimization_system_mixin.dart';
part 'performance_optimization_tuning_mixin.dart';

/// 性能优化共享基础：日志管理器与系统优化器。
/// mixin 分片通过 `on PerformanceOptimizationServiceBase` 访问这些私有成员。
abstract class PerformanceOptimizationServiceBase {
  // 日志管理器实例
  final LogManager _logManager = LogManager();

  // 系统优化器实例
  final SystemOptimizer _systemOptimizer = SystemOptimizer();

  /// 获取内存使用情况（由 PerformanceOptimizationStatsMixin 实现，
  /// 供 Stats 与 System 分片共享）
  Future<PerfMemoryUsage> _getMemoryUsage();
}

// 性能优化服务类（单例）
class PerformanceOptimizationService extends PerformanceOptimizationServiceBase
    with
        PerformanceOptimizationLifecycleMixin,
        PerformanceOptimizationStatsMixin,
        PerformanceOptimizationFetchersMixin,
        PerformanceOptimizationSystemMixin,
        PerformanceOptimizationTuningMixin
    implements PerformanceOptimizationServicePort {
  // 单例模式实现
  static final PerformanceOptimizationService _instance =
      PerformanceOptimizationService._internal();

  factory PerformanceOptimizationService() {
    return _instance;
  }

  PerformanceOptimizationService._internal();
}

/// 性能优化服务端口（依赖倒置，供 Provider 依赖、便于测试注入伪实现）。
abstract class PerformanceOptimizationServicePort {
  Future<void> initialize();
  Future<PerformanceStatistics> getPerformanceStatistics();
  Future<PerfMemoryCleanupResult> cleanupMemory();
  Future<SystemOptimizationResult> optimizeSystem();
  Future<void> close();
}
