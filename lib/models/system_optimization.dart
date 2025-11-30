/// 文件名: system_optimization.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-30
/// 描述: 系统优化相关模型类
/// 作者: Sut

import 'package:flutter/material.dart';

/// 优化结果类
class OptimizationResult {
  /// 优化是否成功
  final bool success;
  /// 优化信息
  final String message;
  /// 优化项数量
  final int optimizedCount;
  /// 优化前的性能评分
  final int beforeScore;
  /// 优化后的性能评分
  final int afterScore;
  /// 优化时间
  final DateTime timestamp;

  OptimizationResult({
    required this.success,
    required this.message,
    required this.optimizedCount,
    required this.beforeScore,
    required this.afterScore,
    required this.timestamp,
  });
}

/// 优化备份类
class OptimizationBackup {
  /// 备份ID
  final String backupId;
  /// 备份时间
  final DateTime backupTime;
  /// 备份类型
  final String backupType;
  /// 备份描述
  final String description;
  /// 备份数据
  final Map<String, dynamic> backupData;

  OptimizationBackup({
    required this.backupId,
    required this.backupTime,
    required this.backupType,
    required this.description,
    required this.backupData,
  });
}

/// 启动项类
class StartupItem {
  /// 启动项ID
  final String id;
  /// 启动项名称
  final String name;
  /// 启动项路径
  final String path;
  /// 是否启用
  final bool isEnabled;
  /// 启动项类型
  final String type;
  /// 启动项评分
  final int score;
  /// 启动项描述
  final String? description;
  /// 启动项大小
  final int? size;
  /// 启动项创建时间
  final DateTime? createTime;
  /// 启动项修改时间
  final DateTime? modifyTime;

  StartupItem({
    required this.id,
    required this.name,
    required this.path,
    required this.isEnabled,
    required this.type,
    required this.score,
    this.description,
    this.size,
    this.createTime,
    this.modifyTime,
  });
}

/// 服务项类
class ServiceItem {
  /// 服务ID
  final String id;
  /// 服务名称
  final String name;
  /// 服务显示名称
  final String displayName;
  /// 服务描述
  final String? description;
  /// 服务状态
  final ServiceStatus status;
  /// 启动类型
  final ServiceStartupType startupType;
  /// 服务评分
  final int score;
  /// 服务路径
  final String? path;
  /// 服务进程ID
  final int? processId;

  ServiceItem({
    required this.id,
    required this.name,
    required this.displayName,
    this.description,
    required this.status,
    required this.startupType,
    required this.score,
    this.path,
    this.processId,
  });
}

/// 服务状态枚举
enum ServiceStatus {
  stopped,
  running,
  paused,
  starting,
  stopping,
  unknown,
}

/// 服务启动类型枚举
enum ServiceStartupType {
  automatic,
  manual,
  disabled,
  delayedAutomatic,
}

/// 网络信息类
class NetworkInfo {
  /// 网络连接状态
  final bool isConnected;
  /// 网络类型
  final String networkType;
  /// 下载速度 (KB/s)
  final double downloadSpeed;
  /// 上传速度 (KB/s)
  final double uploadSpeed;
  /// 网络延迟 (ms)
  final int latency;
  /// 网络评分
  final int score;
  /// 网络适配器信息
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
}

/// 网络适配器类
class NetworkAdapter {
  /// 适配器名称
  final String name;
  /// 适配器描述
  final String description;
  /// 适配器状态
  final bool isEnabled;
  /// IP地址列表
  final List<String> ipAddresses;
  /// MAC地址
  final String macAddress;
  /// 连接速度 (Mbps)
  final int speed;

  NetworkAdapter({
    required this.name,
    required this.description,
    required this.isEnabled,
    required this.ipAddresses,
    required this.macAddress,
    required this.speed,
  });
}

/// 设置类别枚举
enum SettingCategory {
  visualEffects,
  powerSettings,
  virtualMemory,
  systemUpdates,
}

