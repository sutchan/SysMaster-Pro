// 自启动项采集 · Web 平台桩（无真实来源，返回 ok=false）
// path: lib/services/startup_service_web.dart v1.8.164
import 'startup_service.dart';

/// Web 平台无注册表 / 服务概念，返回「未采集」结论，绝不返回任何伪造数据。
class StartupListService {
  static Future<StartupListResult> list() async => kStartupListUnavailable;
}
