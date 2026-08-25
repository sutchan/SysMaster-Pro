// lib/services/service_ports.dart
//
// 服务抽象端口（依赖倒置 / 端口适配器）。
// 代码审查标准 §1：Provider 依赖抽象而非具体单例，便于集成测试注入伪实现。
// 仅声明各 Provider 实际调用的方法子集，降低测试替身（fake）的实现成本。
import '../models/system_optimization.dart' as sys_opt;
import '../models/performance_data.dart';
import '../models/settings.dart';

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
