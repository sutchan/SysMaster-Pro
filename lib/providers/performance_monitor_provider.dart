import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:sysmaster_pro/modules/performance_monitor.dart';
import 'package:sysmaster_pro/services/service_ports.dart';
import 'package:sysmaster_pro/models/performance_data.dart';

// 性能监控提供器（代码审查改进 §1：PerformanceMonitorPort 构造函数注入，默认取单例）。
// 其余行为与原实现一致，仅将内部 `PerformanceMonitor()` 单例改为可注入的端口依赖。
class PerformanceMonitorProvider extends ChangeNotifier {
  PerformanceMonitorProvider({PerformanceMonitorPort? monitor})
    : _monitor = monitor ?? PerformanceMonitor();

  final PerformanceMonitorPort _monitor;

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
    _isMonitoring = true;

    // 先注册 stream 监听，再启动监控：避免 initialize 内部启动 timer 后，首帧数据
    // 在监听注册前发射（broadcast stream 不缓冲）而丢失，导致概览长期无数据。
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

    await _monitor.initialize(updateInterval: interval);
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
  List<NetworkPerformanceData> getNetworkHistory() =>
      _monitor.getNetworkHistory();

  Future<void> clearHistory() async {
    await _monitor.clearHistory();
    notifyListeners();
  }

  @override
  void dispose() {
    _isMonitoring = false;
    // 同步取消订阅：不能复用异步的 stopMonitoring()——它在 await 之后调用
    // notifyListeners()，而 dispose() 内 super.dispose() 同步完成，届时该
    // notify 会作用于已销毁的 ChangeNotifier 并抛异常。
    // cancel() 一经调用，广播流即不再向本 provider 投递事件。
    unawaited(_cpuSub?.cancel());
    unawaited(_memorySub?.cancel());
    unawaited(_diskSub?.cancel());
    unawaited(_networkSub?.cancel());
    unawaited(_gpuSub?.cancel());
    _cpuSub = null;
    _memorySub = null;
    _diskSub = null;
    _networkSub = null;
    _gpuSub = null;
    // 注意：_monitor 是全局单例且 StreamController 为 final 字段，不能 close()；
    // 也不在此停止单例定时器，避免销毁共享资源导致重建后 Bad state（SEC-008）。
    super.dispose();
  }
}
