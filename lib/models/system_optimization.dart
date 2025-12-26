// 文件名: system_optimization.dart
// 版本: 1.0.8
// 更新日期: 2025-12-14
// 作者: Sut
// 描述: 系统优化相关数据模型

// 视觉效果级别枚举
enum VisualEffectsLevel {
  // 完整视觉效果
  full,
  // 基本视觉效果
  basic,
  // 最小视觉效果
  minimal,
  // 关闭视觉效果
  off,
}

// 视觉效果设置模型
class VisualEffectsSettings {
  // 是否启用视觉效果
  final bool enabled;
  // 视觉效果级别
  final VisualEffectsLevel level;
  // 是否启用窗口动画
  final bool windowAnimations;
  // 是否启用桌面组合
  final bool desktopComposition;
  // 是否启用任务栏动画
  final bool taskbarAnimations;
  // 是否启用平滑滚动
  final bool smoothScrolling;

  VisualEffectsSettings({
    required this.enabled,
    required this.level,
    required this.windowAnimations,
    required this.desktopComposition,
    required this.taskbarAnimations,
    required this.smoothScrolling,
  });

  // 从JSON创建VisualEffectsSettings实例
  factory VisualEffectsSettings.fromJson(Map<String, dynamic> json) {
    return VisualEffectsSettings(
      enabled: json['enabled'] as bool,
      level: VisualEffectsLevel.values.byName(json['level'] as String),
      windowAnimations: json['windowAnimations'] as bool,
      desktopComposition: json['desktopComposition'] as bool,
      taskbarAnimations: json['taskbarAnimations'] as bool,
      smoothScrolling: json['smoothScrolling'] as bool,
    );
  }

  // 转换为JSON格式
  Map<String, dynamic> toJson() {
    return {
      'enabled': enabled,
      'level': level.name,
      'windowAnimations': windowAnimations,
      'desktopComposition': desktopComposition,
      'taskbarAnimations': taskbarAnimations,
      'smoothScrolling': smoothScrolling,
    };
  }
}

// 电源计划模型
class PowerPlan {
  // 电源计划ID
  final String id;
  // 电源计划名称
  final String name;
  // 电源计划描述
  final String description;

  PowerPlan({
    required this.id,
    required this.name,
    required this.description,
  });

  // 从JSON创建PowerPlan实例
  factory PowerPlan.fromJson(Map<String, dynamic> json) {
    return PowerPlan(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
    );
  }

  // 转换为JSON格式
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
    };
  }
}

// 电源设置模型
class PowerSettings {
  // 当前电源计划ID
  final String currentPlan;
  // 可用电源计划列表
  final List<PowerPlan> plans;

  PowerSettings({
    required this.currentPlan,
    required this.plans,
  });

  // 从JSON创建PowerSettings实例
  factory PowerSettings.fromJson(Map<String, dynamic> json) {
    return PowerSettings(
      currentPlan: json['currentPlan'] as String,
      plans: (json['plans'] as List)
          .map((plan) => PowerPlan.fromJson(plan as Map<String, dynamic>))
          .toList(),
    );
  }

  // 转换为JSON格式
  Map<String, dynamic> toJson() {
    return {
      'currentPlan': currentPlan,
      'plans': plans.map((plan) => plan.toJson()).toList(),
    };
  }
}

// 启动应用模型
class StartupApp {
  // 应用ID
  final String id;
  // 应用名称
  final String name;
  // 应用路径
  final String path;
  // 是否启用
  final bool enabled;
  // 启动延迟（秒）
  final int delay;

  StartupApp({
    required this.id,
    required this.name,
    required this.path,
    required this.enabled,
    required this.delay,
  });

  // 从JSON创建StartupApp实例
  factory StartupApp.fromJson(Map<String, dynamic> json) {
    return StartupApp(
      id: json['id'] as String,
      name: json['name'] as String,
      path: json['path'] as String,
      enabled: json['enabled'] as bool,
      delay: json['delay'] as int,
    );
  }

  // 转换为JSON格式
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'path': path,
      'enabled': enabled,
      'delay': delay,
    };
  }
}

// 系统保护设置模型
class SystemProtectionSettings {
  // 是否启用系统保护
  final bool enabled;
  // 磁盘空间使用百分比
  final int diskSpaceUsage;
  // 还原点列表
  final List<Map<String, dynamic>> restorePoints;

