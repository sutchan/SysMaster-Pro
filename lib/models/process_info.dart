// 文件名: process_info.dart
// 版本: 1.0.7
// 更新日期: 2025-11-30
// 作者: Sut
// 描述: 进程信息模型定义

/// 进程信息模型
class ProcessInfo {
  /// 进程ID
  final int pid;
  /// 进程名称
  final String name;
  /// 进程路径
  final String path;
  /// 进程占用CPU百分比
  final double cpuUsage;
  /// 进程占用内存大小（字节）
  final int memoryUsage;
  /// 进程状态
  final ProcessStatus status;
  /// 进程优先级
  final ProcessPriority priority;
  /// 进程启动时间
  final DateTime startTime;
  /// 进程用户
  final String username;
  /// 进程描述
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

/// 进程状态枚举
enum ProcessStatus {
  running,    // 运行中
  suspended,  // 暂停
  stopped,    // 已停止
  zombie,     // 僵尸进程
  unknown,    // 未知
}

/// 进程优先级枚举
enum ProcessPriority {
  realtime,   // 实时
  high,       // 高
  aboveNormal,// 高于正常
  normal,     // 正常
  belowNormal,// 低于正常
  low,        // 低
  idle,       // 空闲
}

/// 进程组模型
class ProcessGroup {
  /// 进程组名称
  final String name;
  /// 进程组内的进程数量
  final int processCount;
  /// 进程组占用CPU百分比
  final double cpuUsage;
  /// 进程组占用内存大小（字节）
  final int memoryUsage;
  /// 进程组内的进程列表
  final List<ProcessInfo> processes;

  ProcessGroup({
    required this.name,
    required this.processCount,
    required this.cpuUsage,
    required this.memoryUsage,
    required this.processes,
  });
}

/// 进程资源使用统计模型
class ProcessResourceStats {
  /// 总进程数
  final int totalProcesses;
  /// 运行中的进程数
  final int runningProcesses;
  /// 总CPU使用率
  final double totalCpuUsage;
  /// 总内存使用量（字节）
  final int totalMemoryUsage;
  /// 系统可用内存（字节）
  final int availableMemory;
  /// 系统总内存（字节）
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

/// 进程风险评估模型
class ProcessRiskAssessment {
  /// 风险等级
  final String riskLevel;
  /// 风险分数
  final int riskScore;
  /// 风险描述
  final String description;
  /// 风险因素
  final List<String> riskFactors;
  /// 建议
  final List<String> recommendations;

  ProcessRiskAssessment({
    required this.riskLevel,
    required this.riskScore,
    required this.description,
    required this.riskFactors,
    required this.recommendations,
  });
}

/// 资源使用分析模型
class ResourceUsageAnalysis {
  /// CPU使用趋势
  final List<double> cpuUsageTrend;
  /// 内存使用趋势
  final List<int> memoryUsageTrend;
  /// 磁盘IO趋势
  final List<int> diskIoTrend;
  /// 网络IO趋势
  final List<int> networkIoTrend;
  /// 峰值CPU使用率
  final double peakCpuUsage;
  /// 峰值内存使用率
  final int peakMemoryUsage;
  /// 平均CPU使用率
  final double averageCpuUsage;
  /// 平均内存使用率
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

/// 进程模块模型
class ProcessModule {
  /// 模块名称
  final String name;
  /// 模块路径
  final String path;
  /// 模块大小
  final int size;
  /// 模块版本
  final String version;
  /// 模块描述
  final String description;

  ProcessModule({
    required this.name,
    required this.path,
    required this.size,
    required this.version,
    required this.description,
  });
}

/// 依赖树项模型
class DependencyTreeItem {
  /// 模块
  final ProcessModule module;
  /// 子依赖
  final List<DependencyTreeItem> children;

  DependencyTreeItem({
    required this.module,
    this.children = const [],
  });
}

/// 依赖分析模型
class DependencyAnalysis {
  /// 正常依赖
  final List<ProcessModule> normalDependencies;
  /// 缺失依赖
  final List<ProcessModule> missingDependencies;
  /// 可疑依赖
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

/// 进程详细信息模型
class ProcessDetail {
  /// 基本信息
  final ProcessInfo basicInfo;
  /// 详细信息（预留扩展字段）
  final Map<String, dynamic> detailedInfo;

  ProcessDetail({
    required this.basicInfo,
    this.detailedInfo = const {},
  });
}

/// 进程报告模型
class ProcessReport {
  /// 生成时间
  final DateTime generatedAt;
  /// 进程基本信息
  final ProcessInfo processInfo;
  /// 进程详细信息
  final ProcessDetail processDetail;
  /// 风险评估
  final ProcessRiskAssessment riskAssessment;
  /// 资源使用分析
  final ResourceUsageAnalysis resourceUsage;
  /// 依赖分析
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
