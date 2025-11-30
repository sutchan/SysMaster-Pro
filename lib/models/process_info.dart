// ? process_info.dart
// : 1.0.7
// : 2025-11-30
// : Sut
// : 

/// 
class ProcessInfo {
  /// ID
  final int pid;
  /// 
  final String name;
  /// 
  final String path;
  /// CPU?  final double cpuUsage;
  /// 
  final int memoryUsage;
  /// ?  final ProcessStatus status;
  /// ?  final ProcessPriority priority;
  /// 
  final DateTime startTime;
  /// 
  final String username;
  /// 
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

/// ?enum ProcessStatus {
  running,    // ?  suspended,  // 
  stopped,    // ?  zombie,     // 
  unknown,    // 
}

/// ?enum ProcessPriority {
  realtime,   // 
  high,       // ?  aboveNormal,// 
  normal,     // 
  belowNormal,// 
  low,        // ?  idle,       // 
}

/// ?class ProcessGroup {
  /// ?  final String name;
  /// ?  final int processCount;
  /// PU?  final double cpuUsage;
  /// ?  final int memoryUsage;
  /// ?  final List<ProcessInfo> processes;

  ProcessGroup({
    required this.name,
    required this.processCount,
    required this.cpuUsage,
    required this.memoryUsage,
    required this.processes,
  });
}

/// 
class ProcessResourceStats {
  /// 
  final int totalProcesses;
  /// ?  final int runningProcesses;
  /// PU?  final double totalCpuUsage;
  /// 
  final int totalMemoryUsage;
  /// 
  final int availableMemory;
  /// ?  final int totalMemory;

  ProcessResourceStats({
    required this.totalProcesses,
    required this.runningProcesses,
    required this.totalCpuUsage,
    required this.totalMemoryUsage,
    required this.availableMemory,
    required this.totalMemory,
  });
}

/// 
class ProcessRiskAssessment {
  /// 
  final String riskLevel;
  /// 
  final int riskScore;
  /// 
  final String description;
  /// 
  final List<String> riskFactors;
  /// 
  final List<String> recommendations;

  ProcessRiskAssessment({
    required this.riskLevel,
    required this.riskScore,
    required this.description,
    required this.riskFactors,
    required this.recommendations,
  });
}

/// 
class ResourceUsageAnalysis {
  /// CPU
  final List<double> cpuUsageTrend;
  /// 
  final List<int> memoryUsageTrend;
  /// IO
  final List<int> diskIoTrend;
  /// IO
  final List<int> networkIoTrend;
  /// PU?  final double peakCpuUsage;
  /// 
  final int peakMemoryUsage;
  /// CPU?  final double averageCpuUsage;
  /// ?  final int averageMemoryUsage;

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

/// 
class ProcessModule {
  /// 
  final String name;
  /// 
  final String path;
  /// 
  final int size;
  /// 
  final String version;
  /// 
  final String description;

  ProcessModule({
    required this.name,
    required this.path,
    required this.size,
    required this.version,
    required this.description,
  });
}

/// 
class DependencyTreeItem {
  /// 
  final ProcessModule module;
  /// ?  final List<DependencyTreeItem> children;

  DependencyTreeItem({
    required this.module,
    this.children = const [],
  });
}

/// 
class DependencyAnalysis {
  /// 
  final List<ProcessModule> normalDependencies;
  /// 
  final List<ProcessModule> missingDependencies;
  /// 
  final List<ProcessModule> suspiciousDependencies;
  /// ?  final List<DependencyTreeItem> dependencyTree;

  DependencyAnalysis({
    required this.normalDependencies,
    required this.missingDependencies,
    required this.suspiciousDependencies,
    required this.dependencyTree,
  });
}

/// 
class ProcessDetail {
  /// 
  final ProcessInfo basicInfo;
  /// 
  final Map<String, dynamic> detailedInfo;

  ProcessDetail({
    required this.basicInfo,
    this.detailedInfo = const {},
  });
}

/// 
class ProcessReport {
  /// 
  final DateTime generatedAt;
  /// 
  final ProcessInfo processInfo;
  /// 
  final ProcessDetail processDetail;
  /// 
  final ProcessRiskAssessment riskAssessment;
  /// 
  final ResourceUsageAnalysis resourceUsage;
  /// 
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