  SystemProtectionSettings({
    required this.enabled,
    required this.diskSpaceUsage,
    required this.restorePoints,
  });

  // 从JSON创建SystemProtectionSettings实例
  factory SystemProtectionSettings.fromJson(Map<String, dynamic> json) {
    return SystemProtectionSettings(
      enabled: json['enabled'] as bool,
      diskSpaceUsage: json['diskSpaceUsage'] as int,
      restorePoints:
          List<Map<String, dynamic>>.from(json['restorePoints'] as List),
    );
  }

  // 转换为JSON格式
  Map<String, dynamic> toJson() {
    return {
      'enabled': enabled,
      'diskSpaceUsage': diskSpaceUsage,
      'restorePoints': restorePoints,
    };
  }
}

// 系统设置模型
class SystemSettings {
  // 视觉效果设置
  final VisualEffectsSettings visualEffects;
  // 电源设置
  final PowerSettings powerSettings;
  // 启动应用列表
  final List<StartupApp> startupApps;
  // 计划任务列表
  final List<Map<String, dynamic>> scheduledTasks;
  // 系统保护设置
  final SystemProtectionSettings systemProtection;

  SystemSettings({
    required this.visualEffects,
    required this.powerSettings,
    required this.startupApps,
    required this.scheduledTasks,
    required this.systemProtection,
  });

  // 从JSON创建SystemSettings实例
  factory SystemSettings.fromJson(Map<String, dynamic> json) {
    return SystemSettings(
      visualEffects: VisualEffectsSettings.fromJson(
          json['visualEffects'] as Map<String, dynamic>),
      powerSettings:
          PowerSettings.fromJson(json['powerSettings'] as Map<String, dynamic>),
      startupApps: (json['startupApps'] as List)
          .map((app) => StartupApp.fromJson(app as Map<String, dynamic>))
          .toList(),
      scheduledTasks:
          List<Map<String, dynamic>>.from(json['scheduledTasks'] as List),
      systemProtection: SystemProtectionSettings.fromJson(
          json['systemProtection'] as Map<String, dynamic>),
    );
  }

  // 转换为JSON格式
  Map<String, dynamic> toJson() {
    return {
      'visualEffects': visualEffects.toJson(),
      'powerSettings': powerSettings.toJson(),
      'startupApps': startupApps.map((app) => app.toJson()).toList(),
      'scheduledTasks': scheduledTasks,
      'systemProtection': systemProtection.toJson(),
    };
  }
}

// 优化建议模型
class OptimizationSuggestion {
  // 建议ID
  final String id;
  // 建议标题
  final String title;
  // 建议描述
  final String description;
  // 影响级别(1-5)
  final int impactLevel;
  // 是否已应用
  final bool isApplied;
  // 建议分类
  final String category;

  OptimizationSuggestion({
    required this.id,
    required this.title,
    required this.description,
    required this.impactLevel,
    required this.isApplied,
    required this.category,
  });

  // 从JSON创建OptimizationSuggestion实例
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

  // 转换为JSON格式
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
class OptimizationResult {
  // 是否成功
  final bool success;
  // 结果消息
  final String message;
  // 优化项目数量
  final int optimizedCount;
  // 优化前分数
  final int beforeScore;
  // 优化后分数
  final int afterScore;
  // 优化时间
  final DateTime timestamp;

  OptimizationResult({
    required this.success,
    required this.message,
    required this.optimizedCount,
    required this.beforeScore,
    required this.afterScore,
    required this.timestamp,
  });

  // 从JSON创建OptimizationResult实例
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

  // 转换为JSON格式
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
enum ServiceStatus {
  // 运行中
  running,
  // 已停止
  stopped,
  // 已暂停
  paused,
  // 正在启动
  starting,
  // 正在停止
  stopping,
}

// 服务启动类型枚举
enum ServiceStartupType {
  // 自动
  automatic,
  // 手动
  manual,
  // 禁用
  disabled,
  // 延迟自动
  delayedAutomatic,
}

// 服务项模型
class ServiceItem {
  // 服务ID
  final String id;
  // 服务名称
  final String name;
  // 服务显示名称
  final String displayName;
  // 服务描述
  final String description;
  // 服务状态
  final ServiceStatus status;
  // 服务启动类型
  final ServiceStartupType startupType;
  // 服务评分
  final int score;
  // 服务路径
  final String path;
  // 进程ID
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

