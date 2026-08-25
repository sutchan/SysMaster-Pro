// test/providers/performance_monitor_provider_test.dart
import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/providers/performance_monitor_provider.dart';
import 'package:sysmaster_pro/services/service_ports.dart';
import 'package:sysmaster_pro/models/performance_data.dart';

class FakePerformanceMonitor implements PerformanceMonitorPort {
  @override
  Future<void> initialize({int updateInterval = 1000}) async {}

  @override
  Stream<CpuPerformanceData> get cpuDataStream => const Stream.empty();
  @override
  Stream<MemoryPerformanceData> get memoryDataStream => const Stream.empty();
  @override
  Stream<DiskPerformanceData> get diskDataStream => const Stream.empty();
  @override
  Stream<NetworkPerformanceData> get networkDataStream => const Stream.empty();
  @override
  Stream<GpuPerformanceData> get gpuDataStream => const Stream.empty();

  @override
  Future<void> stopMonitoring() async {}

  @override
  List<CpuPerformanceData> getCpuHistory() => const [];
  @override
  List<MemoryPerformanceData> getMemoryHistory() => const [];
  @override
  List<DiskPerformanceData> getDiskHistory() => const [];
  @override
  List<NetworkPerformanceData> getNetworkHistory() => const [];

  @override
  Future<void> clearHistory() async {}
}

void main() {
  group('PerformanceMonitorProvider', () {
    test('startMonitoring 置 isMonitoring=true，stopMonitoring 置 false', () async {
      final fake = FakePerformanceMonitor();
      final provider = PerformanceMonitorProvider(monitor: fake);

      expect(provider.isMonitoring, isFalse);

      await provider.startMonitoring();
      expect(provider.isMonitoring, isTrue);

      await provider.stopMonitoring();
      expect(provider.isMonitoring, isFalse);
    });

    test('clearHistory 不抛异常且保持监控状态语义一致', () async {
      final fake = FakePerformanceMonitor();
      final provider = PerformanceMonitorProvider(monitor: fake);

      await provider.clearHistory();

      expect(provider.isMonitoring, isFalse);
    });
  });
}
