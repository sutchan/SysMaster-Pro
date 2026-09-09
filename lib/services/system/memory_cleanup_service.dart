// 内存清理服务（瘦壳）：内存监控独立在 memory_monitor_service.dart；
// 清理策略、优化操作、真实回收分别落在多个 part mixin 分片。
// （part 共享同一 library，私有成员与方法可见，需导入的来源统一收敛于此。）
import 'dart:math';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/models/cleanup_history.dart'
    show CleanupLevel, CleanupType, CleanupHistory;
import 'package:sysmaster_pro/utils/command_executor.dart';
import 'package:sysmaster_pro/services/file/cleanup_history_service.dart';
import 'package:sysmaster_pro/services/system/memory_cleanup_models.dart';
import 'package:sysmaster_pro/services/system/memory_monitor_service.dart';

export 'memory_cleanup_models.dart';

part 'memory_cleanup_strategy_mixin.dart';
part 'memory_cleanup_operation_mixin.dart';
part 'memory_cleanup_reclaim_mixin.dart';

/// 命令执行超时时间（库级常量，part 分片直接可见）。
const Duration _commandTimeout = Duration(seconds: 15);

// 内存清理服务（单例）
class MemoryCleanupService
    with MemoryCleanupStrategyMixin,
        MemoryCleanupOperationMixin,
        MemoryCleanupReclaimMixin {
  static final MemoryCleanupService _instance =
      MemoryCleanupService._internal();
  factory MemoryCleanupService() => _instance;
  MemoryCleanupService._internal();

  static const Duration _commandTimeout = Duration(seconds: 15);
}