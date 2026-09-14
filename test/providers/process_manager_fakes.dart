// test/providers/process_manager_fakes.dart
//
// ProcessManagerProvider 测试共用替身与样例数据，供各 *_test.dart 复用。
// 注：文件名不以 _test.dart 结尾，`flutter test` 不会将其作为测试入口执行。
import 'package:sysmaster_pro/models/process_info.dart';
import 'package:sysmaster_pro/services/service_ports.dart';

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

/// 测试用进程样例（3 项：System / chrome.exe / notepad.exe）。
List<ProcessInfo> sampleProcesses() => [
  ProcessInfo(
    pid: 1024,
    name: 'System',
    path: r'C:\Windows\system',
    cpuUsage: 0,
    memoryUsage: 10,
    priority: ProcessPriority.idle,
    status: ProcessStatus.running,
    startTime: DateTime(2024),
    username: 'SYSTEM',
    description: 'sys',
  ),
  ProcessInfo(
    pid: 2048,
    name: 'chrome.exe',
    path: r'C:\Program Files\chrome',
    cpuUsage: 10,
    memoryUsage: 100,
    priority: ProcessPriority.normal,
    status: ProcessStatus.running,
    startTime: DateTime(2024, 2),
    username: 'user',
    description: 'browser',
  ),
  ProcessInfo(
    pid: 3360,
    name: 'notepad.exe',
    path: r'C:\Windows\notepad',
    cpuUsage: 1,
    memoryUsage: 20,
    priority: ProcessPriority.normal,
    status: ProcessStatus.notResponding,
    startTime: DateTime(2024, 3),
    username: 'user',
    description: 'note',
  ),
];
