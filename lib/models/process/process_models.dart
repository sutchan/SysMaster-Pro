// lib/modules/process_models.dart v1.0.14
// 进程管理相关数据模型

// 进程优先级枚举
enum ProcessPriority {
  idle,
  belowNormal,
  normal,
  aboveNormal,
  high,
  realTime,
}

// 进程信息类型
class ProcessInfo {
  final int pid;
  final String name;
  final String path;
  final int parentPid;
  final ProcessPriority priority;
  final double cpuUsage;
  final int memoryUsage;
  final int threadCount;
  final DateTime startTime;
  final String status;

  ProcessInfo({
    required this.pid,
    required this.name,
    required this.path,
    required this.parentPid,
    required this.priority,
    required this.cpuUsage,
    required this.memoryUsage,
    required this.threadCount,
    required this.startTime,
    required this.status,
  });

  factory ProcessInfo.fromMap(Map<String, dynamic> map) {
    return ProcessInfo(
      pid: map['pid'] as int,
      name: map['name'] as String,
      path: map['path'] as String,
      parentPid: map['parentPid'] as int,
      priority: ProcessPriority.values[map['priority'] as int],
      cpuUsage: map['cpuUsage'] as double,
      memoryUsage: map['memoryUsage'] as int,
      threadCount: map['threadCount'] as int,
      startTime: DateTime.fromMillisecondsSinceEpoch(map['startTime'] as int),
      status: map['status'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'pid': pid,
      'name': name,
      'path': path,
      'parentPid': parentPid,
      'priority': priority.index,
      'cpuUsage': cpuUsage,
      'memoryUsage': memoryUsage,
      'threadCount': threadCount,
      'startTime': startTime.millisecondsSinceEpoch,
      'status': status,
    };
  }
}

// 进程详细信息类型
class ProcessDetail extends ProcessInfo {
  final List<String> modules;
  final List<NetworkConnection> networkConnections;
  final Map<String, String> environmentVariables;
  final MemoryMap memoryMap;
  final List<ProcessThread> threads;

  ProcessDetail({
    required super.pid,
    required super.name,
    required super.path,
    required super.parentPid,
    required super.priority,
    required super.cpuUsage,
    required super.memoryUsage,
    required super.threadCount,
    required super.startTime,
    required super.status,
    required this.modules,
    required this.networkConnections,
    required this.environmentVariables,
    required this.memoryMap,
    required this.threads,
  });

