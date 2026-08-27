// test/services/memory_cleanup_models_test.dart
//
// 内存清理数据模型单元测试（纯逻辑，无 Flutter / Windows 命令依赖）。
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/services/system/memory_cleanup_models.dart';
import 'package:sysmaster_pro/models/cleanup_history.dart' show CleanupLevel;

void main() {
  group('MemoryUsage', () {
    final usage = MemoryUsage(
      totalPhysical: 16 * 1024 * 1024 * 1024,
      freePhysical: 4 * 1024 * 1024 * 1024,
      usedPhysical: 12 * 1024 * 1024 * 1024,
      totalVirtual: 32 * 1024 * 1024 * 1024,
      freeVirtual: 8 * 1024 * 1024 * 1024,
      usedVirtual: 24 * 1024 * 1024 * 1024,
    );

    test('physicalUsagePercent 按 used/total 计算', () {
      // 12 / 16 = 75.0
      expect(usage.physicalUsagePercent, closeTo(75.0, 0.001));
    });

    test('virtualUsagePercent 按 used/total 计算', () {
      // 24 / 32 = 75.0
      expect(usage.virtualUsagePercent, closeTo(75.0, 0.001));
    });

    test('total=0 时百分比安全返回 0 而非抛除零错误', () {
      final zero = MemoryUsage.empty();
      expect(zero.physicalUsagePercent, 0.0);
      expect(zero.virtualUsagePercent, 0.0);
    });

    test('empty 工厂返回全零实例', () {
      final empty = MemoryUsage.empty();
      expect(empty.totalPhysical, 0);
      expect(empty.freePhysical, 0);
      expect(empty.usedPhysical, 0);
      expect(empty.totalVirtual, 0);
      expect(empty.freeVirtual, 0);
      expect(empty.usedVirtual, 0);
    });

    test('formatSize 按 1024 进制格式化', () {
      expect(MemoryUsage.formatSize(0), '0 B');
      expect(MemoryUsage.formatSize(512), '512.0 B');
      expect(MemoryUsage.formatSize(1024), '1.0 KB');
      expect(MemoryUsage.formatSize(1024 * 1024), '1.0 MB');
      expect(MemoryUsage.formatSize(1024 * 1024 * 1024), '1.0 GB');
      expect(MemoryUsage.formatSize(1024 * 1024 * 1024 * 1024), '1.0 TB');
    });

    test('toString 包含关键字段', () {
      expect(usage.toString(), contains('totalPhysical'));
      expect(usage.toString(), contains('usedPhysical'));
    });
  });

  group('内存清理结果数据类', () {
    test('MemoryCleanupResult 正确持有前后用量与释放量', () {
      final before = MemoryUsage.empty();
      final after = MemoryUsage(
        totalPhysical: 8,
        freePhysical: 4,
        usedPhysical: 4,
        totalVirtual: 16,
        freeVirtual: 8,
        usedVirtual: 8,
      );
      final result = MemoryCleanupResult(
        success: true,
        freedMemory: 1024,
        beforeUsage: before,
        afterUsage: after,
        duration: const Duration(seconds: 3),
        cleanupLevel: CleanupLevel.medium,
      );
      expect(result.success, isTrue);
      expect(result.freedMemory, 1024);
      expect(result.cleanupLevel, CleanupLevel.medium);
      expect(result.duration.inSeconds, 3);
    });

    test('MemoryReclaimResult 携带 deep 标记与消息', () {
      final result = MemoryReclaimResult(
        success: true,
        freedBytes: 2048,
        beforeUsage: MemoryUsage.empty(),
        afterUsage: MemoryUsage.empty(),
        duration: const Duration(seconds: 1),
        deep: true,
        message: 'reclaimed',
      );
      expect(result.deep, isTrue);
      expect(result.message, 'reclaimed');
      expect(result.freedBytes, 2048);
    });

    test('MemoryDetails 聚合 MemoryModule 列表', () {
      final details = MemoryDetails(
        memoryModules: [
          MemoryModule(
            capacity: 1024,
            manufacturer: 'Kingston',
            partNumber: 'K1',
            speed: 3200,
          ),
        ],
      );
      expect(details.memoryModules, hasLength(1));
      expect(details.memoryModules.first.manufacturer, 'Kingston');
      expect(details.memoryModules.first.speed, 3200);
    });

    test('ProcessMemoryUsage 持有进程内存信息', () {
      final proc = ProcessMemoryUsage(
        name: 'dart',
        pid: 1234,
        memoryUsage: 999,
      );
      expect(proc.name, 'dart');
      expect(proc.pid, 1234);
      expect(proc.memoryUsage, 999);
    });

    test('MemoryOptimizationResult / MemoryDefragResult 携带成功与消息', () {
      final opt = MemoryOptimizationResult(success: true, message: 'ok');
      final defrag = MemoryDefragResult(success: false, message: 'fail');
      expect(opt.success, isTrue);
      expect(opt.message, 'ok');
      expect(defrag.success, isFalse);
      expect(defrag.message, 'fail');
    });

    test('ScheduledCleanupSettings toString 包含关键字段', () {
      final settings = ScheduledCleanupSettings(
        interval: const Duration(hours: 1),
        cleanupLevel: CleanupLevel.light,
        enabled: true,
      );
      expect(settings.enabled, isTrue);
      expect(settings.toString(), contains('cleanupLevel'));
      expect(settings.toString(), contains('enabled'));
    });
  });
}
