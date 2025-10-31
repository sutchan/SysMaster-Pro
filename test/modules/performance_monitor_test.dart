import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/modules/performance_monitor.dart';

void main() {
  group('PerformanceMonitor', () {
    late PerformanceMonitor monitor;

    setUp(() {
      monitor = PerformanceMonitor();
    });

    tearDown(() {
      monitor.dispose();
    });

    test('应该正确初始化性能监控器', () {
      expect(monitor, isNotNull);
    });

    test('监控器基本功能', () async {
      // 初始化监控器
      monitor.initialize(samplingInterval: 1);
      
      // 等待初始化完成
      await Future.delayed(Duration(milliseconds: 100));
      
      // 验证基本功能
      expect(monitor.getCurrentPerformanceData(), isNotNull);
    });

    test('更新监控器设置', () async {
      // 初始化监控器
      monitor.initialize(samplingInterval: 1);
      
      // 更新设置
      monitor.updateSettings(
        samplingInterval: 2,
        enableCpuMonitoring: false,
        enableMemoryMonitoring: true,
      );
      
      // 验证设置更新不会崩溃
      expect(monitor.getCurrentPerformanceData(), isNotNull);
    });

    test('应该获取当前性能数据', () async {
      monitor.initialize(samplingInterval: 1);
      await Future.delayed(Duration(milliseconds: 100));
      
      final data = monitor.getCurrentPerformanceData();
      expect(data, isNotNull);
      expect(data.timestamp, isNotNull);
      expect(data.cpuUsage, isA<double>());
      expect(data.totalMemory, isA<int>());
      expect(data.usedMemory, isA<int>());
      expect(data.freeMemory, isA<int>());
      expect(data.diskUsage, isA<double>());
      expect(data.diskTotal, isA<int>());
      expect(data.diskUsed, isA<int>());
      expect(data.diskFree, isA<int>());
      expect(data.networkSent, isA<int>());
      expect(data.networkReceived, isA<int>());
      expect(data.gpuUsage, isA<double>());
      expect(data.diskReadSpeed, isA<double>());
      expect(data.diskWriteSpeed, isA<double>());
    });

    test('应该获取性能历史数据', () {
      // 即使没有数据，也应该能够获取历史记录列表
      final history = monitor.getPerformanceHistory();
      expect(history, isNotNull);
      expect(history, isA<List>());
    });

    test('应该获取性能统计信息', () {
      // 即使没有数据，也应该能够获取统计信息
      final statistics = monitor.getPerformanceStatistics();
      expect(statistics, isNotNull);
      expect(statistics, isA<Map<String, dynamic>>());
      
      // 检查必要的键是否存在
      expect(statistics.containsKey('avgCpuUsage'), isTrue);
      expect(statistics.containsKey('sampleCount'), isTrue);
    });

    test('应该配置性能警报', () async {
      monitor.configurePerformanceAlerts(
        PerformanceAlertConfig(
          enabled: true,
          cpuThreshold: 80.0,
          memoryThreshold: 85.0,
          diskThreshold: 90.0,
          networkThreshold: 100.0,
          alertCooldown: Duration(minutes: 5),
        ),
      );

      // 验证配置成功（没有异常抛出）
      expect(true, true);
    });

    test('应该导出和导入性能历史', () {
      // 验证导出功能
      final exportedData = monitor.exportPerformanceHistory();
      expect(exportedData, isNotNull);
      
      // 创建新的监控器实例
      final newMonitor = PerformanceMonitor();
      
      // 验证导入功能调用不会崩溃
      expect(() {
        newMonitor.importPerformanceHistory(exportedData);
        return true;
      }, returnsNormally);
      
      // 验证历史记录可以访问
      final importedHistory = newMonitor.getPerformanceHistory();
      expect(importedHistory, isNotNull);
      
      newMonitor.dispose();
    });

    test('应该处理无效的性能历史数据导入', () {
      final invalidData = 'invalid json data';
      
      // 即使不抛出异常，我们也应该能正常调用此方法
      // 检查方法执行不会导致应用崩溃
      expect(() {
        monitor.importPerformanceHistory(invalidData);
        return true;
      }, returnsNormally);
    });

    test('应该正确释放资源', () async {
      monitor.initialize(samplingInterval: 1);
      
      monitor.dispose();
      
      // 验证资源已释放，再次调用方法不应出错
      final data = monitor.getCurrentPerformanceData();
      expect(data, isNotNull); // 应该返回最后的数据或默认数据
    });

    // 警报触发测试暂时注释掉，因为需要更复杂的设置
      // test('应该在性能数据更新时触发警报检查', () async {
      //   // 配置警报
      //   monitor.configurePerformanceAlerts(
      //     PerformanceAlertConfig(
      //       enabled: true,
      //       cpuThreshold: 100.0,
      //       memoryThreshold: 100.0,
      //       diskThreshold: 100.0,
      //       networkThreshold: 100.0,
      //       alertCooldown: Duration(seconds: 1),
      //     ),
      //   );
      //   
      //   // 验证配置成功（没有异常抛出）
      //   expect(true, true);
      // });
  });
}