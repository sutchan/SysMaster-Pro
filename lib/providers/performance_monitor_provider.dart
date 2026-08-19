// lib/providers/performance_monitor_provider.dart v1.7.1
import 'dart:async';
import 'package:flutter/foundation.dart';
import '../modules/performance_monitor.dart';
import '../models/performance_data.dart';

class PerformanceMonitorProvider extends ChangeNotifier {
  final PerformanceMonitor _monitor = PerformanceMonitor();
  
  CpuPerformanceData? _cpuData;
  MemoryPerformanceData? _memoryData;
  DiskPerformanceData? _diskData;
  NetworkPerformanceData? _networkData;
  GpuPerformanceData? _gpuData;
  
  bool _isMonitoring = false;
  
  StreamSubscription<CpuPerformanceData>? _cpuSub;
  StreamSubscription<MemoryPerformanceData>? _memorySub;
  StreamSubscription<DiskPerformanceData>? _diskSub;
  StreamSubscription<NetworkPerformanceData>? _networkSub;
  StreamSubscription<GpuPerformanceData>? _gpuSub;

  CpuPerformanceData? get cpuData => _cpuData;
  MemoryPerformanceData? get memoryData => _memoryData;
  DiskPerformanceData? get diskData => _diskData;
  NetworkPerformanceData? get networkData => _networkData;
  GpuPerformanceData? get gpuData => _gpuData;
  bool get isMonitoring => _isMonitoring;

  Future<void> startMonitoring({int interval = 1000}) async {
    if (_isMonitoring) return;
    
    await _monitor.initialize(updateInterval: interval);
    _isMonitoring = true;
    
    _cpuSub = _monitor.cpuDataStream.listen((data) {
      _cpuData = data;
      notifyListeners();
    });
    
    _memorySub = _monitor.memoryDataStream.listen((data) {
      _memoryData = data;
      notifyListeners();
    });
    
    _diskSub = _monitor.diskDataStream.listen((data) {
      _diskData = data;
      notifyListeners();
    });
    
    _networkSub = _monitor.networkDataStream.listen((data) {
      _networkData = data;
      notifyListeners();
    });
    
    _gpuSub = _monitor.gpuDataStream.listen((data) {
      _gpuData = data;
      notifyListeners();
    });
    
    notifyListeners();
  }

  Future<void> stopMonitoring() async {
    _isMonitoring = false;
    await _cpuSub?.cancel();
    await _memorySub?.cancel();
    await _diskSub?.cancel();
    await _networkSub?.cancel();
    await _gpuSub?.cancel();
    await _monitor.stopMonitoring();
    notifyListeners();
  }

  List<CpuPerformanceData> getCpuHistory() => _monitor.getCpuHistory();
  List<MemoryPerformanceData> getMemoryHistory() => _monitor.getMemoryHistory();
  List<DiskPerformanceData> getDiskHistory() => _monitor.getDiskHistory();
  List<NetworkPerformanceData> getNetworkHistory() => _monitor.getNetworkHistory();

  Future<void> clearHistory() async {
    await _monitor.clearHistory();
    notifyListeners();
  }

  @override
  void dispose() {
    stopMonitoring();
    // 注意：_monitor 是全局单例且其 StreamController 为 final 字段，不能 close()。
    // 取消订阅/定时器由 stopMonitoring() 完成，避免销毁共享单例导致重建后 Bad state。
    super.dispose();
  }
}
