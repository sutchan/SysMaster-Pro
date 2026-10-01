// 启动项管理器（瘦壳）：按职责拆分为多个 part mixin 分片（part 共享同一
// library，私有字段可见）。共享日志与路径索引下沉到 StartupManagerBase，
// 分析结果模型在 startup_manager_models.dart。
import 'dart:io';
import 'package:sysmaster_pro/models/system_optimization.dart' as sys_opt;
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';
import 'package:sysmaster_pro/modules/startup_boot_time_parser.dart';
import 'package:sysmaster_pro/services/service_ports.dart';
import 'startup_manager_models.dart';

export 'startup_manager_models.dart';

part 'startup_manager_lifecycle_mixin.dart';
part 'startup_manager_query_mixin.dart';
part 'startup_manager_analysis_mixin.dart';
part 'startup_manager_action_mixin.dart';

/// 启动项管理共享基础：日志管理器、已加载/已禁用项路径索引与跨分片方法声明。
/// mixin 分片通过 `on StartupManagerBase` 访问这些私有成员。
abstract class StartupManagerBase {
  /// 日志管理器实例。
  final LogManager _logManager = LogManager();
  /// 已加载启动项的 id -> 路径 索引（用于启用时写回注册表）。
  final Map<String, String> _itemPaths = {};
  /// 已禁用启动项的 id -> 路径 缓存（用于启用时恢复）。
  final Map<String, String> _disabledPaths = {};

  /// 获取所有启动项（由 StartupManagerQueryMixin 实现）。
  Future<List<sys_opt.StartupApp>> getStartupItems();

  /// 启用启动项（由 StartupManagerActionMixin 实现）。
  Future<bool> enableStartupItem(String itemId);

  /// 禁用启动项（由 StartupManagerActionMixin 实现）。
  Future<bool> disableStartupItem(String itemId);
}

/// 启动项管理器服务类（单例）。
class StartupManager extends StartupManagerBase
    with StartupManagerLifecycleMixin,
        StartupManagerQueryMixin,
        StartupManagerAnalysisMixin,
        StartupManagerActionMixin
    implements StartupManagerPort {
  static final StartupManager _instance = StartupManager._internal();
  factory StartupManager() => _instance;
  StartupManager._internal();
}