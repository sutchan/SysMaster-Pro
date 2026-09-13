import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/utils/optimize_progress_state_machine.dart';

void main() {
  group('OptimizeProgressStateMachine 初始化', () {
    test('初始状态：currentStep=0, 未完成', () {
      final sm = OptimizeProgressStateMachine(totalSteps: 5);
      expect(sm.currentStep, 0);
      expect(sm.isCompleted, false);
      expect(sm.completedSteps, 0);
    });

    test('初始进度为 (0+0.5)/totalSteps', () {
      final sm = OptimizeProgressStateMachine(totalSteps: 5);
      expect(sm.progress, closeTo(0.1, 0.001));
      expect(sm.progressPercent, 10);
    });

    test('totalSteps=1 时初始进度为 0.5', () {
      final sm = OptimizeProgressStateMachine(totalSteps: 1);
      expect(sm.progress, closeTo(0.5, 0.001));
    });

    test('totalSteps<=0 抛出断言错误', () {
      expect(
        () => OptimizeProgressStateMachine(totalSteps: 0),
        throwsA(isA<AssertionError>()),
      );
    });
  });

  group('OptimizeProgressStateMachine 步骤推进', () {
    test('advance() 推进到下一步', () {
      final sm = OptimizeProgressStateMachine(totalSteps: 5);
      expect(sm.advance(), true);
      expect(sm.currentStep, 1);
      expect(sm.progress, closeTo(0.3, 0.001));
    });

    test('连续推进到最后一步', () {
      final sm = OptimizeProgressStateMachine(totalSteps: 3);
      expect(sm.advance(), true); // step 1
      expect(sm.currentStep, 1);
      expect(sm.advance(), true); // step 2
      expect(sm.currentStep, 2);
      expect(sm.advance(), true); // step 3 (last) → completed
      expect(sm.currentStep, 3);
      expect(sm.isCompleted, true);
      expect(sm.progress, 1.0);
    });

    test('完成后 advance() 返回 false', () {
      final sm = OptimizeProgressStateMachine(totalSteps: 2);
      sm.advance(); // step 1
      sm.advance(); // step 2 → completed
      expect(sm.advance(), false);
      expect(sm.isCompleted, true);
    });

    test('5 步流程完整推进', () {
      final sm = OptimizeProgressStateMachine(totalSteps: 5);
      for (var i = 0; i < 5; i++) {
        expect(sm.advance(), true);
      }
      expect(sm.isCompleted, true);
      expect(sm.currentStep, 5);
      expect(sm.progress, 1.0);
      expect(sm.progressPercent, 100);
    });
  });

  group('OptimizeProgressStateMachine 步骤状态', () {
    test('初始时第一步为 active，其余为 pending', () {
      final sm = OptimizeProgressStateMachine(totalSteps: 5);
      expect(sm.getStepStatus(0), StepStatus.active);
      expect(sm.getStepStatus(1), StepStatus.pending);
      expect(sm.getStepStatus(4), StepStatus.pending);
    });

    test('推进后：已完成的步骤为 done，当前为 active', () {
      final sm = OptimizeProgressStateMachine(totalSteps: 5);
      sm.advance(); // step 1
      expect(sm.getStepStatus(0), StepStatus.done);
      expect(sm.getStepStatus(1), StepStatus.active);
      expect(sm.getStepStatus(2), StepStatus.pending);
    });

    test('完成后所有步骤为 done', () {
      final sm = OptimizeProgressStateMachine(totalSteps: 3);
      sm.complete();
      expect(sm.getStepStatus(0), StepStatus.done);
      expect(sm.getStepStatus(1), StepStatus.done);
      expect(sm.getStepStatus(2), StepStatus.done);
    });

    test('allStepStatus 返回正确的状态列表', () {
      final sm = OptimizeProgressStateMachine(totalSteps: 4);
      sm.advance(); // step 1
      final statuses = sm.allStepStatus;
      expect(statuses.length, 4);
      expect(statuses[0], StepStatus.done);
      expect(statuses[1], StepStatus.active);
      expect(statuses[2], StepStatus.pending);
      expect(statuses[3], StepStatus.pending);
    });

    test('getStepStatus 越界抛出 RangeError', () {
      final sm = OptimizeProgressStateMachine(totalSteps: 3);
      expect(() => sm.getStepStatus(-1), throwsRangeError);
      expect(() => sm.getStepStatus(3), throwsRangeError);
    });
  });

  group('OptimizeProgressStateMachine complete/reset', () {
    test('complete() 直接标记完成', () {
      final sm = OptimizeProgressStateMachine(totalSteps: 5);
      sm.complete();
      expect(sm.isCompleted, true);
      expect(sm.progress, 1.0);
      expect(sm.completedSteps, 5);
    });

    test('reset() 重置到初始状态', () {
      final sm = OptimizeProgressStateMachine(totalSteps: 5);
      sm.advance();
      sm.advance();
      sm.reset();
      expect(sm.currentStep, 0);
      expect(sm.isCompleted, false);
      expect(sm.progress, closeTo(0.1, 0.001));
    });

    test('完成后 reset 可重新开始', () {
      final sm = OptimizeProgressStateMachine(totalSteps: 3);
      sm.complete();
      expect(sm.isCompleted, true);
      sm.reset();
      expect(sm.isCompleted, false);
      expect(sm.advance(), true);
    });
  });

  group('OptimizeProgressStateMachine 显示文本', () {
    test('currentStepLabel 初始为 1/totalSteps', () {
      final sm = OptimizeProgressStateMachine(totalSteps: 5);
      expect(sm.currentStepLabel, '1/5');
    });

    test('currentStepLabel 推进后正确更新', () {
      final sm = OptimizeProgressStateMachine(totalSteps: 5);
      sm.advance();
      expect(sm.currentStepLabel, '2/5');
    });

    test('currentStepLabel 完成后为"完成"', () {
      final sm = OptimizeProgressStateMachine(totalSteps: 5);
      sm.complete();
      expect(sm.currentStepLabel, '完成');
    });

    test('title 初始为"正在优化系统…（1/5）"', () {
      final sm = OptimizeProgressStateMachine(totalSteps: 5);
      expect(sm.title, '正在优化系统…（1/5）');
    });

    test('title 完成后为"优化完成"', () {
      final sm = OptimizeProgressStateMachine(totalSteps: 5);
      sm.complete();
      expect(sm.title, '优化完成');
    });
  });

  group('OptimizeProgressStateMachine 进度计算', () {
    test('5 步流程各阶段进度正确', () {
      final sm = OptimizeProgressStateMachine(totalSteps: 5);
      // step 0: (0+0.5)/5 = 0.1
      expect(sm.progress, closeTo(0.1, 0.001));
      sm.advance();
      // step 1: (1+0.5)/5 = 0.3
      expect(sm.progress, closeTo(0.3, 0.001));
      sm.advance();
      // step 2: (2+0.5)/5 = 0.5
      expect(sm.progress, closeTo(0.5, 0.001));
      sm.advance();
      // step 3: (3+0.5)/5 = 0.7
      expect(sm.progress, closeTo(0.7, 0.001));
      sm.advance();
      // step 4: (4+0.5)/5 = 0.9
      expect(sm.progress, closeTo(0.9, 0.001));
      sm.advance();
      // completed: 1.0
      expect(sm.progress, 1.0);
    });

    test('completedSteps 在执行中等于 currentStep', () {
      final sm = OptimizeProgressStateMachine(totalSteps: 5);
      sm.advance();
      sm.advance();
      expect(sm.completedSteps, 2);
    });

    test('completedSteps 完成后等于 totalSteps', () {
      final sm = OptimizeProgressStateMachine(totalSteps: 5);
      sm.complete();
      expect(sm.completedSteps, 5);
    });
  });
}
