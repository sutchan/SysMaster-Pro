// 鏂囦欢: network_diagnostic_service.dart
// 鐗堟湰: 1.1.0
// 鏇存柊鏃ユ湡: 2026-01-07 18:37
// 浣滆€? Sut
// 鎻忚堪: 缃戠粶璇婃柇鏈嶅姟锛岀敤浜庢墽琛孭ing娴嬭瘯銆侀€熷害娴嬭瘯鍜岀綉缁滈厤缃鏌?
import 'dart:async';
import '../models/network_info.dart';
import '../modules/log_manager.dart';

/// 缃戠粶璇婃柇鏈嶅姟锛岀敤浜庢墽琛孭ing娴嬭瘯銆侀€熷害娴嬭瘯鍜岀綉缁滈厤缃鏌?
/// 瀹炵幇浜嗗崟渚嬫ā寮忥紝鎻愪緵鍏ㄩ潰鐨勭綉缁滆瘖鏂姛鑳?
class NetworkDiagnosticService {
  /// 鍗曚緥瀹炰緥
  static final NetworkDiagnosticService _instance =
      NetworkDiagnosticService._internal();

  /// 宸ュ巶鏋勯€犲嚱鏁? 杩斿洖鍗曚緥瀹炰緥
  factory NetworkDiagnosticService() => _instance;

  /// 绉佹湁鏋勯€犲嚱鏁?
  NetworkDiagnosticService._internal();

  /// 鏃ュ織绠＄悊鍣ㄥ疄渚?
  final LogManager _logManager = LogManager();

