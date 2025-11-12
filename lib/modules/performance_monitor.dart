import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:process_run/process_run.dart';
import '../utils/system_monitor_util.dart';
import '../modules/log_manager.dart';
import 'dart:io' as io;
import 'dart:io' if (dart.library.html) 'dart:html' as platform;

/// 鎬ц兘璀︽姤绫诲瀷鏋氫妇
enum PerformanceAlertType {
  cpuHigh,
  memoryHigh,
  diskHigh,
  networkHigh,
  systemOverload,
  diskLowSpeed,
}

/// 鎬ц兘璀︽姤绾у埆鏋氫妇
enum PerformanceAlertLevel {
  warning,
  critical,
  emergency,
}

/// 鎶ュ憡鏍煎紡鏋氫妇
enum ReportFormat { csv, json, pdf }

/// 鎬ц兘璀︽姤閰嶇疆
class PerformanceAlertConfig {
  final bool enabled;
  final double cpuThreshold;
  final double memoryThreshold;
  final double diskThreshold;
  final double networkThreshold;
  final double diskSpeedLowThreshold; // 纾佺洏璇诲啓閫熷害浣庨槇鍊?KB/s)
  final Duration alertCooldown;
  final Map<PerformanceAlertLevel, Duration> levelThresholds;

  // 绯荤粺杩囪浇鎸囨爣榛樿鍊?  final double cpuOverloadThreshold;
  final double memoryOverloadThreshold;
  final double diskOverloadThreshold;
  final double gpuOverloadThreshold;
  final int overloadMetricsCount;
  final double systemLoadThreshold;

  const PerformanceAlertConfig({
    this.enabled = true,
    this.cpuThreshold = 80.0,
    this.memoryThreshold = 85.0,
    this.diskThreshold = 90.0,
    this.networkThreshold = 1000.0, // MB/s
    this.diskSpeedLowThreshold = 10240.0, // 10MB/s (10240KB/s) 瑙嗕负浣庢€ц兘鍊?    this.alertCooldown = const Duration(minutes: 5)
    this.levelThresholds = const {
      PerformanceAlertLevel.warning: Duration(seconds: 30),
      PerformanceAlertLevel.critical: Duration(minutes: 2),
      PerformanceAlertLevel.emergency: Duration(minutes: 5),
    },

    // 绯荤粺杩囪浇鐩稿叧鍙傛暟
    this.cpuOverloadThreshold = 70.0,
    this.memoryOverloadThreshold = 75.0,
    this.diskOverloadThreshold = 80.0,
    this.gpuOverloadThreshold = 75.0,
    this.overloadMetricsCount = 2, // 瓒呰繃姝ゆ寚鏍囨暟閲忚Е鍙戠郴缁熻繃杞借鎶?    this.systemLoadThreshold = 70.0, // 绯荤粺璐熻浇闃堝€?  );

  PerformanceAlertConfig copyWith({
    bool? enabled,
    double? cpuThreshold,
    double? memoryThreshold,
    double? diskThreshold,
    double? networkThreshold,
    double? diskSpeedLowThreshold,
    Duration? alertCooldown,
    Map<PerformanceAlertLevel, Duration>? levelThresholds,
    double? cpuOverloadThreshold,
    double? memoryOverloadThreshold,
    double? diskOverloadThreshold,
    double? gpuOverloadThreshold,
    int? overloadMetricsCount,
    double? systemLoadThreshold,
  }) {
    return PerformanceAlertConfig(
      enabled: enabled ?? this.enabled,
      cpuThreshold: cpuThreshold ?? this.cpuThreshold,
      memoryThreshold: memoryThreshold ?? this.memoryThreshold,
      diskThreshold: diskThreshold ?? this.diskThreshold,
      networkThreshold: networkThreshold ?? this.networkThreshold,
      diskSpeedLowThreshold:
          diskSpeedLowThreshold ?? this.diskSpeedLowThreshold,
      alertCooldown: alertCooldown ?? this.alertCooldown,
      levelThresholds: levelThresholds ?? this.levelThresholds,

      // 杩囪浇鎸囨爣鐩稿叧鍙傛暟
      cpuOverloadThreshold: cpuOverloadThreshold ?? this.cpuOverloadThreshold
      memoryOverloadThreshold:
          memoryOverloadThreshold ?? this.memoryOverloadThreshold,
      diskOverloadThreshold:
          diskOverloadThreshold ?? this.diskOverloadThreshold,
      gpuOverloadThreshold: gpuOverloadThreshold ?? this.gpuOverloadThreshold,
      overloadMetricsCount: overloadMetricsCount ?? this.overloadMetricsCount,
      systemLoadThreshold: systemLoadThreshold ?? this.systemLoadThreshold,
    );
  }
}

/// 鎬ц兘璀︽姤
class PerformanceAlert {
  final PerformanceAlertType type;
  final PerformanceAlertLevel level;
  final String message;
  final double currentValue;
  final double threshold;
  final DateTime timestamp;
  final Map<String, dynamic> additionalData;

  const PerformanceAlert({
    required this.type,
    required this.level,
    required this.message,
    required this.currentValue,
    required this.threshold,
    required this.timestamp,
    this.additionalData = const {},
  });

  Map<String, dynamic> toJson() {
    return {
      'type': type.toString().split('.').last,
      'level': level.toString().split('.').last,
      'message': message,
      'currentValue': currentValue,
      'threshold': threshold,
      'timestamp': timestamp.toIso8601String(),
      'additionalData': additionalData,
    };
  }

  factory PerformanceAlert.fromJson(Map<String, dynamic> json) {
    return PerformanceAlert(
      type: PerformanceAlertType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
        orElse: () => PerformanceAlertType.cpuHigh,
      ),
      level: PerformanceAlertLevel.values.firstWhere(
        (e) => e.toString().split('.').last == json['level'],
        orElse: () => PerformanceAlertLevel.warning,
      ),
      message: json['message']?.toString() ?? '',
      currentValue: (json['currentValue'] as num?)?.toDouble() ?? 0.0,
      threshold: (json['threshold'] as num?)?.toDouble() ?? 0.0,
      timestamp: DateTime.tryParse(json['timestamp']?.toString() ?? '') ??
          DateTime.now(),
      additionalData: json['additionalData'] as Map<String, dynamic>? ?? {},
    );
  }
}

/// 绯荤粺鎬ц兘鏁版嵁绫?class SystemPerformanceData {
  final double cpuUsage; // CPU浣跨敤鐜?%)
  final int totalMemory; // 鎬诲唴瀛?MB)
  final int usedMemory; // 宸茬敤鍐呭瓨(MB)
  final int freeMemory; // 绌洪棽鍐呭瓨(MB)
  final double diskUsage; // 纾佺洏浣跨敤鐜?%)
  final int diskTotal; // 鎬荤鐩樼┖闂?MB)
  final int diskUsed; // 宸茬敤纾佺洏绌洪棿(MB)
  final int diskFree; // 鍙敤纾佺洏绌洪棿(MB)
  final int networkSent; // 宸插彂閫佸瓧鑺傛暟
  final int networkReceived; // 宸叉帴鏀跺瓧鑺傛暟
  final double gpuUsage; // GPU浣跨敤鐜?%)
  final double diskReadSpeed; // 纾佺洏璇诲彇閫熷害(KB/s)
  final double diskWriteSpeed; // 纾佺洏鍐欏叆閫熷害(KB/s)
  final DateTime timestamp; // 鏁版嵁閲囬泦鏃堕棿鎴?  SystemPerformanceData({
    required this.cpuUsage,
    required this.totalMemory,
    required this.usedMemory,
    required this.freeMemory,
    required this.diskUsage,
    required this.diskTotal,
    required this.diskUsed,
    required this.diskFree,
    required this.networkSent,
    required this.networkReceived,
    this.gpuUsage = 0.0,
    this.diskReadSpeed = 0.0,
    this.diskWriteSpeed = 0.0,
    required this.timestamp,
  });

  @override
  String toString() {
    return '''
CPU浣跨敤鐜? ${cpuUsage.toStringAsFixed(1)}%
GPU浣跨敤鐜? ${gpuUsage.toStringAsFixed(1)}%
鍐呭瓨: ${usedMemory}MB/${totalMemory}MB (${(usedMemory / totalMemory * 100).toStringAsFixed(1)}%)
纾佺洏: ${diskUsed}MB/${diskTotal}MB (${diskUsage.toStringAsFixed(1)}%)
纾佺洏璇诲啓: 璇?{diskReadSpeed.toStringAsFixed(1)}KB/s, 鍐?{diskWriteSpeed.toStringAsFixed(1)}KB/s
缃戠粶: 鍙戦€?${networkSent}B, 鎺ユ敹 ${networkReceived}B
鏃堕棿: $timestamp
''';
  }
}

