/// 鏂囦欢鍚? performance_monitor_service.dart
/// 鐗堟湰: 1.0.6
/// 鏇存柊鏃ユ湡: 2025-11-30
/// 鎻忚堪: 鎬ц兘鐩戞帶鏈嶅姟锛岃礋璐ｉ噰闆嗙郴缁熸€ц兘鏁版嵁
/// 浣滆€? Sut

import 'dart:async';
import '../models/performance_data.dart';
import '../modules/log_manager.dart' as log;

/// 鎬ц兘鐩戞帶鏈嶅姟绫?class PerformanceMonitorService {
  /// 鍗曚緥瀹炰緥
  static final PerformanceMonitorService _instance = PerformanceMonitorService._internal();
  
  /// 宸ュ巶鏋勯€犲嚱鏁?  factory PerformanceMonitorService() => _instance;
  
  /// 鍐呴儴鏋勯€犲嚱鏁?  PerformanceMonitorService._internal();
  
  /// 鐩戞帶瀹氭椂鍣?  Timer? _timer;
  
  /// 閲囬泦闂撮殧锛堟绉掞級
  int _interval = 1000;
  
  /// 鎬ц兘鏁版嵁鍥炶皟
  Function(PerformanceData)? _onPerformanceData;
  
  /// 寮€濮嬫€ц兘鐩戞帶
  /// [interval] 閲囬泦闂撮殧锛堟绉掞級
  /// [onPerformanceData] 鎬ц兘鏁版嵁鍥炶皟鍑芥暟
  void startMonitoring({
    int interval = 1000,
    required Function(PerformanceData) onPerformanceData,
  }) {
    _interval = interval;
    _onPerformanceData = onPerformanceData;
    
    // 绔嬪嵆閲囬泦涓€娆℃暟鎹?    _collectPerformanceData();
    
    // 鍚姩瀹氭椂鍣?    _timer = Timer.periodic(Duration(milliseconds: _interval), (timer) {
      _collectPerformanceData();
    });
    
    log.LogManager.logInfo('鎬ц兘鐩戞帶鏈嶅姟宸插惎鍔紝閲囬泦闂撮殧: $_interval ms', 'PerformanceMonitorService');
  }
  
  /// 鍋滄鎬ц兘鐩戞帶
  void stopMonitoring() {
    _timer?.cancel();
    _timer = null;
    log.LogManager.logInfo('鎬ц兘鐩戞帶鏈嶅姟宸插仠姝?, 'PerformanceMonitorService');
  }
  
  /// 閲囬泦鎬ц兘鏁版嵁
  Future<void> _collectPerformanceData() async {
    try {
      // 閲囬泦鍚勬€ц兘鎸囨爣
      final cpu = await getCpuUsage();
      final memory = await getMemoryUsage();
      final disks = await getDiskUsage();
      final networks = await getNetworkSpeed();
      
      // 鍒涘缓鎬ц兘鏁版嵁瀵硅薄
      final performanceData = PerformanceData(
        cpu: cpu,
        memory: memory,
        disks: disks,
        networks: networks,
        timestamp: DateTime.now(),
      );
      
      // 璋冪敤鍥炶皟鍑芥暟
      _onPerformanceData?.call(performanceData);
    } catch (e) {
      log.LogManager.logError('閲囬泦鎬ц兘鏁版嵁澶辫触: $e', 'PerformanceMonitorService');
    }
  }
  
  /// 鑾峰彇CPU浣跨敤鐜?  Future<CpuPerformance> getCpuUsage() async {
    // 妯℃嫙鏁版嵁 - 瀹為檯椤圭洰涓渶瑕佽皟鐢╓indows API
    // 杩欓噷浣跨敤闅忔満鏁版ā鎷烠PU浣跨敤鐜?    final usage = (50 + (DateTime.now().millisecond % 50)).toDouble();
    final temperature = (40 + (DateTime.now().millisecond % 20)).toDouble();
    final coreUsages = List.generate(4, (index) {
      return (40 + (DateTime.now().millisecond % 40) + index * 5).toDouble();
    });
    
    return CpuPerformance(
      usage: usage,
      temperature: temperature,
      coreUsages: coreUsages,
      timestamp: DateTime.now(),
    );
  }
  
  /// 鑾峰彇鍐呭瓨浣跨敤鐜?  Future<MemoryUsage> getMemoryUsage() async {
    // 妯℃嫙鏁版嵁 - 瀹為檯椤圭洰涓渶瑕佽皟鐢╓indows API
    final total = 16 * 1024 * 1024 * 1024; // 16GB
    final used = (8 * 1024 * 1024 * 1024) + (DateTime.now().millisecond % (8 * 1024 * 1024 * 1024));
    final available = total - used;
    final usagePercentage = (used / total) * 100;
    final virtualTotal = 32 * 1024 * 1024 * 1024; // 32GB
    final virtualUsed = (16 * 1024 * 1024 * 1024) + (DateTime.now().millisecond % (16 * 1024 * 1024 * 1024));
    
    return MemoryUsage(
      total: total,
      used: used,
      available: available,
      usagePercentage: usagePercentage,
      virtualTotal: virtualTotal,
      virtualUsed: virtualUsed,
      timestamp: DateTime.now(),
    );
  }
  
  /// 鑾峰彇纾佺洏浣跨敤鐜?  Future<List<DiskUsage>> getDiskUsage() async {
    // 妯℃嫙鏁版嵁 - 瀹為檯椤圭洰涓渶瑕佽皟鐢╓indows API
    final disks = [
      DiskUsage(
        name: 'C鐩?,
        path: 'C:',
        total: 512 * 1024 * 1024 * 1024, // 512GB
        used: (256 * 1024 * 1024 * 1024) + (DateTime.now().millisecond % (256 * 1024 * 1024 * 1024)),
        available: 256 * 1024 * 1024 * 1024 - (DateTime.now().millisecond % (256 * 1024 * 1024 * 1024)),
        usagePercentage: 50 + (DateTime.now().millisecond % 30),
        readSpeed: (100 + (DateTime.now().millisecond % 200)) * 1024 * 1024, // 100-300 MB/s
        writeSpeed: (50 + (DateTime.now().millisecond % 150)) * 1024 * 1024, // 50-200 MB/s
        timestamp: DateTime.now(),
      ),
      DiskUsage(
        name: 'D鐩?,
        path: 'D:',
        total: 1024 * 1024 * 1024 * 1024, // 1TB
        used: (512 * 1024 * 1024 * 1024) + (DateTime.now().millisecond % (512 * 1024 * 1024 * 1024)),
        available: 512 * 1024 * 1024 * 1024 - (DateTime.now().millisecond % (512 * 1024 * 1024 * 1024)),
        usagePercentage: 50 + (DateTime.now().millisecond % 20),
        readSpeed: (150 + (DateTime.now().millisecond % 250)) * 1024 * 1024, // 150-400 MB/s
        writeSpeed: (80 + (DateTime.now().millisecond % 180)) * 1024 * 1024, // 80-260 MB/s
        timestamp: DateTime.now(),
      ),
    ];
    
    return disks;
  }
  
  /// 鑾峰彇缃戠粶閫熷害
  Future<List<NetworkSpeed>> getNetworkSpeed() async {
    // 妯℃嫙鏁版嵁 - 瀹為檯椤圭洰涓渶瑕佽皟鐢╓indows API
    final networks = [
      NetworkSpeed(
        interfaceName: '浠ュお缃?,
        uploadSpeed: (10 + (DateTime.now().millisecond % 50)) * 1024 * 1024, // 10-60 MB/s
        downloadSpeed: (20 + (DateTime.now().millisecond % 100)) * 1024 * 1024, // 20-120 MB/s
        totalUpload: 100 * 1024 * 1024 * 1024, // 100GB
        totalDownload: 500 * 1024 * 1024 * 1024, // 500GB
        isConnected: true,
        timestamp: DateTime.now(),
      ),
      NetworkSpeed(
        interfaceName: 'Wi-Fi',
        uploadSpeed: (5 + (DateTime.now().millisecond % 30)) * 1024 * 1024, // 5-35 MB/s
        downloadSpeed: (10 + (DateTime.now().millisecond % 80)) * 1024 * 1024, // 10-90 MB/s
        totalUpload: 50 * 1024 * 1024 * 1024, // 50GB
        totalDownload: 200 * 1024 * 1024 * 1024, // 200GB
        isConnected: false,
        timestamp: DateTime.now(),
      ),
    ];
    
    return networks;
  }
  
  /// 鐢熸垚鎬ц兘鎶ュ憡
  /// [start] 寮€濮嬫椂闂?  /// [end] 缁撴潫鏃堕棿
  /// [format] 鎶ュ憡鏍煎紡锛坈sv銆乯son銆乸df锛?  Future<String> generateReport(DateTime start, DateTime end, String format) async {
    // 妯℃嫙瀹炵幇 - 瀹為檯椤圭洰涓渶瑕佷粠鏁版嵁搴撹幏鍙栧巻鍙叉暟鎹苟鐢熸垚鎶ュ憡
    log.LogManager.logInfo('鐢熸垚鎬ц兘鎶ュ憡锛屾椂闂磋寖鍥? $start 鑷?$end锛屾牸寮? $format', 'PerformanceMonitorService');
    return '鎬ц兘鎶ュ憡宸茬敓鎴愶紝鏍煎紡: $format锛屾椂闂磋寖鍥? $start 鑷?$end';
  }
}
