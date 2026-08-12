// lib/models/process/process_report.dart v1.6.3
// 进程风险/资源/依赖分析及报告模型（从 process_models.dart 抽离）。
import 'process_core.dart';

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

  RiskFactor({required this.type, required this.description, required this.severity});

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

  SecurityCheck({required this.name, required this.passed, required this.details});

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
      missingDependencies: List<String>.from(map['missingDependencies'] as List),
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
