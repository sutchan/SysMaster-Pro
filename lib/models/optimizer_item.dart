// lib/models/optimizer_item.dart v1.8.149
// 系统调优项模型。OptimizerScreen 消费。

/// 单条系统优化策略。
class OptimizationItem {
  final String id;
  final String category;
  final String title;
  final String description;

  /// 预期收益描述（文案，非实测数据）。
  final String gain;
  bool isApplied;
  final bool recommended;

  OptimizationItem({
    required this.id,
    required this.category,
    required this.title,
    required this.description,
    required this.gain,
    this.isApplied = false,
    this.recommended = true,
  });
}
