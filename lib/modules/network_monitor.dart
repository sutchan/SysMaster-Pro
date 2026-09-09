// 网络监控服务（瘦壳）：按领域拆分为多个 mixin 分片（part 共享同一 library，
// 私有字段可见）。实时监控状态与日志统一下沉到 NetworkMonitorBase。
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:sysmaster_pro/models/network_monitor.dart';
import 'package:sysmaster_pro/utils/custom_error.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';

part 'network_monitor_speed_mixin.dart';
part 'network_monitor_connection_mixin.dart';
part 'network_monitor_adapter_mixin.dart';
part 'network_monitor_scan_mixin.dart';

/// 网络监控共享基础：日志管理器与实时速度监控的定时器/控制器。
/// mixin 分片通过 `on NetworkMonitorBase` 访问这些私有成员。
class NetworkMonitorBase {
  // 日志管理器实例
  final LogManager _logManager = LogManager();
  // 实时速度监控：当前存活的 StreamController 列表与单例定时器（防重复启动）
  final List<StreamController<MonitorNetworkSpeed>> _speedControllers = [];
  Timer? _speedTimer;
}

// 网络监控服务类（单例）
class NetworkMonitorService extends NetworkMonitorBase
    with NetworkSpeedMixin, NetworkConnectionMixin, NetworkAdapterMixin, NetworkScanMixin {
  static final NetworkMonitorService _instance = NetworkMonitorService._internal();
  factory NetworkMonitorService() => _instance;
  NetworkMonitorService._internal();
}