import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/utils/system_suggestion_generator.dart';

void main() {
  group('SystemSuggestionGenerator.generate', () {
    test('所有指标正常时返回空列表', () {
      final result = SystemSuggestionGenerator.generate(
        cpu: 30,
        memory: 40,
        disk: 50,
        startupCount: 5,
      );
      expect(result, isEmpty);
    });

    test('磁盘 >=85% 触发磁盘空间建议', () {
      final result = SystemSuggestionGenerator.generate(
        cpu: 30,
        memory: 40,
        disk: 85,
        startupCount: 5,
      );
      expect(result.length, 1);
      expect(result.first.type, SuggestionType.diskSpace);
      expect(result.first.severity, SuggestionSeverity.destructive);
      expect(result.first.route, '/disk-management');
      expect(result.first.title, contains('85%'));
    });

    test('磁盘 84% 不触发磁盘建议', () {
      final result = SystemSuggestionGenerator.generate(
        cpu: 30,
        memory: 40,
        disk: 84,
        startupCount: 5,
      );
      expect(result.where((s) => s.type == SuggestionType.diskSpace), isEmpty);
    });

    test('内存 >=70% 触发内存建议', () {
      final result = SystemSuggestionGenerator.generate(
        cpu: 30,
        memory: 70,
        disk: 50,
        startupCount: 5,
      );
      expect(result.length, 1);
      expect(result.first.type, SuggestionType.memoryUsage);
      expect(result.first.severity, SuggestionSeverity.info);
      expect(result.first.route, '/memory-optimizer');
    });

    test('内存 69% 不触发内存建议', () {
      final result = SystemSuggestionGenerator.generate(
        cpu: 30,
        memory: 69,
        disk: 50,
        startupCount: 5,
      );
      expect(
        result.where((s) => s.type == SuggestionType.memoryUsage),
        isEmpty,
      );
    });

    test('CPU >=80% 触发 CPU 建议', () {
      final result = SystemSuggestionGenerator.generate(
        cpu: 80,
        memory: 40,
        disk: 50,
        startupCount: 5,
      );
      expect(result.length, 1);
      expect(result.first.type, SuggestionType.cpuUsage);
      expect(result.first.severity, SuggestionSeverity.destructive);
      expect(result.first.route, '/process-manager');
    });

    test('CPU 79% 不触发 CPU 建议', () {
      final result = SystemSuggestionGenerator.generate(
        cpu: 79,
        memory: 40,
        disk: 50,
        startupCount: 5,
      );
      expect(result.where((s) => s.type == SuggestionType.cpuUsage), isEmpty);
    });

    test('启动项 >=15 触发启动项建议', () {
      final result = SystemSuggestionGenerator.generate(
        cpu: 30,
        memory: 40,
        disk: 50,
        startupCount: 15,
      );
      expect(result.length, 1);
      expect(result.first.type, SuggestionType.startupItems);
      expect(result.first.severity, SuggestionSeverity.warning);
      expect(result.first.route, '/startup-manager');
      expect(result.first.title, contains('15 项'));
    });

    test('启动项 14 不触发启动项建议', () {
      final result = SystemSuggestionGenerator.generate(
        cpu: 30,
        memory: 40,
        disk: 50,
        startupCount: 14,
      );
      expect(
        result.where((s) => s.type == SuggestionType.startupItems),
        isEmpty,
      );
    });

    test('多指标异常时按优先级排序：磁盘 > CPU > 内存 > 启动项', () {
      final result = SystemSuggestionGenerator.generate(
        cpu: 90,
        memory: 80,
        disk: 95,
        startupCount: 20,
        maxCount: 10,
      );
      expect(result.length, 4);
      expect(result[0].type, SuggestionType.diskSpace);
      expect(result[1].type, SuggestionType.cpuUsage);
      expect(result[2].type, SuggestionType.memoryUsage);
      expect(result[3].type, SuggestionType.startupItems);
    });

    test('默认最多返回 3 条建议', () {
      final result = SystemSuggestionGenerator.generate(
        cpu: 90,
        memory: 80,
        disk: 95,
        startupCount: 20,
      );
      expect(result.length, 3);
      expect(result[0].type, SuggestionType.diskSpace);
      expect(result[1].type, SuggestionType.cpuUsage);
      expect(result[2].type, SuggestionType.memoryUsage);
    });

    test('自定义 maxCount 限制返回数量', () {
      final result = SystemSuggestionGenerator.generate(
        cpu: 90,
        memory: 80,
        disk: 95,
        startupCount: 20,
        maxCount: 2,
      );
      expect(result.length, 2);
    });

    test('maxCount=0 返回空列表', () {
      final result = SystemSuggestionGenerator.generate(
        cpu: 90,
        memory: 80,
        disk: 95,
        startupCount: 20,
        maxCount: 0,
      );
      expect(result, isEmpty);
    });

    test('边界值：所有指标恰好等于阈值', () {
      final result = SystemSuggestionGenerator.generate(
        cpu: 80,
        memory: 70,
        disk: 85,
        startupCount: 15,
        maxCount: 10,
      );
      expect(result.length, 4);
    });

    test('建议包含正确的操作按钮文本', () {
      final result = SystemSuggestionGenerator.generate(
        cpu: 30,
        memory: 40,
        disk: 90,
        startupCount: 5,
      );
      expect(result.first.actionLabel, '去清理');
    });
  });

  group('阈值常量验证', () {
    test('磁盘阈值为 85', () {
      expect(SystemSuggestionGenerator.diskThreshold, 85);
    });

    test('内存阈值为 70', () {
      expect(SystemSuggestionGenerator.memoryThreshold, 70);
    });

    test('CPU 阈值为 80', () {
      expect(SystemSuggestionGenerator.cpuThreshold, 80);
    });

    test('启动项阈值为 15', () {
      expect(SystemSuggestionGenerator.startupThreshold, 15);
    });

    test('默认最大建议数为 3', () {
      expect(SystemSuggestionGenerator.defaultMaxSuggestions, 3);
    });
  });
}
