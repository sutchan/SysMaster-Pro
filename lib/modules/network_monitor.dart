import 'dart:io' as io;
import 'dart:io' if (dart.library.html) 'dart:html' as platform;
import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../modules/log_manager.dart';

/// 网络接口类型枚举
enum NetworkInterfaceType {
  wired,
  wireless,
  loopback,
  virtual,
  unknown
}

/// 网络接口信息类
class NetworkInterfaceInfo {
  final String name;
  final String description;
  final String macAddress;
  final NetworkInterfaceType type;
  final bool isActive;
  final List<String> ipv4Addresses;
  final List<String> ipv6Addresses;
  final int speedMbps;
  final int mtu;

  NetworkInterfaceInfo({
    required this.name,
    required this.description,
    required this.macAddress,
    required this.type,
    required this.isActive,
    required this.ipv4Addresses,
    required this.ipv6Addresses,
    required this.speedMbps,
    required this.mtu,
  });
  
  /// 转换为Map格式
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'macAddress': macAddress,
      'type': type.toString().split('.').last,
      'isActive': isActive,
      'ipv4Addresses': ipv4Addresses,
      'ipv6Addresses': ipv6Addresses,
      'speedMbps': speedMbps,
      'mtu': mtu,
    };
  }

  @override
  String toString() {
    return 'NetworkInterfaceInfo{name: $name, description: $description, macAddress: $macAddress, type: $type, isActive: $isActive}';
  }
}

/// 网络流量统计类
class NetworkTrafficStats {
  final String interfaceName;
  final int bytesSent;
  final int bytesReceived;
  final int packetsSent;
  final int packetsReceived;
  final int errorsReceived;
  final int errorsSent;
  final int droppedReceived;
  final int droppedSent;
  final DateTime timestamp;

  NetworkTrafficStats({
    required this.interfaceName,
    required this.bytesSent,
    required this.bytesReceived,
    required this.packetsSent,
    required this.packetsReceived,
    required this.errorsReceived,
    required this.errorsSent,
    required this.droppedReceived,
    required this.droppedSent,
    required this.timestamp,
  });
  
  /// 转换为Map格式
  Map<String, dynamic> toMap() {
    return {
      'interfaceName': interfaceName,
      'bytesSent': bytesSent,
      'bytesReceived': bytesReceived,
      'packetsSent': packetsSent,
      'packetsReceived': packetsReceived,
      'errorsReceived': errorsReceived,
      'errorsSent': errorsSent,
      'droppedReceived': droppedReceived,
      'droppedSent': droppedSent,
      'timestamp': timestamp.millisecondsSinceEpoch,
    };
  }

  // 计算与另一个流量统计对象之间的速率
  Map<String, double> calculateRates(NetworkTrafficStats previous) {
    final duration = timestamp.difference(previous.timestamp).inSeconds;
    if (duration <= 0) {
      return {
        'downloadSpeed': 0.0,
        'uploadSpeed': 0.0,
        'packetsSentRate': 0.0,
        'packetsReceivedRate': 0.0,
      };
    }

    final downloadBytesDelta = bytesReceived - previous.bytesReceived;
    final uploadBytesDelta = bytesSent - previous.bytesSent;
    final packetsSentDelta = packetsSent - previous.packetsSent;
    final packetsReceivedDelta = packetsReceived - previous.packetsReceived;

    return {
      'downloadSpeed': downloadBytesDelta / duration,
      'uploadSpeed': uploadBytesDelta / duration,
      'packetsSentRate': packetsSentDelta / duration,
      'packetsReceivedRate': packetsReceivedDelta / duration,
    };
  }
}

/// 网络连接信息类
class NetworkConnectionInfo {
  final String protocol;
  final String localAddress;
  final int localPort;
  final String remoteAddress;
  final int remotePort;
  final String state;
  final int processId;
  final String processName;

  NetworkConnectionInfo({
    required this.protocol,
    required this.localAddress,
    required this.localPort,
    required this.remoteAddress,
    required this.remotePort,
    required this.state,
    required this.processId,
    required this.processName,
  });
  
  /// 转换为Map格式
  Map<String, dynamic> toMap() {
    return {
      'protocol': protocol,
      'localAddress': localAddress,
      'localPort': localPort,
      'remoteAddress': remoteAddress,
      'remotePort': remotePort,
      'state': state,
      'processId': processId,
      'processName': processName,
    };
  }
}

/// 网络监控器类
class NetworkMonitor {
  /// 单例实例
  static final NetworkMonitor _instance = NetworkMonitor._internal();

  /// 上次流量统计数据
  Map<String, NetworkTrafficStats>? _lastTrafficStats;

  /// 流量监听定时器
  Timer? _trafficTimer;
  
  /// 监控状态标志
  bool _isMonitoringTraffic = false;
  
  /// 是否已初始化
  bool _isInitialized = false;

  /// 流量变化回调函数
  Function(Map<String, Map<String, double>>)? _onTrafficUpdate;

  /// 私有构造函数
  NetworkMonitor._internal();

  /// 获取单例实例
  factory NetworkMonitor() => _instance;

  /// 初始化网络监控器
  void initialize() {
    LogManager.logInfo('初始化网络监控器', 'NetworkMonitor');
    _isInitialized = true;
  }

  /// 获取是否已初始化
  bool get isInitialized => _isInitialized;

  /// 获取是否正在监控流量
  bool get isMonitoringTraffic => _isMonitoringTraffic;

  /// 开始监控网络流量
  void startTrafficMonitoring({
    Duration interval = const Duration(seconds: 1),
    required Function(Map<String, Map<String, double>>) onUpdate,
  }) {
    LogManager.logInfo('开始监控网络流量，间隔: ${interval.inSeconds}秒', 'NetworkMonitor');
    
    _onTrafficUpdate = onUpdate;
    
    // 停止之前的定时器
    _stopTrafficMonitoring();
    
    // 立即获取一次初始数据
    _updateTrafficStats();
    
    // 设置定时器
    _trafficTimer = Timer.periodic(interval, (_) {
      _updateTrafficStats();
    });
  }

