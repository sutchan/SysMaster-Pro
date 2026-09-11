// 进程排序类型枚举
import 'package:sysmaster_pro/utils/value_equality.dart';

enum ProcessSortType {
  name,
  pid,
  cpuUsage,
  memoryUsage,
  priority,
  status,
  startTime,
  username,
}

// 进程优先级枚举
enum ProcessPriority { idle, belowNormal, normal, aboveNormal, high, realTime }

// 进程状态枚举
enum ProcessStatus { running, suspended, notResponding, terminated }

// 进程基本信息类
class ProcessInfo with ValueEquality {
  // 进程ID
  final int pid;
  // 进程名称
  final String name;
  // 进程路径
  final String path;
  // CPU使用率
  final double cpuUsage;
  // 内存使用率
  final int memoryUsage;
  // 进程优先级
  final ProcessPriority priority;
  // 进程状态
  final ProcessStatus status;
  // 启动时间
  final DateTime startTime;
  // 用户名
  final String username;
  // 进程描述
  final String description;

  // 构造函数
  const ProcessInfo({
    required this.pid,
    required this.name,
    required this.path,
    required this.cpuUsage,
    required this.memoryUsage,
    required this.priority,
    required this.status,
    required this.startTime,
    required this.username,
    required this.description,
  });

  @override
  List<Object?> get props => [
    pid,
    name,
    path,
    cpuUsage,
    memoryUsage,
    priority,
    status,
    startTime,
    username,
    description,
  ];

  // 从JSON创建ProcessInfo实例
  factory ProcessInfo.fromJson(Map<String, dynamic> json) {
    return ProcessInfo(
      pid: json['pid'] as int,
      name: json['name'] as String,
      path: json['path'] as String,
      cpuUsage: json['cpuUsage'] as double,
      memoryUsage: json['memoryUsage'] as int,
      priority: ProcessPriority.values[json['priority'] as int],
      status: ProcessStatus.values[json['status'] as int],
      startTime: DateTime.parse(json['startTime'] as String),
      username: json['username'] as String,
      description: json['description'] as String,
    );
  }

  // 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'pid': pid,
      'name': name,
      'path': path,
      'cpuUsage': cpuUsage,
      'memoryUsage': memoryUsage,
      'priority': priority.index,
      'status': status.index,
      'startTime': startTime.toIso8601String(),
      'username': username,
      'description': description,
    };
  }
}

// 进程资源统计类
class ProcessResourceStats with ValueEquality {
  // 总进程数
  final int totalProcesses;
  // 运行中进程数
  final int runningProcesses;
  // 总CPU使用率
  final double totalCpuUsage;
  // 总内存使用量
  final int totalMemoryUsage;
  // 可用内存
  final int availableMemory;
  // 总内存
  final int totalMemory;

  // 构造函数
  const ProcessResourceStats({
    required this.totalProcesses,
    required this.runningProcesses,
    required this.totalCpuUsage,
    required this.totalMemoryUsage,
    required this.availableMemory,
    required this.totalMemory,
  });

  @override
  List<Object?> get props => [
    totalProcesses,
    runningProcesses,
    totalCpuUsage,
    totalMemoryUsage,
    availableMemory,
    totalMemory,
  ];

  // 从JSON创建ProcessResourceStats实例
  factory ProcessResourceStats.fromJson(Map<String, dynamic> json) {
    return ProcessResourceStats(
      totalProcesses: json['totalProcesses'] as int,
      runningProcesses: json['runningProcesses'] as int,
      totalCpuUsage: json['totalCpuUsage'] as double,
      totalMemoryUsage: json['totalMemoryUsage'] as int,
      availableMemory: json['availableMemory'] as int,
      totalMemory: json['totalMemory'] as int,
    );
  }

  // 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'totalProcesses': totalProcesses,
      'runningProcesses': runningProcesses,
      'totalCpuUsage': totalCpuUsage,
      'totalMemoryUsage': totalMemoryUsage,
      'availableMemory': availableMemory,
      'totalMemory': totalMemory,
    };
  }
}

// 进程风险等级（进程风险分析 Requirement）
enum RiskLevel { low, medium, high, critical }

// 进程依赖项（DLL / 子进程等）
class ProcessDependency with ValueEquality {
  final String name;
  final String path;
  final bool isSigned;

  const ProcessDependency({
    required this.name,
    required this.path,
    required this.isSigned,
  });

  @override
  List<Object?> get props => [name, path, isSigned];

  factory ProcessDependency.fromJson(Map<String, dynamic> json) {
    return ProcessDependency(
      name: json['name'] as String,
      path: json['path'] as String,
      isSigned: json['isSigned'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'path': path, 'isSigned': isSigned};
  }
}

// 进程风险评估结果（ProcessAnalyzerService.assessProcessRisk 返回）
class ProcessRiskAssessment with ValueEquality {
  final RiskLevel riskLevel;
  final double score; // 0-100，越高风险越大
  final List<String> factors; // 触发风险的因素说明
  final String recommendation; // 处置建议（影响结束确认文案）

  const ProcessRiskAssessment({
    required this.riskLevel,
    required this.score,
    required this.factors,
    required this.recommendation,
  });

  @override
  List<Object?> get props => [riskLevel, score, factors, recommendation];

  factory ProcessRiskAssessment.fromJson(Map<String, dynamic> json) {
    return ProcessRiskAssessment(
      riskLevel: RiskLevel.values[json['riskLevel'] as int],
      score: json['score'] as double,
      factors: List<String>.from(json['factors'] as List),
      recommendation: json['recommendation'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'riskLevel': riskLevel.index,
      'score': score,
      'factors': factors,
      'recommendation': recommendation,
    };
  }
}

// 进程详细信息类
class ProcessDetail with ValueEquality {
  // 基本信息
  final ProcessInfo basicInfo;
  // 详细信息
  final Map<String, dynamic> detailedInfo;
  // 风险评估（进程风险分析 Requirement，可为空直到分析完成）
  final ProcessRiskAssessment? riskAssessment;
  // 依赖项列表（进程风险分析 Requirement）
  final List<ProcessDependency>? dependencies;

  // 构造函数
  const ProcessDetail({
    required this.basicInfo,
    required this.detailedInfo,
    this.riskAssessment,
    this.dependencies,
  });

  @override
  List<Object?> get props => [
    basicInfo,
    detailedInfo,
    riskAssessment,
    dependencies,
  ];

  // 从JSON创建ProcessDetail实例
  factory ProcessDetail.fromJson(Map<String, dynamic> json) {
    return ProcessDetail(
      basicInfo: ProcessInfo.fromJson(
        json['basicInfo'] as Map<String, dynamic>,
      ),
      detailedInfo: json['detailedInfo'] as Map<String, dynamic>,
      riskAssessment: json['riskAssessment'] == null
          ? null
          : ProcessRiskAssessment.fromJson(
              json['riskAssessment'] as Map<String, dynamic>,
            ),
      dependencies: (json['dependencies'] as List?)
          ?.map((e) => ProcessDependency.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  // 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'basicInfo': basicInfo.toJson(),
      'detailedInfo': detailedInfo,
      'riskAssessment': riskAssessment?.toJson(),
      'dependencies': dependencies?.map((d) => d.toJson()).toList(),
    };
  }
}
