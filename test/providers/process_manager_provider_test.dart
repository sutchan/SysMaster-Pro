// test/providers/process_manager_provider_test.dart v1.8.48
//
// ProcessManagerProvider 集成测试（依赖注入 ProcessManagerPort / ProcessAnalyzerPort 抽象，
// 无需 mockito；纯 Dart 运行，不触发 PowerShell / 真实系统调用）。
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/models/process_info.dart';
import 'package:sysmaster_pro/services/service_ports.dart';
import 'package:sysmaster_pro/providers/process_manager_provider.dart';
import 'package:sysmaster_pro/utils/process_messages.dart';

/// 进程管理服务端口替身。
class FakeProcessManager implements ProcessManagerPort {
  List<ProcessInfo> processesToReturn = const [];
  bool getProcessesThrows = false;

  bool terminateResult = true;
  bool terminateThrows = false;
  int? lastTerminatePid;
  bool? lastTerminateForce;

  bool setPriorityResult = true;
  bool suspendResult = true;
  bool resumeResult = true;

  @override
  Future<List<ProcessInfo>> getProcesses() async {
    if (getProcessesThrows) throw Exception('getProcesses failed');
    return processesToReturn;
  }

  @override
  Future<bool> terminateProcess(int pid, bool force) async {
    if (terminateThrows) throw Exception('terminate failed');
    lastTerminatePid = pid;
    lastTerminateForce = force;
    return terminateResult;
  }

  @override
  Future<bool> setProcessPriority(int pid, ProcessPriority priority) async =>
      setPriorityResult;

  @override
  Future<bool> suspendProcess(int pid) async => suspendResult;

  @override
  Future<bool> resumeProcess(int pid) async => resumeResult;
}

/// 进程风险分析服务端口替身。
class FakeProcessAnalyzer implements ProcessAnalyzerPort {
  ProcessDetail? detail;
  ProcessRiskAssessment? risk;
  List<ProcessDependency> deps = const [];
  bool getProcessDetailThrows = false;

  @override
  Future<ProcessDetail?> getProcessDetail(int pid) async {
    if (getProcessDetailThrows) throw Exception('analyze failed');
    return detail;
  }

  @override
  Future<ProcessRiskAssessment> assessProcessRisk(int pid) async =>
      risk ??
      const ProcessRiskAssessment(
        riskLevel: RiskLevel.low,
        score: 0,
        factors: [],
        recommendation: '',
      );

  @override
  Future<List<ProcessDependency>> analyzeDependencies(int pid) async => deps;
}

List<ProcessInfo> _sample() => [
      ProcessInfo(
        pid: 1024,
        name: 'System',
        path: r'C:\Windows\system', cpuUsage: 0, memoryUsage: 10,
        priority: ProcessPriority.idle, status: ProcessStatus.running,
        startTime: DateTime(2024), username: 'SYSTEM', description: 'sys',
      ),
      ProcessInfo(
        pid: 2048,
        name: 'chrome.exe',
        path: r'C:\Program Files\chrome', cpuUsage: 10, memoryUsage: 100,
        priority: ProcessPriority.normal, status: ProcessStatus.running,
        startTime: DateTime(2024, 2), username: 'user', description: 'browser',
      ),
      ProcessInfo(
        pid: 3360,
        name: 'notepad.exe',
        path: r'C:\Windows\notepad', cpuUsage: 1, memoryUsage: 20,
        priority: ProcessPriority.normal, status: ProcessStatus.notResponding,
        startTime: DateTime(2024, 3), username: 'user', description: 'note',
      ),
    ];

void main() {
  group('ProcessManagerProvider 加载态（AsyncState 转换）', () {
    test('loadProcesses 调用瞬间进入 loading 态', () {
      final p = ProcessManagerProvider(
        service: FakeProcessManager()..processesToReturn = _sample(),
        analyzer: FakeProcessAnalyzer(),
      );
      final future = p.loadProcesses();
      expect(p.isLoading, isTrue); // 首个 await 前同步置为 loading
      return future;
    });

    test('loadProcesses 成功 → data 态且列表填充', () async {
      final p = ProcessManagerProvider(
        service: FakeProcessManager()..processesToReturn = _sample(),
        analyzer: FakeProcessAnalyzer(),
      );
      await p.loadProcesses();
      expect(p.isLoading, isFalse);
      expect(p.errorMessage, isEmpty);
      expect(p.processes, hasLength(_sample().length));
    });

    test('loadProcesses 失败 → error 态 + 安全文案 + 清空列表 (SEC)', () async {
      final p = ProcessManagerProvider(
        service: FakeProcessManager()..getProcessesThrows = true,
        analyzer: FakeProcessAnalyzer(),
      );
      await p.loadProcesses();
      expect(p.isLoading, isFalse);
      expect(p.errorMessage, ProcessMessages.loadProcessFailed);
      expect(p.processes, isEmpty);
    });
  });

  group('ProcessManagerProvider 过滤与排序（纯逻辑）', () {
    Future<ProcessManagerProvider> loaded() async {
      final p = ProcessManagerProvider(
        service: FakeProcessManager()..processesToReturn = _sample(),
        analyzer: FakeProcessAnalyzer(),
      );
      await p.loadProcesses();
      return p;
    }

    test('setSearchKeyword 按名称过滤', () async {
      final p = await loaded();
      p.setSearchKeyword('chrome');
      expect(p.processes, hasLength(1));
      expect(p.processes.first.name, 'chrome.exe');
    });

    test('setSortType 产生稳定有序序列（升序或降序）', () async {
      final p = await loaded();
      p.setSortType(ProcessSortType.name);
      final names = p.processes.map((String e) => e.name).toList();
      final asc = [...names]..sort();
      final desc = [...names]..sort((String a, String b) => b.compareTo(a));
      expect(names, anyOf(equals(asc), equals(desc)));
    });
  });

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
      final p = ProcessManagerProvider(service: fake, analyzer: FakeProcessAnalyzer());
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
          basicInfo: _sample().first,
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
        service: FakeProcessManager()..processesToReturn = _sample(),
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
        service: FakeProcessManager()..processesToReturn = _sample(),
        analyzer: analyzer,
      );
      await p.analyzeProcess(1024);
      expect(p.processDetail, isNull);
      expect(p.errorMessage, ProcessMessages.analyzeFailed);
    });
  });
}