  /// 停止监控网络流量
  void stopTrafficMonitoring() {
    LogManager.logInfo('停止监控网络流量', 'NetworkMonitor');
    _stopTrafficMonitoring();
  }

  /// 内部停止监控方法
  void _stopTrafficMonitoring() {
    _trafficTimer?.cancel();
    _trafficTimer = null;
  }

  /// 更新流量统计数据
  Future<void> _updateTrafficStats() async {
    try {
      final currentStats = await getNetworkTrafficStats();
      if (currentStats.isEmpty) return;

      if (_lastTrafficStats != null && _onTrafficUpdate != null) {
        final rates = <String, Map<String, double>>{};
        
        // 计算每个接口的速率
        for (final interfaceName in currentStats.keys) {
          final currentStat = currentStats[interfaceName];
          final previousStat = _lastTrafficStats![interfaceName];
          
          if (currentStat != null && previousStat != null) {
            rates[interfaceName] = currentStat.calculateRates(previousStat);
          }
        }
        
        // 调用回调函数
        _onTrafficUpdate!(rates);
      }
      
      // 更新上次统计数据
      _lastTrafficStats = currentStats;
    } catch (e) {
      LogManager.logError('更新流量统计失败: $e', 'NetworkMonitor');
    }
  }

  /// 获取网络接口信息列表
  Future<List<NetworkInterfaceInfo>> getNetworkInterfaces() async {
    LogManager.logInfo('获取网络接口信息', 'NetworkMonitor');
    
    try {
      if (!kIsWeb && io.Platform.isWindows) {
        return await _getWindowsNetworkInterfaces();
      } else if (!kIsWeb && io.Platform.isLinux) {
        return await _getLinuxNetworkInterfaces();
      } else if (!kIsWeb && io.Platform.isMacOS) {
        return await _getMacOSNetworkInterfaces();
      } else {
        LogManager.logDebug('当前操作系统平台: ${!kIsWeb ? io.Platform.operatingSystem : 'Web'}', 'NetworkMonitor');
        return [];
      }
    } catch (e) {
      LogManager.logError('获取网络接口信息失败: $e', 'NetworkMonitor');
      return [];
    }
  }

