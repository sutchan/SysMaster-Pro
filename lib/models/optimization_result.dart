// 系统优化结果与网络相关模型（从 system_optimization.dart 抽离）。

import 'package:sysmaster_pro/utils/value_equality.dart';

part 'optimization_result_network.dart';

// 优化建议模型
class OptimizationSuggestion with ValueEquality {
  final String id;
  final String title;
  final String description;
  final int impactLevel;
  final bool isApplied;
  final String category;

  OptimizationSuggestion({
    required this.id,
    required this.title,
    required this.description,
    required this.impactLevel,
    required this.isApplied,
    required this.category,
  });

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    impactLevel,
    isApplied,
    category,
  ];

  factory OptimizationSuggestion.fromJson(Map<String, dynamic> json) {
    return OptimizationSuggestion(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      impactLevel: json['impactLevel'] as int,
      isApplied: json['isApplied'] as bool,
      category: json['category'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'impactLevel': impactLevel,
      'isApplied': isApplied,
      'category': category,
    };
  }
}

// 优化结果模型
class OptimizationResult with ValueEquality {
  final bool success;
  final String message;
  final int optimizedCount;
  final int beforeScore;
  final int afterScore;
  final DateTime timestamp;

  OptimizationResult({
    required this.success,
    required this.message,
    required this.optimizedCount,
    required this.beforeScore,
    required this.afterScore,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [
    success,
    message,
    optimizedCount,
    beforeScore,
    afterScore,
    timestamp,
  ];

  factory OptimizationResult.fromJson(Map<String, dynamic> json) {
    return OptimizationResult(
      success: json['success'] as bool,
      message: json['message'] as String,
      optimizedCount: json['optimizedCount'] as int,
      beforeScore: json['beforeScore'] as int,
      afterScore: json['afterScore'] as int,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'optimizedCount': optimizedCount,
      'beforeScore': beforeScore,
      'afterScore': afterScore,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}

// 服务状态枚举
enum ServiceStatus { running, stopped, paused, starting, stopping }

// 服务启动类型枚举
enum ServiceStartupType { automatic, manual, disabled, delayedAutomatic }

// 服务项模型
class ServiceItem with ValueEquality {
  final String id;
  final String name;
  final String displayName;
  final String description;
  final ServiceStatus status;
  final ServiceStartupType startupType;
  final int score;
  final String path;
  final int? processId;

  ServiceItem({
    required this.id,
    required this.name,
    required this.displayName,
    required this.description,
    required this.status,
    required this.startupType,
    required this.score,
    required this.path,
    this.processId,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    displayName,
    description,
    status,
    startupType,
    score,
    path,
    processId,
  ];

  factory ServiceItem.fromJson(Map<String, dynamic> json) {
    return ServiceItem(
      id: json['id'] as String,
      name: json['name'] as String,
      displayName: json['displayName'] as String,
      description: json['description'] as String,
      status: ServiceStatus.values.byName(json['status'] as String),
      startupType: ServiceStartupType.values.byName(
        json['startupType'] as String,
      ),
      score: json['score'] as int,
      path: json['path'] as String,
      processId: json['processId'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'displayName': displayName,
      'description': description,
      'status': status.name,
      'startupType': startupType.name,
      'score': score,
      'path': path,
      'processId': processId,
    };
  }
}

// 网络适配器模型
