/// 文件名称: system_info_service.dart
/// 版本: 1.0.7
/// 更新日期: 2025-11-30
/// 描述: 系统信息服务类，用于获取系统信息
/// 作者: Sut

import '../models/system_optimization.dart';
import '../models/task_scheduler.dart'; // 导入任务调度相关模型
import 'package:flutter/material.dart'; // 导入TimeOfDay

/// 系统基本信息类
class SystemBasicInfo {
  /// 操作系统名称
  final String osName;
  /// 操作系统版本
  final String osVersion;
  /// 操作系统架构
  final String osArchitecture;
  /// 计算机名称
  final String computerName;
  /// 用户名
  final String userName;
  /// 系统启动时间
  final DateTime bootTime;
  /// 系统运行时间
  final Duration uptime;
  
  SystemBasicInfo({
    required this.osName,
    required this.osVersion,
    required this.osArchitecture,
    required this.computerName,
    required this.userName,
    required this.bootTime,
    required this.uptime,
  });
}

/// 磁盘信息类
class DiskInfo {
  /// 驱动器号
  final String driveLetter;
  /// 驱动器名称
  final String name;
  /// 文件系统
  final String fileSystem;
  /// 总大小(字节)
  final int totalSize;
  /// 可用大小 (字节)
  final int freeSize;
  /// 已用大小 (字节)
  final int usedSize;
  /// 使用率(%)
  final double usagePercent;
  /// 驱动器类型
  final String driveType;
  
  DiskInfo({
    required this.driveLetter,
    required this.name,
    required this.fileSystem,
    required this.totalSize,
    required this.freeSize,
    required this.usedSize,
    required this.usagePercent,
    required this.driveType,
  });
}

/// 系统健康状态类
class SystemHealthStatus {
  /// 总体状态
  final String status;
  /// CPU温度
  final double cpuTemperature;
  /// CPU温度状态
  final String cpuTemperatureStatus;
  /// 风扇转速
  final int fanSpeed;
  /// 风扇转速状态
  final String fanSpeedStatus;
  /// 电池状态
  final String batteryStatus;
  /// 电池电量
  final int batteryLevel;
  
  SystemHealthStatus({
    required this.status,
    required this.cpuTemperature,
    required this.cpuTemperatureStatus,
    required this.fanSpeed,
    required this.fanSpeedStatus,
    required this.batteryStatus,
    required this.batteryLevel,
  });
}

/// 系统信息服务类
class SystemInfoService {
  /// 获取系统概览信息
  Future<Map<String, dynamic>> getSystemOverview() async {
    // 模拟获取系统概览信息
    await Future.delayed(const Duration(seconds: 1));
    
    return {
      'osName': 'Windows 11',
      'osVersion': '23H2',
      'architecture': 'x64',
      'uptime': '2h 30m',
    };
  }
  
  /// 获取CPU使用率
  Future<double> getCpuUsage() async {
    // 模拟获取CPU使用率
    await Future.delayed(const Duration(milliseconds: 100));
    return 45.5;
  }
  
  /// 获取内存使用率
  Future<double> getMemoryUsage() async {
    // 模拟获取内存使用率
    await Future.delayed(const Duration(milliseconds: 100));
    return 68.2;
  }
  
  /// 获取磁盘使用率
  Future<double> getDiskUsage(String driveLetter) async {
    // 模拟获取磁盘使用率
    await Future.delayed(const Duration(milliseconds: 100));
    return 52.8;
  }
  
  /// 获取系统健康状态
  Future<Map<String, dynamic>> getSystemHealthStatus() async {
    // 模拟获取系统健康状态
    await Future.delayed(const Duration(seconds: 1));
    
    return {
      'status': 'healthy',
      'cpuTemperature': 45,
      'cpuTemperatureStatus': 'normal',
      'fanSpeed': 2000,
      'fanSpeedStatus': 'normal',
      'batteryStatus': 'charging',
      'batteryLevel': 85,
    };
  }
  
