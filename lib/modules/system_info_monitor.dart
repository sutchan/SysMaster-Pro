// lib/modules/system_info_monitor.dart v1.8.50
import 'dart:async';
import 'package:sysmaster_pro/models/system_info.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/modules/system_info_parts.dart';
import 'package:sysmaster_pro/modules/system_info_queries.dart';

// 系统信息监控服务类（单例）。
// 编排职责保留于此，具体数据查询/解析已抽离到 system_info_queries.dart。
class SystemInfoMonitor {
  static final SystemInfoMonitor _instance = SystemInfoMonitor._internal();
  final LogManager _logManager = LogManager();
  factory SystemInfoMonitor() => _instance;
  SystemInfoMonitor._internal();

  Timer? _monitorTimer;
  static const int _defaultMonitorInterval = 1000;
  int _monitorInterval = _defaultMonitorInterval;
  final StreamController<SystemMonitorData> _monitorDataStream =
      StreamController<SystemMonitorData>.broadcast();
  bool _isClosed = false;

  Future<void> initialize({
    int monitorInterval = _defaultMonitorInterval,
  }) async {
    await _logManager.logInfo(
      'Initializing system info monitor...',
      'SystemInfoMonitor',
    );
    _monitorInterval = monitorInterval;
    _startMonitoring();
    await _logManager.logInfo(
      'System info monitor initialized successfully',
      'SystemInfoMonitor',
    );
  }

  void _startMonitoring() {
    _monitorTimer?.cancel();
    _monitorTimer = Timer.periodic(Duration(milliseconds: _monitorInterval), (
      timer,
    ) {
      _updateMonitorData();
    });
    _updateMonitorData();
  }

  Future<void> _updateMonitorData() async {
    if (_isClosed) return;
    try {
      final cpuUsage = await fetchCpuUsage(_logManager.logError);
      final memoryUsage = await fetchMemoryUsage(_logManager.logError);
      final diskUsage = await fetchDiskUsage(_logManager.logError);
      final networkSpeed = await fetchNetworkSpeed(_logManager.logError);
      final cpuTemperature = await fetchCpuTemperature(_logManager.logError);
      _monitorDataStream.add(
        SystemMonitorData(
          cpuUsage: cpuUsage,
          memoryUsage: memoryUsage,
          diskUsage: diskUsage,
          networkSpeed: networkSpeed,
          cpuTemperature: cpuTemperature,
          timestamp: DateTime.now(),
        ),
      );
    } on Exception catch (e) {
      await _logManager.logError(
        'Failed to update monitor data: $e',
        'SystemInfoMonitor',
      );
    }
  }

  Future<SystemOverview> getSystemOverview() =>
      fetchSystemOverview(_logManager.logError);
  Future<CpuInfo> getCpuInfo() => fetchCpuInfo(_logManager.logError);
  Future<MemoryInfo> getMemoryInfo() => fetchMemoryInfo(_logManager.logError);
  Future<List<SystemDiskInfo>> getDisksInfo() =>
      fetchDisksInfo(_logManager.logError);
  Future<MotherboardInfo> getMotherboardInfo() =>
      fetchMotherboardInfo(_logManager.logError);
  Future<List<GpuInfo>> getGpusInfo() => fetchGpusInfo(_logManager.logError);
  Future<List<NetworkAdapter>> getNetworkAdapters() =>
      fetchNetworkAdapters(_logManager.logError);
  Future<OsInfo> getOsInfo() => fetchOsInfo(_logManager.logError);
  Future<List<InstalledProgram>> getInstalledPrograms() =>
      fetchInstalledPrograms(_logManager.logError);
  Future<List<SystemService>> getSystemServices() =>
      fetchSystemServices(_logManager.logError);
  Future<double> getCpuUsage() => fetchCpuUsage(_logManager.logError);
  Future<double> getMemoryUsage() => fetchMemoryUsage(_logManager.logError);
  Future<Map<String, double>> getDiskUsage() =>
      fetchDiskUsage(_logManager.logError);
  Future<NetworkSpeed> getNetworkSpeed() =>
      fetchNetworkSpeed(_logManager.logError);
  Future<double> getCpuTemperature() =>
      fetchCpuTemperature(_logManager.logError);

  Future<SystemHealthStatus> getSystemHealthStatus() async {
    try {
      final cpuUsage = await fetchCpuUsage(_logManager.logError);
      final memoryUsage = await fetchMemoryUsage(_logManager.logError);
      final diskUsage = await fetchDiskUsage(_logManager.logError);
      final cpuTemperature = await fetchCpuTemperature(_logManager.logError);
      final cpuStatus = evaluateCpuStatus(cpuUsage, cpuTemperature);
      final memoryStatus = evaluateMemoryStatus(memoryUsage);
      final diskStatus = evaluateDiskStatus(diskUsage);
      const networkStatus = 'normal';
      final performanceScore = calculatePerformanceScore(
        cpuUsage,
        memoryUsage,
        diskUsage,
        cpuTemperature,
      );
      final healthSuggestions = generateHealthSuggestions(
        cpuStatus,
        memoryStatus,
        diskStatus,
      );
      final overallStatus = determineOverallStatus([
        cpuStatus,
        memoryStatus,
        diskStatus,
        networkStatus,
      ]);
      return SystemHealthStatus(
        cpuStatus: cpuStatus,
        memoryStatus: memoryStatus,
        diskStatus: diskStatus,
        networkStatus: networkStatus,
        overallStatus: overallStatus,
        performanceScore: performanceScore,
        healthSuggestions: healthSuggestions,
      );
    } on Exception catch (e) {
      await _logManager.logError(
        'Failed to get system health status: $e',
        'SystemInfoMonitor',
      );
      return SystemHealthStatus(
        cpuStatus: 'normal',
        memoryStatus: 'normal',
        diskStatus: 'normal',
        networkStatus: 'normal',
        overallStatus: 'normal',
        performanceScore: 100,
        healthSuggestions: [],
      );
    }
  }

  Stream<SystemMonitorData> get monitorDataStream => _monitorDataStream.stream;

  Future<void> setMonitorInterval(int milliseconds) async {
    _monitorInterval = milliseconds;
    _startMonitoring();
    await _logManager.logInfo(
      'Monitor interval set to $milliseconds ms',
      'SystemInfoMonitor',
    );
  }

  Future<void> stopMonitoring() async {
    _monitorTimer?.cancel();
    _monitorTimer = null;
    await _logManager.logInfo(
      'System info monitoring stopped',
      'SystemInfoMonitor',
    );
  }

  Future<void> close() async {
    _isClosed = true;
    await _logManager.logInfo(
      'Closing system info monitor...',
      'SystemInfoMonitor',
    );
    _monitorTimer?.cancel();
    await _monitorDataStream.close();
    await _logManager.logInfo(
      'System info monitor closed successfully',
      'SystemInfoMonitor',
    );
  }
}
