import 'dart:async';
import 'package:flutter/foundation.dart';
import '../modules/log_manager.dart';

/// 鎬ц兘鐩戞帶Provider绫伙紝鐢ㄤ簬绠＄悊绯荤粺鎬ц兘鐩戞帶鐘舵€?class PerformanceMonitorProvider extends ChangeNotifier {
  // 鎬ц兘鐘舵€?- 浣跨敤鍩烘湰鏁版嵁绫诲瀷
  Map<String, dynamic>? _currentPerformanceData;
  
  // 鎬ц兘鍘嗗彶鏁版嵁
  List<Map<String, dynamic>> _performanceHistory = [];
  
  // 鐩戞帶鐘舵€?  bool _isMonitoring = false;
  
  // 瀹氭椂鍣?  Timer? _performanceUpdateTimer;
  
  // Getters
  Map<String, dynamic>? get currentPerformanceData => _currentPerformanceData;
  List<Map<String, dynamic>> get performanceHistory => _performanceHistory;
  bool get isMonitoring => _isMonitoring;
  
  /// 鍒濆鍖栨€ц兘鐩戞帶Provider
  Future<void> initialize() async {
    try {
        LogManager.logInfo('鍒濆鍖栨€ц兘鐩戞帶Provider', 'PerformanceMonitorProvider');
        
        // 鍔犺浇鍒濆鎬ц兘鏁版嵁
        await _loadInitialPerformanceData();
        
        notifyListeners();
      } catch (e) {
        LogManager.logError('鍒濆鍖栨€ц兘鐩戞帶Provider澶辫触: $e', 'PerformanceMonitorProvider');
      }
  }
  
  /// 鍔犺浇鍒濆鎬ц兘鏁版嵁
  Future<void> _loadInitialPerformanceData() async {
    try {
        final performanceData = await _collectPerformanceData();
        if (performanceData != null) {
          _currentPerformanceData = performanceData;
          _performanceHistory.add(performanceData);
        }
      } catch (e) {
        LogManager.logError('鍔犺浇鍒濆鎬ц兘鏁版嵁澶辫触: $e', 'PerformanceMonitorProvider');
      }
  }
  
  /// 寮€濮嬫€ц兘鐩戞帶
  void startMonitoring() {
    try {
      if (_isMonitoring) return;
      
      _isMonitoring = true;
      
      // 姣?000姣鏇存柊涓€娆℃€ц兘鏁版嵁
      _performanceUpdateTimer = Timer.periodic(const Duration(milliseconds: 1000), (_) async {
        try {
          await _updatePerformanceData();
        } catch (e) {
          LogManager.logError('鏇存柊鎬ц兘鏁版嵁澶辫触: $e', 'PerformanceMonitorProvider');
        }
      });
      
      LogManager.logInfo('鎬ц兘鐩戞帶宸插惎鍔?, 'PerformanceMonitorProvider');
        notifyListeners();
      } catch (e) {
        _isMonitoring = false;
        LogManager.logError('鍚姩鎬ц兘鐩戞帶閿欒: $e', 'PerformanceMonitorProvider');
      }
  }
  
  /// 鍋滄鎬ц兘鐩戞帶
  void stopMonitoring() {
    try {
      if (!_isMonitoring) return;
      
      _performanceUpdateTimer?.cancel();
      _performanceUpdateTimer = null;
      _isMonitoring = false;
      
      LogManager.logInfo('鎬ц兘鐩戞帶宸插仠姝?, 'PerformanceMonitorProvider');
        notifyListeners();
      } catch (e) {
        LogManager.logError('鍋滄鎬ц兘鐩戞帶閿欒: $e', 'PerformanceMonitorProvider');
      }
  }
  
  /// 鏇存柊鎬ц兘鏁版嵁
  Future<void> _updatePerformanceData() async {
    try {
      final performanceData = await _collectPerformanceData();
      if (performanceData != null) {
        _currentPerformanceData = performanceData;
        _performanceHistory.add(performanceData);
        
        // 闄愬埗鍘嗗彶鏁版嵁澶у皬
        if (_performanceHistory.length > 60) {
          _performanceHistory = _performanceHistory.sublist(_performanceHistory.length - 60);
        }
        
        notifyListeners();
      }
    } catch (e) {
      LogManager.logError('鏇存柊鎬ц兘鏁版嵁閿欒: $e', 'PerformanceMonitorProvider');
    }
  }
  
  /// 鏀堕泦鎬ц兘鏁版嵁
  Future<Map<String, dynamic>?> _collectPerformanceData() async {
    try {
      // 鍒涘缓妯℃嫙鎬ц兘鏁版嵁
      return {
        'cpuUsage': 50.0,
        'totalMemory': 8192,
        'usedMemory': 4096,
        'freeMemory': 4096,
        'diskUsage': 50.0,
        'diskTotal': 100000,
        'diskUsed': 50000,
        'diskFree': 50000,
        'networkSent': 1024,
        'networkReceived': 2048,
        'gpuUsage': 30.0,
        'diskReadSpeed': 1000.0,
        'diskWriteSpeed': 500.0,
        'timestamp': DateTime.now(),
      };
    } catch (e) {
        LogManager.logError('鏀堕泦鎬ц兘鏁版嵁閿欒: $e', 'PerformanceMonitorProvider');
        return null;
      }
  }
  
  /// 鑾峰彇鎬ц兘鎽樿鏁版嵁
  Map<String, dynamic> getPerformanceSummary() {
    return {
      'timestamp': DateTime.now(),
      'cpuUsage': _currentPerformanceData?['cpuUsage'] ?? 0.0,
      'diskUsage': _currentPerformanceData?['diskUsage'] ?? 0.0,
      'gpuUsage': _currentPerformanceData?['gpuUsage'] ?? 0.0,
    };
  }
  
  /// 閲嶇疆鎬ц兘鏁版嵁
    void resetPerformanceData() {
      _currentPerformanceData = null;
      _performanceHistory.clear();
      LogManager.logInfo('閲嶇疆鎬ц兘鏁版嵁', 'PerformanceMonitorProvider');
      notifyListeners();
    }
  

  
  /// 閲婃斁璧勬簮
  @override
  void dispose() {
    stopMonitoring();
    super.dispose();
  }
}

