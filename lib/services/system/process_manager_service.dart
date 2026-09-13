// 进程管理服务（瘦壳）：按职责拆分为多个 part mixin 分片
// （part 共享同一 library，私有字段/方法可见）。命令超时下沉到
// ProcessManagerServiceBase。
import 'dart:io';
import 'package:sysmaster_pro/models/process_info.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/utils/custom_error.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';
import 'package:sysmaster_pro/services/service_ports.dart';

part 'process_manager_listing_mixin.dart';
part 'process_manager_samples_mixin.dart';
part 'process_manager_operation_mixin.dart';
part 'process_manager_thread_mixin.dart';

/// 进程管理共享基础：命令执行超时时间与跨分片方法声明。
/// mixin 分片通过 `on ProcessManagerServiceBase` 访问这些成员。
abstract class ProcessManagerServiceBase {
  /// 命令执行超时时间（实例常量，mixin 通过 `on` 约束访问）
  final Duration _commandTimeout = const Duration(seconds: 10);

  /// 获取进程列表（由 ProcessManagerListingMixin 实现）
  Future<List<ProcessInfo>> getProcesses();

  /// 验证进程 ID 是否安全（SEC-005）。
  ///
  /// [pid] 为无效值或指向系统进程时抛出 [ArgumentError]。
  void _validatePid(int pid) => CommandExecutor.validatePid(pid);
}

/// 进程管理服务类，使用单例模式。
///
/// 该类提供对系统进程的基本操作，包括获取列表、终止、优先级调整以及暂停/恢复功能。
class ProcessManagerService extends ProcessManagerServiceBase
    with
        ProcessManagerListingMixin,
        ProcessManagerOperationMixin,
        ProcessManagerThreadMixin
    implements ProcessManagerPort {
  static final ProcessManagerService _instance =
      ProcessManagerService._internal();

  /// 工厂构造函数，返回单例实例。
  factory ProcessManagerService() {
    return _instance;
  }

  /// 私有构造函数。
  ProcessManagerService._internal();
}
