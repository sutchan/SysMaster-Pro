/ 文件鍚? network_diagnostic_service.dart
// 版本: 1.0.8
// 更新日期: 2025-12-03
// 作者? Sut
// 描述: 网络璇婃柇服务锛岀敤浜庢墽琛孭ing测试銆侀€熷害测试鍜岀綉缁滈厤缃鏌?
import 'dart:async';
import '../models/network_info.dart';
import '../modules/log_manager.dart';
// 网络璇婃柇服务锛岀敤浜庢墽琛孭ing测试銆侀€熷害测试鍜岀綉缁滈厤缃鏌?
// 实现浜嗗崟渚嬫ā寮忥紝鎻愪緵鍏ㄩ潰鐨勭綉缁滆瘖鏂姛鑳?
class NetworkDiagnosticService {
  // 鍗曚緥实例
  static final NetworkDiagnosticService _instance =
      NetworkDiagnosticService._internal();
  // 宸ュ巶鏋勯€犲嚱鏁帮紝返回鍗曚緥实例
  factory NetworkDiagnosticService() => _instance;
  // 绉佹湁鏋勯€犲嚱鏁?
  NetworkDiagnosticService._internal();
  // 鏃ュ織绠＄悊鍣ㄥ疄渚?
  final LogManager _logManager = LogManager();
  // 鎵ц Ping 测试锛屾鏌ョ綉缁滆繛閫氭€у拰寤惰繜
  // 参数:
  // - host: 瑕佹祴璇曠殑涓绘満鍦板潃
  // - count: 鍙戦€佺殑数据鍖呮暟閲忥紝榛樿涓?涓?
  // 返回:
  // - PingResult: 鍖呭惈Ping测试结果鐨勫璞?
  Future<PingResult> ping(String host, {int count = 4}) async {
    try {
      await _logManager.logInfo(
          '寮€濮嬫墽琛孭ing测试: $host, 数据鍖呮暟閲? $count', 'NetworkDiagnosticService');
      final startTime = DateTime.now();
      // 妯℃嫙Ping测试结果锛堝悗缁皢閫氳繃Windows API实现鐪熷疄Ping锛?
      int receivedCount =
          count - (DateTime.now().millisecondsSinceEpoch % 2); // 妯℃嫙0鎴?涓涪鍖?
      int lostCount = count - receivedCount;
      double lossRate = (lostCount / count) * 100;
      // 鐢熸垚妯℃嫙寤惰繜数据
      double minLatency = 10.0 + (DateTime.now().millisecondsSinceEpoch % 20);
      double maxLatency =
          minLatency + 30.0 + (DateTime.now().millisecondsSinceEpoch % 50);
      double avgLatency = (minLatency + maxLatency) / 2;
      double jitter = (maxLatency - minLatency) / 3;
      final endTime = DateTime.now();
      // 妯℃嫙Ping测试寤惰繜
      await Future.delayed(Duration(milliseconds: count * 100));
      final result = PingResult(
        host: host,
        packetCount: count,
        receivedCount: receivedCount,
        lostCount: lostCount,
        lossRate: lossRate,
        minLatency: minLatency,
        maxLatency: maxLatency,
        avgLatency: avgLatency,
        jitter: jitter,
        startTime: startTime,
        endTime: endTime,
      );
      await _logManager.logInfo(
          'Ping测试瀹屾垚: $host, 骞冲潎寤惰繜: ${avgLatency.toStringAsFixed(1)}ms, 涓㈠寘鐜? ${lossRate.toStringAsFixed(1)}%',
          'NetworkDiagnosticService');
      return result;
    } catch (e) {
      await _logManager.logError('Ping测试错误: $e', 'NetworkDiagnosticService');
      return PingResult(
        host: host,
        packetCount: count,
        receivedCount: 0,
        lostCount: count,
        lossRate: 100.0,
        minLatency: 0.0,
        maxLatency: 0.0,
        avgLatency: 0.0,
        jitter: 0.0,
        startTime: DateTime.now(),
        endTime: DateTime.now(),
      );
    }
  }
  // 测试网络下载鍜屼笂浼犻€熷害
  // 返回:
  // - SpeedTestResult: 鍖呭惈下载速度銆佷笂浼犻€熷害銆佸欢杩熷拰鎶栧姩鐨勬祴璇曠粨鏋?
  Future<SpeedTestResult> testSpeed() async {
    try {
      await _logManager.logInfo('寮€濮嬫墽琛岀綉缁滈€熷害测试', 'NetworkDiagnosticService');
      final startTime = DateTime.now();
      // 妯℃嫙网络速度测试结果锛堝悗缁皢閫氳繃HTTP下载/上传实现鐪熷疄速度测试锛?
      double downloadSpeed =
          50.0 + (DateTime.now().millisecondsSinceEpoch % 100); // 50-150 Mbps
      double uploadSpeed =
          20.0 + (DateTime.now().millisecondsSinceEpoch % 50); // 20-70 Mbps
      double latency =
          15.0 + (DateTime.now().millisecondsSinceEpoch % 30); // 15-45 ms
      double jitter =
          2.0 + (DateTime.now().millisecondsSinceEpoch % 10); // 2-12 ms
      final endTime = DateTime.now();
      // 妯℃嫙速度测试寤惰繜
      await Future.delayed(const Duration(seconds: 3));
      final result = SpeedTestResult(
        downloadSpeed: downloadSpeed,
        uploadSpeed: uploadSpeed,
        latency: latency,
        jitter: jitter,
        serverName: 'SpeedTest Server',
        serverLocation: 'Beijing, China',
        startTime: startTime,
        endTime: endTime,
      );
      await _logManager.logInfo(
          '网络速度测试瀹屾垚: 下载 ${downloadSpeed.toStringAsFixed(1)} Mbps, 上传 ${uploadSpeed.toStringAsFixed(1)} Mbps',
          'NetworkDiagnosticService');
      return result;
    } catch (e) {
      await _logManager.logError('网络速度测试错误: $e', 'NetworkDiagnosticService');
      return SpeedTestResult(
        downloadSpeed: 0.0,
        uploadSpeed: 0.0,
        latency: 0.0,
        jitter: 0.0,
        serverName: '',
        serverLocation: '',
        startTime: DateTime.now(),
        endTime: DateTime.now(),
      );
    }
  }
  // 璇婃柇网络闂锛岃瘑鍒綉缁滆繛鎺ヤ笉绋冲畾銆丏NS 閰嶇疆寮傚父绛夐棶棰?
  // 返回:
  // - DiagnosticResult: 鍖呭惈网络鍋ュ悍鐘舵€併€侀棶棰樺垪琛ㄥ拰寤鸿鐨勮瘖鏂粨鏋?
  Future<DiagnosticResult> diagnoseNetworkIssues() async {
    try {
      await _logManager.logInfo('寮€濮嬫墽琛岀綉缁滈棶棰樿瘖鏂?, 'NetworkDiagnosticService');
      final startTime = DateTime.now();
      // 妯℃嫙网络璇婃柇结果锛堝悗缁皢閫氳繃Windows API实现鐪熷疄璇婃柇锛?
      bool isHealthy = DateTime.now().millisecondsSinceEpoch % 2 == 0;
      List<String> issues = [];
      List<String> recommendations = [];
      if (!isHealthy) {
        issues.add('网络杩炴帴涓嶇ǔ瀹?);
        issues.add('DNS 閰嶇疆寮傚父');
        recommendations.add('妫€鏌ョ綉缁滅嚎缂嗚繛鎺?);
        recommendations.add('閲嶇疆 DNS 閰嶇疆');
        recommendations.add('閲嶅惎网络璁惧');
      } else {
        recommendations.add('网络鐘舵€佽壇濂?);
      }
      final endTime = DateTime.now();
      // 妯℃嫙璇婃柇寤惰繜
      await Future.delayed(const Duration(seconds: 2));
      final result = DiagnosticResult(
        isHealthy: isHealthy,
        issues: issues,
        recommendations: recommendations,
        startTime: startTime,
        endTime: endTime,
      );
      await _logManager.logInfo(
          '网络闂璇婃柇瀹屾垚: ${isHealthy ? '网络鐘舵€佽壇濂? : '鍙戠幇 ${issues.length} 涓棶棰?}',
          'NetworkDiagnosticService');
      return result;
    } catch (e) {
      await _logManager.logError('网络闂璇婃柇错误: $e', 'NetworkDiagnosticService');
      return DiagnosticResult(
        isHealthy: false,
        issues: ['网络璇婃柇错误'],
        recommendations: ['妫€鏌ョ綉缁滆繛鎺ュ苟閲嶈瘯'],
        startTime: DateTime.now(),
        endTime: DateTime.now(),
      );
    }
  }
  // 妫€鏌ョ綉缁滈厤缃湁鏁堟€?
  // 返回:
  // - ConfigCheckResult: 鍖呭惈IP閰嶇疆銆丏NS閰嶇疆鍜岀綉鍏抽厤缃湁鏁堟€х殑妫€鏌ョ粨鏋?
  Future<ConfigCheckResult> checkNetworkConfig() async {
    try {
      await _logManager.logInfo('寮€濮嬫墽琛岀綉缁滈厤缃鏌?, 'NetworkDiagnosticService');
      // 妯℃嫙网络閰嶇疆妫€鏌ョ粨鏋滐紙鍚庣画灏嗛€氳繃Windows API实现鐪熷疄妫€鏌ワ級
      bool isIpConfigValid =
          DateTime.now().millisecondsSinceEpoch % 2 == 0; // 闅忔満IP閰嶇疆鏈夋晥鎬?
      bool isDnsConfigValid =
          DateTime.now().millisecondsSinceEpoch % 3 != 0; // 闅忔満DNS閰嶇疆鏈夋晥鎬?
      bool isGatewayValid = true; // 鍋囪缃戝叧鏈夋晥
      List<String> issues = [];
      List<String> recommendations = [];
      if (!isIpConfigValid) {
        issues.add('IP 閰嶇疆寮傚父');
        recommendations.add('妫€鏌?IP 鍦板潃设置');
        recommendations.add('灏濊瘯閲嶆柊鑾峰彇 IP 鍦板潃');
      }
      if (!isDnsConfigValid) {
        issues.add('DNS 閰嶇疆寮傚父');
        recommendations.add('妫€鏌?DNS 服务鍣ㄨ缃?);
        recommendations.add('灏濊瘯浣跨敤鍏叡 DNS 濡?8.8.8.8');
      }
      if (issues.isEmpty) {
        recommendations.add('网络閰嶇疆姝ｅ父');
      }
      final result = ConfigCheckResult(
        isIpConfigValid: isIpConfigValid,
        isDnsConfigValid: isDnsConfigValid,
        isGatewayValid: isGatewayValid,
        issues: issues,
        recommendations: recommendations,
      );
      await _logManager.logInfo(
          '网络閰嶇疆妫€鏌ュ畬鎴? ${issues.isEmpty ? '閰嶇疆姝ｅ父' : '鍙戠幇 ${issues.length} 涓棶棰?}',
          'NetworkDiagnosticService');
      return result;
    } catch (e) {
      await _logManager.logError('网络閰嶇疆妫€鏌ュけ璐? $e', 'NetworkDiagnosticService');
      return ConfigCheckResult(
        isIpConfigValid: false,
        isDnsConfigValid: false,
        isGatewayValid: false,
        issues: ['网络閰嶇疆妫€鏌ュけ璐?],
        recommendations: ['妫€鏌ョ綉缁滆繛鎺ュ苟閲嶈瘯'],
      );
    }
  }
  // 鐢熸垚缁煎悎网络璇婃柇鎶ュ憡
  // 鎵цPing测试銆侀€熷害测试銆佺綉缁滈棶棰樿瘖鏂拰网络閰嶇疆妫€鏌ワ紝鐢熸垚瀹屾暣鐨勮瘖鏂姤鍛?
  // 返回:
  // - DiagnosticReport: 鍖呭惈鎵€鏈夋祴璇曠粨鏋滃拰缁煎悎分析鐨勮瘖鏂姤鍛?
  Future<DiagnosticReport> generateDiagnosticReport() async {
    try {
      await _logManager.logInfo('寮€濮嬬敓鎴愮患鍚堢綉缁滆瘖鏂姤鍛?, 'NetworkDiagnosticService');
      // 鐢熸垚鎶ュ憡ID鍜屽垱寤烘椂闂?
      final reportId = 'report_${DateTime.now().millisecondsSinceEpoch}';
      final createdAt = DateTime.now();
      // 鎵ц鍚勯」网络测试
      final pingResult = await ping('www.baidu.com');
      final speedTestResult = await testSpeed();
      final diagnosticResult = await diagnoseNetworkIssues();
      final configCheckResult = await checkNetworkConfig();
      // 鐢熸垚鎶ュ憡鎽樿
      String summary = '\n';
      summary += '====================================\n';
      summary += ' 鎶ュ憡 ID: $reportId\n';
      summary += '鐢熸垚时间: ${createdAt.toLocal().toString()}\n';
      summary += '====================================\n';
      summary += 'Ping 状态 ${pingResult.lossRate < 10 ? '姝ｅ父' : '寮傚父'}\n';
      summary += '骞冲潎寤惰繜: ${pingResult.avgLatency.toStringAsFixed(1)} ms\n';
      summary += '涓㈠寘鐜? ${pingResult.lossRate.toStringAsFixed(1)}%\n';
      summary += '====================================\n';
      summary +=
          '下载速度: ${speedTestResult.downloadSpeed.toStringAsFixed(1)} Mbps\n';
      summary +=
          '上传速度: ${speedTestResult.uploadSpeed.toStringAsFixed(1)} Mbps\n';
      summary += '网络寤惰繜: ${speedTestResult.latency.toStringAsFixed(1)} ms\n';
      summary += '====================================\n';
      summary += '网络鍋ュ悍: ${diagnosticResult.isHealthy ? '姝ｅ父' : '寮傚父'}\n';
      if (diagnosticResult.issues.isNotEmpty) {
        summary += '闂: ${diagnosticResult.issues.join(', ')}\n';
      }
      summary += '====================================\n';
      summary += 'IP 閰嶇疆: ${configCheckResult.isIpConfigValid ? '姝ｅ父' : '寮傚父'}\n';
      summary +=
          'DNS 閰嶇疆: ${configCheckResult.isDnsConfigValid ? '姝ｅ父' : '寮傚父'}\n';
      summary += '缃戝叧閰嶇疆: ${configCheckResult.isGatewayValid ? '姝ｅ父' : '寮傚父'}\n';
      final result = DiagnosticReport(
        reportId: reportId,
        createdAt: createdAt,
        pingResult: pingResult,
        speedTestResult: speedTestResult,
        diagnosticResult: diagnosticResult,
        configCheckResult: configCheckResult,
        summary: summary,
      );
      await _logManager.logInfo('缁煎悎网络璇婃柇鎶ュ憡鐢熸垚瀹屾垚', 'NetworkDiagnosticService');
      return result;
    } catch (e) {
      await _logManager.logError(
          '鐢熸垚缁煎悎网络璇婃柇鎶ュ憡错误: $e', 'NetworkDiagnosticService');
      return DiagnosticReport(
        reportId: 'error_report',
        createdAt: DateTime.now(),
        diagnosticResult: DiagnosticResult(
          isHealthy: false,
          issues: ['鐢熸垚鎶ュ憡错误'],
          recommendations: ['妫€鏌ョ綉缁滆繛鎺ュ苟閲嶈瘯'],
          startTime: DateTime.now(),
          endTime: DateTime.now(),
        ),
        configCheckResult: ConfigCheckResult(
          isIpConfigValid: false,
          isDnsConfigValid: false,
          isGatewayValid: false,
          issues: [],
          recommendations: [],
        ),
        summary: '鐢熸垚鎶ュ憡错误: $e',
      );
    }
  }
}