  factory ProcessDetail.fromMap(Map<String, dynamic> map) {
    return ProcessDetail(
      pid: map['pid'] as int,
      name: map['name'] as String,
      path: map['path'] as String,
      parentPid: map['parentPid'] as int,
      priority: ProcessPriority.values[map['priority'] as int],
      cpuUsage: map['cpuUsage'] as double,
      memoryUsage: map['memoryUsage'] as int,
      threadCount: map['threadCount'] as int,
      startTime: DateTime.fromMillisecondsSinceEpoch(map['startTime'] as int),
      status: map['status'] as String,
      modules: List<String>.from(map['modules'] as List),
      networkConnections: (map['networkConnections'] as List)
          .map((e) => NetworkConnection.fromMap(e as Map<String, dynamic>))
          .toList(),
      environmentVariables:
          Map<String, String>.from(map['environmentVariables'] as Map),
      memoryMap: MemoryMap.fromMap(map['memoryMap'] as Map<String, dynamic>),
      threads: (map['threads'] as List)
          .map((e) => ProcessThread.fromMap(e as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      ...super.toMap(),
      'modules': modules,
      'networkConnections': networkConnections.map((e) => e.toMap()).toList(),
      'environmentVariables': environmentVariables,
      'memoryMap': memoryMap.toMap(),
      'threads': threads.map((e) => e.toMap()).toList(),
    };
  }
}

// 进程线程类型
class ProcessThread {
  final int threadId;
  final String status;
  final double cpuUsage;
  final int startTime;

  ProcessThread({
    required this.threadId,
    required this.status,
    required this.cpuUsage,
    required this.startTime,
  });

  factory ProcessThread.fromMap(Map<String, dynamic> map) {
    return ProcessThread(
      threadId: map['threadId'] as int,
      status: map['status'] as String,
      cpuUsage: map['cpuUsage'] as double,
      startTime: map['startTime'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'threadId': threadId,
      'status': status,
      'cpuUsage': cpuUsage,
      'startTime': startTime,
    };
  }
}

// 网络连接类型
class NetworkConnection {
  final String localAddress;
  final int localPort;
  final String remoteAddress;
  final int remotePort;
  final String protocol;
  final String status;

  NetworkConnection({
    required this.localAddress,
    required this.localPort,
    required this.remoteAddress,
    required this.remotePort,
    required this.protocol,
    required this.status,
  });

  factory NetworkConnection.fromMap(Map<String, dynamic> map) {
    return NetworkConnection(
      localAddress: map['localAddress'] as String,
      localPort: map['localPort'] as int,
      remoteAddress: map['remoteAddress'] as String,
      remotePort: map['remotePort'] as int,
      protocol: map['protocol'] as String,
      status: map['status'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'localAddress': localAddress,
      'localPort': localPort,
      'remoteAddress': remoteAddress,
      'remotePort': remotePort,
      'protocol': protocol,
      'status': status,
    };
  }
}

// 内存映射类型
class MemoryMap {
  final int totalSize;
  final int allocatedSize;
  final int freeSize;
  final List<MemoryRegion> regions;

  MemoryMap({
    required this.totalSize,
    required this.allocatedSize,
    required this.freeSize,
    required this.regions,
  });

  factory MemoryMap.fromMap(Map<String, dynamic> map) {
    return MemoryMap(
      totalSize: map['totalSize'] as int,
      allocatedSize: map['allocatedSize'] as int,
      freeSize: map['freeSize'] as int,
      regions: (map['regions'] as List)
          .map((e) => MemoryRegion.fromMap(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'totalSize': totalSize,
      'allocatedSize': allocatedSize,
      'freeSize': freeSize,
      'regions': regions.map((e) => e.toMap()).toList(),
    };
  }
}

// 内存区域类型
class MemoryRegion {
  final String addressRange;
  final int size;
  final String state;
  final String protection;
  final String type;
  final String moduleName;

  MemoryRegion({
    required this.addressRange,
    required this.size,
    required this.state,
    required this.protection,
    required this.type,
    required this.moduleName,
  });

  factory MemoryRegion.fromMap(Map<String, dynamic> map) {
    return MemoryRegion(
      addressRange: map['addressRange'] as String,
      size: map['size'] as int,
      state: map['state'] as String,
      protection: map['protection'] as String,
      type: map['type'] as String,
      moduleName: map['moduleName'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'addressRange': addressRange,
      'size': size,
      'state': state,
      'protection': protection,
      'type': type,
      'moduleName': moduleName,
    };
  }
}

// 进程树项类型
class ProcessTreeItem {
  final ProcessInfo process;
  final List<ProcessTreeItem> children;

  ProcessTreeItem({
    required this.process,
    required this.children,
  });

  factory ProcessTreeItem.fromMap(Map<String, dynamic> map) {
    return ProcessTreeItem(
      process: ProcessInfo.fromMap(map['process'] as Map<String, dynamic>),
      children: (map['children'] as List)
          .map((e) => ProcessTreeItem.fromMap(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'process': process.toMap(),
      'children': children.map((e) => e.toMap()).toList(),
    };
  }
}

// 风险等级枚举
enum RiskLevel {
  low,
  medium,
  high,
  critical,
}

// 进程风险评估结果
class ProcessRiskAssessment {
  final int pid;
  final String processName;
  final double riskScore;
  final RiskLevel riskLevel;
  final List<RiskFactor> riskFactors;
  final List<SecurityCheck> securityChecks;
  final List<String> recommendations;

  ProcessRiskAssessment({
    required this.pid,
    required this.processName,
    required this.riskScore,
    required this.riskLevel,
    required this.riskFactors,
    required this.securityChecks,
    required this.recommendations,
  });

  factory ProcessRiskAssessment.fromMap(Map<String, dynamic> map) {
    return ProcessRiskAssessment(
      pid: map['pid'] as int,
      processName: map['processName'] as String,
      riskScore: (map['riskScore'] as num).toDouble(),
      riskLevel: RiskLevel.values[map['riskLevel'] as int],
      riskFactors: (map['riskFactors'] as List)
          .map((e) => RiskFactor.fromMap(e as Map<String, dynamic>))
          .toList(),
      securityChecks: (map['securityChecks'] as List)
          .map((e) => SecurityCheck.fromMap(e as Map<String, dynamic>))
          .toList(),
      recommendations: List<String>.from(map['recommendations'] as List),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'pid': pid,
      'processName': processName,
      'riskScore': riskScore,
      'riskLevel': riskLevel.index,
      'riskFactors': riskFactors.map((e) => e.toMap()).toList(),
      'securityChecks': securityChecks.map((e) => e.toMap()).toList(),
      'recommendations': recommendations,
    };
  }
}

// 风险因素
class RiskFactor {
  final String type;
  final String description;
  final RiskLevel severity;

  RiskFactor({
    required this.type,
    required this.description,
    required this.severity,
  });

  factory RiskFactor.fromMap(Map<String, dynamic> map) {
    return RiskFactor(
      type: map['type'] as String,
      description: map['description'] as String,
      severity: RiskLevel.values[map['severity'] as int],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'description': description,
      'severity': severity.index,
    };
  }
}

// 安全检查
class SecurityCheck {
  final String name;
  final bool passed;
  final String details;

  SecurityCheck({
    required this.name,
    required this.passed,
    required this.details,
  });

  factory SecurityCheck.fromMap(Map<String, dynamic> map) {
    return SecurityCheck(
      name: map['name'] as String,
      passed: map['passed'] as bool,
      details: map['details'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'passed': passed,
      'details': details,
    };
  }
}

// 资源使用分析结果
class ResourceUsageAnalysis {
  final int pid;
  final String processName;
  final double cpuUsage;
  final int memoryUsage;
  final int diskUsage;
  final int networkUsage;
  final int threadCount;
  final int handleCount;
  final Map<String, int> ioCounters;
  final int cpuCores;
  final Map<String, dynamic> memoryInfo;
  final List<String> recommendations;

  ResourceUsageAnalysis({
    required this.pid,
    required this.processName,
    required this.cpuUsage,
    required this.memoryUsage,
    required this.diskUsage,
    required this.networkUsage,
    required this.threadCount,
    required this.handleCount,
    required this.ioCounters,
    required this.cpuCores,
    required this.memoryInfo,
    required this.recommendations,
  });

  factory ResourceUsageAnalysis.fromMap(Map<String, dynamic> map) {
    return ResourceUsageAnalysis(
      pid: map['pid'] as int,
      processName: map['processName'] as String,
      cpuUsage: (map['cpuUsage'] as num).toDouble(),
      memoryUsage: map['memoryUsage'] as int,
      diskUsage: map['diskUsage'] as int,
      networkUsage: map['networkUsage'] as int,
      threadCount: map['threadCount'] as int,
      handleCount: map['handleCount'] as int,
      ioCounters: Map<String, int>.from(map['ioCounters'] as Map),
      cpuCores: map['cpuCores'] as int,
      memoryInfo: Map<String, dynamic>.from(map['memoryInfo'] as Map),
      recommendations: List<String>.from(map['recommendations'] as List),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'pid': pid,
      'processName': processName,
      'cpuUsage': cpuUsage,
      'memoryUsage': memoryUsage,
      'diskUsage': diskUsage,
      'networkUsage': networkUsage,
      'threadCount': threadCount,
      'handleCount': handleCount,
      'ioCounters': ioCounters,
      'cpuCores': cpuCores,
      'memoryInfo': memoryInfo,
      'recommendations': recommendations,
    };
  }
}

// 依赖模块类型
class DependencyModule {
  final String name;
  final String path;
  final String version;
  final String company;
  final String description;
  final bool isSystemModule;
  final bool isSigned;

  DependencyModule({
    required this.name,
    required this.path,
    required this.version,
    required this.company,
    required this.description,
    required this.isSystemModule,
    required this.isSigned,
  });

  factory DependencyModule.fromMap(Map<String, dynamic> map) {
    return DependencyModule(
      name: map['name'] as String,
      path: map['path'] as String,
      version: map['version'] as String,
      company: map['company'] as String,
      description: map['description'] as String,
      isSystemModule: map['isSystemModule'] as bool,
      isSigned: map['isSigned'] as bool,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'path': path,
      'version': version,
      'company': company,
      'description': description,
      'isSystemModule': isSystemModule,
      'isSigned': isSigned,
    };
  }
}

// 依赖分析结果
class DependencyAnalysis {
  final int pid;
  final String processName;
  final List<DependencyModule> modules;
  final List<String> missingDependencies;
  final String analysisResult;
  final String recommendation;

  DependencyAnalysis({
    required this.pid,
    required this.processName,
    required this.modules,
    required this.missingDependencies,
    required this.analysisResult,
    required this.recommendation,
  });

  factory DependencyAnalysis.fromMap(Map<String, dynamic> map) {
    return DependencyAnalysis(
      pid: map['pid'] as int,
      processName: map['processName'] as String,
      modules: (map['modules'] as List)
          .map((e) => DependencyModule.fromMap(e as Map<String, dynamic>))
          .toList(),
      missingDependencies:
          List<String>.from(map['missingDependencies'] as List),
      analysisResult: map['analysisResult'] as String,
      recommendation: map['recommendation'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'pid': pid,
      'processName': processName,
      'modules': modules.map((e) => e.toMap()).toList(),
      'missingDependencies': missingDependencies,
      'analysisResult': analysisResult,
      'recommendation': recommendation,
    };
  }
}

// 进程报告类型
class ProcessReport {
  final int pid;
  final String processName;
  final String path;
  final DateTime reportTime;
  final ProcessDetail processDetail;
  final ProcessRiskAssessment riskAssessment;
  final ResourceUsageAnalysis resourceUsage;
  final DependencyAnalysis dependencyAnalysis;

  ProcessReport({
    required this.pid,
    required this.processName,
    required this.path,
    required this.reportTime,
    required this.processDetail,
    required this.riskAssessment,
    required this.resourceUsage,
    required this.dependencyAnalysis,
  });

  factory ProcessReport.fromMap(Map<String, dynamic> map) {
    return ProcessReport(
      pid: map['pid'] as int,
      processName: map['processName'] as String,
      path: map['path'] as String,
      reportTime: DateTime.fromMillisecondsSinceEpoch(map['reportTime'] as int),
      processDetail:
          ProcessDetail.fromMap(map['processDetail'] as Map<String, dynamic>),
      riskAssessment: ProcessRiskAssessment.fromMap(
          map['riskAssessment'] as Map<String, dynamic>),
      resourceUsage: ResourceUsageAnalysis.fromMap(
          map['resourceUsage'] as Map<String, dynamic>),
      dependencyAnalysis: DependencyAnalysis.fromMap(
          map['dependencyAnalysis'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'pid': pid,
      'processName': processName,
      'path': path,
      'reportTime': reportTime.millisecondsSinceEpoch,
      'processDetail': processDetail.toMap(),
      'riskAssessment': riskAssessment.toMap(),
      'resourceUsage': resourceUsage.toMap(),
      'dependencyAnalysis': dependencyAnalysis.toMap(),
    };
  }
}
