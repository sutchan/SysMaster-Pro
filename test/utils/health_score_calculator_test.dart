import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/utils/health_score_calculator.dart';

void main() {
  group('HealthScoreCalculator.calculateScore', () {
    test('全零使用率返回满分 100', () {
      expect(HealthScoreCalculator.calculateScore(0, 0, 0), 100);
    });

    test('全满使用率返回 0 分', () {
      expect(HealthScoreCalculator.calculateScore(100, 100, 100), 0);
    });

    test('磁盘权重最高：磁盘 100 其他 0 得 50 分', () {
      // 100 * 0.50 = 50, 100 - 50 = 50
      expect(HealthScoreCalculator.calculateScore(0, 0, 100), 50);
    });

    test('CPU 权重：CPU 100 其他 0 得 75 分', () {
      // 100 * 0.25 = 25, 100 - 25 = 75
      expect(HealthScoreCalculator.calculateScore(100, 0, 0), 75);
    });

    test('内存权重：内存 100 其他 0 得 75 分', () {
      // 100 * 0.25 = 25, 100 - 25 = 75
      expect(HealthScoreCalculator.calculateScore(0, 100, 0), 75);
    });

    test('典型场景：CPU 45 内存 78 磁盘 89', () {
      // 45*0.25 + 78*0.25 + 89*0.5 = 11.25 + 19.5 + 44.5 = 75.25
      // 100 - 75.25 = 24.75 → round = 25
      expect(HealthScoreCalculator.calculateScore(45, 78, 89), 25);
    });

    test('良好场景：CPU 20 内存 40 磁盘 60', () {
      // 20*0.25 + 40*0.25 + 60*0.5 = 5 + 10 + 30 = 45
      // 100 - 45 = 55
      expect(HealthScoreCalculator.calculateScore(20, 40, 60), 55);
    });

    test('优秀场景：CPU 10 内存 20 磁盘 30', () {
      // 10*0.25 + 20*0.25 + 30*0.5 = 2.5 + 5 + 15 = 22.5
      // 100 - 22.5 = 77.5 → banker's rounding → 78
      expect(HealthScoreCalculator.calculateScore(10, 20, 30), 78);
    });

    test('使用率超过 100 时 clamp 到 0 分', () {
      expect(HealthScoreCalculator.calculateScore(150, 150, 150), 0);
    });

    test('负使用率 clamp 到 100 分', () {
      expect(HealthScoreCalculator.calculateScore(-10, -10, -10), 100);
    });
  });

  group('HealthScoreCalculator.getLevel', () {
    test('85 分及以上为 excellent', () {
      expect(HealthScoreCalculator.getLevel(85), HealthLevel.excellent);
      expect(HealthScoreCalculator.getLevel(100), HealthLevel.excellent);
      expect(HealthScoreCalculator.getLevel(90), HealthLevel.excellent);
    });

    test('70-84 分为 good', () {
      expect(HealthScoreCalculator.getLevel(70), HealthLevel.good);
      expect(HealthScoreCalculator.getLevel(84), HealthLevel.good);
      expect(HealthScoreCalculator.getLevel(75), HealthLevel.good);
    });

    test('70 分以下为 attention', () {
      expect(HealthScoreCalculator.getLevel(69), HealthLevel.attention);
      expect(HealthScoreCalculator.getLevel(0), HealthLevel.attention);
      expect(HealthScoreCalculator.getLevel(50), HealthLevel.attention);
    });
  });

  group('HealthScoreCalculator.getStatusText', () {
    test('excellent 对应正确文本', () {
      expect(HealthScoreCalculator.getStatusText(90), '优秀，系统运行流畅');
    });

    test('good 对应正确文本', () {
      expect(HealthScoreCalculator.getStatusText(75), '良好，有优化空间');
    });

    test('attention 对应正确文本', () {
      expect(HealthScoreCalculator.getStatusText(50), '需关注，建议立即优化');
    });
  });

  group('HealthScoreCalculator.evaluate', () {
    test('返回正确的评分、等级和状态文本', () {
      final result = HealthScoreCalculator.evaluate(10, 20, 30);
      expect(result.score, 78);
      expect(result.level, HealthLevel.good);
      expect(result.statusText, '良好，有优化空间');
    });

    test('优秀场景返回 excellent', () {
      final result = HealthScoreCalculator.evaluate(5, 10, 15);
      // 5*0.25 + 10*0.25 + 15*0.5 = 1.25 + 2.5 + 7.5 = 11.25
      // 100 - 11.25 = 88.75 → round = 89
      expect(result.score, 89);
      expect(result.level, HealthLevel.excellent);
      expect(result.statusText, '优秀，系统运行流畅');
    });

    test('需关注场景返回 attention', () {
      final result = HealthScoreCalculator.evaluate(80, 90, 95);
      // 80*0.25 + 90*0.25 + 95*0.5 = 20 + 22.5 + 47.5 = 90
      // 100 - 90 = 10
      expect(result.score, 10);
      expect(result.level, HealthLevel.attention);
      expect(result.statusText, '需关注，建议立即优化');
    });
  });

  group('权重常量验证', () {
    test('CPU + 内存 + 磁盘权重之和为 1.0', () {
      const sum =
          HealthScoreCalculator.cpuWeight +
          HealthScoreCalculator.memoryWeight +
          HealthScoreCalculator.diskWeight;
      expect(sum, 1.0);
    });

    test('磁盘权重高于 CPU 和内存', () {
      expect(
        HealthScoreCalculator.diskWeight,
        greaterThan(HealthScoreCalculator.cpuWeight),
      );
      expect(
        HealthScoreCalculator.diskWeight,
        greaterThan(HealthScoreCalculator.memoryWeight),
      );
    });
  });
}
