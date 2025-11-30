/// 文件名: system_info_service.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-30
/// 描述: 系统信息服务类，用于获取系统信息
/// 作者: Sut

import '../models/system_optimization.dart';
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
  /// 总大小 (字节)
  final int totalSize;
  /// 可用大小 (字节)
  final int freeSize;
  /// 已用大小 (字节)
  final int usedSize;
  /// 使用率 (%)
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

/// 系统信息服务类
class SystemInfoService {
  /// 获取系统基本信息
  Future<SystemBasicInfo> getSystemBasicInfo() async {
    // 模拟获取系统基本信息
    await Future.delayed(const Duration(seconds: 1));
    
    final now = DateTime.now();
    final bootTime = now.subtract(const Duration(hours: 2, minutes: 30));
    
    return SystemBasicInfo(
      osName: 'Windows',
      osVersion: '10.0.19045',
      osArchitecture: 'x64',
      computerName: 'DESKTOP-ABC123',
      userName: 'Sut',
      bootTime: bootTime,
      uptime: now.difference(bootTime),
    );
  }
  
  /// 获取启动项信息
  Future<List<StartupItem>> getStartupItems() async {
    // 模拟获取启动项列表
    await Future.delayed(const Duration(seconds: 1));
    
    return [
      StartupItem(
        id: '1',
        name: '微信',
        path: 'C:\\Program Files\\WeChat\\WeChat.exe',
        isEnabled: true,
        type: 'Application',
        score: 60,
        description: '微信聊天软件',
        size: 1024 * 1024 * 100,
        createTime: DateTime.now().subtract(const Duration(days: 30)),
        modifyTime: DateTime.now().subtract(const Duration(days: 7)),
      ),
      StartupItem(
        id: '2',
        name: 'QQ',
        path: 'C:\\Program Files\\Tencent\\QQ\\Bin\\QQ.exe',
        isEnabled: true,
        type: 'Application',
        score: 55,
        description: 'QQ聊天软件',
        size: 1024 * 1024 * 120,
        createTime: DateTime.now().subtract(const Duration(days: 60)),
        modifyTime: DateTime.now().subtract(const Duration(days: 15)),
      ),
      StartupItem(
        id: '3',
        name: 'Chrome',
        path: 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe',
        isEnabled: true,
        type: 'Application',
        score: 70,
        description: 'Google Chrome浏览器',
        size: 1024 * 1024 * 150,
        createTime: DateTime.now().subtract(const Duration(days: 90)),
        modifyTime: DateTime.now().subtract(const Duration(days: 5)),
      ),
    ];
  }
  
  /// 获取服务信息
  Future<List<ServiceItem>> getServices() async {
    // 模拟获取服务列表
    await Future.delayed(const Duration(seconds: 1));
    
    return [
      ServiceItem(
        id: '1',
        name: 'wuauserv',
        displayName: 'Windows Update',
        description: '启用检测、下载和安装Windows更新。如果此服务被禁用，这台计算机将无法使用Windows Update或其自动更新功能，且这些程序将无法使用Windows Update代理(WUA)。',
        status: ServiceStatus.running,
        startupType: ServiceStartupType.automatic,
        score: 80,
        path: 'C:\\Windows\\system32\\svchost.exe -k netsvcs',
        processId: 1234,
      ),
      ServiceItem(
        id: '2',
        name: 'BITS',
        displayName: 'Background Intelligent Transfer Service',
        description: '使用空闲网络带宽在后台传输文件。如果服务被禁用，例如Windows Update和MSN Explorer的功能将无法自动下载程序和其他信息。',
        status: ServiceStatus.running,
        startupType: ServiceStartupType.automatic,
        score: 75,
        path: 'C:\\Windows\\system32\\svchost.exe -k netsvcs',
        processId: 5678,
      ),
      ServiceItem(
        id: '3',
        name: 'PrintSpooler',
        displayName: 'Print Spooler',
        description: '将文件加载到内存中以便稍后打印。',
        status: ServiceStatus.stopped,
        startupType: ServiceStartupType.manual,
        score: 40,
        path: 'C:\\Windows\\system32\\spoolsv.exe',
        processId: null,
      ),
    ];
  }
  
