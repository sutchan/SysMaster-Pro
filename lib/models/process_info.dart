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
  /// CPU使用率
  final double cpuUsage;
  /// 内存使用率
  final int memoryUsage;
  /// 进程状态
  final ProcessStatus status;
  /// 进程优先级
  final ProcessPriority priority;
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

/// 
enum ProcessStatus {
  running,    // 运行中
  suspended,  // 已暂停
  stopped,    // 已停止
  zombie,     // 僵尸进程
  unknown,    // 未知
}

/// 
enum ProcessPriority {
  realtime,   // 实时
  high,       // 高
  aboveNormal,// 高于正常
  normal,     // 正常
  belowNormal,// 低于正常
  low,        // 低
  idle,       // 空闲
}

/// 
class ProcessGroup {
  /// 进程组名称
  final String name;
  /// 进程数量
  final int processCount;
  /// CPU使用率
  final double cpuUsage;
  /// 内存使用率
  final int memoryUsage;
  /// 进程列表
  final List<ProcessInfo> processes;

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
  /// 运行中的进程数量
  final int runningProcesses;
  /// 总CPU使用率
  final double totalCpuUsage;
  /// 总内存使用率
  final int totalMemoryUsage;
  /// 可用内存
  final int availableMemory;
  /// 总内存
  final int totalMemory;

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

