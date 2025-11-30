// 鏂囦欢鍚? performance_data.dart
// 版本: 1.0.7
// 更新日期: 2025-11-30
// 作者: Sut
// 描述: 鎬ц兘鏁版嵁鐩稿叧妯″瀷瀹氫箟

/// CPU鎬ц兘鏁版嵁妯″瀷
class CpuPerformanceData {
  /// CPU浣跨敤鐜囩櫨鍒嗘瘮
  final double usage;
  /// 姣忎釜CPU鏍稿績鐨勪娇鐢ㄧ巼
  final List<double> coreUsages;
  /// CPU娓╁害锛堟憚姘忓害锛?  final double temperature;
  /// CPU棰戠巼锛圡Hz锛?  final int frequency;
  /// 绯荤粺鍚姩鏃堕棿
  final DateTime startTime;
  /// 閲囨牱鏃堕棿
  final DateTime timestamp;

  CpuPerformanceData({
    required this.usage,
    required this.coreUsages,
    required this.temperature,
    required this.frequency,
    required this.startTime,
    required this.timestamp,
  });
}

/// 鍐呭瓨鎬ц兘鏁版嵁妯″瀷
class MemoryPerformanceData {
  /// 鎬荤墿鐞嗗唴瀛橈紙瀛楄妭锛?  final int totalPhysical;
  /// 宸茬敤鐗╃悊鍐呭瓨锛堝瓧鑺傦級
  final int usedPhysical;
  /// 鍙敤鐗╃悊鍐呭瓨锛堝瓧鑺傦級
  final int availablePhysical;
  /// 鎬昏櫄鎷熷唴瀛橈紙瀛楄妭锛?  final int totalVirtual;
  /// 宸茬敤铏氭嫙鍐呭瓨锛堝瓧鑺傦級
  final int usedVirtual;
  /// 鍙敤铏氭嫙鍐呭瓨锛堝瓧鑺傦級
  final int availableVirtual;
  /// 鍐呭瓨浣跨敤鐜囩櫨鍒嗘瘮
  final double usage;
  /// 閲囨牱鏃堕棿
  final DateTime timestamp;

  MemoryPerformanceData({
    required this.totalPhysical,
    required this.usedPhysical,
    required this.availablePhysical,
    required this.totalVirtual,
    required this.usedVirtual,
    required this.availableVirtual,
    required this.usage,
    required this.timestamp,
  });
}

/// 纾佺洏鎬ц兘鏁版嵁妯″瀷
class DiskPerformanceData {
  /// 纾佺洏鐩樼
  final String driveLetter;
  /// 璇诲彇閫熷害锛堝瓧鑺?绉掞級
  final double readSpeed;
  /// 鍐欏叆閫熷害锛堝瓧鑺?绉掞級
  final double writeSpeed;
  /// IOPS锛堟瘡绉掕緭鍏ヨ緭鍑烘搷浣滄暟锛?  final int iops;
  /// 纾佺洏浣跨敤鐜囩櫨鍒嗘瘮
  final double utilization;
  /// 閲囨牱鏃堕棿
  final DateTime timestamp;

  DiskPerformanceData({
    required this.driveLetter,
    required this.readSpeed,
    required this.writeSpeed,
    required this.iops,
    required this.utilization,
    required this.timestamp,
  });
}

/// 缃戠粶鎬ц兘鏁版嵁妯″瀷
class NetworkPerformanceData {
  /// 缃戠粶鎺ュ彛鍚嶇О
  final String interfaceName;
  /// 涓嬭浇閫熷害锛堝瓧鑺?绉掞級
  final double downloadSpeed;
  /// 涓婁紶閫熷害锛堝瓧鑺?绉掞級
  final double uploadSpeed;
  /// 缃戠粶浣跨敤鐜囩櫨鍒嗘瘮
  final double utilization;
  /// 閲囨牱鏃堕棿
  final DateTime timestamp;

  NetworkPerformanceData({
    required this.interfaceName,
    required this.downloadSpeed,
    required this.uploadSpeed,
    required this.utilization,
    required this.timestamp,
  });
}

/// 绯荤粺鎬ц兘姒傝妯″瀷
class SystemPerformanceOverview {
  /// CPU鎬ц兘鏁版嵁
  final CpuPerformanceData cpu;
  /// 鍐呭瓨鎬ц兘鏁版嵁
  final MemoryPerformanceData memory;
  /// 纾佺洏鎬ц兘鏁版嵁鍒楄〃
  final List<DiskPerformanceData> disks;
  /// 缃戠粶鎬ц兘鏁版嵁鍒楄〃
  final List<NetworkPerformanceData> networks;
  /// 绯荤粺鍚姩鏃堕棿
  final DateTime startTime;
  /// 閲囨牱鏃堕棿
  final DateTime timestamp;

  SystemPerformanceOverview({
    required this.cpu,
    required this.memory,
    required this.disks,
    required this.networks,
    required this.startTime,
    required this.timestamp,
  });
}

/// 鎬ц兘鍘嗗彶鏁版嵁妯″瀷
class PerformanceHistoryData {
  /// 鍘嗗彶鏁版嵁绫诲瀷
  final PerformanceDataType type;
  /// 鍘嗗彶鏁版嵁鐐瑰垪琛?  final List<PerformanceDataPoint> dataPoints;
  /// 鏁版嵁閲囨牱闂撮殧锛堟绉掞級
  final int interval;
  /// 鏁版嵁鏃堕棿鑼冨洿
  final Duration timeRange;

  PerformanceHistoryData({
    required this.type,
    required this.dataPoints,
    required this.interval,
    required this.timeRange,
  });
}

/// 鎬ц兘鏁版嵁绫诲瀷鏋氫妇
enum PerformanceDataType {
  cpu,
  memory,
  diskRead,
  diskWrite,
  networkDownload,
  networkUpload,
}

/// 鎬ц兘鏁版嵁鐐规ā鍨?class PerformanceDataPoint {
  /// 鏁版嵁鍊?  final double value;
  /// 鏁版嵁鏃堕棿鎴?  final DateTime timestamp;

  PerformanceDataPoint({
    required this.value,
    required this.timestamp,
  });
}

/// 绯荤粺璐熻浇妯″瀷
class SystemLoad {
  /// 1鍒嗛挓璐熻浇骞冲潎鍊?  final double load1m;
  /// 5鍒嗛挓璐熻浇骞冲潎鍊?  final double load5m;
  /// 15鍒嗛挓璐熻浇骞冲潎鍊?  final double load15m;
  /// 閲囨牱鏃堕棿
  final DateTime timestamp;

  SystemLoad({
    required this.load1m,
    required this.load5m,
    required this.load15m,
    required this.timestamp,
  });
}

