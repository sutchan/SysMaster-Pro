/// 鏂囦欢鍚? system_info_service.dart
/// 鐗堟湰: 1.0.6
/// 鏇存柊鏃ユ湡: 2025-11-30
/// 鎻忚堪: 绯荤粺淇℃伅鏈嶅姟绫伙紝鐢ㄤ簬鑾峰彇绯荤粺淇℃伅
/// 浣滆€? Sut

import '../models/system_optimization.dart';
import 'package:flutter/material.dart'; // 瀵煎叆TimeOfDay

/// 绯荤粺鍩烘湰淇℃伅绫?class SystemBasicInfo {
  /// 鎿嶄綔绯荤粺鍚嶇О
  final String osName;
  /// 鎿嶄綔绯荤粺鐗堟湰
  final String osVersion;
  /// 鎿嶄綔绯荤粺鏋舵瀯
  final String osArchitecture;
  /// 璁＄畻鏈哄悕绉?  final String computerName;
  /// 鐢ㄦ埛鍚?  final String userName;
  /// 绯荤粺鍚姩鏃堕棿
  final DateTime bootTime;
  /// 绯荤粺杩愯鏃堕棿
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

/// 纾佺洏淇℃伅绫?class DiskInfo {
  /// 椹卞姩鍣ㄥ彿
  final String driveLetter;
  /// 椹卞姩鍣ㄥ悕绉?  final String name;
  /// 鏂囦欢绯荤粺
  final String fileSystem;
  /// 鎬诲ぇ灏?(瀛楄妭)
  final int totalSize;
  /// 鍙敤澶у皬 (瀛楄妭)
  final int freeSize;
  /// 宸茬敤澶у皬 (瀛楄妭)
  final int usedSize;
  /// 浣跨敤鐜?(%)
  final double usagePercent;
  /// 椹卞姩鍣ㄧ被鍨?  final String driveType;
  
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

