// 鏂囦欢: performance_monitor_service.dart
// 鐗堟湰: 1.1.0
// 鏇存柊鏃ユ湡: 2026-01-07 18:37
// 浣滆€? Sut
// 鎻忚堪: 鎬ц兘鐩戞帶鏈嶅姟锛岀敤浜庡疄鏃剁洃鎺х郴缁烠PU銆佸唴瀛樸€佺鐩樺拰缃戠粶鎬ц兘
import 'dart:async';
import 'dart:io';
import './network_monitor_service.dart';

// 鎬ц兘鐩戞帶鏈嶅姟锛岀敤浜庡疄鏃剁洃鎺х郴缁熸€ц兘鎸囨爣
// 瀹炵幇浜嗗崟渚嬫ā寮忥紝鎻愪緵鎬ц兘鏁版嵁鐨勫疄鏃舵祦
class PerformanceMonitorService {
  static final PerformanceMonitorService _instance =
      PerformanceMonitorService._internal();
  // 宸ュ巶鏋勯€犲嚱鏁帮紝杩斿洖鍗曚緥瀹炰緥
  factory PerformanceMonitorService() {
    return _instance;
  }
  // 绉佹湁鏋勯€犲嚱鏁?
  PerformanceMonitorService._internal();
  // 鎬ц兘鏁版嵁娴佹帶鍒跺櫒锛岀敤浜庡箍鎾€ц兘鏁版嵁
  final StreamController<Map<String, dynamic>> _performanceController =
      StreamController<Map<String, dynamic>>.broadcast();
  // 鎬ц兘鏁版嵁娴侊紝澶栭儴鍙互鑾峰彇瀹炴椂鎬ц兘鏁版嵁
  Stream<Map<String, dynamic>> get performanceStream =>
      _performanceController.stream;
  // 鐩戞帶瀹氭椂鍣紝鐢ㄤ簬瀹氭湡鏇存柊鎬ц兘鏁版嵁
  Timer? _monitoringTimer;
  // 寮€濮嬫€ц兘鐩戞帶
  // 鏍规嵁涓嶅悓鍦烘櫙璋冩暣鏇存柊棰戠巼
  // 榛樿涓烘瘡绉掓洿鏂颁竴娆★紝鍙€氳繃鍙傛暟璋冩暣
  void startMonitoring({Duration interval = const Duration(seconds: 1)}) {
    // 纭繚鍙垱寤轰竴涓畾鏃跺櫒
    if (_monitoringTimer?.isActive ?? false) {
      return;
    }
    _monitoringTimer = Timer.periodic(interval, (timer) {
      _updatePerformanceData();
    });
  }

  // 鍋滄鎬ц兘鐩戞帶
  void stopMonitoring() {
    _monitoringTimer?.cancel();
  }

  // 涓婁竴娆℃€ц兘鏁版嵁锛岀敤浜庨伩鍏嶅啑浣欐洿鏂?
  Map<String, dynamic>? _lastPerformanceData;
  // 鏁版嵁鍙樺寲闃堝€硷紝瓒呰繃璇ラ槇鍊兼墠鏇存柊锛堢櫨鍒嗘瘮锛?
  static const double _dataChangeThreshold = 0.5;

  // 鏇存柊鎬ц兘鏁版嵁
  // 浠庣郴缁熻幏鍙栨渶鏂版€ц兘鏁版嵁骞堕€氳繃娴佸箍鎾?
  Future<void> _updatePerformanceData() async {
    final performanceData = await _getRealPerformanceData();

    // 妫€鏌ユ祦鏄惁宸插叧闂紝閬垮厤鍦ㄥ叧闂悗娣诲姞鏁版嵁
    if (_performanceController.isClosed) {
      return;
    }

    // 妫€鏌ユ暟鎹槸鍚︽湁鏄捐憲鍙樺寲锛岄伩鍏嶅啑浣欐洿鏂?
    if (_shouldUpdateData(performanceData)) {
      _performanceController.add(performanceData);
      _lastPerformanceData = performanceData;
    }
  }

