// 鏂囦欢鍚? performance_data.dart
// 鐗堟湰: 1.0.8
// 鏇存柊鏃ユ湡: 2025-12-01
// 浣滆€? Sut
// 鎻忚堪: 鎬ц兘鏁版嵁鐩稿叧妯″瀷锛屽寘鎷珻PU銆佸唴瀛樸€佺鐩樺拰缃戠粶鎬ц兘鏁版嵁

// CPU鎬ц兘鏁版嵁妯″瀷
class CpuPerformanceData {
  // CPU浣跨敤鐜囩櫨鍒嗘瘮
  final double usage;
  // 鍚勪釜鏍稿績鐨勪娇鐢ㄧ巼
  final List<double> coreUsages;
  // CPU娓╁害锛堟憚姘忓害锛?
  final double temperature;
  // CPU棰戠巼锛圚z锛?
  final int frequency;
  // 鏁版嵁鏀堕泦寮€濮嬫椂闂?
  final DateTime startTime;
  // 鏁版嵁鏀堕泦鏃堕棿鎴?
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

// 鍐呭瓨鎬ц兘鏁版嵁妯″瀷
class MemoryPerformanceData {
  // 鎬荤墿鐞嗗唴瀛橈紙瀛楄妭锛?
  final int totalPhysical;
  // 宸蹭娇鐢ㄧ墿鐞嗗唴瀛橈紙瀛楄妭锛?
  final int usedPhysical;
  // 鍙敤鐗╃悊鍐呭瓨锛堝瓧鑺傦級
  final int availablePhysical;
  // 鎬昏櫄鎷熷唴瀛橈紙瀛楄妭锛?
  final int totalVirtual;
  // 宸蹭娇鐢ㄨ櫄鎷熷唴瀛橈紙瀛楄妭锛?
  final int usedVirtual;
  // 鍙敤铏氭嫙鍐呭瓨锛堝瓧鑺傦級
  final int availableVirtual;
  // 鍐呭瓨浣跨敤鐜囩櫨鍒嗘瘮
  final double usage;
  // 鏁版嵁鏀堕泦鏃堕棿鎴?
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

// 纾佺洏鎬ц兘鏁版嵁妯″瀷
class DiskPerformanceData {
  // 椹卞姩鍣ㄧ洏绗︼紙渚嬪锛欳:锛?
  final String driveLetter;
  // 纾佺洏璇诲彇閫熷害锛圡B/绉掞級
  final double readSpeed;
  // 纾佺洏鍐欏叆閫熷害锛圡B/绉掞級
  final double writeSpeed;
  // 姣忕杈撳叆杈撳嚭鎿嶄綔鏁?
  final int iops;
  // 纾佺洏浣跨敤鐜囩櫨鍒嗘瘮
  final double utilization;
  // 鏁版嵁鏀堕泦鏃堕棿鎴?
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

// 缃戠粶鎬ц兘鏁版嵁妯″瀷
class NetworkPerformanceData {
  // 缃戠粶鎺ュ彛鍚嶇О
  final String interfaceName;
  // 缃戠粶涓嬭浇閫熷害锛圡B/绉掞級
  final double downloadSpeed;
  // 缃戠粶涓婁紶閫熷害锛圡B/绉掞級
  final double uploadSpeed;
  // 缃戠粶浣跨敤鐜囩櫨鍒嗘瘮
  final double utilization;
  // 鏁版嵁鏀堕泦鏃堕棿鎴?
  final DateTime timestamp;

  NetworkPerformanceData({
    required this.interfaceName,
    required this.downloadSpeed,
    required this.uploadSpeed,
    required this.utilization,
    required this.timestamp,
  });
}

// 绯荤粺鎬ц兘姒傝妯″瀷
class SystemPerformanceOverview {
  // CPU鎬ц兘鏁版嵁
  final CpuPerformanceData cpu;
  // 鍐呭瓨鎬ц兘鏁版嵁
  final MemoryPerformanceData memory;
  // 纾佺洏鎬ц兘鏁版嵁鍒楄〃
  final List<DiskPerformanceData> disks;
  // 缃戠粶鎬ц兘鏁版嵁鍒楄〃
  final List<NetworkPerformanceData> networks;
  // 鏁版嵁鏀堕泦寮€濮嬫椂闂?
  final DateTime startTime;
  // 鏁版嵁鏀堕泦鏃堕棿鎴?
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

// 鎬ц兘鍘嗗彶鏁版嵁妯″瀷
class PerformanceHistoryData {
  // 鎬ц兘鏁版嵁绫诲瀷
  final PerformanceDataType type;
  // 鎬ц兘鏁版嵁鐐瑰垪琛?
  final List<PerformanceDataPoint> dataPoints;
  // 鏁版嵁鏀堕泦闂撮殧锛堢锛?
  final int interval;
  // 鍘嗗彶鏁版嵁鐨勬椂闂磋寖鍥?
  final Duration timeRange;

  PerformanceHistoryData({
    required this.type,
    required this.dataPoints,
    required this.interval,
    required this.timeRange,
  });
}

// 鎬ц兘鏁版嵁绫诲瀷鏋氫妇
enum PerformanceDataType {
  cpu, // CPU鎬ц兘
  memory, // 鍐呭瓨鎬ц兘
  diskRead, // 纾佺洏璇诲彇
  diskWrite, // 纾佺洏鍐欏叆
  networkDownload, // 缃戠粶涓嬭浇
  networkUpload, // 缃戠粶涓婁紶
  gpu, // GPU鎬ц兘
}

// GPU鎬ц兘鏁版嵁妯″瀷
class GpuPerformanceData {
  // GPU浣跨敤鐜囩櫨鍒嗘瘮
  final double usage;
  // GPU娓╁害锛堟憚姘忓害锛?
  final double temperature;
  // GPU棰戠巼锛圚z锛?
  final int frequency;
  // 鏄惧瓨鎬诲閲忥紙瀛楄妭锛?
  final int totalMemory;
  // 宸蹭娇鐢ㄦ樉瀛橈紙瀛楄妭锛?
  final int usedMemory;
  // 鍙敤鏄惧瓨锛堝瓧鑺傦級
  final int availableMemory;
  // 鏁版嵁鏀堕泦鏃堕棿鎴?
  final DateTime timestamp;

  GpuPerformanceData({
    required this.usage,
    required this.temperature,
    required this.frequency,
    required this.totalMemory,
    required this.usedMemory,
    required this.availableMemory,
    required this.timestamp,
  });
}

// 鎬ц兘鏁版嵁鐐规ā鍨?
class PerformanceDataPoint {
  // 鏁版嵁鍊?
  final double value;
  // 鏁版嵁鏃堕棿鎴?
  final DateTime timestamp;

  PerformanceDataPoint({
    required this.value,
    required this.timestamp,
  });
}

// 绯荤粺璐熻浇鏁版嵁妯″瀷
class SystemLoad {
  // 1鍒嗛挓绯荤粺骞冲潎璐熻浇
  final double load1m;
  // 5鍒嗛挓绯荤粺骞冲潎璐熻浇
  final double load5m;
  // 15鍒嗛挓绯荤粺骞冲潎璐熻浇
  final double load15m;
  // 鏁版嵁鏀堕泦鏃堕棿鎴?
  final DateTime timestamp;

  SystemLoad({
    required this.load1m,
    required this.load5m,
    required this.load15m,
    required this.timestamp,
  });
}

