/// 系统健康评分计算器
/// 基于 CPU/内存/磁盘使用率计算综合健康分与状态等级。
/// 纯 Dart 实现，无 Flutter 依赖，可直接单元测试。
library;

/// 健康状态等级
enum HealthLevel {
  /// 优秀（评分 >= 85）
  excellent,

  /// 良好（评分 >= 70 且 < 85）
  good,

  /// 需关注（评分 < 70）
  attention,
}

/// 健康评分计算结果
class HealthScoreResult {
  /// 综合评分（0-100）
  final int score;

  /// 状态等级
  final HealthLevel level;

  /// 状态描述文本
  final String statusText;

  const HealthScoreResult({
    required this.score,
    required this.level,
    required this.statusText,
  });
}

/// 系统健康评分计算器
///
/// 评分公式：CPU 25% + 内存 25% + 磁盘 50% 加权使用率，
/// 得分 = 100 - 加权使用率，clamp 到 [0, 100]。
/// 磁盘权重最高（空间不足对系统体验影响最大）。
class HealthScoreCalculator {
  /// CPU 使用率权重
  static const double cpuWeight = 0.25;

  /// 内存使用率权重
  static const double memoryWeight = 0.25;

  /// 磁盘使用率权重
  static const double diskWeight = 0.50;

  /// 优秀状态最低分
  static const int excellentThreshold = 85;

  /// 良好状态最低分
  static const int goodThreshold = 70;

  /// 计算综合健康评分
  ///
  /// [cpu] CPU 使用率（0-100）
  /// [mem] 内存使用率（0-100）
  /// [disk] 磁盘使用率（0-100）
  ///
  /// 返回 0-100 的整数评分
  static int calculateScore(double cpu, double mem, double disk) {
    final weighted = cpu * cpuWeight + mem * memoryWeight + disk * diskWeight;
    final score = (100 - weighted).clamp(0, 100).round();
    return score;
  }

  /// 根据评分获取状态等级
  static HealthLevel getLevel(int score) {
    if (score >= excellentThreshold) return HealthLevel.excellent;
    if (score >= goodThreshold) return HealthLevel.good;
    return HealthLevel.attention;
  }

  /// 根据评分获取状态描述文本
  static String getStatusText(int score) {
    final level = getLevel(score);
    switch (level) {
      case HealthLevel.excellent:
        return '优秀，系统运行流畅';
      case HealthLevel.good:
        return '良好，有优化空间';
      case HealthLevel.attention:
        return '需关注，建议立即优化';
    }
  }

  /// 计算完整的健康评分结果（评分 + 等级 + 状态文本）
  static HealthScoreResult evaluate(double cpu, double mem, double disk) {
    final score = calculateScore(cpu, mem, disk);
    return HealthScoreResult(
      score: score,
      level: getLevel(score),
      statusText: getStatusText(score),
    );
  }
}
