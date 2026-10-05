// 自启巡检 · Web 桩实现
// path: lib/services/startup_inspection_web.dart v1.8.155
//
// Web 端无法访问注册表，如实返回"巡检未执行"，**不编造自启项数量**。
import 'startup_inspection.dart';

class StartupInspectionService {
  static Future<StartupInspectionResult> inspect() async {
    return const StartupInspectionResult(
      ok: false,
      runKeyCount: 0,
      startupLinkCount: 0,
      message: '当前平台不支持读取系统自启动项，自启巡检已跳过',
    );
  }
}