  /// Ping 娴嬭瘯锛屾娴嬬綉缁滆繛閫氭€у拰寤惰繜
  /// 鍙傛暟:
  /// - host: 瑕佹祴璇曠殑鐩爣涓绘満鍦板潃
  /// - count: 鍙戦€佺殑鏁版嵁鍖呮暟閲忥紝榛樿4涓?
  /// 杩斿洖:
  /// - PingResult: 鍖呭惈Ping娴嬭瘯缁撴灉鐨勫璞?
  Future<PingResult> ping(String host, {int count = 4}) async {
    try {
      await _logManager.logInfo(
          '寮€濮嬫墽琛孭ing娴嬭瘯: $host, 鏁版嵁鍖呮暟閲?$count', 'NetworkDiagnosticService');
      final startTime = DateTime.now();

      // 妯℃嫙Ping娴嬭瘯缁撴灉锛堝悗缁皢閫氳繃Windows API瀹炵幇鐪熷疄Ping鍔熻兘锛?
      int receivedCount =
          count - (DateTime.now().millisecondsSinceEpoch % 2); // 妯℃嫙0鎴?涓涪鍖?
      int lostCount = count - receivedCount;
      double lossRate = (lostCount / count) * 100;

      // 鐢熸垚妯℃嫙寤惰繜鏁版嵁
      double minLatency = 10.0 + (DateTime.now().millisecondsSinceEpoch % 20);
      double maxLatency =
          minLatency + 30.0 + (DateTime.now().millisecondsSinceEpoch % 50);
      double avgLatency = (minLatency + maxLatency) / 2;
      double jitter = (maxLatency - minLatency) / 3;

      final endTime = DateTime.now();

      // 妯℃嫙Ping娴嬭瘯寤惰繜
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
          'Ping娴嬭瘯瀹屾垚 $host, 骞冲潎寤惰繜: ${avgLatency.toStringAsFixed(1)}ms, 涓㈠寘鐜?${lossRate.toStringAsFixed(1)}%',
          'NetworkDiagnosticService');

      return result;
    } catch (e) {
      await _logManager.logError('Ping娴嬭瘯閿欒: $e', 'NetworkDiagnosticService');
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

  /// 娴嬭瘯缃戠粶涓嬭浇鍜屼笂浼犻€熷害
  /// 杩斿洖:
  /// - SpeedTestResult: 鍖呭惈涓嬭浇閫熷害銆佷笂浼犻€熷害銆佸欢杩熷拰鎶栧姩鐨勬祴璇曠粨鏋?
  Future<SpeedTestResult> testSpeed() async {
    try {
      await _logManager.logInfo('寮€濮嬫墽琛岀綉缁滈€熷害娴嬭瘯', 'NetworkDiagnosticService');
      final startTime = DateTime.now();

      // 妯℃嫙缃戠粶閫熷害娴嬭瘯缁撴灉锛堝悗缁皢閫氳繃HTTP涓嬭浇/涓婁紶瀹炵幇鐪熷疄閫熷害娴嬭瘯鍔熻兘锛?
      double downloadSpeed =
          50.0 + (DateTime.now().millisecondsSinceEpoch % 100); // 50-150 Mbps
      double uploadSpeed =
          20.0 + (DateTime.now().millisecondsSinceEpoch % 50); // 20-70 Mbps
      double latency =
          15.0 + (DateTime.now().millisecondsSinceEpoch % 30); // 15-45 ms
      double jitter =
          2.0 + (DateTime.now().millisecondsSinceEpoch % 10); // 2-12 ms

      final endTime = DateTime.now();

      // 妯℃嫙閫熷害娴嬭瘯寤惰繜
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
          '缃戠粶閫熷害娴嬭瘯瀹屾垚 涓嬭浇 ${downloadSpeed.toStringAsFixed(1)} Mbps, 涓婁紶 ${uploadSpeed.toStringAsFixed(1)} Mbps',
          'NetworkDiagnosticService');

      return result;
    } catch (e) {
      await _logManager.logError('缃戠粶閫熷害娴嬭瘯閿欒: $e', 'NetworkDiagnosticService');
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

  /// 璇婃柇缃戠粶闂锛屾娴嬬綉缁滆繛鎺ヤ笉绋冲畾銆丏NS 閰嶇疆寮傚父绛夐棶棰?
  /// 杩斿洖:
  /// - DiagnosticResult: 鍖呭惈缃戠粶鍋ュ悍鐘跺喌銆侀棶棰樺垪琛ㄥ拰寤鸿鐨勮瘖鏂粨鏋?
  Future<DiagnosticResult> diagnoseNetworkIssues() async {
    try {
      await _logManager.logInfo('寮€濮嬫墽琛岀綉缁滈棶棰樿瘖鏂?,', 'NetworkDiagnosticService');
      final startTime = DateTime.now();

      // 妯℃嫙缃戠粶璇婃柇缁撴灉锛堝悗缁皢閫氳繃Windows API瀹炵幇鐪熷疄璇婃柇鍔熻兘锛?
      bool isHealthy = DateTime.now().millisecondsSinceEpoch % 2 == 0;
      List<String> issues = [];
      List<String> recommendations = [];

      if (!isHealthy) {
        issues.add('缃戠粶杩炴帴涓嶇ǔ瀹?');
        issues.add('DNS 閰嶇疆寮傚父');
        recommendations.add('妫€鏌ョ綉缁滅嚎缂嗚繛鎺?');
        recommendations.add('閲嶆柊璁剧疆DNS 閰嶇疆');
        recommendations.add('閲嶅惎缃戠粶璁惧');
      } else {
        recommendations.add('缃戠粶鐘舵€佽壇濂?');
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
          'Network diagnostics completed: ${isHealthy ? 'Network is healthy' : 'Found ${issues.length} issues'}',
          'NetworkDiagnosticService');

      return result;
    } catch (e) {
      await _logManager.logError('缃戠粶闂璇婃柇閿欒: $e', 'NetworkDiagnosticService');
      return DiagnosticResult(
        isHealthy: false,
        issues: ['缃戠粶璇婃柇閿欒'],
        recommendations: ['妫€鏌ョ綉缁滆繛鎺ュ苟閲嶈瘯'],
        startTime: DateTime.now(),
        endTime: DateTime.now(),
      );
    }
  }

  /// 妫€鏌ョ綉缁滈厤缃湁鏁堟€?
  /// 杩斿洖:
  /// - ConfigCheckResult: 鍖呭惈IP閰嶇疆銆丏NS閰嶇疆鍜岀綉鍏抽厤缃湁鏁堟€х殑妫€鏌ョ粨鏋?
  Future<ConfigCheckResult> checkNetworkConfig() async {
    try {
      await _logManager.logInfo('寮€濮嬫墽琛岀綉缁滈厤缃鏌?,', 'NetworkDiagnosticService');

      // 妯℃嫙缃戠粶閰嶇疆妫€鏌ョ粨鏋滐紙鍚庣画灏嗛€氳繃Windows API瀹炵幇鐪熷疄妫€鏌ュ姛鑳斤級
      bool isIpConfigValid =
          DateTime.now().millisecondsSinceEpoch % 2 == 0; // 闅忔満IP閰嶇疆鏈夋晥鐜?
      bool isDnsConfigValid =
          DateTime.now().millisecondsSinceEpoch % 3 != 0; // 闅忔満DNS閰嶇疆鏈夋晥鐜?
      bool isGatewayValid = true; // 缃戝叧閰嶇疆鏈夋晥

      List<String> issues = [];
      List<String> recommendations = [];

      if (!isIpConfigValid) {
        issues.add('IP 閰嶇疆寮傚父');
        recommendations.add('妫€鏌P 鍦板潃璁剧疆');
        recommendations.add('灏濊瘯閲嶆柊鑾峰彇IP 鍦板潃');
      }

      if (!isDnsConfigValid) {
        issues.add('DNS 閰嶇疆寮傚父');
        recommendations.add('妫€鏌NS 鏈嶅姟鍣ㄩ厤缃?');
        recommendations.add('灏濊瘯浣跨敤鍏叡DNS 8.8.8.8');
      }

      if (issues.isEmpty) {
        recommendations.add('缃戠粶閰嶇疆姝ｅ父');
      }

      final result = ConfigCheckResult(
        isIpConfigValid: isIpConfigValid,
        isDnsConfigValid: isDnsConfigValid,
        isGatewayValid: isGatewayValid,
        issues: issues,
        recommendations: recommendations,
      );

      await _logManager.logInfo(
          'Network config check completed: ${issues.isEmpty ? 'Config is valid' : 'Found ${issues.length} issues'}',
          'NetworkDiagnosticService');

      return result;
    } catch (e) {
      await _logManager.logError('缃戠粶閰嶇疆妫€鏌ラ敊璇? $e', 'NetworkDiagnosticService');
      return ConfigCheckResult(
        isIpConfigValid: false,
        isDnsConfigValid: false,
        isGatewayValid: false,
        issues: ['缃戠粶閰嶇疆妫€鏌ラ敊璇?,'],
        recommendations: ['妫€鏌ョ綉缁滆繛鎺ュ苟閲嶈瘯'],
      );
    }
  }

  /// 鐢熸垚缁煎悎缃戠粶璇婃柇鎶ュ憡
  /// 鎵цPing娴嬭瘯銆侀€熷害娴嬭瘯銆佺綉缁滈棶棰樿瘖鏂拰缃戠粶閰嶇疆妫€鏌ワ紝鐢熸垚瀹屾暣鐨勮瘖鏂姤鍛?
  /// 杩斿洖:
  /// - DiagnosticReport: 鍖呭惈鎵€鏈夋祴璇曠粨鏋滃拰缁煎悎鍒嗘瀽鐨勮瘖鏂姤鍛?
  Future<DiagnosticReport> generateDiagnosticReport() async {
    try {
      await _logManager.logInfo('寮€濮嬬敓鎴愮患鍚堢綉缁滆瘖鏂姤鍛?,', 'NetworkDiagnosticService');

      // 鐢熸垚鎶ュ憡ID鍜屽垱寤烘椂闂?
      final reportId = 'report_${DateTime.now().millisecondsSinceEpoch}';
      final createdAt = DateTime.now();

      // 鎵ц鍚勯」缃戠粶娴嬭瘯
      final pingResult = await ping('www.baidu.com');
      final speedTestResult = await testSpeed();
      final diagnosticResult = await diagnoseNetworkIssues();
      final configCheckResult = await checkNetworkConfig();

      // 鐢熸垚鎶ュ憡鎽樿
      String summary = '\n';
      summary += '====================================\n';
      summary += ' 鎶ュ憡 ID: $reportId\n';
      summary += '鐢熸垚鏃堕棿: ${createdAt.toLocal().toString()}\n';
      summary += '====================================\n';
      summary += 'Ping 鐘舵€? ${pingResult.lossRate < 10 ? '姝ｅ父' : '寮傚父'}\n';
      summary += '骞冲潎寤惰繜: ${pingResult.avgLatency.toStringAsFixed(1)} ms\n';
      summary += '涓㈠寘鐜? ${pingResult.lossRate.toStringAsFixed(1)}%\n';
      summary += '====================================\n';
      summary +=
          '涓嬭浇閫熷害: ${speedTestResult.downloadSpeed.toStringAsFixed(1)} Mbps\n';
      summary +=
          '涓婁紶閫熷害: ${speedTestResult.uploadSpeed.toStringAsFixed(1)} Mbps\n';
      summary += '缃戠粶寤惰繜: ${speedTestResult.latency.toStringAsFixed(1)} ms\n';
      summary += '====================================\n';
      summary += '缃戠粶鍋ュ悍: ${diagnosticResult.isHealthy ? '姝ｅ父' : '寮傚父'}\n';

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

      await _logManager.logInfo('缁煎悎缃戠粶璇婃柇鎶ュ憡鐢熸垚瀹屾垚', 'NetworkDiagnosticService');

      return result;
    } catch (e) {
      await _logManager.logError(
          '鐢熸垚缁煎悎缃戠粶璇婃柇鎶ュ憡閿欒: $e', 'NetworkDiagnosticService');

      return DiagnosticReport(
        reportId: 'error_report',
        createdAt: DateTime.now(),
        pingResult: PingResult(
          host: '',
          packetCount: 0,
          receivedCount: 0,
          lostCount: 0,
          lossRate: 0.0,
          minLatency: 0.0,
          maxLatency: 0.0,
          avgLatency: 0.0,
          jitter: 0.0,
          startTime: DateTime.now(),
          endTime: DateTime.now(),
        ),
        speedTestResult: SpeedTestResult(
          downloadSpeed: 0.0,
          uploadSpeed: 0.0,
          latency: 0.0,
          jitter: 0.0,
          serverName: '',
          serverLocation: '',
          startTime: DateTime.now(),
          endTime: DateTime.now(),
        ),
        diagnosticResult: DiagnosticResult(
          isHealthy: false,
          issues: ['鐢熸垚鎶ュ憡閿欒'],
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
        summary: '鐢熸垚鎶ュ憡閿欒: $e',
      );
    }
  }
}

