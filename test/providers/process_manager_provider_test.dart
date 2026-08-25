// test/providers/process_manager_provider_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/providers/process_manager_provider.dart';
import 'package:sysmaster_pro/services/system/process_manager_service.dart';
import 'package:sysmaster_pro/services/system/process_analyzer_service.dart';
import 'package:sysmaster_pro/models/process_info.dart'
    show
        ProcessInfo,
        ProcessStatus,
        ProcessPriority,
        ProcessDetail,
        ProcessRiskAssessment,
        ProcessResourceStats,
        ProcessDependency,
        RiskLevel;

class FakeProcessManagerService implements ProcessManagerService {
  FakeProcessManagerService({
    this.processes = const [],
    this.terminateOk = true,
    this.getProcessesThrows = false,
  });

  final List<ProcessInfo> processes;
  final bool terminateOk;
  final bool getProcessesThrows;

  @override
  Future<List<ProcessInfo>> getProcesses() async {
    if (getProcessesThrows) throw Exception('boom-detail');
    return processes;
  }

  @override
  Future<bool> terminateProcess(int pid, bool force) async => terminateOk;

  @override
  Future<bool> setProcessPriority(int pid, ProcessPriority priority) async => true;

  @override
  Future<bool> suspendProcess(int pid) async => true;

  @override
  Future<bool> resumeProcess(int pid) async => true;

  @override
  Future<List<String>> queryDependencies(int pid) async => const [];
}

class FakeProcessAnalyzerService implements ProcessAnalyzerService {
  @override
  Future<ProcessDetail?> getProcessDetail(int pid) async => null;

  @override
  Future<ProcessRiskAssessment> assessProcessRisk(int pid) async =>
      const ProcessRiskAssessment(
        riskLevel: RiskLevel.low,
        score: 0,
        factors: [],
        recommendation: '',
      );

  @override
  Future<ProcessResourceStats> analyzeResourceUsage(int pid) async =>
      const ProcessResourceStats(
        totalProcesses: 0,
        runningProcesses: 0,
        totalCpuUsage: 0,
        totalMemoryUsage: 0,
        availableMemory: 0,
        totalMemory: 0,
      );

  @override
  Future<List<ProcessDependency>> analyzeDependencies(int pid) async => const [];

  @override
  Future<Map<String, dynamic>> generateProcessReport(int pid) async => {};
}

ProcessInfo _sample(int pid) => ProcessInfo(
      pid: pid,
      name: 'proc$pid',
      path: 'C:\\proc$pid.exe',
      cpuUsage: 0,
      memoryUsage: 0,
      priority: ProcessPriority.normal,
      status: ProcessStatus.running,
      startTime: DateTime.now(),
      username: 'user',
      description: 'sample',
    );

void main() {
  group('ProcessManagerProvider', () {
    test('loadProcesses 成功：填充进程且 isLoading 归位', () async {
      final svc = FakeProcessManagerService(processes: [_sample(1)]);
      final provider = ProcessManagerProvider(
        service: svc,
        analyzer: FakeProcessAnalyzerService(),
      );

      await provider.loadProcesses();

      expect(provider.isLoading, isFalse);
      expect(provider.processes, hasLength(1));
      expect(provider.errorMessage, isEmpty);
    });

    test('loadProcesses 异常：errorMessage 不暴露原始异常', () async {
      final svc = FakeProcessManagerService(getProcessesThrows: true);
      final provider = ProcessManagerProvider(
        service: svc,
        analyzer: FakeProcessAnalyzerService(),
      );

      await provider.loadProcesses();

      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNotEmpty);
      expect(provider.errorMessage, isNot(contains('boom-detail')));
    });

    test('terminateProcess 成功返回 true', () async {
      final svc = FakeProcessManagerService(processes: [_sample(1)]);
      final provider = ProcessManagerProvider(
        service: svc,
        analyzer: FakeProcessAnalyzerService(),
      );
      await provider.loadProcesses();

      final ok = await provider.terminateProcess(1, false);

      expect(ok, isTrue);
    });
  });
}
