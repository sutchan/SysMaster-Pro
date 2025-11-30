// 文件名: process_info.dart
// 版本号: 1.0.6
// 更新日期: 2025-11-30
// 作者: Sut
// 描述: 进程管理模块数据模型

/// 进程基本信息
class ProcessInfo {
  /// 进程ID
  final int pid;
  
  /// 父进程ID
  final int parentPid;
  
  /// 进程名称
  final String name;
  
  /// 进程路径
  final String path;
  
  /// CPU使用率（百分比）
  final double cpuUsage;
  
  /// 内存使用量（字节）
  final int memoryUsage;
  
  /// 进程优先级
  final ProcessPriority priority;
  
  /// 进程状态
  final String status;
  
  /// 进程创建时间
  final DateTime startTime;
  
  /// 进程所有者
  final String owner;
  
  /// 进程描述
  final String description;

  const ProcessInfo({
    required this.pid,
    required this.parentPid,
    required this.name,
    required this.path,
    required this.cpuUsage,
    required this.memoryUsage,
    required this.priority,
    required this.status,
    required this.startTime,
    required this.owner,
    required this.description,
  });
}

/// 进程优先级枚举
enum ProcessPriority {
  /// 实时优先级
  realtime,
  
  /// 高优先级
  high,
  
  /// 高于正常
  aboveNormal,
  
  /// 正常优先级
  normal,
  
  /// 低于正常
  belowNormal,
  
  /// 空闲优先级
  idle,
}

/// 进程详细信息
class ProcessDetail {
  /// 基本进程信息
  final ProcessInfo basicInfo;
  
  /// 线程数
  final int threadCount;
  
  /// 句柄数
  final int handleCount;
  
  /// 模块数
  final int moduleCount;
  
  /// 已加载的模块列表
  final List<ProcessModule> modules;
  
  /// 网络连接列表
  final List<NetworkConnection> networkConnections;
  
  /// 环境变量
  final Map<String, String> environmentVariables;
  
  /// 命令行参数
  final String commandLine;
  
  /// 工作目录
  final String workingDirectory;
  
  /// 进程架构（x86/x64）
  final String architecture;

  const ProcessDetail({
    required this.basicInfo,
    required this.threadCount,
    required this.handleCount,
    required this.moduleCount,
    required this.modules,
    required this.networkConnections,
    required this.environmentVariables,
    required this.commandLine,
    required this.workingDirectory,
    required this.architecture,
  });
}

/// 进程模块信息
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

  const ProcessModule({
    required this.name,
    required this.path,
    required this.size,
    required this.version,
    required this.description,
  });
}

/// 网络连接信息
class NetworkConnection {
  /// 本地IP地址
  final String localIp;
  
  /// 本地端口
  final int localPort;
  
  /// 远程IP地址
  final String remoteIp;
  
  /// 远程端口
  final int remotePort;
  
  /// 连接状态
  final String state;
  
  /// 协议类型（TCP/UDP）
  final String protocol;

  const NetworkConnection({
    required this.localIp,
    required this.localPort,
    required this.remoteIp,
    required this.remotePort,
    required this.state,
    required this.protocol,
  });
}

/// 进程树节点
class ProcessTreeItem {
  /// 进程信息
  final ProcessInfo process;
  
  /// 子进程列表
  final List<ProcessTreeItem> children;

  const ProcessTreeItem({
    required this.process,
    this.children = const [],
  });
}

/// 进程风险评估
class ProcessRiskAssessment {
  /// 风险等级（低/中/高）
  final String riskLevel;
  
  /// 风险分数（0-100）
  final int riskScore;
  
  /// 风险描述
  final String description;
  
  /// 风险因素列表
  final List<String> riskFactors;
  
  /// 建议操作
  final List<String> recommendations;

  const ProcessRiskAssessment({
    required this.riskLevel,
    required this.riskScore,
    required this.description,
    required this.riskFactors,
    required this.recommendations,
  });
}

/// 资源使用分析
class ResourceUsageAnalysis {
  /// CPU使用趋势（最近5分钟）
  final List<double> cpuUsageTrend;
  
  /// 内存使用趋势（最近5分钟）
  final List<int> memoryUsageTrend;
  
  /// 磁盘I/O趋势（最近5分钟）
  final List<int> diskIoTrend;
  
  /// 网络I/O趋势（最近5分钟）
  final List<int> networkIoTrend;
  
  /// 峰值CPU使用率
  final double peakCpuUsage;
  
  /// 峰值内存使用量
  final int peakMemoryUsage;
  
  /// 平均CPU使用率
  final double averageCpuUsage;
  
  /// 平均内存使用量
  final int averageMemoryUsage;

  const ResourceUsageAnalysis({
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

/// 依赖分析
class DependencyAnalysis {
  /// 正常依赖模块列表
  final List<ProcessModule> normalDependencies;
  
  /// 缺失依赖模块列表
  final List<String> missingDependencies;
  
  /// 可疑依赖模块列表
  final List<ProcessModule> suspiciousDependencies;
  
  /// 依赖树
  final List<DependencyTreeItem> dependencyTree;

  const DependencyAnalysis({
    required this.normalDependencies,
    required this.missingDependencies,
    required this.suspiciousDependencies,
    required this.dependencyTree,
  });
}

/// 依赖树节点
class DependencyTreeItem {
  /// 模块信息
  final ProcessModule module;
  
  /// 子依赖列表
  final List<DependencyTreeItem> children;

  const DependencyTreeItem({
    required this.module,
    this.children = const [],
  });
}

/// 进程报告
class ProcessReport {
  /// 报告生成时间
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

  const ProcessReport({
    required this.generatedAt,
    required this.processInfo,
    required this.processDetail,
    required this.riskAssessment,
    required this.resourceUsage,
    required this.dependencyAnalysis,
  });
}
