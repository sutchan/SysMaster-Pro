// 系统优化器（瘦壳）：按职责拆分为多个 part mixin 分片
// （part 共享同一 library，私有字段可见）。共享日志与各子模块下沉到
// SystemOptimizerBase。可复用的纯解析函数在 system_optimizer_impl.dart。
import 'dart:async';
import 'package:sysmaster_pro/models/system_optimization.dart';
import 'package:sysmaster_pro/models/system_cleanup.dart';
import 'package:sysmaster_pro/models/cleanup_history.dart' show CleanupLevel;
import 'package:sysmaster_pro/utils/custom_error.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';
import 'package:sysmaster_pro/modules/startup_manager.dart';
import 'package:sysmaster_pro/services/system/memory_cleanup_service.dart';
import 'package:sysmaster_pro/modules/system_cleaner.dart';
import 'package:sysmaster_pro/modules/system_optimizer_impl.dart';

part 'system_optimizer_lifecycle_mixin.dart';
part 'system_optimizer_visual_mixin.dart';
part 'system_optimizer_power_mixin.dart';
part 'system_optimizer_startup_mixin.dart';
part 'system_optimizer_suggest_mixin.dart';

/// 系统优化器共享基础：日志管理器与各子模块实例。
/// mixin 分片通过 `on SystemOptimizerBase` 访问这些私有成员；
/// 跨分片调用的方法在此声明，由对应 mixin 实现。
abstract class SystemOptimizerBase {
  // Log manager instance
  final LogManager _logManager = LogManager();
  // Other module instances
  final StartupManager _startupManager = StartupManager();
  final MemoryCleanupService _memoryCleaner = MemoryCleanupService();
  final SystemCleaner _systemCleaner = SystemCleaner(LogManager());

  /// 优化启动项（由 SystemOptimizerStartupMixin 实现）
  Future<OptimizationResult> _optimizeStartupItems();

  /// 调整视觉效果（由 SystemOptimizerVisualMixin 实现）
  Future<OptimizationResult> _adjustVisualEffects();
}

// System optimizer service class（单例）
class SystemOptimizer extends SystemOptimizerBase
    with
        SystemOptimizerLifecycleMixin,
        SystemOptimizerVisualMixin,
        SystemOptimizerPowerMixin,
        SystemOptimizerStartupMixin,
        SystemOptimizerSuggestMixin {
  // Singleton pattern implementation
  static final SystemOptimizer _instance = SystemOptimizer._internal();
  factory SystemOptimizer() => _instance;
  SystemOptimizer._internal();
}
