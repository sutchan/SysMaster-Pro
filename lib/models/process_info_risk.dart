// 进程信息·风险与详情组：风险评估与进程详情。
part of 'process_info.dart';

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
