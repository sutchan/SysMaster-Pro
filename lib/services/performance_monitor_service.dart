// 文件�?performance_monitor_service.dart
// 版本: 1.0.8
// 更新日期: 2025-12-02
// 作�? Sut
// 描述: 性能监控服务锛岀敤浜庡疄鏃剁洃鎺郴缁烠PU銆佸唴瀛樸佺鐩樺拰网络性能
import 'dart:async';
import 'dart:io';
import 'network_monitor_service.dart';
// 性能监控服务锛岀敤浜庡疄鏃剁洃鎺郴缁熸兘指标
// 实现浜嗗崟渚嬫寮�? 鎻愪緵性能数据鐨勫疄鏃舵祦
class PerformanceMonitorService {
  static final PerformanceMonitorService _instance =
      PerformanceMonitorService._internal();
  // 宸巶鏋勯犲嚱鏁帮, 返回鍗曚緥实�?
  factory PerformanceMonitorService() {
    return _instance;
  }
  // 绉佹湁鏋勯犲嚱鏁
  PerformanceMonitorService._internal();
  // 性能数据娴佹帶鍒跺櫒锛岀敤浜庡箍鎾兘数据
  final StreamController<Map<String, dynamic>> _performanceController =
      StreamController<Map<String, dynamic>>.broadcast();
  // 性能数据娴侊, 澶栭儴鍙闃呰幏鍙栧疄鏃舵兘数�?
  Stream<Map<String, dynamic>> get performanceStream =>
      _performanceController.stream;
  // 监控瀹氭椂鍣, 鐢簬瀹氭湡更新性能数据
  Timer? _monitoringTimer;
  // 寮濮嬫兘监控
  // 姣忛�?绉掓洿鏂颁竴娆兘数据
  void startMonitoring() {
    _monitoringTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updatePerformanceData();
    });
  }
  // 停止性能监控
  void stopMonitoring() {
    _monitoringTimer?.cancel();
  }
  // 更新性能数据
  // 浠庣郴缁熻幏鍙栨渶鏂版兘数据骞堕氳繃娴佸箍鎾
  Future<void> _updatePerformanceData() async {
    final performanceData = await _getRealPerformanceData();
    _performanceController.add(performanceData);
  }
  // 鑾峰彇性能数据
  // 閫氳繃璋冪敤Windows系统鍛戒护鑾峰彇CPU銆佸唴瀛樸佺鐩樺拰网络性能数据
  Future<Map<String, dynamic>> getPerformanceData() async {
    return _getRealPerformanceData();
  }
  // 鑾峰彇鐪熷疄性能数据
  // 閫氳繃璋冪敤Windows系统鍛戒护鑾峰彇CPU銆佸唴瀛樸佺鐩樺拰网络性能数据
  Future<Map<String, dynamic>> _getRealPerformanceData() async {
    final data = <String, dynamic>{};
    try {
      // 鑾峰彇CPU使用率
      final cpuResult = await Process.run(
          'wmic', ['cpu', 'get', 'LoadPercentage', '/format:list']);
      final cpuOutput = cpuResult.stdout.toString();
      final cpuLines = cpuOutput.split('\n');
      for (final line in cpuLines) {
        if (line.startsWith('LoadPercentage')) {
          final cpuUsage = int.tryParse(line.split('=')[1].trim()) ?? 0;
          data['cpuUsage'] = cpuUsage.toDouble();
          break;
        }
      }
    } catch (e) {
      data['cpuUsage'] = 0.0;
    }
    try {
      // 鑾峰彇内存使用鐜
      final memResult = await Process.run('wmic', [
        'OS',
        'get',
        'TotalVisibleMemorySize,FreePhysicalMemory',
        '/format:list'
      ]);
      final memOutput = memResult.stdout.toString();
      int totalMemory = 0;
      int freeMemory = 0;
      final memLines = memOutput.split('\n');
      for (final line in memLines) {
        if (line.startsWith('TotalVisibleMemorySize')) {
          totalMemory = int.tryParse(line.split('=')[1].trim()) ?? 0;
        } else if (line.startsWith('FreePhysicalMemory')) {
          freeMemory = int.tryParse(line.split('=')[1].trim()) ?? 0;
        }
      }
      if (totalMemory > 0) {
        final usedMemory = totalMemory - freeMemory;
        final memoryUsage = (usedMemory / totalMemory * 100).toDouble();
        data['memoryUsage'] = memoryUsage;
      } else {
        data['memoryUsage'] = 0.0;
      }
    } catch (e) {
      data['memoryUsage'] = 0.0;
    }
    try {
      // 鑾峰彇磁盘使用鐜
      final diskResult = await Process.run('wmic', [
        'logicaldisk',
        'where',
        'DeviceID="C:"',
        'get',
        'Size,FreeSpace',
        '/format:list'
      ]);
      final diskOutput = diskResult.stdout.toString();
      int totalDisk = 0;
      int freeDisk = 0;
      final diskLines = diskOutput.split('\n');
      for (final line in diskLines) {
        if (line.startsWith('Size')) {
          totalDisk = int.tryParse(line.split('=')[1].trim()) ?? 0;
        } else if (line.startsWith('FreeSpace')) {
          freeDisk = int.tryParse(line.split('=')[1].trim()) ?? 0;
        }
      }
      if (totalDisk > 0) {
        final usedDisk = totalDisk - freeDisk;
        final diskUsage = (usedDisk / totalDisk * 100).toDouble();
        data['diskUsage'] = diskUsage;
      } else {
        data['diskUsage'] = 0.0;
      }
    } catch (e) {
      data['diskUsage'] = 0.0;
    }
    // 鑾峰彇网络速度
    try {
      final networkMonitor = NetworkMonitorService();
      final networkSpeed = await networkMonitor.getNetworkSpeed();
      data['uploadSpeed'] = networkSpeed.uploadSpeed.toDouble();
      data['downloadSpeed'] = networkSpeed.downloadSpeed.toDouble();
    } catch (e) {
      data['uploadSpeed'] = 0.0;
      data['downloadSpeed'] = 0.0;
    }
    return data;
  }
  // 释放璧勬�?
  // 鍏抽棴瀹氭椂鍣拰娴佹帶鍒跺櫒锛岄槻姝唴瀛樻硠婕
  void dispose() {
    _monitoringTimer?.cancel();
    _performanceController.close();
  }
}
