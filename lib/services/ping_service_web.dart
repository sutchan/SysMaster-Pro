// 网络延迟探测 · Web 平台桩（如实返回「未探测」，不伪造数值）
// path: lib/services/ping_service_web.dart v1.8.157
//
// Web 平台受浏览器同源与 CORS 限制，无法可靠探测 ICMP 往返时延
// （HTML5 fetch 只能间接反映可达性，拿不到 RTT）。
//
//⚠️ **不得在此返回任何占位延迟**：本服务存在的目的就是消灭
// 「编造测速数值」这一虚假成功提示。任何在此处填写 12ms 之类的默认值，
// 都会让 Web 端重新出现同一个缺陷。
import 'ping_service.dart';

/// 一次探测的结果报告（Web 桩：全部为 null）。
class PingReport {
  final int? gatewayMs;
  final int? dnsMs;
  final int? internetMs;
  final String summary;

  const PingReport({
    required this.gatewayMs,
    required this.dnsMs,
    required this.internetMs,
    required this.summary,
  });

  int? get worstMs => null;
}

class PingService {
  static Future<PingReport> probe() async {
    return const PingReport(
      gatewayMs: null,
      dnsMs: null,
      internetMs: null,
      summary: 'Web 平台无法探测 ICMP 延迟（浏览器同源限制），本次未产生任何实测数据。'
          '如需真实延迟数据，请使用 Windows 桌面版。',
    );
  }
}