  // 鍒ゆ柇鏄惁搴旇鏇存柊鏁版嵁
  // 鍙湁褰撴暟鎹彉鍖栬秴杩囬槇鍊兼椂鎵嶆洿鏂?
  bool _shouldUpdateData(Map<String, dynamic> newData) {
    if (_lastPerformanceData == null) {
      return true; // 棣栨鏇存柊锛屾€绘槸鍙戦€佹暟鎹?
    }

    // 妫€鏌ヤ富瑕佹€ц兘鎸囨爣鏄惁鏈夋樉钁楀彉鍖?
    final metricsToCheck = ['cpuUsage', 'memoryUsage', 'diskUsage'];
    for (final metric in metricsToCheck) {
      // 纭繚鎸囨爣瀛樺湪涓斾负鏁板瓧
      if (!_lastPerformanceData!.containsKey(metric) ||
          !newData.containsKey(metric)) {
        return true; // 鎸囨爣涓嶅瓨鍦紝鍙戦€佹暟鎹?
      }

      final oldValue = _lastPerformanceData![metric] as double;
      final newValue = newData[metric] as double;

      // 澶勭悊鏃у€间负0鐨勬儏鍐碉紝閬垮厤闄や互闆?
      if (oldValue == 0) {
        return newValue > 0; // 鏃у€间负0锛屾柊鍊煎ぇ浜?鍒欏彂閫佹暟鎹?
      }

      final change = ((newValue - oldValue).abs() / oldValue) * 100;
      if (change >= _dataChangeThreshold) {
        return true; // 鍙樺寲瓒呰繃闃堝€硷紝鍙戦€佹暟鎹?
      }
    }

    return false;
  }

  // 鑾峰彇鎬ц兘鏁版嵁
  // 閫氳繃璋冪敤Windows绯荤粺鍛戒护鑾峰彇CPU銆佸唴瀛樸€佺鐩樺拰缃戠粶鎬ц兘鏁版嵁
  Future<Map<String, dynamic>> getPerformanceData() async {
    return _getRealPerformanceData();
  }

  // 鑾峰彇鐪熷疄鎬ц兘鏁版嵁
  // 閫氳繃璋冪敤骞冲彴鐗瑰畾鍛戒护鑾峰彇CPU銆佸唴瀛樸€佺鐩樺拰缃戠粶鎬ц兘鏁版嵁
  Future<Map<String, dynamic>> _getRealPerformanceData() async {
    final data = <String, dynamic>{};

    // 浣跨敤骞惰澶勭悊鎻愰珮鏁版嵁閲囬泦鏁堢巼
    List<Future<void>> futures = [];

    // 骞冲彴鐗瑰畾瀹炵幇
    if (Platform.isWindows) {
      // 并发获取CPU使用率
      futures.add(Future<void>(() async {
        try {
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
      }));

      // 并发获取内存使用情况
      futures.add(Future<void>(() async {
        try {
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
      }));

      // 并发获取磁盘使用情况
      futures.add(Future<void>(() async {
        try {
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
      }));
    } else {
      // 闈濿indows骞冲彴榛樿瀹炵幇
      data['cpuUsage'] = 0.0;
      data['memoryUsage'] = 0.0;
      data['diskUsage'] = 0.0;
    }

    // 并发获取网络速度
    futures.add(Future<void>(() async {
      try {
        final networkMonitor = NetworkMonitorService();
        final networkSpeed = await networkMonitor.getNetworkSpeed();
        data['uploadSpeed'] = networkSpeed.uploadSpeed.toDouble();
        data['downloadSpeed'] = networkSpeed.downloadSpeed.toDouble();
      } catch (e) {
        data['uploadSpeed'] = 0.0;
        data['downloadSpeed'] = 0.0;
      }
    }));

    // 绛夊緟鎵€鏈夊苟琛屼换鍔″畬鎴?    await Future.wait(futures);

    return data;
  }

  // 閲婃斁璧勬簮
  // 鍏抽棴瀹氭椂鍣ㄥ拰娴佹帶鍒跺櫒锛岄槻姝㈠唴瀛樻硠婕?
  void dispose() {
    _monitoringTimer?.cancel();
    _performanceController.close();
  }
}
