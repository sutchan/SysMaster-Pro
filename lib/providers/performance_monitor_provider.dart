/// 文件名: performance_monitor_provider.dart

/// 版本: 1.0.8

/// 更新日期: 2025-12-01

/// 作者: Sut

/// 描述: SysMaster-Pro 模块

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/performance_monitor_service.dart';

///

class PerformanceMonitorProvider extends ChangeNotifier {

  ///

  final PerformanceMonitorService _performanceService =

      PerformanceMonitorService();

  ///

  Map<String, dynamic> _performanceData = {

    'cpuUsage': 0.0,

    'memoryUsage': 0.0,

    'diskUsage': 0.0,

    'uploadSpeed': 0.0,

    'downloadSpeed': 0.0,

  };

  ///

  bool _isMonitoring = false;

  ///

  bool _isLoading = false;

  ///

  Map<String, dynamic> get performanceData => _performanceData;

  ///

  bool get isMonitoring => _isMonitoring;

  ///

  bool get isLoading => _isLoading;

  ///

  StreamSubscription<Map<String, dynamic>>? _performanceStreamSubscription;

  ///

  void startMonitoring() {

    if (_isMonitoring) return;

    _isMonitoring = true;

    _performanceService.startMonitoring();

    //

    _performanceStreamSubscription =

        _performanceService.performanceStream.listen((data) {

      _performanceData = data;

      notifyListeners();

    });

    notifyListeners();

  }

  ///

  void stopMonitoring() {

    if (!_isMonitoring) return;

    _isMonitoring = false;

    _performanceService.stopMonitoring();

    //

    _performanceStreamSubscription?.cancel();

    _performanceStreamSubscription = null;

    notifyListeners();

  }

  ///

  void toggleMonitoring() {

    if (_isMonitoring) {

      stopMonitoring();

    } else {

      startMonitoring();

    }

  }

  ///

  void initializeMonitoring() {

    _isLoading = true;

    notifyListeners();

    // UI

    Future.delayed(const Duration(milliseconds: 500), () {

      startMonitoring();

      _isLoading = false;

      notifyListeners();

    });

  }

}