  /// 获取Windows网络接口信息
  Future<List<NetworkInterfaceInfo>> _getWindowsNetworkInterfaces() async {
    // Web平台不支持Process API
    if (kIsWeb) {
      LogManager.logDebug('Web平台不支持获取Windows网络接口信息', 'NetworkMonitor');
      return [];
    }
    
    final interfaces = <NetworkInterfaceInfo>[];
    
    try {
      LogManager.logDebug('开始获取Windows网络接口信息', 'NetworkMonitor');
      // 使用PowerShell获取网络接口信息
      final result = await io.Process.run(
        'powershell',
        [
          '-Command',
          'Get-NetAdapter | Select-Object Name, Description, MacAddress, Status, LinkSpeed, Mtu, InterfaceType | ConvertTo-Json'
        ],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      
      if (result.exitCode == 0 && result.stdout.isNotEmpty) {
        final jsonData = jsonDecode(result.stdout);
        
        // 处理单个接口和多个接口的情况
        final List<dynamic> adapters;
        if (jsonData is List) {
          adapters = jsonData;
        } else if (jsonData is Map) {
          adapters = [jsonData];
        } else {
          return interfaces;
        }
        
        for (final adapter in adapters) {
          // 解析接口类型
          NetworkInterfaceType interfaceType = NetworkInterfaceType.unknown;
          final typeValue = adapter['InterfaceType'];
          if (typeValue is String) {
            if (typeValue.contains('Ethernet')) {
              interfaceType = NetworkInterfaceType.wired;
            } else if (typeValue.contains('Wireless')) {
              interfaceType = NetworkInterfaceType.wireless;
            } else if (typeValue.contains('Loopback')) {
              interfaceType = NetworkInterfaceType.loopback;
            } else if (typeValue.contains('Virtual')) {
              interfaceType = NetworkInterfaceType.virtual;
            }
          }
          
          // 获取IP地址
          final ipv4Addresses = <String>[];
          final ipv6Addresses = <String>[];
          
          final ipResult = await io.Process.run(
            'powershell',
            [
              '-Command',
              "Get-NetIPAddress -InterfaceAlias \"${adapter['Name']}\" | Select-Object IPAddress, AddressFamily | ConvertTo-Json"
            ],
            stdoutEncoding: utf8,
            stderrEncoding: utf8,
          );
          
          if (ipResult.exitCode == 0 && ipResult.stdout.isNotEmpty) {
            final ipJsonData = jsonDecode(ipResult.stdout);
            
            // 处理单个IP和多个IP的情况
            final List<dynamic> ips;
            if (ipJsonData is List) {
              ips = ipJsonData;
            } else if (ipJsonData is Map) {
              ips = [ipJsonData];
            } else {
              ips = [];
            }
            
            for (final ip in ips) {
              if (ip['AddressFamily'] == 2) {
                ipv4Addresses.add(ip['IPAddress']);
              } else if (ip['AddressFamily'] == 23) {
                ipv6Addresses.add(ip['IPAddress']);
              }
            }
          }
          
          // 解析网速
          int speedMbps = 0;
          final speedStr = adapter['LinkSpeed'];
          if (speedStr is String) {
            final match = RegExp(r'(\d+)').firstMatch(speedStr);
            if (match != null) {
              speedMbps = int.tryParse(match.group(1)!) ?? 0;
            }
          }
          
          interfaces.add(NetworkInterfaceInfo(
            name: adapter['Name'] ?? '',
            description: adapter['Description'] ?? '',
            macAddress: adapter['MacAddress'] ?? '',
            type: interfaceType,
            isActive: adapter['Status'] == 'Up',
            ipv4Addresses: ipv4Addresses,
            ipv6Addresses: ipv6Addresses,
            speedMbps: speedMbps,
            mtu: adapter['Mtu'] ?? 1500,
          ));
        }
      }
    } catch (e) {
      LogManager.logError('获取Windows网络接口信息失败: $e', 'NetworkMonitor');
    }
    
    return interfaces;
  }

  /// 获取Linux网络接口信息
  Future<List<NetworkInterfaceInfo>> _getLinuxNetworkInterfaces() async {
    // Web平台不支持文件系统操作
    if (kIsWeb) {
      LogManager.logDebug('Web平台不支持获取Linux网络接口信息', 'NetworkMonitor');
      return [];
    }
    
    final interfaces = <NetworkInterfaceInfo>[];
    
    try {
      // 读取/proc/net/dev获取网络接口信息
    final devFile = io.File('/proc/net/dev');
      final content = await devFile.readAsString();
      
      final lines = content.split('\n');
      
      // 跳过标题行
      for (int i = 2; i < lines.length; i++) {
        final line = lines[i].trim();
        if (line.isEmpty) continue;
        
        final parts = line.split(':');
        if (parts.length < 2) continue;
        
        final interfaceName = parts[0].trim();
        
        // 获取接口详细信息
        final info = await _getLinuxInterfaceDetails(interfaceName);
        if (info != null) {
          interfaces.add(info);
        }
      }
    } catch (e) {
      LogManager.logError('获取Linux网络接口信息失败: $e', 'NetworkMonitor');
    }
    
    return interfaces;
  }

  /// 获取Linux接口详细信息
  Future<NetworkInterfaceInfo?> _getLinuxInterfaceDetails(String interfaceName) async {
    try {
      // 确定接口类型
      NetworkInterfaceType type = NetworkInterfaceType.unknown;
      
      if (interfaceName == 'lo') {
        type = NetworkInterfaceType.loopback;
      } else {
        // 检查是否为无线接口
      final wirelessPath = io.Directory('/sys/class/net/$interfaceName/wireless');
        if (await wirelessPath.exists()) {
          type = NetworkInterfaceType.wireless;
        } else {
          // 检查是否为虚拟接口
      final virtualFile = io.File('/sys/class/net/$interfaceName/device');
          if (!await virtualFile.exists()) {
            type = NetworkInterfaceType.virtual;
          } else {
            type = NetworkInterfaceType.wired;
          }
        }
      }
      
      // 获取MAC地址
      final macFile = io.File('/sys/class/net/$interfaceName/address');
      String macAddress = '';
      if (await macFile.exists()) {
        macAddress = await macFile.readAsString().then((value) => value.trim());
      }
      
      // 获取MTU
      final mtuFile = io.File('/sys/class/net/$interfaceName/mtu');
      int mtu = 1500;
      if (await mtuFile.exists()) {
        final mtuStr = await mtuFile.readAsString().then((value) => value.trim());
        mtu = int.tryParse(mtuStr) ?? 1500;
      }
      
      // 检查接口是否激活
      final operstateFile = io.File('/sys/class/net/$interfaceName/operstate');
      bool isActive = false;
      if (await operstateFile.exists()) {
        final state = await operstateFile.readAsString().then((value) => value.trim());
        isActive = state == 'up';
      }
      
      // 获取IP地址
      final ipv4Addresses = <String>[];
      final ipv6Addresses = <String>[];
      
      if (!kIsWeb) {
        final interfaces = await io.NetworkInterface.list();
        for (final interface in interfaces) {
          if (interface.name == interfaceName) {
            for (final address in interface.addresses) {
              if (address.address.contains(':')) {
                ipv6Addresses.add(address.address);
              } else {
                ipv4Addresses.add(address.address);
              }
            }
            break;
          }
        }
      }
      
      // 获取网速（需要sudo权限）
      int speedMbps = 0;
      if (!kIsWeb) {
        try {
          final result = await io.Process.run(
          'cat',
          ['/sys/class/net/$interfaceName/speed'],
          stdoutEncoding: utf8,
        );
        if (result.exitCode == 0) {
          speedMbps = int.tryParse(result.stdout.trim()) ?? 0;
        }
        } catch (e) {
          // 获取速度失败，忽略错误
        }
      }
      
      return NetworkInterfaceInfo(
        name: interfaceName,
        description: interfaceName, // Linux上没有直接的描述信息
        macAddress: macAddress,
        type: type,
        isActive: isActive,
        ipv4Addresses: ipv4Addresses,
        ipv6Addresses: ipv6Addresses,
        speedMbps: speedMbps,
        mtu: mtu,
      );
    } catch (e) {
      LogManager.logError('获取Linux接口详细信息失败: $e', 'NetworkMonitor');
      return null;
    }
  }

  /// 获取MacOS网络接口信息
  Future<List<NetworkInterfaceInfo>> _getMacOSNetworkInterfaces() async {
    // Web平台不支持Process API
    if (kIsWeb) {
      LogManager.logDebug('Web平台不支持获取MacOS网络接口信息', 'NetworkMonitor');
      return [];
    }
    
    final interfaces = <NetworkInterfaceInfo>[];
    
    try {
      // 使用networksetup命令获取接口信息
      final result = await io.Process.run(
        'networksetup',
        ['-listallhardwareports'],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      
      if (result.exitCode == 0) {
        final output = result.stdout;
        final sections = output.split('\n\n');
        
        for (final section in sections) {
          if (section.isEmpty) continue;
          
          final lines = section.split('\n');
          String name = '';
          String description = '';
          String macAddress = '';
          
          for (final line in lines) {
            if (line.startsWith('Hardware Port:')) {
              description = line.substring('Hardware Port:'.length).trim();
            } else if (line.startsWith('Device:')) {
              name = line.substring('Device:'.length).trim();
            } else if (line.startsWith('Ethernet Address:')) {
              macAddress = line.substring('Ethernet Address:'.length).trim();
            }
          }
          
          if (name.isNotEmpty) {
            // 确定接口类型
            NetworkInterfaceType type = NetworkInterfaceType.unknown;
            if (name == 'lo0') {
              type = NetworkInterfaceType.loopback;
            } else if (name.startsWith('en')) {
              type = NetworkInterfaceType.wired;
            } else if (name.startsWith('wi')) {
              type = NetworkInterfaceType.wireless;
            } else if (name.startsWith('utun')) {
              type = NetworkInterfaceType.virtual;
            }
            
            // 检查接口是否激活
            final statusResult = await io.Process.run(
              'ifconfig',
              [name],
              stdoutEncoding: utf8,
            );
            bool isActive = statusResult.stdout.contains('status: active');
            
            // 获取IP地址
            final ipv4Addresses = <String>[];
            final ipv6Addresses = <String>[];
            
            final ifconfigResult = await io.Process.run(
              'ifconfig',
              [name],
              stdoutEncoding: utf8,
            );
            
            final ifconfigOutput = ifconfigResult.stdout;
            // 匹配IPv4地址
            final ipv4Regex = RegExp(r'inet\s+([\d.]+)');
            final ipv4Matches = ipv4Regex.allMatches(ifconfigOutput);
            for (final match in ipv4Matches) {
              if (match.groupCount >= 1) {
                ipv4Addresses.add(match.group(1)!);
              }
            }
            
            // 匹配IPv6地址
            final ipv6Regex = RegExp(r'inet6\s+([a-fA-F0-9:]+)');
            final ipv6Matches = ipv6Regex.allMatches(ifconfigOutput);
            for (final match in ipv6Matches) {
              if (match.groupCount >= 1) {
                ipv6Addresses.add(match.group(1)!);
              }
            }
            
            // 获取MTU
            int mtu = 1500;
            final mtuRegex = RegExp(r'mtu\s+(\d+)');
            final mtuMatch = mtuRegex.firstMatch(ifconfigOutput);
            if (mtuMatch != null && mtuMatch.groupCount >= 1) {
              mtu = int.tryParse(mtuMatch.group(1)!) ?? 1500;
            }
            
            // 获取网速
            int speedMbps = 0;
            try {
              // 使用system_profiler获取网络接口详细信息
              final spResult = await io.Process.run(
                'system_profiler',
                ['SPNetworkDataType'],
                stdoutEncoding: utf8,
              );
              
              final spOutput = spResult.stdout;
              // 查找当前接口的网速信息
              final speedRegex = RegExp(r'Link Speed: ([\d]+) Mbps');
              final sectionRegex = RegExp(r'\b$name\b[\s\S]+?(?=\n\n\S|$)');
              final sectionMatch = sectionRegex.firstMatch(spOutput);
              
              if (sectionMatch != null) {
                final section = sectionMatch.group(0)!;
                final speedMatch = speedRegex.firstMatch(section);
                if (speedMatch != null && speedMatch.groupCount >= 1) {
                  speedMbps = int.tryParse(speedMatch.group(1)!) ?? 0;
                }
              }
              
              // 如果system_profiler失败，尝试使用networksetup
              if (speedMbps == 0) {
                final nsResult = await io.Process.run(
                  'networksetup',
                  ['-getlinkstatus', name],
                  stdoutEncoding: utf8,
                );
                
                if (nsResult.stdout.contains('Active') && name.startsWith('en')) {
                  // 假设有线网络的默认速度
                  speedMbps = 1000; // 默认1Gbps
                } else if (nsResult.stdout.contains('Active') && name.startsWith('wi')) {
                  // 假设无线网络的默认速度
                  speedMbps = 54; // 默认54Mbps
                }
              }
            } catch (e) {
              LogManager.logDebug('获取MacOS网络接口速度失败: $e', 'NetworkMonitor');
            }
            
            interfaces.add(NetworkInterfaceInfo(
              name: name,
              description: description,
              macAddress: macAddress,
              type: type,
              isActive: isActive,
              ipv4Addresses: ipv4Addresses,
              ipv6Addresses: ipv6Addresses,
              speedMbps: speedMbps,
              mtu: mtu,
            ));
          }
        }
      }
    } catch (e) {
      LogManager.logError('获取MacOS网络接口信息失败: $e', 'NetworkMonitor');
    }
    
    return interfaces;
  }

  /// 获取网络流量统计信息
  Future<Map<String, NetworkTrafficStats>> getNetworkTrafficStats() async {
    LogManager.logInfo('获取网络流量统计信息', 'NetworkMonitor');
    
    final stats = <String, NetworkTrafficStats>{};
    
    try {
      if (!kIsWeb && io.Platform.isWindows) {
        final windowsStats = await _getWindowsNetworkTrafficStats();
        stats.addAll(windowsStats);
      } else if (!kIsWeb && io.Platform.isLinux) {
        final linuxStats = await _getLinuxNetworkTrafficStats();
        stats.addAll(linuxStats);
      } else if (!kIsWeb && io.Platform.isMacOS) {
        final macosStats = await _getMacOSNetworkTrafficStats();
        stats.addAll(macosStats);
      }
    } catch (e) {
      LogManager.logError('获取网络流量统计失败: $e', 'NetworkMonitor');
    }
    
    return stats;
  }

  /// 获取Windows网络流量统计
  Future<Map<String, NetworkTrafficStats>> _getWindowsNetworkTrafficStats() async {
    final stats = <String, NetworkTrafficStats>{};
    
    try {
      // 使用PowerShell获取网络适配器统计信息
      final result = await io.Process.run(
        'powershell',
        [
          '-Command',
          'Get-NetAdapterStatistics | Select-Object Name, ReceivedBytes, SentBytes, ReceivedUnicastPackets, SentUnicastPackets, ReceivedDiscarded, SentDiscarded, ReceivedErrors, SentErrors | ConvertTo-Json'
        ],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      
      if (result.exitCode == 0 && result.stdout.isNotEmpty) {
        final jsonData = jsonDecode(result.stdout);
        
        // 处理单个接口和多个接口的情况
        final List<dynamic> adapters;
        if (jsonData is List) {
          adapters = jsonData;
        } else if (jsonData is Map) {
          adapters = [jsonData];
        } else {
          return stats;
        }
        
        for (final adapter in adapters) {
          final name = adapter['Name'];
          if (name != null) {
            stats[name] = NetworkTrafficStats(
              interfaceName: name,
              bytesSent: adapter['SentBytes'] ?? 0,
              bytesReceived: adapter['ReceivedBytes'] ?? 0,
              packetsSent: adapter['SentUnicastPackets'] ?? 0,
              packetsReceived: adapter['ReceivedUnicastPackets'] ?? 0,
              errorsReceived: adapter['ReceivedErrors'] ?? 0,
              errorsSent: adapter['SentErrors'] ?? 0,
              droppedReceived: adapter['ReceivedDiscarded'] ?? 0,
              droppedSent: adapter['SentDiscarded'] ?? 0,
              timestamp: DateTime.now(),
            );
          }
        }
      }
    } catch (e) {
      LogManager.logError('获取Windows网络流量统计失败: $e', 'NetworkMonitor');
    }
    
    return stats;
  }

  /// 获取Linux网络流量统计
  Future<Map<String, NetworkTrafficStats>> _getLinuxNetworkTrafficStats() async {
    final stats = <String, NetworkTrafficStats>{};
    
    try {
      // 读取/proc/net/dev获取流量统计
    final devFile = io.File('/proc/net/dev');
      final content = await devFile.readAsString();
      
      final lines = content.split('\n');
      
      // 跳过标题行
      for (int i = 2; i < lines.length; i++) {
        final line = lines[i].trim();
        if (line.isEmpty) continue;
        
        final parts = line.split(':');
        if (parts.length < 2) continue;
        
        final interfaceName = parts[0].trim();
        final values = parts[1].trim().split(RegExp(r'\s+'));
        
        if (values.length >= 16) {
          stats[interfaceName] = NetworkTrafficStats(
            interfaceName: interfaceName,
            bytesReceived: int.tryParse(values[0]) ?? 0,
            packetsReceived: int.tryParse(values[1]) ?? 0,
            errorsReceived: int.tryParse(values[2]) ?? 0,
            droppedReceived: int.tryParse(values[3]) ?? 0,
            bytesSent: int.tryParse(values[8]) ?? 0,
            packetsSent: int.tryParse(values[9]) ?? 0,
            errorsSent: int.tryParse(values[10]) ?? 0,
            droppedSent: int.tryParse(values[11]) ?? 0,
            timestamp: DateTime.now(),
          );
        }
      }
    } catch (e) {
      LogManager.logError('获取Linux网络流量统计失败: $e', 'NetworkMonitor');
    }
    
    return stats;
  }

  /// 获取MacOS网络流量统计
  Future<Map<String, NetworkTrafficStats>> _getMacOSNetworkTrafficStats() async {
    final stats = <String, NetworkTrafficStats>{};
    
    try {
      // 使用netstat命令获取基本网络统计
      final result = await io.Process.run(
        'netstat',
        ['-ibn'],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      
      if (result.exitCode == 0) {
        final lines = result.stdout.split('\n');
        
        // 尝试通过sysctl获取更详细的错误和丢包信息
        final sysctlResult = await io.Process.run(
          'sysctl',
          ['-a'],
          stdoutEncoding: utf8,
        );
        
        final sysctlOutput = sysctlResult.stdout;
        
        // 跳过标题行
        for (int i = 1; i < lines.length; i++) {
          final line = lines[i].trim();
          if (line.isEmpty || line.startsWith('--')) continue;
          
          final parts = line.split(RegExp(r'\s+'));
          if (parts.length >= 10) {
            final interfaceName = parts[0];
            
            // 尝试从sysctl获取更准确的错误和丢包数据
            int errorsReceived = int.tryParse(parts[2]) ?? 0;
            int errorsSent = errorsReceived; // 默认为接收错误值
            int droppedReceived = 0;
            int droppedSent = 0;
            
            // 从sysctl输出中提取更详细的统计信息
            final interfaceRegex = RegExp(r'net\.stat\.interface\.$interfaceName\.(.+?)=(\d+)');
            final matches = interfaceRegex.allMatches(sysctlOutput);
            
            for (final match in matches) {
              if (match.groupCount >= 2) {
                final key = match.group(1)!;
                final value = int.tryParse(match.group(2)!) ?? 0;
                
                // 根据sysctl键名映射到对应的统计数据
                if (key == 'ierrors') {
                  errorsReceived = value;
                } else if (key == 'oerrors') {
                  errorsSent = value;
                } else if (key == 'idrops') {
                  droppedReceived = value;
                } else if (key == 'odrops') {
                  droppedSent = value;
                }
              }
            }
            
            stats[interfaceName] = NetworkTrafficStats(
              interfaceName: interfaceName,
              bytesSent: int.tryParse(parts[7]) ?? 0,
              bytesReceived: int.tryParse(parts[5]) ?? 0,
              packetsSent: int.tryParse(parts[6]) ?? 0,
              packetsReceived: int.tryParse(parts[4]) ?? 0,
              errorsReceived: errorsReceived,
              errorsSent: errorsSent,
              droppedReceived: droppedReceived,
              droppedSent: droppedSent,
              timestamp: DateTime.now(),
            );
          }
        }
      }
    } catch (e) {
      LogManager.logError('获取MacOS网络流量统计失败: $e', 'NetworkMonitor');
    }
    
    return stats;
  }

  /// 获取网络连接信息
  Future<List<NetworkConnectionInfo>> getNetworkConnections() async {
    LogManager.logInfo('获取网络连接信息', 'NetworkMonitor');
    
    final connections = <NetworkConnectionInfo>[];
    
    try {
      if (!kIsWeb && io.Platform.isWindows) {
        final windowsConnections = await _getWindowsNetworkConnections();
        connections.addAll(windowsConnections);
      } else if (!kIsWeb && io.Platform.isLinux) {
        final linuxConnections = await _getLinuxNetworkConnections();
        connections.addAll(linuxConnections);
      } else if (!kIsWeb && io.Platform.isMacOS) {
        final macosConnections = await _getMacOSNetworkConnections();
        connections.addAll(macosConnections);
      }
    } catch (e) {
      LogManager.logError('获取网络连接信息失败: $e', 'NetworkMonitor');
    }
    
    return connections;
  }

  /// 获取Windows网络连接信息
  Future<List<NetworkConnectionInfo>> _getWindowsNetworkConnections() async {
    final connections = <NetworkConnectionInfo>[];
    
    try {
      // 使用PowerShell获取网络连接
      final result = await io.Process.run(
        'powershell',
        [
          '-Command',
          'Get-NetTCPConnection | Select-Object LocalAddress, LocalPort, RemoteAddress, RemotePort, State, OwningProcess | ConvertTo-Json'
        ],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      
      if (result.exitCode == 0 && result.stdout.isNotEmpty) {
        final jsonData = jsonDecode(result.stdout);
        
        // 处理单个连接和多个连接的情况
        final List<dynamic> tcpConnections;
        if (jsonData is List) {
          tcpConnections = jsonData;
        } else if (jsonData is Map) {
          tcpConnections = [jsonData];
        } else {
          tcpConnections = [];
        }
        
        // 获取进程ID到进程名称的映射
        final processMap = <int, String>{};
        final processResult = await io.Process.run(
          'powershell',
          [
            '-Command',
            'Get-Process | Select-Object Id, ProcessName | ConvertTo-Json'
          ],
          stdoutEncoding: utf8,
        );
        
        if (processResult.exitCode == 0 && processResult.stdout.isNotEmpty) {
          final processJsonData = jsonDecode(processResult.stdout);
          
          final List<dynamic> processes;
          if (processJsonData is List) {
            processes = processJsonData;
          } else if (processJsonData is Map) {
            processes = [processJsonData];
          } else {
            processes = [];
          }
          
          for (final process in processes) {
            final processId = process['Id'];
            final processName = process['ProcessName'];
            if (processId is int && processName is String) {
              processMap[processId] = processName;
            }
          }
        }
        
        // 处理TCP连接
        for (final connection in tcpConnections) {
          final localAddress = connection['LocalAddress'] ?? '';
          final localPort = connection['LocalPort'] ?? 0;
          final remoteAddress = connection['RemoteAddress'] ?? '';
          final remotePort = connection['RemotePort'] ?? 0;
          final state = connection['State'] ?? '';
          final processId = connection['OwningProcess'] ?? 0;
          
          connections.add(NetworkConnectionInfo(
            protocol: 'TCP',
            localAddress: localAddress,
            localPort: localPort,
            remoteAddress: remoteAddress,
            remotePort: remotePort,
            state: state,
            processId: processId,
            processName: processMap[processId] ?? '',
          ));
        }
        
        // 获取UDP连接
        final udpResult = await io.Process.run(
          'powershell',
          [
            '-Command',
            'Get-NetUDPEndpoint | Select-Object LocalAddress, LocalPort, OwningProcess | ConvertTo-Json'
          ],
          stdoutEncoding: utf8,
        );
        
        if (udpResult.exitCode == 0 && udpResult.stdout.isNotEmpty) {
          final udpJsonData = jsonDecode(udpResult.stdout);
          
          // 处理单个UDP端点和多个UDP端点的情况
          final List<dynamic> udpEndpoints;
          if (udpJsonData is List) {
            udpEndpoints = udpJsonData;
          } else if (udpJsonData is Map) {
            udpEndpoints = [udpJsonData];
          } else {
            udpEndpoints = [];
          }
          
          // 处理UDP端点
          for (final endpoint in udpEndpoints) {
            final localAddress = endpoint['LocalAddress'] ?? '';
            final localPort = endpoint['LocalPort'] ?? 0;
            final processId = endpoint['OwningProcess'] ?? 0;
            
            connections.add(NetworkConnectionInfo(
              protocol: 'UDP',
              localAddress: localAddress,
              localPort: localPort,
              remoteAddress: '',
              remotePort: 0,
              state: 'LISTENING',
              processId: processId,
              processName: processMap[processId] ?? '',
            ));
          }
        }
      }
    } catch (e) {
      LogManager.logError('获取Windows网络连接信息失败: $e', 'NetworkMonitor');
    }
    
    return connections;
  }

  /// 获取Linux网络连接信息
  Future<List<NetworkConnectionInfo>> _getLinuxNetworkConnections() async {
    final connections = <NetworkConnectionInfo>[];
    
    try {
        // 使用netstat命令获取连接信息
        final result = await io.Process.run(
          'netstat',
          ['-tunapl'],
          stdoutEncoding: utf8,
          stderrEncoding: utf8,
        );
      
      if (result.exitCode == 0) {
        final lines = result.stdout.split('\n');
        
        // 跳过标题行
        for (int i = 2; i < lines.length; i++) {
          final line = lines[i].trim();
          if (line.isEmpty) continue;
          
          final parts = line.split(RegExp(r'\s+'));
          if (parts.length >= 7) {
            final protocol = parts[0];
            final localAddress = parts[3];
            final remoteAddress = parts[4];
            final state = protocol == 'udp' ? 'LISTENING' : parts[5];
            
            // 解析本地地址和端口
            String localAddr = '0.0.0.0';
            int localPort = 0;
            final localParts = localAddress.split(':');
            if (localParts.length >= 2) {
              localAddr = localParts.sublist(0, localParts.length - 1).join(':');
              localPort = int.tryParse(localParts.last) ?? 0;
            }
            
            // 解析远程地址和端口
            String remoteAddr = '';
            int remotePort = 0;
            final remoteParts = remoteAddress.split(':');
            if (remoteParts.length >= 2 && remoteAddress != '*:*') {
              remoteAddr = remoteParts.sublist(0, remoteParts.length - 1).join(':');
              remotePort = int.tryParse(remoteParts.last) ?? 0;
            }
            
            // 解析进程信息
            String processInfo = parts.length > 6 ? parts[6] : '';
            int processId = 0;
            String processName = '';
            
            final pidMatch = RegExp(r'(\d+)/').firstMatch(processInfo);
            if (pidMatch != null && pidMatch.groupCount >= 1) {
              processId = int.tryParse(pidMatch.group(1)!) ?? 0;
            }
            
            final nameMatch = RegExp(r'/(\S+)$').firstMatch(processInfo);
            if (nameMatch != null && nameMatch.groupCount >= 1) {
              processName = nameMatch.group(1)!;
            }
            
            connections.add(NetworkConnectionInfo(
              protocol: protocol.toUpperCase(),
              localAddress: localAddr,
              localPort: localPort,
              remoteAddress: remoteAddr,
              remotePort: remotePort,
              state: state,
              processId: processId,
              processName: processName,
            ));
          }
        }
      }
    } catch (e) {
      LogManager.logError('获取Linux网络连接信息失败: $e', 'NetworkMonitor');
    }
    
    return connections;
  }

  /// 获取MacOS网络连接信息
  Future<List<NetworkConnectionInfo>> _getMacOSNetworkConnections() async {
    final connections = <NetworkConnectionInfo>[];
    
    try {
        // 使用lsof命令获取网络连接
        final result = await io.Process.run(
          'lsof',
          ['-i', '-n', '-P'],
          stdoutEncoding: utf8,
          stderrEncoding: utf8,
        );
      
      if (result.exitCode == 0) {
        final lines = result.stdout.split('\n');
        
        // 跳过标题行
        for (int i = 1; i < lines.length; i++) {
          final line = lines[i].trim();
          if (line.isEmpty) continue;
          
          final parts = line.split(RegExp(r'\s+'));
          if (parts.length >= 9) {
            final processName = parts[0];
            final processId = int.tryParse(parts[1]) ?? 0;
            final protocolInfo = parts[8];
            
            // 解析协议信息
            final protocolMatch = RegExp(r'^(tcp|udp)').firstMatch(protocolInfo);
            final protocol = protocolMatch != null ? protocolMatch.group(1)!.toUpperCase() : 'UNKNOWN';
            
            // 解析地址信息
            String localAddress = '';
            int localPort = 0;
            String remoteAddress = '';
            int remotePort = 0;
            String state = 'LISTENING';
            
            // 处理TCP连接
            if (protocol == 'TCP') {
              final tcpMatch = RegExp(r'(\S+):(\d+)->(\S+):(\d+)\s*(\w+)').firstMatch(protocolInfo);
              if (tcpMatch != null && tcpMatch.groupCount >= 5) {
                localAddress = tcpMatch.group(1)!;
                localPort = int.tryParse(tcpMatch.group(2)!) ?? 0;
                remoteAddress = tcpMatch.group(3)!;
                remotePort = int.tryParse(tcpMatch.group(4)!) ?? 0;
                state = tcpMatch.group(5)!;
              }
            } 
            // 处理UDP连接
            else if (protocol == 'UDP') {
              final udpMatch = RegExp(r'(\S+):(\d+)').firstMatch(protocolInfo);
              if (udpMatch != null && udpMatch.groupCount >= 2) {
                localAddress = udpMatch.group(1)!;
                localPort = int.tryParse(udpMatch.group(2)!) ?? 0;
              }
            }
            
            connections.add(NetworkConnectionInfo(
              protocol: protocol,
              localAddress: localAddress,
              localPort: localPort,
              remoteAddress: remoteAddress,
              remotePort: remotePort,
              state: state,
              processId: processId,
              processName: processName,
            ));
          }
        }
      }
    } catch (e) {
      LogManager.logError('获取MacOS网络连接信息失败: $e', 'NetworkMonitor');
    }
    
    return connections;
  }

  /// 获取DNS服务器信息
  Future<List<String>> getDnsServers() async {
    LogManager.logInfo('获取DNS服务器信息', 'NetworkMonitor');
    
    final dnsServers = <String>[];
    
    try {
        if (!kIsWeb && io.Platform.isWindows) {
          final result = await io.Process.run(
            'powershell',
            [
              '-Command',
              'Get-NetIPConfiguration | Select-Object -ExpandProperty DNSServer | Select-Object -ExpandProperty ServerAddresses | ConvertTo-Json'
            ],
            stdoutEncoding: utf8,
            stderrEncoding: utf8,
          );
        
        if (result.exitCode == 0 && result.stdout.isNotEmpty) {
          final jsonData = jsonDecode(result.stdout);
          if (jsonData is List) {
            dnsServers.addAll(List<String>.from(jsonData));
          } else if (jsonData is String) {
            dnsServers.add(jsonData);
          }
        }
      } else if (!kIsWeb && (io.Platform.isLinux || io.Platform.isMacOS)) {
          // 读取/etc/resolv.conf
          final resolvFile = io.File('/etc/resolv.conf');
        if (await resolvFile.exists()) {
          final content = await resolvFile.readAsString();
          final lines = content.split('\n');
          
          for (final line in lines) {
            final trimmedLine = line.trim();
            if (trimmedLine.startsWith('nameserver')) {
              final parts = trimmedLine.split(RegExp(r'\s+'));
              if (parts.length >= 2) {
                dnsServers.add(parts[1]);
              }
            }
          }
        }
      }
    } catch (e) {
      LogManager.logError('获取DNS服务器信息失败: $e', 'NetworkMonitor');
    }
    
    return dnsServers;
  }

  /// 网络测速结果类
  class NetworkSpeedTestResult {
    final double downloadSpeed; // 下载速度 (字节/秒)
    final double uploadSpeed; // 上传速度 (字节/秒)
    final double latency; // 延迟 (毫秒)
    final int testDuration; // 测试持续时间 (秒)
    final DateTime timestamp; // 测试时间

    NetworkSpeedTestResult({
      required this.downloadSpeed,
      required this.uploadSpeed,
      required this.latency,
      required this.testDuration,
      required this.timestamp,
    });

    /// 转换为Map
    Map<String, dynamic> toMap() {
      return {
        'downloadSpeed': downloadSpeed,
        'uploadSpeed': uploadSpeed,
        'latency': latency,
        'testDuration': testDuration,
        'timestamp': timestamp.toIso8601String(),
      };
    }

    /// 格式化显示下载速度
    String formatDownloadSpeed() {
      if (downloadSpeed < 1024) {
        return '${downloadSpeed.toStringAsFixed(1)} B/s';
      } else if (downloadSpeed < 1024 * 1024) {
        return '${(downloadSpeed / 1024).toStringAsFixed(1)} KB/s';
      } else {
        return '${(downloadSpeed / (1024 * 1024)).toStringAsFixed(1)} MB/s';
      }
    }

    /// 格式化显示上传速度
    String formatUploadSpeed() {
      if (uploadSpeed < 1024) {
        return '${uploadSpeed.toStringAsFixed(1)} B/s';
      } else if (uploadSpeed < 1024 * 1024) {
        return '${(uploadSpeed / 1024).toStringAsFixed(1)} KB/s';
      } else {
        return '${(uploadSpeed / (1024 * 1024)).toStringAsFixed(1)} MB/s';
      }
    }
  }

  /// 执行网络测速
  Future<NetworkSpeedTestResult> runNetworkSpeedTest({
    Duration testDuration = const Duration(seconds: 5),
    String testServerUrl = 'https://www.google.com',
    int pingCount = 5,
  }) async {
    try {
      // 测量延迟
      double totalLatency = 0;
      int successfulPings = 0;
      
      for (int i = 0; i < pingCount; i++) {
        try {
          final stopwatch = Stopwatch()..start();
          final request = await HttpClient().getUrl(Uri.parse(testServerUrl));
          request.connectionTimeout = Duration(seconds: 2);
          final response = await request.close();
          await response.drain();
          stopwatch.stop();
          
          totalLatency += stopwatch.elapsedMilliseconds;
          successfulPings++;
        } catch (e) {
          // 忽略单次ping失败
          continue;
        }
      }
      
      double latency = successfulPings > 0 ? totalLatency / successfulPings : 0;
      
      // 测量下载速度
      final downloadSpeed = await _measureDownloadSpeed(testDuration);
      
      // 测量上传速度（简化实现）
      final uploadSpeed = await _measureUploadSpeed(testDuration);
      
      return NetworkSpeedTestResult(
        downloadSpeed: downloadSpeed,
        uploadSpeed: uploadSpeed,
        latency: latency,
        testDuration: testDuration.inSeconds,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      LogManager.logError('网络测速失败: $e', 'NetworkMonitor');
      rethrow;
    }
  }

  /// 测量下载速度
  Future<double> _measureDownloadSpeed(Duration duration) async {
    try {
      final testFileUrl = 'https://www.google.com/images/branding/googlelogo/1x/googlelogo_color_272x92dp.png';
      final startTime = DateTime.now();
      int totalBytes = 0;
      
      while (DateTime.now().difference(startTime) < duration) {
        try {
          final client = HttpClient();
          final request = await client.getUrl(Uri.parse(testFileUrl));
          request.connectionTimeout = Duration(seconds: 2);
          final response = await request.close();
          
          await response.listen((data) {
            totalBytes += data.length;
          }).asFuture();
          
          client.close();
        } catch (e) {
          // 忽略单次下载错误
          continue;
        }
        
        // 短暂暂停避免过密请求
        await Future.delayed(Duration(milliseconds: 100));
      }
      
      final elapsedSeconds = DateTime.now().difference(startTime).inMilliseconds / 1000.0;
      return elapsedSeconds > 0 ? totalBytes / elapsedSeconds : 0;
    } catch (e) {
      LogManager.logError('测量下载速度失败: $e', 'NetworkMonitor');
      return 0;
    }
  }

  /// 测量上传速度
  Future<double> _measureUploadSpeed(Duration duration) async {
    try {
      // 创建一个1MB的测试数据
      final testData = List<int>.filled(1024 * 1024, 0);
      final startTime = DateTime.now();
      int totalBytes = 0;
      
      while (DateTime.now().difference(startTime) < duration) {
        try {
          final client = HttpClient();
          final request = await client.postUrl(Uri.parse('https://httpbin.org/post'));
          request.headers.contentType = ContentType.binary;
          request.headers.contentLength = testData.length;
          request.writeFrom(testData);
          final response = await request.close();
          await response.drain();
          totalBytes += testData.length;
          client.close();
        } catch (e) {
          // 忽略单次上传错误
          continue;
        }
        
        // 短暂暂停避免过密请求
        await Future.delayed(Duration(milliseconds: 100));
      }
      
      final elapsedSeconds = DateTime.now().difference(startTime).inMilliseconds / 1000.0;
      return elapsedSeconds > 0 ? totalBytes / elapsedSeconds : 0;
    } catch (e) {
      LogManager.logError('测量上传速度失败: $e', 'NetworkMonitor');
      return 0;
    }
  }

  /// 释放网络资源
  void dispose() {
    LogManager.logInfo('释放网络监控器资源', 'NetworkMonitor');
    stopTrafficMonitoring();
  }
}