/// 系统设置类
class SystemSettings {
  /// 视觉效果设置
  final VisualEffectsSettings visualEffects;
  /// 电源设置
  final PowerSettings powerSettings;
  /// 虚拟内存设置
  final VirtualMemorySettings virtualMemory;
  /// 系统更新设置
  final SystemUpdateSettings systemUpdates;

  SystemSettings({
    required this.visualEffects,
    required this.powerSettings,
    required this.virtualMemory,
    required this.systemUpdates,
  });
}

/// 视觉效果设置类
class VisualEffectsSettings {
  /// 是否启用视觉效果
  final bool enabled;
  /// 视觉效果级别
  final VisualEffectsLevel level;
  /// 是否启用窗口动画
  final bool windowAnimations;
  /// 是否启用桌面组合
  final bool desktopComposition;
  /// 是否启用任务栏动画
  final bool taskbarAnimations;
  /// 是否启用平滑滚动
  final bool smoothScrolling;

  VisualEffectsSettings({
    required this.enabled,
    required this.level,
    required this.windowAnimations,
    required this.desktopComposition,
    required this.taskbarAnimations,
    required this.smoothScrolling,
  });
}

/// 视觉效果级别枚举
enum VisualEffectsLevel {
  none,
  minimal,
  medium,
  full,
}

/// 电源设置类
class PowerSettings {
  /// 当前电源计划
  final String currentPlan;
  /// 电源计划列表
  final List<PowerPlan> plans;
  /// 是否启用节能模式
  final bool energySaverEnabled;
  /// 显示器超时时间 (分钟)
  final int displayTimeout;
  /// 硬盘超时时间 (分钟)
  final int hardDiskTimeout;
  /// 睡眠超时时间 (分钟)
  final int sleepTimeout;

  PowerSettings({
    required this.currentPlan,
    required this.plans,
    required this.energySaverEnabled,
    required this.displayTimeout,
    required this.hardDiskTimeout,
    required this.sleepTimeout,
  });
}

/// 电源计划类
class PowerPlan {
  /// 计划ID
  final String id;
  /// 计划名称
  final String name;
  /// 计划描述
  final String? description;
  /// 是否为当前计划
  final bool isActive;

  PowerPlan({
    required this.id,
    required this.name,
    this.description,
    required this.isActive,
  });
}

/// 虚拟内存设置类
class VirtualMemorySettings {
  /// 是否自动管理分页文件大小
  final bool automaticallyManage;
  /// 分页文件大小列表
  final Map<String, VirtualMemoryPageFile> pageFiles;
  /// 总大小 (MB)
  final int totalSize;

  VirtualMemorySettings({
    required this.automaticallyManage,
    required this.pageFiles,
    required this.totalSize,
  });
}

/// 虚拟内存分页文件类
class VirtualMemoryPageFile {
  /// 驱动器号
  final String driveLetter;
  /// 初始大小 (MB)
  final int initialSize;
  /// 最大大小 (MB)
  final int maximumSize;
  /// 是否自动管理
  final bool automaticallyManage;

  VirtualMemoryPageFile({
    required this.driveLetter,
    required this.initialSize,
    required this.maximumSize,
    required this.automaticallyManage,
  });
}

/// 系统更新设置类
class SystemUpdateSettings {
  /// 是否自动检查更新
  final bool automaticallyCheckForUpdates;
  /// 更新安装选项
  final UpdateInstallationOption installationOption;
  /// 更新检查频率 (天)
  final int checkFrequency;
  /// 是否下载更新
  final bool downloadUpdates;
  /// 是否安装推荐更新
  final bool includeRecommendedUpdates;
  /// 更新安装时间
  final TimeOfDay? installationTime;

  SystemUpdateSettings({
    required this.automaticallyCheckForUpdates,
    required this.installationOption,
    required this.checkFrequency,
    required this.downloadUpdates,
    required this.includeRecommendedUpdates,
    this.installationTime,
  });
}

/// 更新安装选项枚举
enum UpdateInstallationOption {
  automatic,
  downloadOnly,
  notifyOnly,
  never,
}