/// 绯荤粺淇℃伅鏈嶅姟绫?class SystemInfoService {
  /// 鑾峰彇绯荤粺鍩烘湰淇℃伅
  Future<SystemBasicInfo> getSystemBasicInfo() async {
    // 妯℃嫙鑾峰彇绯荤粺鍩烘湰淇℃伅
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
  
  /// 鑾峰彇鍚姩椤逛俊鎭?  Future<List<StartupItem>> getStartupItems() async {
    // 妯℃嫙鑾峰彇鍚姩椤瑰垪琛?    await Future.delayed(const Duration(seconds: 1));
    
    return [
      StartupItem(
        id: '1',
        name: '寰俊',
        path: 'C:\\Program Files\\WeChat\\WeChat.exe',
        isEnabled: true,
        type: 'Application',
        score: 60,
        description: '寰俊鑱婂ぉ杞欢',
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
        description: 'QQ鑱婂ぉ杞欢',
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
        description: 'Google Chrome娴忚鍣?,
        size: 1024 * 1024 * 150,
        createTime: DateTime.now().subtract(const Duration(days: 90)),
        modifyTime: DateTime.now().subtract(const Duration(days: 5)),
      ),
    ];
  }
  
  /// 鑾峰彇鏈嶅姟淇℃伅
  Future<List<ServiceItem>> getServices() async {
    // 妯℃嫙鑾峰彇鏈嶅姟鍒楄〃
    await Future.delayed(const Duration(seconds: 1));
    
    return [
      ServiceItem(
        id: '1',
        name: 'wuauserv',
        displayName: 'Windows Update',
        description: '鍚敤妫€娴嬨€佷笅杞藉拰瀹夎Windows鏇存柊銆傚鏋滄鏈嶅姟琚鐢紝杩欏彴璁＄畻鏈哄皢鏃犳硶浣跨敤Windows Update鎴栧叾鑷姩鏇存柊鍔熻兘锛屼笖杩欎簺绋嬪簭灏嗘棤娉曚娇鐢╓indows Update浠ｇ悊(WUA)銆?,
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
        description: '浣跨敤绌洪棽缃戠粶甯﹀鍦ㄥ悗鍙颁紶杈撴枃浠躲€傚鏋滄湇鍔¤绂佺敤锛屼緥濡俉indows Update鍜孧SN Explorer鐨勫姛鑳藉皢鏃犳硶鑷姩涓嬭浇绋嬪簭鍜屽叾浠栦俊鎭€?,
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
        description: '灏嗘枃浠跺姞杞藉埌鍐呭瓨涓互渚跨◢鍚庢墦鍗般€?,
        status: ServiceStatus.stopped,
        startupType: ServiceStartupType.manual,
        score: 40,
        path: 'C:\\Windows\\system32\\spoolsv.exe',
        processId: null,
      ),
    ];
  }
  
  /// 鑾峰彇缃戠粶淇℃伅
  Future<NetworkInfo> getNetworkInfo() async {
    // 妯℃嫙鑾峰彇缃戠粶淇℃伅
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
          name: 'WiFi閫傞厤鍣?,
          description: 'Intel(R) Dual Band Wireless-AC 8265',
          isEnabled: true,
          ipAddresses: ['192.168.1.100', 'fe80::1234:5678:9abc:def0'],
          macAddress: '00:11:22:33:44:55',
          speed: 867,
        ),
        NetworkAdapter(
          name: '浠ュお缃戦€傞厤鍣?,
          description: 'Realtek PCIe GbE Family Controller',
          isEnabled: false,
          ipAddresses: [],
          macAddress: '66:77:88:99:aa:bb',
          speed: 1000,
        ),
      ],
    );
  }
  
  /// 鑾峰彇纾佺洏淇℃伅
  Future<List<DiskInfo>> getDisks() async {
    // 妯℃嫙鑾峰彇纾佺洏淇℃伅
    await Future.delayed(const Duration(seconds: 1));
    
    return [
      DiskInfo(
        driveLetter: 'C:',
        name: '绯荤粺鐩?,
        fileSystem: 'NTFS',
        totalSize: 1024 * 1024 * 1024 * 256, // 256 GB
        freeSize: 1024 * 1024 * 1024 * 128, // 128 GB
        usedSize: 1024 * 1024 * 1024 * 128, // 128 GB
        usagePercent: 50.0,
        driveType: 'Fixed',
      ),
      DiskInfo(
        driveLetter: 'D:',
        name: '鏁版嵁鐩?,
        fileSystem: 'NTFS',
        totalSize: 1024 * 1024 * 1024 * 512, // 512 GB
        freeSize: 1024 * 1024 * 1024 * 384, // 384 GB
        usedSize: 1024 * 1024 * 1024 * 128, // 128 GB
        usagePercent: 25.0,
        driveType: 'Fixed',
      ),
    ];
  }
  
  /// 鑾峰彇绯荤粺璁剧疆
  Future<SystemSettings> getSystemSettings() async {
    // 妯℃嫙鑾峰彇绯荤粺璁剧疆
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
            name: '骞宠　',
            description: '鍦ㄦ€ц兘鍜岃兘鑰椾箣闂村彇寰楀钩琛?,
            isActive: true,
          ),
          PowerPlan(
            id: '2',
            name: '楂樻€ц兘',
            description: '浼樺厛鑰冭檻鎬ц兘锛岃兘鑰楄緝楂?,
            isActive: false,
          ),
          PowerPlan(
            id: '3',
            name: '鑺傝兘',
            description: '浼樺厛鑰冭檻鑺傝兘锛屾€ц兘杈冧綆',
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

  /// 鑾峰彇绯荤粺姒傝淇℃伅
  Future<Map<String, dynamic>> getSystemOverview() async {
    // 妯℃嫙鑾峰彇绯荤粺姒傝淇℃伅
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
        'uptime': '2灏忔椂30鍒嗛挓',
        'hostname': 'DESKTOP-ABC123',
      },
      'processCount': 128,
    };
  }

  /// 鑾峰彇绯荤粺鍋ュ悍鐘舵€?  Future<Map<String, dynamic>> getSystemHealthStatus() async {
    // 妯℃嫙鑾峰彇绯荤粺鍋ュ悍鐘舵€?    await Future.delayed(const Duration(seconds: 1));
    
    return {
      'healthScore': 85,
      'healthStatus': '鑹ソ',
      'healthTips': [
        '绯荤粺杩愯姝ｅ父',
        '寤鸿瀹氭湡娓呯悊纾佺洏绌洪棿',
        '淇濇寔绯荤粺鏇存柊',
      ],
      'hardwareHealth': '鑹ソ',
      'softwareUpdateStatus': '宸叉洿鏂?,
      'securityStatus': '瀹夊叏',
    };
  }

  /// 鐩戝惉绯荤粺姒傝淇℃伅鍙樺寲
  Stream<Map<String, dynamic>> listenSystemOverview({required Duration interval}) {
    return Stream.periodic(interval, (_) async* {
      yield await getSystemOverview();
    }).asyncExpand((event) => event);
  }
}
