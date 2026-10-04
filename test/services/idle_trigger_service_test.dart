// 智能空闲感知触发器单元测试（T-14）
// 覆盖 IdleTriggerService 的默认配置契约、启停幂等性与条件短路逻辑。
// 说明：空闲时长依赖 DateTime.now()，无法注入时钟，故此处只验证
// 「不满足条件时绝不触发、且不空跑 CPU 探针」等可确定性断言。
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/services/idle_trigger_service.dart';

void main() {
  // 构造一个不产生外部副作用的服务，仅用于状态断言。
  IdleTriggerService buildService({
    CpuUsageProbe? probe,
    IdleTriggerCallback? onTrigger,
    Duration idleThreshold = const Duration(minutes: 15),
    Duration checkInterval = const Duration(seconds: 30),
  }) {
    return IdleTriggerService(
      cpuProbe: probe ?? () async => 0,
      onTrigger: onTrigger ?? (String reason) async {},
      idleThreshold: idleThreshold,
      checkInterval: checkInterval,
    );
  }

  group('默认配置契约', () {
    test('阈值与节流窗口符合设计文档', () {
      final IdleTriggerService service = buildService();
      expect(service.idleThreshold, const Duration(minutes: 15));
      expect(service.cpuLimitPercent, 10);
      expect(service.checkInterval, const Duration(seconds: 30));
      expect(service.minTriggerGap, const Duration(hours: 1));
    });

    test('初始状态：未运行、无触发记录', () {
      final IdleTriggerService service = buildService();
      expect(service.isRunning, isFalse);
      expect(service.lastTriggerAt, isNull);
    });
  });

  group('启停生命周期', () {
    test('start 幂等、stop 幂等、dispose 不抛异常', () {
      final IdleTriggerService service = buildService(
        checkInterval: const Duration(milliseconds: 50),
      );
      service.start();
      expect(service.isRunning, isTrue);
      service.start(); // 重复启动应被忽略
      expect(service.isRunning, isTrue);

      service.stop();
      expect(service.isRunning, isFalse);
      service.stop(); // 重复停止应被忽略
      expect(service.isRunning, isFalse);

      service.dispose(); // 未运行时调用也应安全
      expect(service.isRunning, isFalse);
    });
  });

  group('条件短路（不满足前提时不得触发）', () {
    test('空闲时长不足阈值：不触发，且不调用 CPU 探针', () async {
      int probeCalls = 0;
      int triggerCalls = 0;
      final IdleTriggerService service = buildService(
        probe: () async {
          probeCalls++;
          return 0;
        },
        onTrigger: (String reason) async {
          triggerCalls++;
        },
        // 阈值设为 1 小时，实际仅运行百毫秒，必不满足
        idleThreshold: const Duration(hours: 1),
        checkInterval: const Duration(milliseconds: 20),
      );

      service.start();
      try {
        await Future<void>.delayed(const Duration(milliseconds: 150));
      } finally {
        service.stop();
      }

      expect(triggerCalls, 0, reason: '空闲时长不足时不得触发维护');
      expect(probeCalls, 0, reason: '空闲判定应先于 CPU 采样，避免无谓的进程调用');
      expect(service.lastTriggerAt, isNull);
    });
  });

  group('活动基准', () {
    test('notifyUserActivity 刷新空闲基准（idleFor 归零重新累计）', () async {
      final IdleTriggerService service = buildService();
      service.start();
      try {
        await Future<void>.delayed(const Duration(milliseconds: 60));
        final Duration before = service.idleFor;
        service.notifyUserActivity();
        expect(
          service.idleFor,
          lessThan(before),
          reason: '喂入活动事件后空闲时长应被重置',
        );
      } finally {
        service.stop();
      }
    });

    test('start 重置活动基准（避免开机瞬间误触发）', () {
      final IdleTriggerService service = buildService();
      service.start();
      final Duration idleAfterStart = service.idleFor;
      service.stop();
      expect(idleAfterStart, lessThan(const Duration(seconds: 5)));
    });
  });
}
