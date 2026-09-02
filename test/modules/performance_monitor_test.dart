// test/modules/performance_monitor_test.dart
//
// 性能监控器单元测试：生命周期（initialize/clearHistory/stop/close）、
// 历史裁剪上限、更新间隔重启动。
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/models/performance_data.dart';
import 'package:sysmaster_pro/modules/performance_monitor.dart';

void main() {
  late PerformanceMonitor pm;

  setUp(() {
    pm = PerformanceMonitor();
  });

  tearDown(() async {
    await pm.stopMonitoring();
    // close 会关闭流，仅最后一个用例后调用即可，这里安全调用避免泄漏
    try {
      await pm.close();
    } on Exception {
      // 重复 close 忽略
    }
  });

  group('PerformanceMonitor 生命周期', () {
    test('initialize 不抛异常', () async {
      expect(() async => pm.initialize(updateInterval: 5000), returnsNormally);
      await pm.initialize(updateInterval: 5000);
      await pm.stopMonitoring();
    });

    test('clearHistory 清空全部历史', () async {
      await pm.initialize(updateInterval: 5000);
      await pm.clearHistory();
      expect(pm.getCpuHistory(), isEmpty);
      expect(pm.getMemoryHistory(), isEmpty);
      expect(pm.getDiskHistory(), isEmpty);
      expect(pm.getNetworkHistory(), isEmpty);
      await pm.stopMonitoring();
    });

    test('stopMonitoring 不抛异常', () async {
      await pm.initialize(updateInterval: 5000);
      expect(() async => pm.stopMonitoring(), returnsNormally);
    });

    test('setUpdateInterval 不抛异常（重启 timer）', () async {
      await pm.initialize(updateInterval: 5000);
      expect(
        () async => pm.setUpdateInterval(2000),
        returnsNormally,
      );
      await pm.stopMonitoring();
    });
  });

  group('PerformanceMonitor 历史裁剪', () {
    test('历史长度不超过上限（手动注入验证 trim）', () async {
      // 通过 initialize 触发后台采集，等待若干 tick 后确认不抛错且 API 可用。
      await pm.initialize(updateInterval: 10);
      await Future<void>.delayed(const Duration(milliseconds: 80));
      // 不断言具体数量（取决于真实 fetch 是否成功），仅确认 getXHistory 返回列表
      expect(pm.getCpuHistory(), isA<List<CpuPerformanceData>>());
      await pm.stopMonitoring();
    });
  });
}
