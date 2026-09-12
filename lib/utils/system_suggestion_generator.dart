/// 系统建议生成器
/// 基于 CPU/内存/磁盘/启动项等指标生成优化建议列表。
/// 纯 Dart 实现，无 Flutter 依赖，可直接单元测试。
library;

/// 建议严重度
enum SuggestionSeverity {
  /// 危险（需立即处理）
  destructive,

  /// 警告（建议尽快处理）
  warning,

  /// 信息（可择机处理）
  info,
}

/// 建议类型标识
enum SuggestionType {
  diskSpace,
  memoryUsage,
  cpuUsage,
  startupItems,
}

/// 系统建议数据模型
class SystemSuggestion {
  /// 建议类型
  final SuggestionType type;

  /// 严重度
  final SuggestionSeverity severity;

  /// 标题
  final String title;

  /// 描述
  final String description;

  /// 操作按钮文本
  final String actionLabel;

  /// 跳转路由
  final String route;

  const SystemSuggestion({
    required this.type,
    required this.severity,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.route,
  });
}

/// 系统建议生成器
///
/// 根据系统指标阈值生成优化建议，按优先级排序，最多返回指定数量。
class SystemSuggestionGenerator {
  /// 磁盘空间不足阈值（百分比）
  static const double diskThreshold = 85;

  /// 内存占用偏高阈值（百分比）
  static const double memoryThreshold = 70;

  /// CPU 占用过高阈值（百分比）
  static const double cpuThreshold = 80;

  /// 启动项过多阈值
  static const int startupThreshold = 15;

  /// 默认最大建议数量
  static const int defaultMaxSuggestions = 3;

  /// 生成系统建议列表
  ///
  /// [cpu] CPU 使用率（0-100）
  /// [memory] 内存使用率（0-100）
  /// [disk] 磁盘使用率（0-100）
  /// [startupCount] 启动项数量
  /// [maxCount] 最大返回建议数量
  ///
  /// 返回按优先级排序的建议列表（磁盘 > CPU > 内存 > 启动项）
  static List<SystemSuggestion> generate({
    required double cpu,
    required double memory,
    required double disk,
    required int startupCount,
    int maxCount = defaultMaxSuggestions,
  }) {
    final suggestions = <SystemSuggestion>[];

    // 1. 磁盘空间不足（最高优先级）
    if (disk >= diskThreshold) {
      suggestions.add(SystemSuggestion(
        type: SuggestionType.diskSpace,
        severity: SuggestionSeverity.destructive,
        title: 'C 盘空间不足（${disk.toStringAsFixed(0)}%）',
        description: '剩余空间紧张，建议清理临时文件与系统缓存',
        actionLabel: '去清理',
        route: '/disk-management',
      ));
    }

    // 2. CPU 占用过高（次高优先级）
    if (cpu >= cpuThreshold) {
      suggestions.add(SystemSuggestion(
        type: SuggestionType.cpuUsage,
        severity: SuggestionSeverity.destructive,
        title: 'CPU 占用过高（${cpu.toStringAsFixed(0)}%）',
        description: '有进程持续占用 CPU，建议检查并结束异常进程',
        actionLabel: '查看进程',
        route: '/process-manager',
      ));
    }

    // 3. 内存占用偏高
    if (memory >= memoryThreshold) {
      suggestions.add(SystemSuggestion(
        type: SuggestionType.memoryUsage,
        severity: SuggestionSeverity.info,
        title: '内存占用偏高（${memory.toStringAsFixed(0)}%）',
        description: '后台进程占用较多内存，建议清理或结束高内存进程',
        actionLabel: '一键清理',
        route: '/memory-optimizer',
      ));
    }

    // 4. 启动项过多（固定建议）
    if (startupCount >= startupThreshold) {
      suggestions.add(SystemSuggestion(
        type: SuggestionType.startupItems,
        severity: SuggestionSeverity.warning,
        title: '启动项较多（$startupCount 项）',
        description: '建议禁用非必要启动项，可缩短开机时间',
        actionLabel: '去管理',
        route: '/startup-manager',
      ));
    }

    // 限制返回数量
    if (suggestions.length > maxCount) {
      return suggestions.sublist(0, maxCount);
    }
    return suggestions;
  }
}