  // 从JSON创建ServiceItem实例
  factory ServiceItem.fromJson(Map<String, dynamic> json) {
    return ServiceItem(
      id: json['id'] as String,
      name: json['name'] as String,
      displayName: json['displayName'] as String,
      description: json['description'] as String,
      status: ServiceStatus.values.byName(json['status'] as String),
      startupType:
          ServiceStartupType.values.byName(json['startupType'] as String),
      score: json['score'] as int,
      path: json['path'] as String,
      processId: json['processId'] as int?,
    );
  }

  // 转换为JSON格式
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
class NetworkAdapter {
  // 适配器名称
  final String name;
  // 适配器描述
  final String description;
  // 是否启用
  final bool isEnabled;
  // IP地址列表
  final List<String> ipAddresses;
  // MAC地址
  final String macAddress;
  // 连接速度（Mbps）
  final int speed;

  NetworkAdapter({
    required this.name,
    required this.description,
    required this.isEnabled,
    required this.ipAddresses,
    required this.macAddress,
    required this.speed,
  });

  // 从JSON创建NetworkAdapter实例
  factory NetworkAdapter.fromJson(Map<String, dynamic> json) {
    return NetworkAdapter(
      name: json['name'] as String,
      description: json['description'] as String,
      isEnabled: json['isEnabled'] as bool,
      ipAddresses: List<String>.from(json['ipAddresses'] as List),
      macAddress: json['macAddress'] as String,
      speed: json['speed'] as int,
    );
  }

  // 转换为JSON格式
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'isEnabled': isEnabled,
      'ipAddresses': ipAddresses,
      'macAddress': macAddress,
      'speed': speed,
    };
  }
}

// 网络信息模型
class NetworkInfo {
  // 是否已连接
  final bool isConnected;
  // 网络类型
  final String networkType;
  // 下载速度（Mbps）
  final double downloadSpeed;
  // 上传速度（Mbps）
  final double uploadSpeed;
  // 延迟（ms）
  final int latency;
  // 网络评分
  final int score;
  // 网络适配器列表
  final List<NetworkAdapter> adapters;

  NetworkInfo({
    required this.isConnected,
    required this.networkType,
    required this.downloadSpeed,
    required this.uploadSpeed,
    required this.latency,
    required this.score,
    required this.adapters,
  });

  // 从JSON创建NetworkInfo实例
  factory NetworkInfo.fromJson(Map<String, dynamic> json) {
    return NetworkInfo(
      isConnected: json['isConnected'] as bool,
      networkType: json['networkType'] as String,
      downloadSpeed: json['downloadSpeed'] as double,
      uploadSpeed: json['uploadSpeed'] as double,
      latency: json['latency'] as int,
      score: json['score'] as int,
      adapters: (json['adapters'] as List)
          .map((adapter) =>
              NetworkAdapter.fromJson(adapter as Map<String, dynamic>))
          .toList(),
    );
  }

  // 转换为JSON格式
  Map<String, dynamic> toJson() {
    return {
      'isConnected': isConnected,
      'networkType': networkType,
      'downloadSpeed': downloadSpeed,
      'uploadSpeed': uploadSpeed,
      'latency': latency,
      'score': score,
      'adapters': adapters.map((adapter) => adapter.toJson()).toList(),
    };
  }
}

// 设置分类枚举
enum SettingCategory {
  // 视觉效果设置
  visualEffects,
  // 电源设置
  powerSettings,
  // 启动应用设置
  startupApps,
  // 计划任务设置
  scheduledTasks,
  // 系统保护设置
  systemProtection,
}

// 优化备份模型
class OptimizationBackup {
  // 备份ID
  final String id;
  // 备份时间
  final DateTime timestamp;
  // 备份数据
  final Map<String, dynamic> backupData;

  OptimizationBackup({
    required this.id,
    required this.timestamp,
    required this.backupData,
  });

  // 从JSON创建OptimizationBackup实例
  factory OptimizationBackup.fromJson(Map<String, dynamic> json) {
    return OptimizationBackup(
      id: json['id'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      backupData: json['backupData'] as Map<String, dynamic>,
    );
  }

  // 转换为JSON格式
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'backupData': backupData,
    };
  }
}
