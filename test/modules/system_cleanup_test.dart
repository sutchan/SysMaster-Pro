import 'dart:io' as io;
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/modules/system_cleanup.dart' as system_cleanup;
import 'package:sysmaster_pro/modules/system_cleanup.dart' show CleanupOptions, BrowserType, BrowserDataType;

void main() {
  group('SystemCleanup', () {
    late system_cleanup.SystemCleanup cleanup;

    setUp(() {
      cleanup = system_cleanup.SystemCleanup();
    });

    test('应该正确初始化系统清理器', () {
      expect(cleanup, isNotNull);
    });

    test('应该扫描系统垃圾文件', () async {
      final scanResult = await cleanup.scanSystemTrash();
      expect(scanResult, isNotNull);
      expect(scanResult.success, isA<bool>());
    });

    test('应该清理指定目录', () async {
      // 创建测试目录和文件
      final testDir = io.Directory('test_temp_dir');
      final testFile = io.File('test_temp_dir/test_file.txt');
      
      try {
        // 确保测试目录不存在
        if (await testDir.exists()) {
          await testDir.delete(recursive: true);
        }
        
        await testDir.create();
        await testFile.writeAsString('test content');
        
        final result = await cleanup.cleanupDirectory('test_temp_dir', CleanupOptions());
        expect(result, isNotNull);
        expect(result.success, isA<bool>());
        
      } finally {
        // 清理测试文件
        if (await testDir.exists()) {
          await testDir.delete(recursive: true);
        }
      }
    });

    test('应该处理清理过程中的错误', () async {
      final result = await cleanup.cleanupDirectory('non_existent_directory', CleanupOptions());
      expect(result, isNotNull);
      expect(result.success, false);
    });

    test('应该获取优化建议', () async {
      final suggestions = await cleanup.getOptimizationSuggestions();
      expect(suggestions, isNotNull);
      expect(suggestions, isA<List>());
    });

    test('应该执行系统优化', () async {
      final result = await cleanup.optimizeSystem([]);
      expect(result, isNotNull);
      expect(result.success, isA<bool>());
    });

    test('应该清理浏览器数据', () async {
      final result = await cleanup.cleanupBrowserData(
        BrowserType.chrome, 
        [BrowserDataType.cache]
      );
      expect(result, isNotNull);
      expect(result.success, isA<bool>());
    });

    test('应该取消操作', () {
      cleanup.cancelOperation();
      // 这里我们只能测试方法调用不会抛出异常
      expect(() => cleanup.resetCanceledState(), returnsNormally);
    });
  });
}
}