/// 文件名: process_info.dart

/// 版本: 1.0.8

/// 更新日期: 2025-12-01

/// 作者: Sut

/// 描述: SysMaster-Pro 模块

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

  running, // 运行中

  suspended, // 已暂停

  stopped, // 已停止

  zombie, // 僵尸进程

  unknown, // 未知

}

///

enum ProcessPriority {

  realtime, // 实时

  high, // 高

  aboveNormal, // 高于正常

  normal, // 正常

  belowNormal, // 低于正常

  low, // 低

  idle, // 空闲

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

  /// CPU峰值使用率

  final double peakCpuUsage;

  /// 内存峰值使用率

  final int peakMemoryUsage;

  /// CPU平均使用率

  final double averageCpuUsage;

  /// 内存平均使用率

  final int averageMemoryUsage;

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

  /// 模块信息

  final ProcessModule module;

  /// 子依赖项

  final List<DependencyTreeItem> children;

  DependencyTreeItem({

    required this.module,

    this.children = const [],

  });

}

///

class DependencyAnalysis {

  /// 正常依赖项

  final List<ProcessModule> normalDependencies;

  /// 缺失依赖项

  final List<ProcessModule> missingDependencies;

  /// 可疑依赖项

  final List<ProcessModule> suspiciousDependencies;

  /// 依赖树

  final List<DependencyTreeItem> dependencyTree;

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
