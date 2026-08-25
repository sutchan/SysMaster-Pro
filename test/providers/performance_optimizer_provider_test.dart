// test/providers/performance_optimizer_provider_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/providers/performance_optimizer_provider.dart';
import 'package:sysmaster_pro/services/system/performance_optimization_service.dart'
    show
        PerformanceOptimizationServicePort,
        PerformanceStatistics,
        MemoryUsage,
        NetworkSpeed,
        MemoryCleanupResult,
        SystemOptimizationResult;

class FakeOptimizationService implements PerformanceOptimizationServicePort {
  FakeOptimizationService({this.stats});

  final PerformanceStatistics? stats;
  int updateStatsCallCount = 0;

  static PerformanceStatistics _defaultStats() => PerformanceStatistics(
        cpuUsage: 0,
        memoryUsage: MemoryUsage(total: 0, used: 0, available: 0),
        diskUsage: 0,
        networkSpeed: NetworkSpeed(upload: 0, download: 0),
        timestamp: DateTime.now(),
      );

  static MemoryCleanupResult _okCleanup() => MemoryCleanupResult(
        success: true,
        freedMemory: 0,
        beforeUsage: MemoryUsage(total: 0, used: 0, available: 0),
        afterUsage: MemoryUsage(total: 0, used: 0, available: 0),
        timestamp: DateTime.now(),
      );

  static SystemOptimizationResult _okOptimize() => SystemOptimizationResult(
        success: true,
        memoryCleanupResult: _okCleanup(),
        startupItemsOptimized: 0,
        visualEffectsOptimized: false,
        powerSettingsOptimized: false,
        timestamp: DateTime.now(),
      );

  @override
  Future<void> initialize() async {}

  @override
  Future<PerformanceStatistics> getPerformanceStatistics() async {
    updateStatsCallCount++;
    return stats ?? _defaultStats();
  }

  @override
  Future<MemoryCleanupResult> cleanupMemory() async => _okCleanup();

  @override
  Future<SystemOptimizationResult> optimizeSystem() async => _okOptimize();

  @override
  Future<void> close() async {}
}

void main() {
  group('PerformanceOptimizerProvider', () {
    test('updatePerformanceStatistics 填充 latestStatistics', () async {
      final stats = PerformanceStatistics(
        cpuUsage: 10,
        memoryUsage: MemoryUsage(total: 100, used: 50, available: 50),
        diskUsage: 5,
        networkSpeed: NetworkSpeed(upload: 1, download: 2),
        timestamp: DateTime.now(),
      );
      final fake = FakeOptimizationService(stats: stats);
      final provider = PerformanceOptimizerProvider(service: fake);

      await provider.updatePerformanceStatistics();

      expect(provider.state.latestStatistics, isNotNull);
      expect(provider.state.latestStatistics!.cpuUsage, 10);
      expect(fake.updateStatsCallCount, 1);
    });

    test('cleanupMemory 更新 lastMemoryCleanupResult', () async {
      final fake = FakeOptimizationService();
      final provider = PerformanceOptimizerProvider(service: fake);

      await provider.cleanupMemory();

      expect(provider.state.lastMemoryCleanupResult, isNotNull);
      expect(provider.state.lastMemoryCleanupResult!.success, isTrue);
    });

    test('optimizeSystem 更新 lastSystemOptimizationResult', () async {
      final fake = FakeOptimizationService();
      final provider = PerformanceOptimizerProvider(service: fake);

      await provider.optimizeSystem();

      expect(provider.state.lastSystemOptimizationResult, isNotNull);
      expect(provider.state.lastSystemOptimizationResult!.success, isTrue);
    });
  });
}
