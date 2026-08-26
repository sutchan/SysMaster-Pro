// lib/services/service_ports.dart
//
// 服务抽象端口（依赖倒置 / 端口适配器）。
// 代码审查标准 §1：Provider 依赖抽象而非具体单例，便于集成测试注入伪实现。
// 仅声明各 Provider 实际调用的方法子集，降低测试替身（fake）的实现成本。
import 'package:sysmaster_pro/models/system_optimization.dart' as sys_opt;
import 'package:sysmaster_pro/models/performance_data.dart';
import 'package:sysmaster_pro/models/settings.dart';
import 'package:sysmaster_pro/models/process_info.dart';

/// 启动项管理端口。
abstract class StartupManagerPort {
  Future<List<sys_opt.StartupApp>> getStartupItems();
  Future<bool> enableStartupItem(String itemId);
  Future<bool> disableStartupItem(String itemId);
}

/// 性能监控端口。
abstract class PerformanceMonitorPort {
  Future<void> initialize({int updateInterval = 1000});
  Stream<CpuPerformanceData> get cpuDataStream;
  Stream<MemoryPerformanceData> get memoryDataStream;
  Stream<DiskPerformanceData> get diskDataStream;
  Stream<NetworkPerformanceData> get networkDataStream;
  Stream<GpuPerformanceData> get gpuDataStream;
  Future<void> stopMonitoring();
  List<CpuPerformanceData> getCpuHistory();
  List<MemoryPerformanceData> getMemoryHistory();
  List<DiskPerformanceData> getDiskHistory();
  List<NetworkPerformanceData> getNetworkHistory();
  Future<void> clearHistory();
}

/// 设置服务端口。
abstract class SettingsServicePort {
  Future<AppSettings> loadSettings();
  Future<bool> saveSettings(AppSettings settings);
  Future<bool> resetSettings();
}

/// 进程管理服务端口。
///
/// 依赖倒置：让 [ProcessManagerProvider] 依赖抽象而非 [ProcessManagerService]
/// 具体单例，便于集成测试注入 fake（无需 mockito）。
/// 仅声明 Provider 实际调用的方法子集，降低测试替身实现成本。
abstract class ProcessManagerPort {
  Future<List<ProcessInfo>> getProcesses();
  Future<bool> terminateProcess(int pid, bool force);
  Future<bool> setProcessPriority(int pid, ProcessPriority priority);
  Future<bool> suspendProcess(int pid);
  Future<bool> resumeProcess(int pid);
}

/// 进程风险分析服务端口。
///
/// 与 [ProcessAnalyzerService] 解耦，使进程风险分析可在测试中以 fake 驱动。
abstract class ProcessAnalyzerPort {
  Future<ProcessDetail?> getProcessDetail(int pid);
  Future<ProcessRiskAssessment> assessProcessRisk(int pid);
  Future<List<ProcessDependency>> analyzeDependencies(int pid);
}
