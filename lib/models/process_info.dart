// 鏂囦欢鍚? process_info.dart
// 版本: 1.0.7
// 更新日期: 2025-11-30
// 作者: Sut
// 描述: 杩涚▼淇℃伅妯″瀷瀹氫箟

/// 杩涚▼淇℃伅妯″瀷
class ProcessInfo {
  /// 杩涚▼ID
  final int pid;
  /// 杩涚▼鍚嶇О
  final String name;
  /// 杩涚▼璺緞
  final String path;
  /// 杩涚▼鍗犵敤CPU鐧惧垎姣?  final double cpuUsage;
  /// 杩涚▼鍗犵敤鍐呭瓨澶у皬锛堝瓧鑺傦級
  final int memoryUsage;
  /// 杩涚▼鐘舵€?  final ProcessStatus status;
  /// 杩涚▼浼樺厛绾?  final ProcessPriority priority;
  /// 杩涚▼鍚姩鏃堕棿
  final DateTime startTime;
  /// 杩涚▼鐢ㄦ埛
  final String username;
  /// 杩涚▼描述
  final String description;

  ProcessInfo({
    required this.pid,
    required this.name,
    required this.path,
    required this.cpuUsage,
    required this.memoryUsage,
    required this.status,
    required this.priority,
    required this.startTime,
    required this.username,
    required this.description,
  });
}

/// 杩涚▼鐘舵€佹灇涓?enum ProcessStatus {
  running,    // 杩愯涓?  suspended,  // 鏆傚仠
  stopped,    // 宸插仠姝?  zombie,     // 鍍靛案杩涚▼
  unknown,    // 鏈煡
}

/// 杩涚▼浼樺厛绾ф灇涓?enum ProcessPriority {
  realtime,   // 瀹炴椂
  high,       // 楂?  aboveNormal,// 楂樹簬姝ｅ父
  normal,     // 姝ｅ父
  belowNormal,// 浣庝簬姝ｅ父
  low,        // 浣?  idle,       // 绌洪棽
}

/// 杩涚▼缁勬ā鍨?class ProcessGroup {
  /// 杩涚▼缁勫悕绉?  final String name;
  /// 杩涚▼缁勫唴鐨勮繘绋嬫暟閲?  final int processCount;
  /// 杩涚▼缁勫崰鐢–PU鐧惧垎姣?  final double cpuUsage;
  /// 杩涚▼缁勫崰鐢ㄥ唴瀛樺ぇ灏忥紙瀛楄妭锛?  final int memoryUsage;
  /// 杩涚▼缁勫唴鐨勮繘绋嬪垪琛?  final List<ProcessInfo> processes;

  ProcessGroup({
    required this.name,
    required this.processCount,
    required this.cpuUsage,
    required this.memoryUsage,
    required this.processes,
  });
}

/// 杩涚▼璧勬簮浣跨敤缁熻妯″瀷
class ProcessResourceStats {
  /// 鎬昏繘绋嬫暟
  final int totalProcesses;
  /// 杩愯涓殑杩涚▼鏁?  final int runningProcesses;
  /// 鎬籆PU浣跨敤鐜?  final double totalCpuUsage;
  /// 鎬诲唴瀛樹娇鐢ㄩ噺锛堝瓧鑺傦級
  final int totalMemoryUsage;
  /// 绯荤粺鍙敤鍐呭瓨锛堝瓧鑺傦級
  final int availableMemory;
  /// 绯荤粺鎬诲唴瀛橈紙瀛楄妭锛?  final int totalMemory;

  ProcessResourceStats({
    required this.totalProcesses,
    required this.runningProcesses,
    required this.totalCpuUsage,
    required this.totalMemoryUsage,
    required this.availableMemory,
    required this.totalMemory,
  });
}

/// 杩涚▼椋庨櫓璇勪及妯″瀷
class ProcessRiskAssessment {
  /// 椋庨櫓绛夌骇
  final String riskLevel;
  /// 椋庨櫓鍒嗘暟
  final int riskScore;
  /// 椋庨櫓描述
  final String description;
  /// 椋庨櫓鍥犵礌
  final List<String> riskFactors;
  /// 寤鸿
  final List<String> recommendations;

