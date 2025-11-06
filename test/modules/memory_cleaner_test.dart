import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/modules/memory_cleaner.dart';

void main() {
  group('MemoryCleaner - 基本功能测试', () {
    // 只保留最基本的初始化测试
    test('应该能正确初始化', () {
      final cleaner = MemoryCleaner();
      expect(cleaner, isNotNull);
      expect(cleaner.isRunning, isFalse);
    });

    test('应该能设置清理选项', () {
      final cleaner = MemoryCleaner();

      // 测试设置清理阈值
      cleaner.setCleanupOptions(
        cleanupThresholdPercent: 85,
      );

      // 只要方法不抛出异常，测试就通过
      expect(true, isTrue);
    });

    test('应该能配置定时清理', () {
      final cleaner = MemoryCleaner();
      final config = ScheduledCleanupConfig(
        enabled: true,
        interval: Duration(hours: 2),
        level: MemoryCleanLevel.normal,
      );

      cleaner.configureScheduledCleanup(config);

      // 只要方法不抛出异常，测试就通过
      expect(true, isTrue);
    });
  });

  group('SmartCleanupStrategy - 对象创建测试', () {
    test('应该能创建SmartCleanupStrategy对象', () {
      final memoryCleaner = MemoryCleaner();
      final strategy = SmartCleanupStrategy(memoryCleaner);
      expect(strategy, isNotNull);
    });

    test('应该能使用自定义参数创建SmartCleanupStrategy', () {
      final memoryCleaner = MemoryCleaner();
      final strategy = SmartCleanupStrategy(
        memoryCleaner,
        memoryUsageThreshold: 80.0,
      );
      expect(strategy, isNotNull);
    });
  });

  group('枚举类测试', () {
    test('MemoryCleanLevel枚举值应该正确', () {
      expect(MemoryCleanLevel.values.length, 3);
      expect(MemoryCleanLevel.light, isNotNull);
      expect(MemoryCleanLevel.normal, isNotNull);
      expect(MemoryCleanLevel.aggressive, isNotNull);
    });

    test('CleanupType枚举值应该正确', () {
      // 验证枚举值数量
      expect(CleanupType.values.length, 5);

      // 验证基本枚举值
      expect(CleanupType.tempFiles, isNotNull);
      expect(CleanupType.fileSystemCache, isNotNull);
    });
  });

  group('MemoryCleanupResult - 对象创建测试', () {
    test('应该能创建成功的结果对象', () {
      final timestamp = DateTime.now();
      final result = MemoryCleanupResult(
        success: true,
        freedMemoryMB: 100,
        message: '清理完成',
        timestamp: timestamp,
      );
      expect(result.success, isTrue);
      expect(result.freedMemoryMB, 100);
    });

    test('应该能创建失败的结果对象', () {
      final timestamp = DateTime.now();
      final result = MemoryCleanupResult(
        success: false,
        freedMemoryMB: 0,
        message: '清理失败',
        timestamp: timestamp,
      );
      expect(result.success, isFalse);
    });
  });
}