  /// 获取网络信息
  Future<NetworkInfo> getNetworkInfo() async {
    // 模拟获取网络信息
    await Future.delayed(const Duration(seconds: 1));
    
    return NetworkInfo(
      isConnected: true,
      networkType: 'WiFi',
      downloadSpeed: 1024.5,
      uploadSpeed: 512.3,
      latency: 25,
      score: 85,
      adapters: [
        NetworkAdapter(
          name: 'WiFi适配器',
          description: 'Intel(R) Dual Band Wireless-AC 8265',
          isEnabled: true,
          ipAddresses: ['192.168.1.100', 'fe80::1234:5678:9abc:def0'],
          macAddress: '00:11:22:33:44:55',
          speed: 867,
        ),
        NetworkAdapter(
          name: '以太网适配器',
          description: 'Realtek PCIe GbE Family Controller',
          isEnabled: false,
          ipAddresses: [],
          macAddress: '66:77:88:99:aa:bb',
          speed: 1000,
        ),
      ],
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
            description: '在性能和能耗之间取得平衡',
            isActive: true,
          ),
          PowerPlan(
            id: '2',
            name: '高性能',
            description: '优先考虑性能，能耗较高',
            isActive: false,
          ),
          PowerPlan(
            id: '3',
            name: '节能',
            description: '优先考虑节能，性能较低',
            isActive: false,
          ),
        ],
        energySaverEnabled: false,
        displayTimeout: 10,
        hardDiskTimeout: 20,
        sleepTimeout: 30,
      ),
      virtualMemory: VirtualMemorySettings(
        automaticallyManage: true,
        pageFiles: {
          'C:': VirtualMemoryPageFile(
            driveLetter: 'C:',
            initialSize: 1024,
            maximumSize: 8192,
            automaticallyManage: true,
          ),
        },
        totalSize: 8192,
      ),
      systemUpdates: SystemUpdateSettings(
        automaticallyCheckForUpdates: true,
        installationOption: UpdateInstallationOption.automatic,
        checkFrequency: 1,
        downloadUpdates: true,
        includeRecommendedUpdates: true,
        installationTime: const TimeOfDay(hour: 3, minute: 0),
      ),
    );
  }

  /// 获取系统概览信息
  Future<Map<String, dynamic>> getSystemOverview() async {
    // 模拟获取系统概览信息
    await Future.delayed(const Duration(seconds: 1));
    
    return {
      'cpuUsage': 35.5,
      'memoryUsage': {
        'total': 16 * 1024 * 1024 * 1024, // 16 GB
        'free': 8 * 1024 * 1024 * 1024, // 8 GB
        'used': 8 * 1024 * 1024 * 1024, // 8 GB
        'usedPercent': 50.0,
      },
      'diskUsage': [
        {
          'deviceId': 'C:',
          'usedPercent': 50.0,
          'used': 128 * 1024 * 1024 * 1024,
          'total': 256 * 1024 * 1024 * 1024,
        },
        {
          'deviceId': 'D:',
          'usedPercent': 25.0,
          'used': 128 * 1024 * 1024 * 1024,
          'total': 512 * 1024 * 1024 * 1024,
        },
      ],
      'networkUsage': {
        'connections': 24,
      },
      'systemInfo': {
        'osVersion': 'Windows 10.0.19045',
        'cpuName': 'Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz',
        'uptime': '2小时30分钟',
        'hostname': 'DESKTOP-ABC123',
      },
      'processCount': 128,
    };
  }

  /// 获取系统健康状态
  Future<Map<String, dynamic>> getSystemHealthStatus() async {
    // 模拟获取系统健康状态
    await Future.delayed(const Duration(seconds: 1));
    
    return {
      'healthScore': 85,
      'healthStatus': '良好',
      'healthTips': [
        '系统运行正常',
        '建议定期清理磁盘空间',
        '保持系统更新',
      ],
      'hardwareHealth': '良好',
      'softwareUpdateStatus': '已更新',
      'securityStatus': '安全',
    };
  }

  /// 监听系统概览信息变化
  Stream<Map<String, dynamic>> listenSystemOverview({required Duration interval}) {
    return Stream.periodic(interval, (_) async* {
      yield await getSystemOverview();
    }).asyncExpand((event) => event);
  }
}