  ProcessRiskAssessment({
    required this.riskLevel,
    required this.riskScore,
    required this.description,
    required this.riskFactors,
    required this.recommendations,
  });
}

/// 璧勬簮浣跨敤鍒嗘瀽妯″瀷
class ResourceUsageAnalysis {
  /// CPU浣跨敤瓒嬪娍
  final List<double> cpuUsageTrend;
  /// 鍐呭瓨浣跨敤瓒嬪娍
  final List<int> memoryUsageTrend;
  /// 纾佺洏IO瓒嬪娍
  final List<int> diskIoTrend;
  /// 缃戠粶IO瓒嬪娍
  final List<int> networkIoTrend;
  /// 宄板€糃PU浣跨敤鐜?  final double peakCpuUsage;
  /// 宄板€煎唴瀛樹娇鐢ㄧ巼
  final int peakMemoryUsage;
  /// 骞冲潎CPU浣跨敤鐜?  final double averageCpuUsage;
  /// 骞冲潎鍐呭瓨浣跨敤鐜?  final int averageMemoryUsage;

  ResourceUsageAnalysis({
    required this.cpuUsageTrend,
    required this.memoryUsageTrend,
    required this.diskIoTrend,
    required this.networkIoTrend,
    required this.peakCpuUsage,
    required this.peakMemoryUsage,
    required this.averageCpuUsage,
    required this.averageMemoryUsage,
  });
}

/// 杩涚▼妯″潡妯″瀷
class ProcessModule {
  /// 妯″潡鍚嶇О
  final String name;
  /// 妯″潡璺緞
  final String path;
  /// 妯″潡澶у皬
  final int size;
  /// 妯″潡版本
  final String version;
  /// 妯″潡描述
  final String description;

  ProcessModule({
    required this.name,
    required this.path,
    required this.size,
    required this.version,
    required this.description,
  });
}

/// 渚濊禆鏍戦」妯″瀷
class DependencyTreeItem {
  /// 妯″潡
  final ProcessModule module;
  /// 瀛愪緷璧?  final List<DependencyTreeItem> children;

  DependencyTreeItem({
    required this.module,
    this.children = const [],
  });
}

/// 渚濊禆鍒嗘瀽妯″瀷
class DependencyAnalysis {
  /// 姝ｅ父渚濊禆
  final List<ProcessModule> normalDependencies;
  /// 缂哄け渚濊禆
  final List<ProcessModule> missingDependencies;
  /// 鍙枒渚濊禆
  final List<ProcessModule> suspiciousDependencies;
  /// 渚濊禆鏍?  final List<DependencyTreeItem> dependencyTree;

  DependencyAnalysis({
    required this.normalDependencies,
    required this.missingDependencies,
    required this.suspiciousDependencies,
    required this.dependencyTree,
  });
}

/// 杩涚▼璇︾粏淇℃伅妯″瀷
class ProcessDetail {
  /// 鍩烘湰淇℃伅
  final ProcessInfo basicInfo;
  /// 璇︾粏淇℃伅锛堥鐣欐墿灞曞瓧娈碉級
  final Map<String, dynamic> detailedInfo;

  ProcessDetail({
    required this.basicInfo,
    this.detailedInfo = const {},
  });
}

/// 杩涚▼鎶ュ憡妯″瀷
class ProcessReport {
  /// 鐢熸垚鏃堕棿
  final DateTime generatedAt;
  /// 杩涚▼鍩烘湰淇℃伅
  final ProcessInfo processInfo;
  /// 杩涚▼璇︾粏淇℃伅
  final ProcessDetail processDetail;
  /// 椋庨櫓璇勪及
  final ProcessRiskAssessment riskAssessment;
  /// 璧勬簮浣跨敤鍒嗘瀽
  final ResourceUsageAnalysis resourceUsage;
  /// 渚濊禆鍒嗘瀽
  final DependencyAnalysis dependencyAnalysis;

  ProcessReport({
    required this.generatedAt,
    required this.processInfo,
    required this.processDetail,
    required this.riskAssessment,
    required this.resourceUsage,
    required this.dependencyAnalysis,
  });
}

