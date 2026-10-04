// 系统负载采样 · Web / 非 Windows 平台桩（无 dart:io 依赖，避免 Web 编译失败）
// path: lib/services/system_load_stub.dart

/// Web 平台无法调用 PowerShell，统一返回 0（视为“无负载”），
/// 使空闲感知触发器在 Web 上退化为“仅按空闲时长判断”。
class SystemLoadService {
  static Future<double> cpuUsagePercent() async => 0;
}