/// 鎬ц兘鐩戞帶绫?class PerformanceMonitor {
  Timer? _performanceTimer;
  final List<SystemPerformanceData> _performanceHistory = [];
  final int _historySize = 60; // 瀛樺偍60涓暟鎹偣(绾?鍒嗛挓)

  // 鐢ㄤ簬璁＄畻缃戠粶娴侀噺鐨勫彉閲?  int _prevNetworkSent = 0;
  int _prevNetworkReceived = 0;
  DateTime? _lastNetworkUpdate;

  // 瀛樺偍涓婁竴娆℃€ц兘鏁版嵁
  SystemPerformanceData? _lastPerformanceData;

  // 閰嶇疆鍙傛暟
  int _samplingInterval = 1; // 榛樿姣忕閲囬泦涓€娆?    bool _enableCpuMonitoring = true;
  bool _enableMemoryMonitoring = true;
  bool _enableDiskMonitoring = true;
  bool _enableNetworkMonitoring = true;

  // 鐢ㄤ簬娴佸垵濮嬪寲鐘舵€?  bool _initialized = false;

  // 璀︽姤閰嶇疆
  PerformanceAlertConfig _alertConfig = const PerformanceAlertConfig();

  /// 鑾峰彇鏄惁宸插垵濮嬪寲
  bool get isInitialized => _initialized;
  final StreamController<PerformanceAlert> _alertController =
      StreamController<PerformanceAlert>.broadcast();
  final List<PerformanceAlert> _alertHistory = [];
  final List<PerformanceAlert> _activeAlerts = [];
  final Map<PerformanceAlertType, DateTime> _lastAlertTimes = {};
  SystemPerformanceData? _prevPerformanceData;

  // 璁板綍鎬ц兘鍘嗗彶璁板綍

  /// 鍒濆鍖栨€ц兘鐩戞帶绫?  void initialize({
    int samplingInterval = 1,
    bool enableCpuMonitoring = true,
    bool enableMemoryMonitoring = true,
    bool enableDiskMonitoring = true,
    bool enableNetworkMonitoring = true,
  }) {
    LogManager.logInfo('鍒濆鍖栨€ц兘鐩戞帶绫?, 'PerformanceMonitor');

    try {
      // 鍒濆鍖栫綉缁滅姸鎬佸彉閲?      _prevNetworkSent = 0;
      _prevNetworkReceived = 0;
      _lastNetworkUpdate = null;
      _lastPerformanceData = null;

      // 纭繚鎬ц兘鍘嗗彶鍒楄〃宸插垵濮嬪寲
      if (_performanceHistory.isEmpty) {
        // _performanceHistory鍦ㄦ瀯閫犲嚱鏁颁腑宸插垵濮嬪寲锛岃繖閲屼粎浣滃畨鍏ㄦ鏌?        LogManager.logDebug('纭繚鎬ц兘鍘嗗彶鍒楄〃宸插垵濮嬪寲', 'PerformanceMonitor');
      }

      // 閰嶇疆鍙傛暟骞剁‘淇濆彇鍊兼湁鏁?      _samplingInterval = samplingInterval.clamp(1, 60); // 闄愬埗鍦?-60绉掍箣闂?     _enableCpuMonitoring = enableCpuMonitoring;
      _enableMemoryMonitoring = enableMemoryMonitoring;
      _enableDiskMonitoring = enableDiskMonitoring;
      _enableNetworkMonitoring = enableNetworkMonitoring;

      // 闁插洭娉︾粭顑跨濞嗏剝鏆熼幑顔荤稊娑撳搫鍨垫慨瀣偓?      _collectPerformanceData().then((data) {
        try {
          _lastPerformanceData = data;
          _performanceHistory.add(data);
          LogManager.logInfo('鍒濆鍖栨€ц兘鏁版嵁鏀堕泦', 'PerformanceMonitor');
        } catch (addError) {
          LogManager.logError(
              '娣诲姞鍒濆鎬ц兘鏁版嵁閿欒: $addError', 'PerformanceMonitor');
        }
      }).catchError((error) {
        LogManager.logError('鏀堕泦鍒濆鎬ц兘鏁版嵁閿欒: $error', 'PerformanceMonitor');
        // 璁剧疆榛樿鎬ц兘鏁版嵁
        _lastPerformanceData = SystemPerformanceData(
          cpuUsage: 0.0,
          totalMemory: 8192,
          usedMemory: 4096,
          freeMemory: 4096,
          diskUsage: 0.0,
          diskTotal: 100000,
          diskUsed: 50000,
          diskFree: 50000,
          networkSent: 0,
          networkReceived: 0,
          timestamp: DateTime.now(),
        );
      });

      // 鍚姩鎬ц兘鐩戞帶瀹氭椂鍣?      try {
        // 纭繚涔嬪墠鐨勫畾鏃跺櫒琚彇娑堬紙濡傛灉瀛樺湪锛?      _performanceTimer?.cancel();
      } catch (e) {
        // 蹇界暐閿欒
      }

      _performanceTimer =
          Timer.periodic(Duration(seconds: _samplingInterval), (timer) {
        try {
          _updatePerformanceData();
        } catch (updateError) {
          LogManager.logError(
              '瀹氭椂鍣ㄦ洿鏂版€ц兘鏁版嵁閿欒: $updateError', 'PerformanceMonitor');
          // 瀹氭椂鍣ㄤ粛鍦ㄨ繍琛岋紝缁х画
        }
      });

      _initialized = true;
      LogManager.logInfo('鎬ц兘鐩戞帶绫诲垵濮嬪寲鎴愬姛', 'PerformanceMonitor');
    } catch (e) {
      LogManager.logError('鎬ц兘鐩戞帶绫诲垵濮嬪寲閿欒: $e', 'PerformanceMonitor');
      // 鍒濆鍖栧彂鐢熷紓甯革紝灏濊瘯閲婃斁鐩稿叧璧勬簮骞堕噸缃姸鎬?     try {
        _performanceTimer?.cancel();
      } catch (e) {
        LogManager.logError('鍙栨秷鎬ц兘鐩戞帶瀹氭椂鍣ㄦ椂鍑洪敊: $e', 'PerformanceMonitor');
      }

      // 璁剧疆榛樿鏁版嵁锛岀‘淇濇帴鍙ｈ兘澶熸搷浣?     _lastPerformanceData = SystemPerformanceData(
        cpuUsage: 0.0,
        totalMemory: 8192,
        usedMemory: 4096,
        freeMemory: 4096,
        diskUsage: 0.0,
        diskTotal: 100000,
        diskUsed: 50000,
        diskFree: 50000,
        networkSent: 0,
        networkReceived: 0,
        timestamp: DateTime.now(),
      );
    }
  }

  /// 鏇存柊鎬ц兘鐩戞帶璁剧疆
  void updateSettings(
      {int? samplingInterval,
      bool? enableCpuMonitoring,
      bool? enableMemoryMonitoring,
      bool? enableDiskMonitoring,
      bool? enableNetworkMonitoring}) {
    LogManager.logInfo('鏇存柊鎬ц兘鐩戞帶璁剧疆', 'PerformanceMonitor');

    try {
      // 搴旂敤閰嶇疆鍙樻洿
      bool timerNeedRestart = false;

      if (samplingInterval != null) {
        final newInterval = samplingInterval.clamp(1, 60); // 闄愬埗鍦?-60绉掍箣闂?       if (newInterval != _samplingInterval) {
          _samplingInterval = newInterval;
          timerNeedRestart = true;
        }
      }
      if (enableCpuMonitoring != null) {
        _enableCpuMonitoring = enableCpuMonitoring;
      }
      if (enableMemoryMonitoring != null) {
        _enableMemoryMonitoring = enableMemoryMonitoring;
      }
      if (enableDiskMonitoring != null) {
        _enableDiskMonitoring = enableDiskMonitoring;
      }
      if (enableNetworkMonitoring != null) {
        _enableNetworkMonitoring = enableNetworkMonitoring;
      }

      // 濡傛灉闂撮殧鏀瑰彉锛岄渶瑕侀噸鍚畾鏃跺櫒
      if (timerNeedRestart) {
        try {
          // 瀹夊叏鍙栨秷褰撳墠瀹氭椂鍣?          // 瀹夊叏閲嶆柊鍚敤瀹氭椂鍣?          _performanceTimer?.cancel();

          // 鍒涘缓鏂扮殑瀹氭椂鍣?          _performanceTimer =
              Timer.periodic(Duration(seconds: _samplingInterval), (timer) {
            try {
              _updatePerformanceData();
            } catch (updateError) {
              LogManager.logError(
                  '瀹氭椂鍣ㄦ洿鏂版€ц兘鏁版嵁閿欒: $updateError', 'PerformanceMonitor');
              // 瀹氭椂鍣ㄤ粛鍦ㄨ繍琛岋紝缁х画
            }
          });

          LogManager.logInfo(
              '鎬ц兘鐩戞帶瀹氭椂鍣ㄦ洿鏂颁负鏂扮殑闂撮殧: $_samplingInterval绉?, 'PerformanceMonitor');
        } catch (timerError) {
          LogManager.logError(
              '鍒涘缓鎬ц兘鐩戞帶瀹氭椂鍣ㄥけ璐? $timerError', 'PerformanceMonitor');
          // 灏濊瘯閲嶆柊鎭㈠
          try {
            if (_performanceTimer?.isActive == false) {
              _performanceTimer = Timer.periodic(Duration(seconds: 1), (timer) {
                try {
                  _updatePerformanceData();
                } catch (e) {
                  LogManager.logError(
                      '闄嶇骇妯″紡涓嬫洿鏂版€ц兘鏁版嵁閿欒: $e', 'PerformanceMonitor');
                }
              });
            }
          } catch (e) {
            LogManager.logError('鎭㈠鍘熷妯″紡閿欒: $e', 'PerformanceMonitor');
          }
        }
      }

      LogManager.logInfo('鎬ц兘鐩戞帶璁剧疆鏇存柊鎴愬姛', 'PerformanceMonitor');
    } catch (e) {
      LogManager.logError('鏇存柊鎬ц兘鐩戞帶璁剧疆鏃跺紓甯? $e', 'PerformanceMonitor');
    }
  }

  /// 鏇存柊鎬ц兘鏁版嵁
  void _updatePerformanceData() {
    try {
      _collectPerformanceData().then((performanceData) {
        // 娣诲姞鍒板巻鍙茶褰曞苟淇濇寔鍥哄畾澶у皬
        _lastPerformanceData = performanceData;
        _performanceHistory.add(performanceData);
        if (_performanceHistory.length > _historySize) {
          _performanceHistory.removeAt(0);
        }

        // 妫€娴嬫€ц兘璀︽姤
        _checkPerformanceAlerts(performanceData);

        // 璁板綍鎬ц兘蹇収淇℃伅锛屾瘡10涓暟鎹偣璁板綍涓€娆?       if (_performanceHistory.length % 10 == 0) {
          LogManager.logDebug(
              '鎬ц兘鏁版嵁姒傝: CPU=${performanceData.cpuUsage.toStringAsFixed(1)}%, 鍐呭瓨=${performanceData.usedMemory}MB/${performanceData.totalMemory}MB',
              'PerformanceMonitor');
        }
      });
    } catch (e) {
      LogManager.logError('鏇存柊鎬ц兘鏁版嵁閿欒: $e', 'PerformanceMonitor');
    }
  }

  /// 鏀堕泦褰撳墠鎬ц兘鏁版嵁
  Future<SystemPerformanceData> _collectPerformanceData() async {
    try {
      // 鏍规嵁閰嶇疆鑾峰彇CPU浣跨敤鐜?      double cpuUsage = 0.0;
      if (_enableCpuMonitoring) {
        try {
          cpuUsage = await SystemMonitorUtil.getCpuUsage();
          // 纭繚CPU浣跨敤鐜囧湪鏈夋晥鑼冨洿涔嬪唴
          cpuUsage = cpuUsage.clamp(0.0, 100.0);
        } catch (e) {
          LogManager.logError('鑾峰彇CPU浣跨敤鐜囧け璐? $e', 'PerformanceMonitor');
          cpuUsage = 0.0;
        }
      }

      // 鏍规嵁閰嶇疆鑾峰彇鍐呭瓨淇℃伅
      int totalMemory = 0;
      int usedMemory = 0;
      int freeMemory = 0;
      if (_enableMemoryMonitoring) {
        try {
          final memoryInfo = await SystemMonitorUtil.getMemoryInfo();
          totalMemory = memoryInfo['totalMemory'] as int? ?? 0;
          usedMemory = memoryInfo['usedMemory'] as int? ?? 0;
          freeMemory = memoryInfo['freeMemory'] as int? ?? 0;

          // 纭繚鍐呭瓨鏁版嵁鍦ㄥ悎鐞嗚寖鍥村唴
          if (totalMemory < 0) totalMemory = 0;
          if (usedMemory < 0) usedMemory = 0;
          if (freeMemory < 0) freeMemory = 0;
          if (totalMemory > 0 && usedMemory > totalMemory) {
            // 鍐呭瓨鏁版嵁寮傚父鏃讹紝璁剧疆涓哄悎鐞嗗€?            usedMemory = totalMemory ~/ 2;
            freeMemory = totalMemory - usedMemory;
          }
        } catch (e) {
          LogManager.logError('鑾峰彇鍐呭瓨淇℃伅閿欒: $e', 'PerformanceMonitor');
          // 浣跨敤榛樿鍊?         totalMemory = 8 * 1024 * 1024 * 1024; // 8GB
          usedMemory = 4 * 1024 * 1024 * 1024; // 4GB
          freeMemory = 4 * 1024 * 1024 * 1024;
        }
      }

      // 鏍规嵁閰嶇疆鑾峰彇纾佺洏淇℃伅
      double diskUsage = 0.0;
      int diskTotal = 0;
      int diskUsed = 0;
      int diskFree = 0;
      if (_enableDiskMonitoring) {
        try {
          final diskInfo = await _getDiskInfo();
          diskTotal = diskInfo['totalSpaceMB'] as int? ?? 0;
          diskUsed = diskInfo['usedSpaceMB'] as int? ?? 0;
          diskFree = diskInfo['freeSpaceMB'] as int? ?? 0;
          diskUsage = diskInfo['usagePercentage'] as double? ?? 0.0;

          // 楠岃瘉纾佺洏鏁版嵁鐨勫悎鐞嗘€?          if (diskTotal < 0) diskTotal = 0;
          if (diskUsed < 0) diskUsed = 0;
          if (diskFree < 0) diskFree = 0;
          if (diskTotal > 0 && diskUsed > diskTotal) {
            // 纾佺洏寮傚父鎯呭喌锛岃缃负榛樿鍊?            diskUsed = diskTotal ~/ 2;
            diskFree = diskTotal - diskUsed;
            diskUsage = 50.0;
          }
          // 纭繚浣跨敤鐜囧湪鏈夋晥鑼冨洿涔嬪唴
          diskUsage = diskUsage.clamp(0.0, 100.0);
        } catch (e) {
          LogManager.logError('鑾峰彇纾佺洏淇℃伅閿欒: $e', 'PerformanceMonitor');
          // 浣跨敤榛樿鍊?         diskTotal = 100000; // 100GB (MB)
          diskUsed = 50000; // 50GB (MB)
          diskFree = 50000; // 50GB (MB)
          diskUsage = 50.0;
        }
      }

      // 鏍规嵁閰嶇疆鑾峰彇缃戠粶淇℃伅
      int networkSent = 0;
      int networkReceived = 0;
      if (_enableNetworkMonitoring) {
        try {
          final currentTime = DateTime.now();
          // 棣栨璋冪敤鏃跺垵濮嬪寲
          if (_lastNetworkUpdate == null) {
            _lastNetworkUpdate = currentTime;
            // 鑾峰彇鍒濆缃戠粶缁熻鏁版嵁
            final initialStats = await _getNetworkStats();
            _prevNetworkSent = initialStats['sent'] ?? 0;
            _prevNetworkReceived = initialStats['received'] ?? 0;
          } else {
            // 鑾峰彇瀹炴椂缃戠粶缁熻淇℃伅
            final timeDiff =
                currentTime.difference(_lastNetworkUpdate!).inSeconds;
            if (timeDiff > 0) {
              final currentStats = await _getNetworkStats();
              final currentSent = currentStats['sent'] ?? 0;
              final currentReceived = currentStats['received'] ?? 0;

              // 璁＄畻缃戠粶娴侀噺
              try {
                networkSent = (currentSent - _prevNetworkSent).abs();
                networkReceived =
                    (currentReceived - _prevNetworkReceived).abs();
              } catch (e) {
                // 澶勭悊鍙兘鐨勬孩鍑?                networkSent = 0;
                networkReceived = 0;
              }

              // 璁剧疆缃戠粶鏁版嵁鐨勬渶澶у€硷紝澶勭悊寮傚父鏁板€?              const maxNetworkValue = 1024 * 1024 * 1024; // 1GB
              if (networkSent > maxNetworkValue) networkSent = maxNetworkValue;
              if (networkReceived > maxNetworkValue) {
                networkReceived = maxNetworkValue;
              }

              _prevNetworkSent = currentSent;
              _prevNetworkReceived = currentReceived;
              _lastNetworkUpdate = currentTime;
            }
          }
        } catch (e) {
          LogManager.logError('鑾峰彇缃戠粶淇℃伅閿欒: $e', 'PerformanceMonitor');
          networkSent = 0;
          networkReceived = 0;
        }
      }

      // 鑾峰彇瀹炴椂纾佺洏璇诲啓閫熷害
      double diskReadSpeed = 0.0;
      double diskWriteSpeed = 0.0;
      if (_enableDiskMonitoring) {
        try {
          final diskIO = await _getDiskIO();
          diskReadSpeed = diskIO['readSpeed'] ?? 0.0;
          diskWriteSpeed = diskIO['writeSpeed'] ?? 0.0;
        } catch (e) {
          LogManager.logError('鑾峰彇纾佺洏I/O閫熷害閿欒: $e', 'PerformanceMonitor');
        }
      }

      // 鑾峰彇瀹炴椂GPU浣跨敤鐜?      double gpuUsage = 0.0;
      if (_enableCpuMonitoring) {
        try {
          gpuUsage = await _getGPUUsage();
          gpuUsage = gpuUsage.clamp(0.0, 100.0);
        } catch (e) {
          LogManager.logError('鑾峰彇GPU浣跨敤鐜囧け璐? $e', 'PerformanceMonitor');
        }
      }

      return SystemPerformanceData(
        cpuUsage: cpuUsage,
        totalMemory: totalMemory ~/ (1024 * 1024), // 杞崲涓篗B
        usedMemory: usedMemory ~/ (1024 * 1024),
        freeMemory: freeMemory ~/ (1024 * 1024),
        diskUsage: diskUsage,
        diskTotal: diskTotal,
        diskUsed: diskUsed,
        diskFree: diskFree,
        networkSent: networkSent,
        networkReceived: networkReceived,
        gpuUsage: gpuUsage,
        diskReadSpeed: diskReadSpeed,
        diskWriteSpeed: diskWriteSpeed,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      LogManager.logError('鏀堕泦鎬ц兘鏁版嵁寮傚父: $e', 'PerformanceMonitor');
      // 杩斿洖榛樿鏁版嵁
      return SystemPerformanceData(
        cpuUsage: 0.0,
        totalMemory: 8192, // 8GB绀轰緥鍊?       usedMemory: 4096, // 4GB绀轰緥鍊?       freeMemory: 4096,
        diskUsage: 0.0,
        diskTotal: 100000, // 绀轰緥鍊?       diskUsed: 50000,
        diskFree: 50000,
        networkSent: 0,
        networkReceived: 0,
        gpuUsage: 0.0,
        diskReadSpeed: 0.0,
        diskWriteSpeed: 0.0,
        timestamp: DateTime.now(),
      );
    }
  }

  /// 鑾峰彇纾佺洏I/O鎬ц兘鏁版嵁锛屽钩鍙伴€傞厤瀹炵幇
  Future<Map<String, dynamic>> _getDiskIO() async {
    final diskIO = <String, dynamic>{
      'readSpeed': 0.0,
      'writeSpeed': 0.0,
    };

    if (!kIsWeb && io.Platform.isWindows) {
      return _getDiskIOWindows();
    } else if (!kIsWeb && io.Platform.isLinux) {
      return _getDiskIOLinux();
    } else if (!kIsWeb && io.Platform.isMacOS) {
      return _getDiskIOMacOS();
    }

    LogManager.logWarning('涓嶆敮鎸佺殑鎿嶄綔绯荤粺锛屾棤娉曡幏鍙栫鐩業/O鏁版嵁', 'PerformanceMonitor');
    return diskIO;
  }

  /// 鑾峰彇Windows绯荤粺纾佺洏I/O鎬ц兘鏁版嵁
  Future<Map<String, dynamic>> _getDiskIOWindows() async {
    final diskIO = <String, dynamic>{
      'readSpeed': 0.0,
      'writeSpeed': 0.0,
    };

    try {
      // 浣跨敤PowerShell鑾峰彇纾佺洏鎬ц兘鏁版嵁
      final String psCommand = '''
      Get-Counter -Counter "\\PhysicalDisk(_Total)\\Disk Read Bytes/sec", "\\PhysicalDisk(_Total)\\Disk Write Bytes/sec" |
      Select-Object -ExpandProperty CounterSamples |
      ForEach-Object {
        @{Name = \$_.Path; Value = \$_.CookedValue}
      } | ConvertTo-Json''';

      final process = await io.Process.start(
        'powershell',
        ['-Command', psCommand],
        runInShell: true,
      );

      final output = await process.stdout.transform(utf8.decoder).join();
      final exitCode = await process.exitCode;

      if (exitCode == 0 && output.isNotEmpty) {
        try {
          final decodedData = jsonDecode(output) as List;
          double readBytesPerSec = 0.0;
          double writeBytesPerSec = 0.0;

          for (var counter in decodedData) {
            if (counter is Map<String, dynamic>) {
              final path = counter['Name'] as String? ?? '';
              final value = counter['Value'] as double? ?? 0.0;

              if (path.contains('Read Bytes/sec')) {
                readBytesPerSec = value;
              } else if (path.contains('Write Bytes/sec')) {
                writeBytesPerSec = value;
              }
            }
          }

          // 杞崲涓篕B/s
          diskIO['readSpeed'] = readBytesPerSec / 1024;
          diskIO['writeSpeed'] = writeBytesPerSec / 1024;
        } catch (e) {
          LogManager.logError('瑙ｆ瀽纾佺洏I/O鏁版嵁閿欒: $e', 'PerformanceMonitor');
        }
      }
    } catch (e) {
        LogManager.logError('鑾峰彇Windows纾佺洏I/O鏁版嵁寮傚父: $e', 'PerformanceMonitor');
      }

    return diskIO;
  }

  /// 鑾峰彇Linux绯荤粺纾佺洏I/O鎬ц兘鏁版嵁
  Future<Map<String, dynamic>> _getDiskIOLinux() async {
    final diskIO = <String, dynamic>{
      'readSpeed': 0.0,
      'writeSpeed': 0.0,
    };

    try {
      // Linux绯荤粺璇诲彇/proc/diskstats鑾峰彇纾佺洏I/O淇℃伅
      final io.File diskStatsFile = io.File('/proc/diskstats');
      if (await diskStatsFile.exists()) {
        final String content = await diskStatsFile.readAsString();
        final lines = content.split('\n');

        // 鏀堕泦鎵€鏈夌鐩樼粺璁★紝璁＄畻鎬昏鍐欓噺
        double readSectors = 0.0;
        double writeSectors = 0.0;

        for (var line in lines) {
          if (line.trim().isEmpty) continue;

          final parts = line.trim().split(RegExp(r'\s+'));
          if (parts.length >= 14) {
            // 璺宠繃涓嶅繀瑕佺殑璁惧锛屽彧澶勭悊瀹為檯纾佺洏璁惧
            final deviceName = parts[2];
            if (!deviceName.startsWith(RegExp(r'[a-z]+\d+$'))) continue;

            readSectors += double.parse(parts[5]);
            writeSectors += double.parse(parts[9]);
          }
        }

        // 姣忎釜鎵囧尯512瀛楄妭锛岃浆鎹负KB/s
        // 娉ㄦ剰锛氳繖閲岄渶瑕佸畾鏃堕噰鏍凤紝鍚﹀垯浼氭湁鍋忓樊
        diskIO['readSpeed'] = (readSectors * 512) / 1024;
        diskIO['writeSpeed'] = (writeSectors * 512) / 1024;
      }
    } catch (e) {
      LogManager.logError('鑾峰彇Linux纾佺洏I/O鏁版嵁寮傚父: $e', 'PerformanceMonitor');
    }

    return diskIO;
  }

  /// 鑾峰彇macOS绯荤粺纾佺洏I/O鎬ц兘鏁版嵁
  Future<Map<String, dynamic>> _getDiskIOMacOS() async {
    final diskIO = <String, dynamic>{
      'readSpeed': 0.0,
      'writeSpeed': 0.0,
    };

    try {
      // 浣跨敤iostat鍛戒护鑾峰彇纾佺洏I/O淇℃伅
      final process = await io.Process.start(
        'iostat',
        ['-d', '1', '2'], // 闂撮殧1绉掞紝閲囨牱2娆?       runInShell: true,
      );

      final output = await process.stdout.transform(utf8.decoder).join();
      final exitCode = await process.exitCode;

      if (exitCode == 0 && output.isNotEmpty) {
        // 瑙ｆ瀽iostat杈撳嚭鑾峰彇纾佺洏I/O淇℃伅
        // 娉ㄦ剰锛氬疄闄呭疄鐜伴渶瑕佹牴鎹甶ostat杈撳嚭鏍煎紡瑙ｆ瀽
        final lines = output.split('\n');
        for (var i = 0; i < lines.length; i++) {
          if (lines[i].contains('disk0')) {
            final parts = lines[i].trim().split(RegExp(r'\s+'));
            if (parts.length >= 6) {
              // 瑙ｆ瀽绗?鍜岀5鍒楁暟鎹綔涓鸿鍐欓€熺巼
              diskIO['readSpeed'] =
                  double.parse(parts[3]) * 512 / 1024; // 姣忎釜鎵囧尯512瀛楄妭
              diskIO['writeSpeed'] = double.parse(parts[4]) * 512 / 1024;
            }
            break;
          }
        }
      }
    } catch (e) {
      LogManager.logError('鑾峰彇macOS纾佺洏I/O鏁版嵁寮傚父: $e', 'PerformanceMonitor');
    }

    return diskIO;
  }

  /// 鑾峰彇GPU浣跨敤鐜?  Future<double> _getGPUUsage() async {
    try {
      // 鍦╓indows绯荤粺涓娇鐢≒owerShell鑾峰彇GPU浣跨敤鐜?      // 鏂规硶1: 浣跨敤Windows鎬ц兘璁℃暟鍣?     final String psCommand = '''
      Get-Counter -Counter "\\GPU Engine(*)\\Utilization Percentage" |
      Select-Object -ExpandProperty CounterSamples |
      Where-Object { \$_.InstanceName -like "engtype_3D*" } |
      Measure-Object -Property CookedValue -Average |
      Select-Object -ExpandProperty Average''';

      final process = await io.Process.start(
        'powershell',
        ['-Command', psCommand],
        runInShell: true,
      );

      final output = await process.stdout.transform(utf8.decoder).join();
      final exitCode = await process.exitCode;

      if (exitCode == 0 && output.isNotEmpty && output.trim().isNotEmpty) {
        final gpuUsage = double.tryParse(output.trim());
        if (gpuUsage != null) {
          return gpuUsage;
        }
      }

      // 鏂规硶2: 濡傛灉鏂规硶1閿欒锛屽皾璇曚娇鐢╓MI鑾峰彇GPU淇℃伅浣滀负澶囬€?     final String wmiCommand = '''
      Get-CimInstance -Namespace root\\cimv2 -ClassName Win32_VideoController |
      Select-Object Name''';

      final wmiProcess = await io.Process.start(
        'powershell',
        ['-Command', wmiCommand],
        runInShell: true,
      );

      await wmiProcess.stdout.transform(utf8.decoder).join();
      await wmiProcess.exitCode;

      // 濡傛灉鏃犳硶鐩存帴閫氳繃鍛戒护鑾峰彇GPU浣跨敤鐜囷紝鍒欒繑鍥?      // 瀹為檯搴旂敤搴旇鑰冭檻浣跨敤涓撲笟鏄惧崱椹卞姩鐨勬帴鍙?   } catch (e) {
      LogManager.logError('鑾峰彇GPU浣跨敤鐜囧け璐? $e', 'PerformanceMonitor');
    }

    return 0.0;
  }

  /// 鑾峰彇纾佺洏淇℃伅鐨勫唴閮ㄦ柟娉?  Future<Map<String, dynamic>> _getDiskInfo() async {
    final info = <String, dynamic>{
      'totalSpaceMB': 0,
      'usedSpaceMB': 0,
      'freeSpaceMB': 0,
      'usagePercentage': 0.0,
    };

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 灏濊瘯浣跨敤wmic鍛戒护
        try {
          final result = await io.Process.run(
              'wmic', ['logicaldisk', 'get', 'DeviceID,Size,FreeSpace']);

          if (result.exitCode == 0 && result.stdout != null) {
            final output = result.stdout.toString();
            final lines = output.trim().split('\n').skip(1); // 璺宠繃鏍囬琛?
            int totalSpaceBytes = 0;
            int freeSpaceBytes = 0;

            for (final line in lines) {
              if (line.trim().isEmpty) continue;

              try {
                final parts = line.trim().split(RegExp('\\s+'));
                if (parts.length >= 3) {
                  // 纭繚鏁版嵁鏍煎紡姝ｇ‘
                  final freeSpace =
                      double.tryParse(parts[parts.length - 2]) ?? 0;
                  final totalSize =
                      double.tryParse(parts[parts.length - 1]) ?? 0;

                  // 鍙鐞嗘湁鏁堢殑闈為浂鏁版嵁
                  if (totalSize > 0 && freeSpace >= 0) {
                    totalSpaceBytes += totalSize.toInt();
                    freeSpaceBytes += freeSpace.toInt();
                  }
                }
              } catch (parseError) {
                LogManager.logWarning(
                    '瑙ｆ瀽纾佺洏淇℃伅閿欒: $parseError', 'PerformanceMonitor');
                // 璺宠繃褰撳墠琛?                continue;
              }
            }

            // 纭繚璁＄畻缁撴灉鏈夋晥
            if (totalSpaceBytes > 0) {
              final usedSpaceBytes = totalSpaceBytes - freeSpaceBytes;
              final usagePercentage = (usedSpaceBytes / totalSpaceBytes) * 100;

              // 杞崲涓篗B
              info['totalSpaceMB'] = (totalSpaceBytes / (1024 * 1024)).toInt();
              info['usedSpaceMB'] = (usedSpaceBytes / (1024 * 1024)).toInt();
              info['freeSpaceMB'] = (freeSpaceBytes / (1024 * 1024)).toInt();
              info['usagePercentage'] = usagePercentage.clamp(0.0, 100.0);
            } else {
              LogManager.logWarning(
                  '鏈幏鍙栧埌鏈夋晥纾佺洏淇℃伅锛屼娇鐢ㄩ粯璁ゅ€?, 'PerformanceMonitor');
              throw Exception('No valid disk data collected');
            }
          } else {
              LogManager.logWarning(
                  'wmic鍛戒护鎵ц閿欒锛屽皾璇曚娇鐢ㄩ粯璁ゅ€?, 'PerformanceMonitor');
            throw Exception('wmic command failed');
          }
        } catch (primaryError) {
          // 灏濊瘯浣跨敤PowerShell
          try {
            LogManager.logInfo(
                '灏濊瘯浣跨敤PowerShell鑾峰彇纾佺洏淇℃伅', 'PerformanceMonitor');
            final result = await runExecutableArguments('powershell', [
              '-Command',
              "Get-PSDrive -PSProvider FileSystem | ForEach-Object { [PSCustomObject]@{ Used = \$_.Used; Free = \$_.Free } } | ConvertTo-Json"
            ]);

            if (result.exitCode == 0 &&
                result.stdout != null &&
                result.stdout.toString().trim().isNotEmpty) {
              try {
                final jsonOutput = result.stdout.toString().trim();
                List<dynamic> drivesList;

                // 澶勭悊JSON杈撳嚭鏍煎紡
                if (jsonOutput.startsWith('[') && jsonOutput.endsWith(']')) {
                  drivesList = jsonDecode(jsonOutput) as List<dynamic>;
                } else {
                  drivesList = [jsonDecode(jsonOutput)];
                }

                int totalSpaceBytes = 0;
                int freeSpaceBytes = 0;

                for (var drive in drivesList) {
                  final used = drive['Used'] as int? ?? 0;
                  final free = drive['Free'] as int? ?? 0;
                  totalSpaceBytes += (used + free);
                  freeSpaceBytes += free;
                }

                if (totalSpaceBytes > 0) {
                  final usedSpaceBytes = totalSpaceBytes - freeSpaceBytes;
                  final usagePercentage =
                      (usedSpaceBytes / totalSpaceBytes) * 100;

                  // 杞崲涓篗B
                  info['totalSpaceMB'] =
                      (totalSpaceBytes / (1024 * 1024)).toInt();
                  info['usedSpaceMB'] =
                      (usedSpaceBytes / (1024 * 1024)).toInt();
                  info['freeSpaceMB'] =
                      (freeSpaceBytes / (1024 * 1024)).toInt();
                  info['usagePercentage'] = usagePercentage.clamp(0.0, 100.0);
                }
              } catch (jsonError) {
                LogManager.logError(
                    '瑙ｆ瀽PowerShell杈撳嚭JSON閿欒: $jsonError', 'PerformanceMonitor');
              }
            }
          } catch (secondaryError) {
            LogManager.logError(
                'PowerShell鑾峰彇纾佺洏淇℃伅閿欒: $secondaryError', 'PerformanceMonitor');
          }
        }
      } else if (!kIsWeb && (io.Platform.isLinux || io.Platform.isMacOS)) {
        // Unix/Linux/MacOS鐨勭鐩樹俊鎭幏鍙栨柟娉?       try {
          // 灏濊瘯浣跨敤df鍛戒护鑾峰彇鍑嗙‘鏁版嵁
          final result = await io.Process.run('df', ['-B', '1']);

          if (result.exitCode == 0 && result.stdout != null) {
            final output = result.stdout.toString();
            final lines = output.trim().split('\n').skip(1); // 璺宠繃鏍囬琛?
            int totalSpaceBytes = 0;
            int freeSpaceBytes = 0;

            for (final line in lines) {
              if (line.trim().isEmpty) continue;

              final parts = line.trim().split(RegExp('\\s+'));
              if (parts.length >= 6) {
                try {
                  // 杩囨护鏉′欢锛屽彧澶勭悊瀹為檯鐨勭鐩樿澶?                  if (!kIsWeb && io.Platform.isLinux && parts[0].startsWith('/dev/')) {
                    final totalSize = int.tryParse(parts[1]) ?? 0;
                    final freeSize = int.tryParse(parts[3]) ?? 0;
                    if (totalSize > 0) {
                      totalSpaceBytes += totalSize;
                      freeSpaceBytes += freeSize;
                    }
                  } else if (!kIsWeb && io.Platform.isMacOS && parts[0].startsWith('/dev/')) {
                    final totalSize = int.tryParse(parts[1]) ?? 0;
                    final usedSize = int.tryParse(parts[2]) ?? 0;
                    if (totalSize > 0) {
                      totalSpaceBytes += totalSize;
                      freeSpaceBytes += (totalSize - usedSize);
                    }
                  }
                } catch (parseError) {
                  LogManager.logWarning(
                      '瑙ｆ瀽纾佺洏淇℃伅閿欒: $parseError', 'PerformanceMonitor');
                }
              }
            }

            if (totalSpaceBytes > 0) {
              final usedSpaceBytes = totalSpaceBytes - freeSpaceBytes;
              final usagePercentage = (usedSpaceBytes / totalSpaceBytes) * 100;

              // 杞崲涓篗B
              info['totalSpaceMB'] = (totalSpaceBytes / (1024 * 1024)).toInt();
              info['usedSpaceMB'] = (usedSpaceBytes / (1024 * 1024)).toInt();
              info['freeSpaceMB'] = (freeSpaceBytes / (1024 * 1024)).toInt();
              info['usagePercentage'] = usagePercentage.clamp(0.0, 100.0);
            } else {
              // 杩斿洖榛樿鍊?              LogManager.logWarning(
                  'df -B 1鏈幏鍙栨湁鏁堟暟鎹紝浣跨敤澶囬€夋柟娉?, 'PerformanceMonitor');
              throw Exception('df -B 1 failed');
            }
          }
        } catch (primaryError) {
          // 澶囬€夋柟娉?          final result = await io.Process.run('df', ['-h']);

          if (result.exitCode == 0 && result.stdout != null) {
            final output = result.stdout.toString();
            final lines = output.trim().split('\n').skip(1); // 璺宠繃鏍囬琛?
            // 鐢变簬df -h杈撳嚭涓轰汉绫诲彲璇绘牸寮忥紝闇€瑕佺壒娈婂鐞?           for (final line in lines) {
              final parts = line.trim().split(RegExp('\\s+'));
              if (parts.length >= 6) {
                try {
                  // 鍙互鐩存帴浣跨敤鐧惧垎姣?                  final usagePercentage =
                      double.tryParse(parts[4].replaceAll('%', '')) ?? 0.0;

                  // 浼扮畻MB鍊硷紝瀹為檯搴旂敤鍙兘闇€瑕佹洿绮剧‘鐨勮В鏋?                  info['totalSpaceMB'] = 100000; // 绀轰緥鍊?                  info['usedSpaceMB'] =
                      (100000 * usagePercentage / 100).toInt();
                  info['freeSpaceMB'] = 100000 - info['usedSpaceMB'];
                  info['usagePercentage'] = usagePercentage.clamp(0.0, 100.0);
                  break; // 鍙彇绗竴涓鐩樹俊鎭?                } catch (e) {
                  LogManager.logWarning(
                      '瑙ｆ瀽纾佺洏淇℃伅閿欒: $e', 'PerformanceMonitor');
                }
              }
            }
          }
        }
      }
    } catch (e) {
      LogManager.logError('鑾峰彇纾佺洏淇℃伅寮傚父: $e', 'PerformanceMonitor');
      // 鎻愪緵榛樿鍊?     info['totalSpaceMB'] = 100000; // 100GB (MB)
      info['usedSpaceMB'] = 50000; // 50GB (MB)
      info['freeSpaceMB'] = 50000; // 50GB (MB)
      info['usagePercentage'] = 50.0;
    }

    // 鍐嶆楠岃瘉纭繚鍊兼湁鏁?    if (info['totalSpaceMB'] <= 0) {
      info['totalSpaceMB'] = 100000;
      info['usedSpaceMB'] = 50000;
      info['freeSpaceMB'] = 50000;
      info['usagePercentage'] = 50.0;
    }

    return info;
  }

  /// 鑾峰彇缃戠粶缁熻淇℃伅
  Future<Map<String, int>> _getNetworkStats() async {
    LogManager.logInfo('鑾峰彇缃戠粶缁熻淇℃伅', 'PerformanceMonitor');
    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // Windows缃戠粶缁熻鏂规硶
        // 鏂规硶1: PowerShell Get-NetAdapterStatistics
        try {
          final result = await runExecutableArguments('powershell', [
            '-Command',
            "Get-NetAdapterStatistics | Where-Object { -not \$_.Name.Contains('Loopback') } | Select-Object ReceivedBytes, SentBytes | ConvertTo-Json"
          ]);

          if (result.exitCode == 0 && result.stdout != null) {
            final stdoutStr = result.stdout.toString().trim();
            if (stdoutStr.isNotEmpty) {
              try {
                // 娓呯悊杈撳嚭骞跺皾璇曡В鏋怞SON
                final cleanOutput =
                    stdoutStr.replaceAll('\r\n', '').replaceAll('\n', '');
                List<dynamic> statsList;

                // 澶勭悊JSON杈撳嚭鏍煎紡
                if (cleanOutput.startsWith('[') && cleanOutput.endsWith(']')) {
                  statsList = jsonDecode(cleanOutput) as List<dynamic>;
                } else {
                  // 灏濊瘯瑙ｆ瀽涓哄崟涓璞?                  try {
                    statsList = [jsonDecode(cleanOutput)];
                  } catch (e) {
                    // 灏濊瘯浠ユ暟缁勫舰寮忚В鏋?                   try {
                      statsList = jsonDecode('[$cleanOutput]') as List<dynamic>;
                    } catch (nestedError) {
                      LogManager.logError(
                          'JSON鏍煎紡鏃犳硶璇嗗埆: $cleanOutput', 'PerformanceMonitor');
                      throw Exception('Invalid JSON format');
                    }
                  }
                }

                // 璁＄畻缃戠粶娴侀噺缁熻鏁版嵁
                int totalSent = 0;
                int totalReceived = 0;

                for (var stat in statsList) {
                  if (stat is Map<String, dynamic>) {
                    totalSent += stat['SentBytes'] as int? ?? 0;
                    totalReceived += stat['ReceivedBytes'] as int? ?? 0;
                  }
                }

                // 纭繚缁撴灉鏈夋晥
                if (totalSent >= 0 && totalReceived >= 0) {
                  return {'sent': totalSent, 'received': totalReceived};
                }
              } catch (jsonError) {
                LogManager.logError(
                    '瑙ｆ瀽缃戠粶缁熻JSON閿欒: $jsonError', 'PerformanceMonitor');
                throw Exception('JSON parse error');
              }
            }
          }
        } catch (primaryError) {
          LogManager.logWarning(
                  'PowerShell鑾峰彇缃戠粶缁熻閿欒锛屼娇鐢ㄩ粯璁ゅ€?, 'PerformanceMonitor');
        }

        // 鏂规硶2: netstat -e
        try {
          final netstatResult = await io.Process.run('netstat', ['-e']);
          if (netstatResult.exitCode == 0 && netstatResult.stdout != null) {
            final stats = _parseNetstatOutput(netstatResult.stdout.toString());
            if (stats['sent'] != null &&
                stats['received'] != null &&
                stats['sent']! >= 0 &&
                stats['received']! >= 0) {
              return stats;
            }
          }
        } catch (secondaryError) {
          LogManager.logError(
                  'netstat -e鑾峰彇缃戠粶缁熻閿欒: $secondaryError', 'PerformanceMonitor');
        }

        // 鏂规硶3: 绠€鍗曠殑PowerShell鍛戒护
        try {
          final simpleResult = await runExecutableArguments('powershell', [
            '-Command',
            "Get-NetAdapter | Where-Object { -not \$_.Name.Contains('Loopback') } | ForEach-Object { \$_ | Get-NetAdapterStatistics | Select-Object @{Name='Adapter';Expression={\$_.Name}}, ReceivedBytes, SentBytes } | Format-Table -AutoSize"
          ]);

          if (simpleResult.exitCode == 0) {
            LogManager.logInfo(
                '浣跨敤绠€鍗昉owerShell鍛戒护鑾峰彇缃戠粶缁熻', 'PerformanceMonitor');
            // 杩欓噷浠呬綔璁板綍锛屽疄闄呴渶瑕佽В鏋愯〃鏍艰緭鍑鸿幏鍙栨暟鎹?          }
        } catch (tertiaryError) {
          LogManager.logError(
              '绠€鍗昉owerShell鍛戒护鑾峰彇缃戠粶缁熻閿欒: $tertiaryError', 'PerformanceMonitor');
        }
      } else if (!kIsWeb && io.Platform.isLinux) {
        // 鍦↙inux涓娇鐢?proc/net/dev鑾峰彇缃戠粶缁熻淇℃伅
        try {
          final result = await io.Process.run('cat', ['/proc/net/dev']);
          if (result.exitCode == 0 && result.stdout != null) {
            final stats = _parseLinuxNetworkStats(result.stdout.toString());
            if (stats['sent'] != null &&
                stats['received'] != null &&
                stats['sent']! >= 0 &&
                stats['received']! >= 0) {
              return stats;
            }
          }
        } catch (linuxError) {
          LogManager.logError(
              'Linux鑾峰彇缃戠粶缁熻閿欒: $linuxError', 'PerformanceMonitor');
        }
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // 鍦∕acOS涓娇鐢╪etstat鍛戒护鑾峰彇缃戠粶缁熻淇℃伅
        try {
          final result = await io.Process.run('netstat', ['-ibn']);
          if (result.exitCode == 0 && result.stdout != null) {
            final stats = _parseMacOSNetworkStats(result.stdout.toString());
            if (stats['sent'] != null &&
                stats['received'] != null &&
                stats['sent']! >= 0 &&
                stats['received']! >= 0) {
              return stats;
            }
          }
        } catch (macOSError) {
          LogManager.logError(
              'MacOS鑾峰彇缃戠粶缁熻閿欒: $macOSError', 'PerformanceMonitor');
        }
      }

      // 濡傛灉鎵€鏈夋柟娉曢兘澶辫触锛屽垯杩斿洖涓婃鐨勫€兼垨榛樿鍊?      LogManager.logWarning('鎵€鏈夌綉缁滅粺璁℃柟寮忓け璐ワ紝杩斿洖涓婃鐨勫€兼垨榛樿鍊?, 'PerformanceMonitor');
      return {
        'sent': _prevNetworkSent >= 0 ? _prevNetworkSent : 0,
        'received': _prevNetworkReceived >= 0 ? _prevNetworkReceived : 0
      };
    } catch (e) {
      LogManager.logError('鑾峰彇缃戠粶缁熻淇℃伅寮傚父: $e', 'PerformanceMonitor');
      // 杩斿洖涓婃鐨勯粯璁ゅ€?      return {
        'sent': _prevNetworkSent >= 0 ? _prevNetworkSent : 0,
        'received': _prevNetworkReceived >= 0 ? _prevNetworkReceived : 0
      };
    }
  }

  /// 瑙ｆ瀽Windows netstat -e杈撳嚭
  Map<String, int> _parseNetstatOutput(String output) {
    try {
      final lines = output.split('\n');

      // 鏌ユ壘鍖呭惈缁熻淇℃伅鐨勮
      bool foundHeader = false;
      for (var line in lines) {
        if (line.trim().toLowerCase().contains('received') &&
            line.trim().toLowerCase().contains('sent')) {
          foundHeader = true;
          continue;
        }

        if (foundHeader && line.trim().isNotEmpty) {
          final dataLine = line.trim();
          final parts = dataLine.split(RegExp(r'\\s+'));

          // 纭繚鏁版嵁琛岃冻澶熼暱锛屽苟涓旂涓€涓厓绱犳槸鏁板瓧
          if (parts.isNotEmpty && RegExp(r'^\\d+$').hasMatch(parts[0])) {
            try {
              // 閫氳繃绗竴涓暟瀛楄В鏋愭帴鏀跺瓧鑺傦紝閫氳繃绗簩涓暟瀛楄В鏋愬彂閫佸瓧鑺?              final received = int.tryParse(parts[0]) ?? 0;
              final sent = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;

              return {'received': received, 'sent': sent};
            } catch (e) {
              LogManager.logError(
                  '瑙ｆ瀽netstat杈撳嚭閿欒: $e', 'PerformanceMonitor');
            }
          }
          break;
        }
      }
    } catch (e) {
      LogManager.logError('netstat瑙ｆ瀽杩囩▼寮傚父: $e', 'PerformanceMonitor');
    }

    return {'sent': 0, 'received': 0};
  }

  /// 瑙ｆ瀽Linux缃戠粶缁熻淇℃伅
  Map<String, int> _parseLinuxNetworkStats(String output) {
    try {
      final lines = output.split('\n');
      int totalReceived = 0;
      int totalSent = 0;

      for (var line in lines) {
        // 璺宠繃鏍囬琛屽拰鐜洖鎺ュ彛
        if (line.contains(':') &&
            !line.startsWith('Inter') &&
            !line.trim().startsWith('lo:')) {
          try {
            final parts = line.trim().split(RegExp(r'\\s+'));
            // 纭繚鏁版嵁琛岃冻澶熼暱锛屾牸寮忔纭?            if (parts.length >= 10) {
              // 閫氳繃绗?鍒楄В鏋愭帴鏀跺瓧鑺傦紝閫氳繃绗?0鍒楄В鏋愬彂閫佸瓧鑺?              // 娉ㄦ剰锛氭帴鍙ｅ悕鍦╬arts[0]锛屽寘鍚啋鍙凤紝鎺ユ敹鍦╬arts[1]锛屽彂閫佸湪parts[9]
              final receivedBytes = int.tryParse(parts[1]) ?? 0;
              final sentBytes = int.tryParse(parts[9]) ?? 0;

              // 鍙疮鍔犳湁鏁堢殑鏁版嵁
              if (receivedBytes >= 0 && sentBytes >= 0) {
                totalReceived += receivedBytes;
                totalSent += sentBytes;
              }
            }
          } catch (e) {
            // 缁х画澶勭悊涓嬩竴涓帴鍙?            LogManager.logWarning(
                '瑙ｆ瀽Linux缃戠粶缁熻閿欒: $e', 'PerformanceMonitor');
            continue;
          }
        }
      }

      return {'received': totalReceived, 'sent': totalSent};
    } catch (e) {
      LogManager.logError('Linux缃戠粶缁熻瑙ｆ瀽杩囩▼寮傚父: $e', 'PerformanceMonitor');
      return {'received': 0, 'sent': 0};
    }
  }

  /// 瑙ｆ瀽MacOS缃戠粶缁熻淇℃伅
  Map<String, int> _parseMacOSNetworkStats(String output) {
    try {
      final lines = output.split('\n');
      int totalReceived = 0;
      int totalSent = 0;

      for (var line in lines) {
        // 璺宠繃鏍囬琛屽拰鐜洖鎺ュ彛
        if (!line.startsWith('Name') &&
            line.isNotEmpty &&
            !line.startsWith('--') &&
            !line.trim().startsWith('lo0')) {
          try {
            final parts = line.trim().split(RegExp(r'\\s+'));
            // 纭繚鏁版嵁琛岃冻澶熼暱
            if (parts.length >= 7) {
              // 鏍规嵁涓嶅悓macOS鐗堟湰鐨勬暟鎹牸寮忚姹?              // 浣跨敤涓嶅悓浣嶇疆鐨勬暟鎹潵鑾峰彇鎺ユ敹鍜屽彂閫佸瓧鑺?              int receivedBytes = 0;
              int sentBytes = 0;

              // 灏濊瘯浠庡涓彲鑳界殑浣嶇疆
              for (int i = 3; i < (6 < parts.length ? 6 : parts.length); i++) {
                if (receivedBytes == 0) {
                  receivedBytes = int.tryParse(parts[i]) ?? 0;
                }
              }

              for (int i = 5; i < (8 < parts.length ? 8 : parts.length); i++) {
                if (sentBytes == 0) {
                  sentBytes = int.tryParse(parts[i]) ?? 0;
                }
              }

              // 鍙疮鍔犳湁鏁堢殑鏁版嵁
              if (receivedBytes >= 0 && sentBytes >= 0) {
                totalReceived += receivedBytes;
                totalSent += sentBytes;
              }
            }
          } catch (e) {
            // 缁х画澶勭悊涓嬩竴涓帴鍙?            LogManager.logWarning(
                '瑙ｆ瀽MacOS缃戠粶缁熻閿欒: $e', 'PerformanceMonitor');
            continue;
          }
        }
      }

      return {'received': totalReceived, 'sent': totalSent};
    } catch (e) {
      LogManager.logError('MacOS缃戠粶缁熻瑙ｆ瀽杩囩▼寮傚父: $e', 'PerformanceMonitor');
      return {'received': 0, 'sent': 0};
    }
  }

  /// 鑾峰彇褰撳墠鎬ц兘鏁版嵁
  SystemPerformanceData getCurrentPerformanceData() {
    try {
      // 杩斿洖涓婃鐨勬€ц兘鏁版嵁锛岀‘淇濇墍鏈夊€肩殑鍚堢悊鎬?      if (_lastPerformanceData != null) {
        return SystemPerformanceData(
          cpuUsage: _lastPerformanceData!.cpuUsage.clamp(0.0, 100.0),
          totalMemory: _lastPerformanceData!.totalMemory.abs(),
          usedMemory: _lastPerformanceData!.usedMemory.abs(),
          freeMemory: _lastPerformanceData!.freeMemory.abs(),
          diskUsage: _lastPerformanceData!.diskUsage.clamp(0.0, 100.0),
          diskTotal: _lastPerformanceData!.diskTotal.abs(),
          diskUsed: _lastPerformanceData!.diskUsed.abs(),
          diskFree: _lastPerformanceData!.diskFree.abs(),
          networkSent: _lastPerformanceData!.networkSent.abs(),
          networkReceived: _lastPerformanceData!.networkReceived.abs(),
          timestamp: _lastPerformanceData!.timestamp,
        );
      }
    } catch (e) {
      LogManager.logError('鑾峰彇褰撳墠鎬ц兘鏁版嵁閿欒: $e', 'PerformanceMonitor');
    }

    // 濡傛灉娌℃湁鍘嗗彶鏁版嵁鎴栧嚭鐜板紓甯革紝杩斿洖涓€涓粯璁ょ殑鎬ц兘鏁版嵁瀵硅薄
    return SystemPerformanceData(
      cpuUsage: 0.0,
      totalMemory: 8192, // 8GB绀轰緥鍊?      usedMemory: 4096, // 4GB绀轰緥鍊?      freeMemory: 4096,
      diskUsage: 0.0,
      diskTotal: 100000, // 绀轰緥鍊?      diskUsed: 50000,
      diskFree: 50000,
      networkSent: 0,
      networkReceived: 0,
      timestamp: DateTime.now(),
    );
  }

  /// 鑾峰彇鎬ц兘鍘嗗彶鏁版嵁
  List<SystemPerformanceData> getPerformanceHistory() {
    return List.from(_performanceHistory);
  }

  /// 鑾峰彇鎬ц兘缁熻淇℃伅
  Map<String, dynamic> getPerformanceStatistics() {
    try {
      if (_performanceHistory.isEmpty) {
        return {
          'sampleCount': 0,
          'duration': Duration.zero,
          'avgCpuUsage': 0.0,
          'maxCpuUsage': 0.0,
          'minCpuUsage': 0.0,
          'avgMemoryUsage': 0.0,
          'maxMemoryUsage': 0.0,
          'minMemoryUsage': 0.0,
          'avgDiskUsage': 0.0,
          'maxDiskUsage': 0.0,
          'minDiskUsage': 0.0,
          'totalNetworkSent': 0,
          'totalNetworkReceived': 0,
          'avgNetworkSent': 0.0,
          'avgNetworkReceived': 0.0,
        };
      }

      final firstSample = _performanceHistory.first;
      final lastSample = _performanceHistory.last;
      final duration = lastSample.timestamp.difference(firstSample.timestamp);

      double totalCpuUsage = 0.0;
      double maxCpuUsage = 0.0;
      double minCpuUsage = double.infinity;

      double totalMemoryUsage = 0.0;
      double maxMemoryUsage = 0.0;
      double minMemoryUsage = double.infinity;

      double totalDiskUsage = 0.0;
      double maxDiskUsage = 0.0;
      double minDiskUsage = double.infinity;

      int totalNetworkSent = 0;
      int totalNetworkReceived = 0;

      for (final data in _performanceHistory) {
        // CPU缁熻
        totalCpuUsage += data.cpuUsage;
        maxCpuUsage = math.max(maxCpuUsage, data.cpuUsage);
        minCpuUsage = math.min(minCpuUsage, data.cpuUsage);

        // 鍐呭瓨缁熻
        final memoryUsagePercent = (data.usedMemory / data.totalMemory) * 100;
        totalMemoryUsage += memoryUsagePercent;
        maxMemoryUsage = math.max(maxMemoryUsage, memoryUsagePercent);
        minMemoryUsage = math.min(minMemoryUsage, memoryUsagePercent);

        // 纾佺洏缁熻
        totalDiskUsage += data.diskUsage;
        maxDiskUsage = math.max(maxDiskUsage, data.diskUsage);
        minDiskUsage = math.min(minDiskUsage, data.diskUsage);

        // 纾佺洏缁熻
        totalNetworkSent += data.networkSent;
        totalNetworkReceived += data.networkReceived;
      }

      final sampleCount = _performanceHistory.length;
      final avgCpuUsage = totalCpuUsage / sampleCount;
      final avgMemoryUsage = totalMemoryUsage / sampleCount;
      final avgDiskUsage = totalDiskUsage / sampleCount;
      final avgNetworkSent = totalNetworkSent / sampleCount;
      final avgNetworkReceived = totalNetworkReceived / sampleCount;

      return {
        'sampleCount': sampleCount,
        'duration': duration,
        'avgCpuUsage': avgCpuUsage.clamp(0.0, 100.0),
        'maxCpuUsage': maxCpuUsage.clamp(0.0, 100.0),
        'minCpuUsage': minCpuUsage == double.infinity
            ? 0.0
            : minCpuUsage.clamp(0.0, 100.0),
        'avgMemoryUsage': avgMemoryUsage.clamp(0.0, 100.0),
        'maxMemoryUsage': maxMemoryUsage.clamp(0.0, 100.0),
        'minMemoryUsage': minMemoryUsage == double.infinity
            ? 0.0
            : minMemoryUsage.clamp(0.0, 100.0),
        'avgDiskUsage': avgDiskUsage.clamp(0.0, 100.0),
        'maxDiskUsage': maxDiskUsage.clamp(0.0, 100.0),
        'minDiskUsage': minDiskUsage == double.infinity
            ? 0.0
            : minDiskUsage.clamp(0.0, 100.0),
        'totalNetworkSent': totalNetworkSent,
        'totalNetworkReceived': totalNetworkReceived,
        'avgNetworkSent': avgNetworkSent,
        'avgNetworkReceived': avgNetworkReceived,
      };
    } catch (e) {
      LogManager.logError('鑾峰彇鎬ц兘缁熻淇℃伅閿欒: $e', 'PerformanceMonitor');
      return {
        'sampleCount': 0,
        'duration': Duration.zero,
        'avgCpuUsage': 0.0,
        'maxCpuUsage': 0.0,
        'minCpuUsage': 0.0,
        'avgMemoryUsage': 0.0,
        'maxMemoryUsage': 0.0,
        'minMemoryUsage': 0.0,
        'avgDiskUsage': 0.0,
        'maxDiskUsage': 0.0,
        'minDiskUsage': 0.0,
        'totalNetworkSent': 0,
        'totalNetworkReceived': 0,
        'avgNetworkSent': 0.0,
        'avgNetworkReceived': 0.0,
      };
    }
  }

  /// 瀵煎嚭鎬ц兘鍘嗗彶鏁版嵁涓篔SON
  String exportPerformanceHistory() {
    try {
      final historyData = _performanceHistory
          .map((data) => {
                'timestamp': data.timestamp.toIso8601String(),
                'cpuUsage': data.cpuUsage,
                'totalMemory': data.totalMemory,
                'usedMemory': data.usedMemory,
                'freeMemory': data.freeMemory,
                'diskUsage': data.diskUsage,
                'diskTotal': data.diskTotal,
                'diskUsed': data.diskUsed,
                'diskFree': data.diskFree,
                'networkSent': data.networkSent,
                'networkReceived': data.networkReceived,
                'gpuUsage': data.gpuUsage,
                'diskReadSpeed': data.diskReadSpeed,
                'diskWriteSpeed': data.diskWriteSpeed,
              })
          .toList();

      final exportData = {
        'exportTime': DateTime.now().toIso8601String(),
        'sampleInterval': _samplingInterval,
        'historyCount': historyData.length,
        'performanceHistory': historyData,
      };

      return jsonEncode(exportData);
    } catch (e) {
      LogManager.logError('瀵煎嚭鎬ц兘鍘嗗彶鏁版嵁閿欒: $e', 'PerformanceMonitor');
      return '{}';
    }
  }

  /// 浠嶫SON瀵煎叆鎬ц兘鍘嗗彶鏁版嵁
  void importPerformanceHistory(String jsonData) {
    try {
      final data = jsonDecode(jsonData);
      if (data is Map<String, dynamic> &&
          data.containsKey('performanceHistory')) {
        final historyList = data['performanceHistory'] as List<dynamic>;
        final importedHistory = <SystemPerformanceData>[];

        for (final item in historyList) {
          if (item is Map<String, dynamic>) {
            try {
              final performanceData = SystemPerformanceData(
                cpuUsage: (item['cpuUsage'] as num?)?.toDouble() ?? 0.0,
                totalMemory: (item['totalMemory'] as num?)?.toInt() ?? 0,
                usedMemory: (item['usedMemory'] as num?)?.toInt() ?? 0,
                freeMemory: (item['freeMemory'] as num?)?.toInt() ?? 0,
                diskUsage: (item['diskUsage'] as num?)?.toDouble() ?? 0.0,
                diskTotal: (item['diskTotal'] as num?)?.toInt() ?? 0,
                diskUsed: (item['diskUsed'] as num?)?.toInt() ?? 0,
                diskFree: (item['diskFree'] as num?)?.toInt() ?? 0,
                networkSent: (item['networkSent'] as num?)?.toInt() ?? 0,
                networkReceived:
                    (item['networkReceived'] as num?)?.toInt() ?? 0,
                gpuUsage: (item['gpuUsage'] as num?)?.toDouble() ?? 0.0,
                diskReadSpeed:
                    (item['diskReadSpeed'] as num?)?.toDouble() ?? 0.0,
                diskWriteSpeed:
                    (item['diskWriteSpeed'] as num?)?.toDouble() ?? 0.0,
                timestamp:
                    DateTime.tryParse(item['timestamp']?.toString() ?? '') ??
                        DateTime.now(),
              );
              importedHistory.add(performanceData);
            } catch (e) {
              LogManager.logWarning('瑙ｆ瀽鍗曚釜璁板綍閿欒: $e', 'PerformanceMonitor');
            }
          }
        }

        // 娓呯┖鍘熸湁鍘嗗彶鏁版嵁骞舵坊鍔犲鍏ョ殑鏁版嵁
        _performanceHistory.clear();
        _performanceHistory.addAll(importedHistory);

        LogManager.logInfo(
            '鎴愬姛瀵煎叆 ${importedHistory.length} 鏉℃€ц兘鍘嗗彶鏁版嵁', 'PerformanceMonitor');
      }
    } catch (e) {
      LogManager.logError('瀵煎叆鎬ц兘鍘嗗彶鏁版嵁閿欒: $e', 'PerformanceMonitor');
    }
  }

  /// 閰嶇疆鎬ц兘璀﹀憡
  void configurePerformanceAlerts(PerformanceAlertConfig config) {
    try {
      _alertConfig = config;
      LogManager.logInfo('鎬ц兘璀﹀憡閰嶇疆宸叉洿鏂?, 'PerformanceMonitor');
    } catch (e) {
      LogManager.logError('閰嶇疆鎬ц兘璀﹀憡閿欒: $e', 'PerformanceMonitor');
    }
  }

  /// 鑾峰彇鎬ц兘璀﹀憡娴?  Stream<PerformanceAlert> get alertStream => _alertController.stream;

  /// 鑾峰彇璀﹀憡鍘嗗彶
  List<PerformanceAlert> getAlertHistory() {
    return List.from(_alertHistory);
  }

  /// 娓呴櫎璀﹀憡鍘嗗彶
  void clearAlertHistory() {
    try {
      _alertHistory.clear();
      _lastAlertTimes.clear();
      LogManager.logInfo('璀﹀憡鍘嗗彶宸叉竻闄?, 'PerformanceMonitor');
    } catch (e) {
      LogManager.logError('娓呴櫎璀﹀憡鍘嗗彶閿欒: $e', 'PerformanceMonitor');
    }
  }

  /// 妫€娴嬫€ц兘璀﹀憡
  void _checkPerformanceAlerts(SystemPerformanceData currentData) {
    if (!_alertConfig.enabled) return;

    try {
      final now = DateTime.now();

      // 妫€鏌PU浣跨敤鐜囪鍛?      if (_enableCpuMonitoring &&
          currentData.cpuUsage > _alertConfig.cpuThreshold) {
        _triggerAlertIfNeeded(
          PerformanceAlertType.cpuHigh,
          currentData.cpuUsage,
          _alertConfig.cpuThreshold,
          'CPU浣跨敤鐜囪繃楂? ${currentData.cpuUsage.toStringAsFixed(1)}%',
          now,
          {'cpuUsage': currentData.cpuUsage},
        );
      }

      // 妫€娴嬪唴瀛樹娇鐢ㄧ巼璀﹀憡
      if (_enableMemoryMonitoring) {
        final memoryUsagePercent =
            (currentData.usedMemory / currentData.totalMemory) * 100;
        if (memoryUsagePercent > _alertConfig.memoryThreshold) {
          _triggerAlertIfNeeded(
            PerformanceAlertType.memoryHigh,
            memoryUsagePercent,
            _alertConfig.memoryThreshold,
            '鍐呭瓨浣跨敤鐜囪繃楂? ${memoryUsagePercent.toStringAsFixed(1)}%',
            now,
            {
              'usedMemory': currentData.usedMemory,
              'totalMemory': currentData.totalMemory,
              'freeMemory': currentData.freeMemory,
            },
          );
        }
      }

      // 妫€娴嬬鐩樹娇鐢ㄧ巼璀﹀憡
      if (_enableDiskMonitoring &&
          currentData.diskUsage > _alertConfig.diskThreshold) {
        _triggerAlertIfNeeded(
          PerformanceAlertType.diskHigh,
          currentData.diskUsage,
          _alertConfig.diskThreshold,
          '纾佺洏浣跨敤鐜囪繃楂? ${currentData.diskUsage.toStringAsFixed(1)}%',
          now,
          {
            'diskUsage': currentData.diskUsage,
            'diskUsed': currentData.diskUsed,
            'diskTotal': currentData.diskTotal,
            'diskFree': currentData.diskFree,
          },
        );
      }

      // 妫€鏌ョ鐩樿鍐欓€熷害杩囦綆璀﹀憡
      if (_enableDiskMonitoring) {
        // 妫€鏌ヨ鍙栭€熷害锛屽崟浣嶄负KB/s
        if (currentData.diskReadSpeed > 0 &&
            currentData.diskReadSpeed < _alertConfig.diskSpeedLowThreshold) {
          _triggerAlertIfNeeded(
            PerformanceAlertType.diskLowSpeed,
            currentData.diskReadSpeed,
            _alertConfig.diskSpeedLowThreshold,
            '纾佺洏璇诲彇閫熷害寮傚父鎱? ${currentData.diskReadSpeed.toStringAsFixed(2)} KB/s',
            now,
            {
              'diskReadSpeed': currentData.diskReadSpeed,
              'diskWriteSpeed': currentData.diskWriteSpeed,
            },
          );
        }
        // 妫€娴嬪啓鍏ラ€熷害锛屽崟浣嶄负KB/s - 浣跨敤鐩稿悓鐨勮Е鍙戞潯浠剁‘淇濊鍐欓€熷害閮界紦鎱篃鑳芥纭憡璀?        if (currentData.diskWriteSpeed > 0 &&
            currentData.diskWriteSpeed < _alertConfig.diskSpeedLowThreshold) {
          _triggerAlertIfNeeded(
            PerformanceAlertType.diskLowSpeed,
            currentData.diskWriteSpeed,
            _alertConfig.diskSpeedLowThreshold,
            '纾佺洏鍐欏叆閫熷害寮傚父鎱? ${currentData.diskWriteSpeed.toStringAsFixed(2)} KB/s',
            now,
            {
              'diskReadSpeed': currentData.diskReadSpeed,
              'diskWriteSpeed': currentData.diskWriteSpeed,
            },
          );
        }
      }

      // 妫€娴嬬綉缁滀娇鐢ㄧ巼璀﹀憡(涓庝笂涓€涓増鏈浉姣旀湁鏀硅繘)
      if (_enableNetworkMonitoring && _prevPerformanceData != null) {
        final timeDiff = currentData.timestamp
            .difference(_prevPerformanceData!.timestamp)
            .inSeconds;
        if (timeDiff > 0) {
          final sentDiff =
              currentData.networkSent - _prevPerformanceData!.networkSent;
          final receivedDiff = currentData.networkReceived -
              _prevPerformanceData!.networkReceived;
          final totalNetworkRate =
              ((sentDiff + receivedDiff) / timeDiff) / (1024 * 1024); // MB/s

          if (totalNetworkRate > _alertConfig.networkThreshold) {
            _triggerAlertIfNeeded(
              PerformanceAlertType.networkHigh,
              totalNetworkRate,
              _alertConfig.networkThreshold,
              '缃戠粶浣跨敤鐜囪繃楂? ${totalNetworkRate.toStringAsFixed(2)} MB/s',
              now,
              {
                'networkSent': currentData.networkSent,
                'networkReceived': currentData.networkReceived,
                'networkRate': totalNetworkRate,
              },
            );
          }
        }
      }

      // 妫€娴嬬郴缁熻繃杞界姸鎬?缁煎悎鎸囨爣)
      if (_isSystemOverloaded(currentData)) {
        final loadScore = _calculateSystemLoadScore(currentData);
        final alertMessage = _generateOverloadAlertMessage(currentData);
        _triggerAlertIfNeeded(
          PerformanceAlertType.systemOverload,
          loadScore,
          _alertConfig.systemLoadThreshold, // 浣跨敤閰嶇疆鐨勭郴缁熻礋杞介槇鍊?          alertMessage,
          now,
          {
            'cpuUsage': currentData.cpuUsage,
            'memoryUsage':
                (currentData.usedMemory / currentData.totalMemory) * 100,
            'diskUsage': currentData.diskUsage,
            'gpuUsage': currentData.gpuUsage,
            'systemLoadScore': loadScore,
            'overloadedMetrics': _getOverloadedMetrics(currentData),
            'alertDetails': alertMessage,
          },
        );
      }

      // 璁板綍鎬ц兘鏁版嵁鐨勫巻鍙茶褰?      _recordPerformanceHistory(currentData);

      // 璁剧疆褰撳墠鏁版嵁涓轰笅娆℃瘮杈冪殑鏍囧噯
      _prevPerformanceData = currentData;
    } catch (e) {
      LogManager.logError('鎬ц兘鐩戞帶杩囩▼閿欒: $e', 'PerformanceMonitor');
    }
  }

  /// 瑙﹀彂璀﹀憡(濡傛灉闇€瑕?
  void _triggerAlertIfNeeded(
    PerformanceAlertType type,
    double currentValue,
    double threshold,
    String message,
    DateTime timestamp,
    Map<String, dynamic> additionalData,
  ) {
    try {
      // 妫€娴嬪喎鍗存椂闂?      final lastAlertTime = _lastAlertTimes[type];
      if (lastAlertTime != null) {
        final timeSinceLastAlert = timestamp.difference(lastAlertTime);
        if (timeSinceLastAlert < _alertConfig.alertCooldown) {
          return; // 浠嶅湪鍐峰嵈鏈熷唴锛岃烦杩囬€氱煡
        }
      }

      // 纭畾璀﹀憡绾у埆
      final level = _determineAlertLevel(type, currentValue, threshold);

      // 鍒涘缓璀﹀憡瀵硅薄
      final alert = PerformanceAlert(
        type: type,
        level: level,
        message: message,
        currentValue: currentValue,
        threshold: threshold,
        timestamp: timestamp,
        additionalData: additionalData,
      );

      // 娣诲姞鍒板巻鍙茶褰?      _alertHistory.add(alert);

      // 闂勬劕鍩楅崢鍡楀蕉鐠佹澘缍嶆径褍鐨?      if (_alertHistory.length > 1000) {
        _alertHistory.removeAt(0);
      }

      // 鏇存柊鏈€鍚庤Е鍙戞椂闂?     _lastAlertTimes[type] = timestamp;

      // 瑙﹀彂璀︽姤
      _alertController.add(alert);

      // 璁板綍鏃ュ織
      LogManager.logWarning('鎬ц兘璀︽姤: $message', 'PerformanceMonitor');
    } catch (e) {
      LogManager.logError('瑙﹀彂璀︽姤閿欒: $e', 'PerformanceMonitor');
    }
  }

  /// 纭敓鏂ゆ嫹閿熸枻鎷烽敓鏂ゆ嫹閿熸枻鎷烽敓鏂ゆ嫹
  PerformanceAlertLevel _determineAlertLevel(
      PerformanceAlertType type, double currentValue, double threshold) {
    final percentage = (currentValue / threshold) * 100;

    if (percentage >= 150) {
      return PerformanceAlertLevel.emergency;
    } else if (percentage >= 120) {
      return PerformanceAlertLevel.critical;
    } else {
      return PerformanceAlertLevel.warning;
    }
  }

  /// 妫€娴嬬郴缁熸槸鍚﹁繃杞?  bool _isSystemOverloaded(SystemPerformanceData data) {
    try {
      int overloadCount = 0;

      // 楠岃瘉鏁版嵁鏈夋晥鎬?      if (data.totalMemory <= 0) return false;

      // 浣跨敤閰嶇疆鐨勯槇鍊兼鏌ョ郴缁熻繃杞芥寚鏍?      if (data.cpuUsage >= _alertConfig.cpuOverloadThreshold) {
        overloadCount++;
      }
      if ((data.usedMemory / data.totalMemory) * 100 >=
          _alertConfig.memoryOverloadThreshold) {
        overloadCount++;
      }
      if (data.diskUsage >= _alertConfig.diskOverloadThreshold) {
        overloadCount++;
      }
      if (data.gpuUsage >= _alertConfig.gpuOverloadThreshold) {
        overloadCount++;
      }

      return overloadCount >= _alertConfig.overloadMetricsCount; // 杈惧埌閰嶇疆鐨勮繃杞芥寚鏍囨暟閲?    } catch (e) {
      LogManager.logError('妫€娴嬬郴缁熻繃杞界姸鎬侀敊璇? $e', 'PerformanceMonitor');
      return false;
    }
  }

  /// 璁＄畻绯荤粺璐熻浇鍒嗘暟
  double _calculateSystemLoadScore(SystemPerformanceData data) {
    try {
      double score = 0.0;

      // 纭繚鏁版嵁鏈夋晥
      if (data.totalMemory <= 0) return 0.0;

      score += (data.cpuUsage / 100) * 30; // CPU鍗?0鍒?      score +=
          ((data.usedMemory / data.totalMemory) * 100 / 100) * 30; // 鍐呭瓨鍗?0鍒?      score += (data.diskUsage / 100) * 20; // 纾佺洏鍗?0鍒?      score += (data.gpuUsage / 100) * 20; // GPU鍗?0鍒?      return score.clamp(0.0, 100.0);
    } catch (e) {
      LogManager.logError('璁＄畻绯荤粺璐熻浇鍒嗘暟寮傚父: $e', 'PerformanceMonitor');
      return 0.0;
    }
  }

  /// 璁板綍鎬ц兘鏁版嵁鐨勫巻鍙茶褰?  void _recordPerformanceHistory(SystemPerformanceData data) {
    try {
      // 鐩存帴娣诲姞SystemPerformanceData鍒板巻鍙茶褰?      _performanceHistory.add(data);

      // 淇濇寔鍘嗗彶璁板綍鍦ㄥ悎鐞嗚寖鍥村唴
      if (_performanceHistory.length > _historySize) {
        _performanceHistory.removeAt(0);
      }
    } catch (e) {
      LogManager.logError('璁板綍鎬ц兘鍘嗗彶鏁版嵁寮傚父: $e', 'PerformanceMonitor');
    }
  }

  /// 鑾峰彇杩囪浇鐨勬寚鏍囧垪琛?  List<String> _getOverloadedMetrics(SystemPerformanceData data) {
    try {
      final List<String> metrics = [];

      // 纭繚鏁版嵁鏈夋晥
      if (data.totalMemory <= 0) return metrics;

      if (data.cpuUsage >= _alertConfig.cpuOverloadThreshold) {
        metrics.add('CPU浣跨敤鐜?${data.cpuUsage.toStringAsFixed(1)}%)');
      }
      if ((data.usedMemory / data.totalMemory) * 100 >=
          _alertConfig.memoryOverloadThreshold) {
        metrics.add(
            '鍐呭瓨浣跨敤鐜?${((data.usedMemory / data.totalMemory) * 100).toStringAsFixed(1)}%)');
      }
      if (data.diskUsage >= _alertConfig.diskOverloadThreshold) {
        metrics.add('纾佺洏浣跨敤鐜?${data.diskUsage.toStringAsFixed(1)}%)');
      }
      if (data.gpuUsage >= _alertConfig.gpuOverloadThreshold) {
        metrics.add('GPU浣跨敤鐜?${data.gpuUsage.toStringAsFixed(1)}%)');
      }

      return metrics;
    } catch (e) {
      LogManager.logError('鑾峰彇杩囪浇鎸囨爣鍒楄〃寮傚父: $e', 'PerformanceMonitor');
      return [];
    }
  }

  /// 鐢熸垚绯荤粺杩囪浇璀﹀憡娑堟伅
  String _generateOverloadAlertMessage(SystemPerformanceData data) {
    try {
      final List<String> overloadedMetrics = _getOverloadedMetrics(data);
      final double loadScore = _calculateSystemLoadScore(data);

      String message = '绯荤粺璐熻浇杩囬珮\n褰撳墠绯荤粺璐熻浇鍒嗘暟: ${loadScore.toStringAsFixed(1)}/100';
      message += '\n杩囪浇鎸囨爣: ${overloadedMetrics.join(', ')}';

      // 妫€鏌ョ郴缁熻礋杞介槇鍊兼潯浠?      if (loadScore >= _alertConfig.systemLoadThreshold) {
        message += '\n绯荤粺璐熻浇宸茬粡瓒呰繃璀﹀憡闃堝€?${_alertConfig.systemLoadThreshold})';
      }

      return message;
    } catch (e) {
      LogManager.logError('鐢熸垚绯荤粺杩囪浇璀﹀憡娑堟伅寮傚父: $e', 'PerformanceMonitor');
      return '绯荤粺璐熻浇杩囬珮锛屾娴嬪埌绯荤粺璧勬簮鍗犵敤杩囬珮銆?;
    }
  }

  /// 瀵煎嚭鎬ц兘鎶ュ憡
  Future<String> exportPerformanceReport(ReportFormat format) async {
    try {
      final timestamp = DateTime.now();
      final directory = io.Directory.systemTemp;
      String filePath;
      String content;

      // 鐢熸垚鏂囦欢鍚?      final filename =
          'performance_report_${timestamp.year}${timestamp.month.toString().padLeft(2, '0')}${timestamp.day.toString().padLeft(2, '0')}_${timestamp.hour.toString().padLeft(2, '0')}${timestamp.minute.toString().padLeft(2, '0')}';

      // 鍑嗗鏁版嵁
      final historyData = _performanceHistory
          .map((data) => {
                'timestamp': data.timestamp.toIso8601String(),
                'cpuUsage': data.cpuUsage,
                'memoryUsage': (data.usedMemory / data.totalMemory) * 100,
                'diskUsage': data.diskUsage,
                'gpuUsage': data.gpuUsage,
                'diskReadSpeed': data.diskReadSpeed,
                'diskWriteSpeed': data.diskWriteSpeed,
              })
          .toList();

      switch (format) {
        case ReportFormat.csv:
          // 鐢熸垚CSV鎶ュ憡
          content = _generateCSVReport(historyData);
          filePath = '${directory.path}/$filename.csv';
          break;
        case ReportFormat.json:
          // 鐢熸垚JSON鎶ュ憡
          final jsonData = {
            'reportTime': timestamp.toIso8601String(),
            'sampleCount': historyData.length,
            'sampleInterval': _samplingInterval,
            'performanceData': historyData,
            'alerts': _alertHistory.map((alert) => alert.toJson()).toList(),
          };
          content = jsonEncode(jsonData);
          filePath = '${directory.path}/$filename.json';
          break;
        case ReportFormat.pdf:
          // 鐢熸垚PDF鎶ュ憡锛堝疄闄呭簲璇ヤ娇鐢╬df鐢熸垚搴擄級
          content = _generatePDFReport(historyData);
          filePath = '${directory.path}/$filename.txt'; // 浣跨敤txt浣滀负鏇夸唬
          break;
      }

      // 鍐欏叆鏂囦欢
      final file = io.File(filePath);
      await file.writeAsString(content);

      LogManager.logInfo('鎬ц兘鎶ュ憡宸插鍑? $filePath', 'PerformanceMonitor');
      return filePath;
    } catch (e) {
      LogManager.logError('瀵煎嚭鎬ц兘鎶ュ憡閿欒: $e', 'PerformanceMonitor');
      rethrow;
    }
  }

  /// 鐢熸垚CSV鏍煎紡鎶ュ憡
  String _generateCSVReport(List<Map<String, dynamic>> data) {
    final StringBuffer csv = StringBuffer();

    // 娣诲姞鎶ュ憡鏍囬鍜屽厓鏁版嵁
    csv.writeln('===== 绯荤粺鎬ц兘鐩戞帶鎶ュ憡 =====');
    csv.writeln('鐢熸垚鏃堕棿:,${DateTime.now()}');
    csv.writeln('鏍锋湰鏁伴噺:,${data.length}');
    csv.writeln('閲囨牱闂撮殧:,${_samplingInterval}ms');
    csv.writeln('鍛婅鏁伴噺:,${_alertHistory.length}');
    csv.writeln();

    // 娣诲姞缁熻淇℃伅
    String summary = _calculatePerformanceSummary(data);
    csv.writeln(summary);
    csv.writeln();

    // CSV鏁版嵁鍐欏叆
    csv.writeln(
        '鏃堕棿鎴?CPU浣跨敤鐜?%),鍐呭瓨浣跨敤鐜?%),纾佺洏浣跨敤鐜?%),GPU浣跨敤鐜?%),纾佺洏璇诲彇閫熷害(KB/s),纾佺洏鍐欏叆閫熷害(KB/s),缃戠粶鍙戦€侀噺(KB),缃戠粶鎺ユ敹閲?KB)');

    // CSV鏁版嵁琛?    for (int i = 0; i < data.length; i++) {
      final row = data[i];
      // 璁＄畻缃戠粶娴侀噺 (杩欓噷浣跨敤瀹為檯鐨勬€ц兘鍘嗗彶鏁版嵁)
      int sent = 0, received = 0;
      if (i < _performanceHistory.length) {
        sent = (_performanceHistory[i].networkSent / 1024).round();
        received = (_performanceHistory[i].networkReceived / 1024).round();
      }

      csv.writeln(
          '${row['timestamp']},${row['cpuUsage'].toStringAsFixed(2)},${row['memoryUsage'].toStringAsFixed(2)},${row['diskUsage'].toStringAsFixed(2)},${row['gpuUsage'].toStringAsFixed(2)},${row['diskReadSpeed'].toStringAsFixed(2)},${row['diskWriteSpeed'].toStringAsFixed(2)},$sent,$received');
    }

    // 娣诲姞鍛婅鍘嗗彶
    csv.writeln();
    csv.writeln('===== 鍛婅鍘嗗彶 =====');
    csv.writeln('鏃堕棿鎴?鍛婅绾у埆,鍛婅绫诲瀷,娑堟伅');
    for (final alert in _alertHistory) {
      csv.writeln(
          '${alert.timestamp},${alert.level.name},${alert.type.name},${alert.message}');
    }

    return csv.toString();
  }

  /// 鐢熸垚PDF鏍煎紡鎶ュ憡(鍗犱綅)
  String _generatePDFReport(List<Map<String, dynamic>> data) {
    final StringBuffer report = StringBuffer();

    report.writeln('===== 绯荤粺鎬ц兘璇︾粏鎶ュ憡 =====');
    report.writeln('=' * 50);
    report.writeln('鐢熸垚鏃堕棿: ${DateTime.now()}');
    report.writeln('鏍锋湰鏁伴噺: ${data.length}');
    report.writeln('閲囨牱闂撮殧: ${_samplingInterval}ms');
    report.writeln('鐩戞帶鏃堕棿: ${_formatDuration(_calculateMonitoringDuration())}');
    report.writeln('\n===== 鎬ц兘缁熻鎽樿 =====');
    report.writeln('-' * 30);

    // 璁＄畻璇︾粏缁熻淇℃伅
    if (data.isNotEmpty) {
      // CPU缁熻
      final cpuValues = data.map((d) => d['cpuUsage'] as double).toList();
      final cpuAvg = cpuValues.reduce((a, b) => a + b) / cpuValues.length;
      final cpuMax = cpuValues.reduce((a, b) => a > b ? a : b);
      final cpuMin = cpuValues.reduce((a, b) => a < b ? a : b);

      // 鍐呭瓨缁熻
      final memoryValues = data.map((d) => d['memoryUsage'] as double).toList();
      final memoryAvg =
          memoryValues.reduce((a, b) => a + b) / memoryValues.length;
      final memoryMax = memoryValues.reduce((a, b) => a > b ? a : b);
      final memoryMin = memoryValues.reduce((a, b) => a < b ? a : b);

      // 纾佺洏缁熻
      final diskValues = data.map((d) => d['diskUsage'] as double).toList();
      final diskAvg = diskValues.reduce((a, b) => a + b) / diskValues.length;
      final diskMax = diskValues.reduce((a, b) => a > b ? a : b);
      final diskMin = diskValues.reduce((a, b) => a < b ? a : b);

      // GPU缁熻
      final gpuValues = data.map((d) => d['gpuUsage'] as double).toList();
      final gpuAvg = gpuValues.reduce((a, b) => a + b) / gpuValues.length;
      final gpuMax = gpuValues.reduce((a, b) => a > b ? a : b);
      final gpuMin = gpuValues.reduce((a, b) => a < b ? a : b);

      // 纾佺洏I/O缁熻
      final diskReadValues =
          data.map((d) => d['diskReadSpeed'] as double).toList();
      final diskWriteValues =
          data.map((d) => d['diskWriteSpeed'] as double).toList();
      final diskReadAvg =
          diskReadValues.reduce((a, b) => a + b) / diskReadValues.length;
      final diskWriteAvg =
          diskWriteValues.reduce((a, b) => a + b) / diskWriteValues.length;

      // 缃戠粶娴侀噺缁熻
      int totalSent = 0, totalReceived = 0;
      for (var perfData in _performanceHistory) {
        totalSent += perfData.networkSent;
        totalReceived += perfData.networkReceived;
      }

      // 杈撳嚭缁熻淇℃伅
      report.writeln('CPU浣跨敤鐜?);
      report.writeln('  骞冲潎: ${cpuAvg.toStringAsFixed(2)}%');
      report.writeln('  鏈€楂? ${cpuMax.toStringAsFixed(2)}%');
      report.writeln('  鏈€浣? ${cpuMin.toStringAsFixed(2)}%');
      report.writeln();

      report.writeln('鍐呭瓨浣跨敤鐜?);
      report.writeln('  骞冲潎: ${memoryAvg.toStringAsFixed(2)}%');
      report.writeln('  鏈€楂? ${memoryMax.toStringAsFixed(2)}%');
      report.writeln('  鏈€浣? ${memoryMin.toStringAsFixed(2)}%');
      report.writeln();

      report.writeln('纾佺洏浣跨敤鐜?);
      report.writeln('  骞冲潎: ${diskAvg.toStringAsFixed(2)}%');
      report.writeln('  鏈€楂? ${diskMax.toStringAsFixed(2)}%');
      report.writeln('  鏈€浣? ${diskMin.toStringAsFixed(2)}%');
      report.writeln();

      report.writeln('GPU浣跨敤鐜?);
      report.writeln('  骞冲潎: ${gpuAvg.toStringAsFixed(2)}%');
      report.writeln('  鏈€楂? ${gpuMax.toStringAsFixed(2)}%');
      report.writeln('  鏈€浣? ${gpuMin.toStringAsFixed(2)}%');
      report.writeln();

      report.writeln('纾佺洏I/O:');
      report.writeln('  骞冲潎璇诲彇閫熷害: ${diskReadAvg.toStringAsFixed(2)} KB/s');
      report.writeln('  骞冲潎鍐欏叆閫熷害: ${diskWriteAvg.toStringAsFixed(2)} KB/s');
      report.writeln();

      report.writeln('缃戠粶娴侀噺:');
      report.writeln('  鎬诲彂閫? ${_formatBytes(totalSent)}');
      report.writeln('  鎬绘帴鏀? ${_formatBytes(totalReceived)}');
      report.writeln('  鎬昏: ${_formatBytes(totalSent + totalReceived)}');
    }

    // 绯荤粺褰撳墠鐘舵€?    report.writeln('\n===== 绯荤粺褰撳墠鐘舵€?=====');
    report.writeln('-' * 30);
    if (_performanceHistory.isNotEmpty) {
      final latestData = _performanceHistory.last;
      final loadScore = _calculateSystemLoadScore(latestData);
      String loadStatus;

      if (loadScore < 30) {
        loadStatus = '璐熻浇杈冭交';
      } else if (loadScore < 60) {
        loadStatus = '姝ｅ父璐熻浇';
      } else if (loadScore < 80) {
        loadStatus = '璐熻浇杈冮噸';
      } else {
        loadStatus = '涓ラ噸杩囪浇';
      }

      report.writeln('褰撳墠绯荤粺璐熻浇鍒嗘暟: ${loadScore.toStringAsFixed(1)}/100');
      report.writeln('鐘舵€? $loadStatus');
    }

    // 璀﹀憡鍘嗗彶
    report.writeln('\n===== 璀﹀憡鍘嗗彶 =====');
    report.writeln('-' * 30);
    if (_alertHistory.isNotEmpty) {
      report.writeln('鎬昏鍛婃暟: ${_alertHistory.length}');
      report.writeln('褰撳墠娲昏穬璀﹀憡: ${_activeAlerts.length}');
      report.writeln('\n璀﹀憡璇︽儏璁板綍:');

      // 鎸夌骇鍒垎缁勮鍛?      final alertsByLevel = <PerformanceAlertLevel, List<PerformanceAlert>>{};
      for (var level in PerformanceAlertLevel.values) {
        alertsByLevel[level] = [];
      }

      for (final alert in _alertHistory) {
        alertsByLevel[alert.level]?.add(alert);
      }

      // 鎸夌骇鍒樉绀鸿鍛?      for (var level in [
        PerformanceAlertLevel.emergency,
        PerformanceAlertLevel.critical,
        PerformanceAlertLevel.warning
      ]) {
        final levelAlerts = alertsByLevel[level]!;
        if (levelAlerts.isNotEmpty) {
          report.writeln(
              '\n${level.name.toUpperCase()} (${levelAlerts.length}鏉?:');
          for (final alert in levelAlerts.take(5)) {
            // 姣忎釜绾у埆鏈€澶氭樉绀?鏉?            report.writeln(
                '  [${alert.timestamp}] ${alert.type.name}: ${alert.message}');
            if (alert.additionalData.isNotEmpty) {
              report.writeln('    璇︽儏: ${alert.additionalData}');
            }
          }
          if (levelAlerts.length > 5) {
            report.writeln('    ... 鐪佺暐鍏朵綑 ${levelAlerts.length - 5} 鏉?);
          }
        }
      }
    } else {
      report.writeln('鏃犺鍛婅褰?);
    }

    return report.toString();
  }

  /// 璁＄畻鎬ц兘鎽樿
  String _calculatePerformanceSummary(List<Map<String, dynamic>> data) {
    if (data.isEmpty) return '===== 鎬ц兘缁熻鎽樿 =====\n鏆傛棤鏁版嵁';

    final StringBuffer summary = StringBuffer();
    summary.writeln('===== 鎬ц兘缁熻鎽樿 =====');

    // CPU缂佺喕顓?    final cpuValues = data.map((d) => d['cpuUsage'] as double).toList();
    final cpuAvg = cpuValues.reduce((a, b) => a + b) / cpuValues.length;
    final cpuMax = cpuValues.reduce((a, b) => a > b ? a : b);
    final cpuMin = cpuValues.reduce((a, b) => a < b ? a : b);

    // 閸愬懎鐡ㄧ紒鐔活吀
    final memoryValues = data.map((d) => d['memoryUsage'] as double).toList();
    final memoryAvg =
        memoryValues.reduce((a, b) => a + b) / memoryValues.length;

    // 缃戠粶缁熻
    int totalSent = 0, totalReceived = 0;
    for (var perfData in _performanceHistory) {
      totalSent += perfData.networkSent;
      totalReceived += perfData.networkReceived;
    }

    summary.writeln('缁熻椤?骞冲潎鍊?鏈€澶у€?鏈€灏忓€?);
    summary.writeln(
        'CPU浣跨敤鐜?%),${cpuAvg.toStringAsFixed(2)},${cpuMax.toStringAsFixed(2)},${cpuMin.toStringAsFixed(2)}');
    summary.writeln(
        '鍐呭瓨浣跨敤鐜?%),${memoryAvg.toStringAsFixed(2)},${memoryValues.reduce((a, b) => a > b ? a : b).toStringAsFixed(2)},${memoryValues.reduce((a, b) => a < b ? a : b).toStringAsFixed(2)}');
    summary.writeln('缃戠粶娴侀噺缁熻');
    summary.writeln('鎬诲彂閫侀噺,${_formatBytes(totalSent)}');
    summary.writeln('鎬绘帴鏀堕噺,${_formatBytes(totalReceived)}');

    return summary.toString();
  }

  /// 璁＄畻鐩戞帶鏃堕棿
  Duration _calculateMonitoringDuration() {
    if (_performanceHistory.isEmpty) return Duration.zero;

    final firstData = _performanceHistory.first;
    final lastData = _performanceHistory.last;

    // 鐩存帴浣跨敤瀵硅薄涓殑DateTime璁＄畻鏃堕棿宸?    try {
      final firstTime = firstData.timestamp;
      final lastTime = lastData.timestamp;
      return lastTime.difference(firstTime);
    } catch (e) {
      // 鏃堕棿宸绠楀け璐ワ紝浣跨敤浼扮畻鍊?鍩轰簬閲囨牱闂撮殧鍜屾暟鎹噺)
      LogManager.logWarning('璁＄畻鏃堕棿宸け璐ワ紝浣跨敤浼扮畻鍊? $e', 'PerformanceMonitor');
      return Duration(
          milliseconds: _performanceHistory.length * _samplingInterval);
    }
  }

  /// 鏍煎紡鍖栨寔缁椂闂翠负鍙鏍煎紡
  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '$hours灏忔椂$minutes鍒嗛挓$seconds绉?;
    } else if (minutes > 0) {
      return '$minutes鍒嗛挓$seconds绉?;
    } else {
      return '$seconds绉?;
    }
  }

  /// 鏍煎紡鍖栧瓧鑺傚ぇ灏忎负鍙鏍煎紡
  String _formatBytes(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1048576) {
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    } else if (bytes < 1073741824) {
      return '${(bytes / 1048576).toStringAsFixed(2)} MB';
    } else {
      return '${(bytes / 1073741824).toStringAsFixed(2)} GB';
    }
  }

  /// 閲婃斁璧勬簮
  void dispose() {
    LogManager.logInfo('閲婃斁鎬ц兘鐩戞帶鍣ㄨ祫婧?, 'PerformanceMonitor');
    try {
      // 鍙栨秷瀹氭椂鍣?      _performanceTimer?.cancel();
    } catch (timerError) {
      LogManager.logError('鍙栨秷鎬ц兘鐩戞帶瀹氭椂鍣ㄥけ璐? $timerError', 'PerformanceMonitor');
    }

    try {
      // 鍏抽棴璀﹀憡鎺у埗鍣?      _alertController.close();
    } catch (alertError) {
      LogManager.logError('鍏抽棴璀﹀憡鎺у埗鍣ㄥけ璐? $alertError', 'PerformanceMonitor');
    }

    try {
      // 娓呯┖鍘嗗彶鏁版嵁
      _performanceHistory.clear();
      _alertHistory.clear();
      _lastAlertTimes.clear();
    } catch (historyError) {
      LogManager.logError('娓呯┖鍘嗗彶鏁版嵁閿欒: $historyError', 'PerformanceMonitor');
    }

    try {
      // 閲嶇疆鐩戞帶鍣ㄧ姸鎬?      _prevNetworkSent = 0;
      _prevNetworkReceived = 0;
      _lastNetworkUpdate = null;
      _lastPerformanceData = null;
      _prevPerformanceData = null;
    } catch (resetError) {
      LogManager.logError('閲嶇疆鎬ц兘鐩戞帶鍣ㄥけ璐? $resetError', 'PerformanceMonitor');
    }
  }
}
\n\n
