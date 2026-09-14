// test/providers/process_manager_provider_actions_test.dart
//
// ProcessManagerProvider 操作失败文案（SEC-009 脱敏）与进程风险分析测试。
// 共用替身与样例数据见 process_manager_fakes.dart。
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/models/process_info.dart';
import 'package:sysmaster_pro/providers/process_manager_provider.dart';
import 'package:sysmaster_pro/utils/process_messages.dart';

import 'process_manager_fakes.dart';

void main() {
  group('ProcessManagerProvider 操作失败文案（SEC-009 脱敏）', () {
    test('terminateProcess 失败 → 返回 false 且 errorMessage 为安全文案', () async {
      final p = ProcessManagerProvider(
        service: FakeProcessManager()..terminateThrows = true,
        analyzer: FakeProcessAnalyzer(),
      );
      await p.loadProcesses();
      final ok = await p.terminateProcess(1234, false);
      expect(ok, isFalse);
      expect(p.errorMessage, ProcessMessages.terminateProcessFailed);
    });

    test('terminateProcess 成功 → 透传 PID/force 且返回 true', () async {
      final fake = FakeProcessManager()..terminateResult = true;
      final p = ProcessManagerProvider(
        service: fake,
        analyzer: FakeProcessAnalyzer(),
      );
      await p.loadProcesses();
      final ok = await p.terminateProcess(9999, true);
      expect(ok, isTrue);
      expect(fake.lastTerminatePid, 9999);
      expect(fake.lastTerminateForce, isTrue);
    });
  });

  group('ProcessManagerProvider 进程风险分析', () {
    test('analyzeProcess 成功 → 填充 processDetail（含风险评估/依赖）', () async {
      final analyzer = FakeProcessAnalyzer()
        ..detail = ProcessDetail(
          basicInfo: sampleProcesses().first,
          detailedInfo: {'path': 'x'},
        )
        ..risk = const ProcessRiskAssessment(
          riskLevel: RiskLevel.medium,
          score: 30,
          factors: ['f'],
          recommendation: 'r',
        )
        ..deps = const [
          ProcessDependency(name: 'a.dll', path: r'C:\a.dll', isSigned: true),
        ];
      final p = ProcessManagerProvider(
        service: FakeProcessManager()..processesToReturn = sampleProcesses(),
        analyzer: analyzer,
      );
      await p.analyzeProcess(1024);
      expect(p.isAnalyzing, isFalse);
      expect(p.processDetail, isNotNull);
      expect(p.processDetail?.riskAssessment?.riskLevel, RiskLevel.medium);
      expect(p.processDetail?.dependencies, hasLength(1));
      expect(p.errorMessage, isEmpty);
    });

    test('analyzeProcess 失败 → 清空陈旧详情且 errorMessage 为安全文案', () async {
      final analyzer = FakeProcessAnalyzer()..getProcessDetailThrows = true;
      final p = ProcessManagerProvider(
        service: FakeProcessManager()..processesToReturn = sampleProcesses(),
        analyzer: analyzer,
      );
      await p.analyzeProcess(1024);
      expect(p.processDetail, isNull);
      expect(p.errorMessage, ProcessMessages.analyzeFailed);
    });
  });
}