  /// 获取系统基本信息
  Future<SystemBasicInfo> getSystemBasicInfo() async {
    // 模拟获取系统基本信息
    await Future.delayed(const Duration(seconds: 1));
    
    return SystemBasicInfo(
      osName: 'Windows 11',
      osVersion: '23H2',
      osArchitecture: 'x64',
      computerName: 'DESKTOP-ABC123',
      userName: 'Sut',
      bootTime: DateTime.now().subtract(const Duration(hours: 2, minutes: 30)),
      uptime: const Duration(hours: 2, minutes: 30),
    );
  }
  
  /// 获取磁盘信息
  Future<List<DiskInfo>> getDisks() async {
    // 模拟获取磁盘信息
    await Future.delayed(const Duration(seconds: 1));
    
    return [
      DiskInfo(
        driveLetter: 'C:',
        name: '系统盘',
        fileSystem: 'NTFS',
        totalSize: 1024 * 1024 * 1024 * 256, // 256 GB
        freeSize: 1024 * 1024 * 1024 * 128, // 128 GB
        usedSize: 1024 * 1024 * 1024 * 128, // 128 GB
        usagePercent: 50.0,
        driveType: 'Fixed',
      ),
      DiskInfo(
        driveLetter: 'D:',
        name: '数据盘',
        fileSystem: 'NTFS',
        totalSize: 1024 * 1024 * 1024 * 512, // 512 GB
        freeSize: 1024 * 1024 * 1024 * 384, // 384 GB
        usedSize: 1024 * 1024 * 1024 * 128, // 128 GB
        usagePercent: 25.0,
        driveType: 'Fixed',
      ),
    ];
  }
  
  /// 获取系统设置
  Future<SystemSettings> getSystemSettings() async {
    // 模拟获取系统设置
    await Future.delayed(const Duration(seconds: 1));
    
    return SystemSettings(
      visualEffects: VisualEffectsSettings(
        enabled: true,
        level: VisualEffectsLevel.full,
        windowAnimations: true,
        desktopComposition: true,
        taskbarAnimations: true,
        smoothScrolling: true,
      ),
      powerSettings: PowerSettings(
        currentPlan: '1',
        plans: [
          PowerPlan(
            id: '1',
            name: '平衡',
            description: '自动平衡性能和能耗',
          ),
          PowerPlan(
            id: '2',
            name: '高性能',
            description: '优先考虑性能',
          ),
          PowerPlan(
            id: '3',
            name: '节能',
            description: '优先考虑能耗',
          ),
        ],
      ),
      startupApps: [
        StartupApp(
          id: '1',
          name: '微信',
          path: 'C:\\Program Files\\WeChat\\WeChat.exe',
          enabled: true,
          delay: 0,
        ),
        StartupApp(
          id: '2',
          name: 'QQ',
          path: 'C:\\Program Files\\Tencent\\QQ\\Bin\\QQ.exe',
          enabled: false,
          delay: 0,
        ),
      ],
      scheduledTasks: [
        ScheduledTask(
          id: '1',
          name: '磁盘清理',
          description: '每周日清理临时文件',
          enabled: true,
          schedule: TaskSchedule(
            type: TaskScheduleType.weekly,
            days: [TaskDay.sunday],
            time: const TimeOfDay(hour: 2, minute: 0),
          ),
          action: 'C:\\Windows\\System32\\cleanmgr.exe',
          arguments: '/sagerun:1',
          createdAt: DateTime.now().subtract(const Duration(days: 7)),
          updatedAt: DateTime.now(),
        ),
      ],
      systemProtection: SystemProtectionSettings(
        enabled: true,
        diskSpaceUsage: 5,
        restorePoints: [
          RestorePoint(
            id: '1',
            name: '系统更新前',
            date: DateTime.now().subtract(const Duration(days: 1)),
            type: RestorePointType.systemUpdate,
          ),
        ],
      ),
    );
  }
}