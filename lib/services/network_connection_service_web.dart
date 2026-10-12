// 网络连接表采集 · Web 平台桩
// path: lib/services/network_connection_service_web.dart v1.8.159
//
// Web 平台无 dart:io，无法枚举本机 TCP/UDP 连接。
//
// ⚠️ **不得在此返回任何演示连接**（更不可返回
// `buildSeedData().connections`）：连接表是用户判断「本机是否存在可疑外联」
// 的唯一依据，返回编造的 `chrome.exe → 142.250.207.46:443 (Google)` 会让
// 用户据此得出完全错误的结论。故 Web 端一律返回 `ok=false`。
import '../models/network.dart';
import 'network_connection_service.dart';

class NetworkConnectionService {
  static Future<ConnectionListResult> list() async {
    return const ConnectionListResult(
      connections: <NetworkConnection>[],
      ok: false,
      message: 'Web 平台不支持枚举本机网络连接（无任何真实连接数据）',
    );
  }
}