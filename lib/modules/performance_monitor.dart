// 性能监控模块
// 文件版本: 1.0.15
// 更新日期: 2026-01-10 00:00
// 作者: Sut
// 功能: 实时监控系统性能数据，改进了CPU使用率检测不准确的问题，优化了CPU使用率计算方法
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import '../models/performance_data.dart';
import '../modules/log_manager.dart';

// Performance monitor service class
class PerformanceMonitor {
  // Singleton pattern implementation
  static final PerformanceMonitor _instance = PerformanceMonitor._internal();
  factory PerformanceMonitor() => _instance;
  PerformanceMonitor._internal();
  // Log manager instance
  final LogManager _logManager = LogManager();
  // Performance data streams
  final StreamController<CpuPerformanceData> _cpuDataStream =
      StreamController<CpuPerformanceData>.broadcast();
  final StreamController<MemoryPerformanceData> _memoryDataStream =
      StreamController<MemoryPerformanceData>.broadcast();
  final StreamController<DiskPerformanceData> _diskDataStream =
      StreamController<DiskPerformanceData>.broadcast();
  final StreamController<NetworkPerformanceData> _networkDataStream =
      StreamController<NetworkPerformanceData>.broadcast();
  final StreamController<GpuPerformanceData> _gpuDataStream =
      StreamController<GpuPerformanceData>.broadcast();
  // Update intervals (in milliseconds)
  static const int _defaultUpdateInterval = 1000;
  int _updateInterval = _defaultUpdateInterval;
  // Update timer
  Timer? _updateTimer;
  // Performance history
  final List<CpuPerformanceData> _cpuHistory = [];
  final List<MemoryPerformanceData> _memoryHistory = [];
  final List<DiskPerformanceData> _diskHistory = [];
  final List<NetworkPerformanceData> _networkHistory = [];
  final List<GpuPerformanceData> _gpuHistory = [];
  // Maximum history length
  static const int _maxHistoryLength = 1000;
  // Initialize the performance monitor
  Future<void> initialize({int updateInterval = _defaultUpdateInterval}) async {
    await _logManager.logInfo(
        'Initializing performance monitor...', 'PerformanceMonitor');
    _updateInterval = updateInterval;
    // Start monitoring
    _startMonitoring();
    await _logManager.logInfo(
        'Performance monitor initialized successfully', 'PerformanceMonitor');
  }

  // Start monitoring performance
  void _startMonitoring() {
    if (_updateTimer != null) {
      _updateTimer!.cancel();
    }
    _updateTimer =
        Timer.periodic(Duration(milliseconds: _updateInterval), (timer) {
      _updatePerformanceData();
    });
    // Initial update
    _updatePerformanceData