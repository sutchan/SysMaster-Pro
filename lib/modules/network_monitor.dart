import 'dart:async';
import 'dart:convert';
import 'dart:io' as io;
import 'dart:math';
import 'dart:typed_data';
import 'dart:io'; // 娣诲姞HttpClient闇€瑕佺殑import

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../utils/log_manager.dart';

/// 网络接口类型枚举
enum NetworkInterfaceType {
  wifi,       // 无线网络
  ethernet,   // 有线网络
  mobile,     // 移动网络
  loopback,   // 回环网络
  bluetooth,  // 蓝牙网络
  vpn,        // VPN网络
  other       // 其他类型
}

/// 网络接口信息类
class NetworkInterfaceInfo {
  final String name;           // 接口名称
  final String description;    // 接口描述
  final String macAddress;     // MAC地址
  final NetworkInterfaceType type; // 接口类型
  final bool isActive;         // 是否活动
  final List<String> ipv4Addresses; // IPv4地址列表
  final List<String> ipv6Addresses; // IPv6地址列表
  final int speedMbps;         // 连接速度(Mbps)
  final int mtu;               // MTU值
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

  /// 转换为Map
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

  /// 从Map创建实例
  factory NetworkInterfaceInfo.fromMap(Map<String, dynamic> map) {
    return NetworkInterfaceInfo(
      name: map['name'],
      description: map['description'],
      macAddress: map['macAddress'],
      type: NetworkInterfaceType.values.firstWhere(
        (e) => e.toString().split('.').last == map['type'],
        orElse: () => NetworkInterfaceType.other,
      ),
      isActive: map['isActive'],
      ipv4Addresses: List<String>.from(map['ipv4Addresses']),
      ipv6Addresses: List<String>.from(map['ipv6Addresses']),
      speedMbps: map['speedMbps'],
      mtu: map['mtu'],
    );
  }
}

/// 网络流量统计类
class NetworkTrafficStats {
  final String interfaceName;    // 接口名称
  final int bytesSent;           // 发送字节数
  final int bytesReceived;       // 接收字节数
  final int packetsSent;         // 发送数据包数
  final int packetsReceived;     // 接收数据包数
  final int errorsSent;          // 发送错误数
  final int errorsReceived;      // 接收错误数
  final int droppedSent;         // 丢弃的发送包数
  final int droppedReceived;     // 丢弃的接收包数
  final DateTime timestamp;      // 统计时间戳
  NetworkTrafficStats({
    required this.interfaceName,
    required this.bytesSent,
    required this.bytesReceived,
    required this.packetsSent,
    required this.packetsReceived,
    required this.errorsSent,
    required this.errorsReceived,
    required this.droppedSent,
    required this.droppedReceived,
    required this.timestamp,
  });

  /// 转换为Map
  Map<String, dynamic> toMap() {
    return {
      'interfaceName': interfaceName,
      'bytesSent': bytesSent,
      'bytesReceived': bytesReceived,
      'packetsSent': packetsSent,
      'packetsReceived': packetsReceived,
      'errorsSent': errorsSent,
      'errorsReceived': errorsReceived,
      'droppedSent': droppedSent,
      'droppedReceived': droppedReceived,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  /// 从Map创建实例  factory NetworkTrafficStats.fromMap(Map<String, dynamic> map) {
    return NetworkTrafficStats(
      interfaceName: map['interfaceName'],
      bytesSent: map['bytesSent'],
      bytesReceived: map['bytesReceived'],
      packetsSent: map['packetsSent'],
      packetsReceived: map['packetsReceived'],
      errorsSent: map['errorsSent'],
      errorsReceived: map['errorsReceived'],
      droppedSent: map['droppedSent'],
      droppedReceived: map['droppedReceived'],
      timestamp: DateTime.parse(map['timestamp']),
    );
  }

  /// 计算发送速率(字节/秒)  double calculateSentRate(NetworkTrafficStats previous) {
    final timeDiff = timestamp.difference(previous.timestamp).inSeconds.toDouble();
    if (timeDiff <= 0) return 0;
    return (bytesSent - previous.bytesSent) / timeDiff;
  }

  /// 计算接收速率(字节/秒)
  double calculateReceivedRate(NetworkTrafficStats previous) {
    final timeDiff = timestamp.difference(previous.timestamp).inSeconds.toDouble();
    if (timeDiff <= 0) return 0;
    return (bytesReceived - previous.bytesReceived) / timeDiff;
  }
}

/// 网络连接信息类class NetworkConnectionInfo {
  final String protocol;       // 协议(TCP/UDP)
  final String localAddress;   // 本地地址
  final int localPort;         // 本地端口
  final String remoteAddress;  // 远程地址
  final int remotePort;        // 远程端口
  final String state;          // 连接状态  final int processId;         // 进程ID
  final String processName;    // 进程名称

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

  /// 转换为Map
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

  /// 从Map创建实例
  factory NetworkConnectionInfo.fromMap(Map<String, dynamic> map) {
    return NetworkConnectionInfo(
      protocol: map['protocol'],
      localAddress: map['localAddress'],
      localPort: map['localPort'],
      remoteAddress: map['remoteAddress'],
      remotePort: map['remotePort'],
      state: map['state'],
      processId: map['processId'],
      processName: map['processName'],
    );
  }

  /// 是否为本地连接  bool isLocalConnection() {
    return remoteAddress == '127.0.0.1' || 
           remoteAddress == 'localhost' ||
           remoteAddress == '::1' ||
           remoteAddress.startsWith('fe80:');
  }

  /// 获取连接方向  String getConnectionDirection() {
    if (remoteAddress.isEmpty || remotePort == 0) {
      return 'LISTENING';
    } else if (isLocalConnection()) {
      return 'LOCAL';
    } else {
      return 'EXTERNAL';
    }
  }
}

/// 网络监控类
class NetworkMonitor {
  /// 单例实例
  static final NetworkMonitor _instance = NetworkMonitor._internal();
  factory NetworkMonitor() => _instance;
  
  NetworkMonitor._internal();
  
  /// 流量监控定时器
  Timer? _trafficMonitoringTimer;
  
  /// 上一次流量统计
  Map<String, NetworkTrafficStats>? _previousTrafficStats;
  
  /// 流量变化监听器
  Function(Map<String, Map<String, double>>)? _onTrafficChanged;
  
  /// 启动流量监控
  void startTrafficMonitoring({
    Duration interval = const Duration(seconds: 1),
    required Function(Map<String, Map<String, double>>) onTrafficChanged,
  }) {
    LogManager.logInfo('启动流量监控', 'NetworkMonitor');
    
    // 停止之前的监控   stopTrafficMonitoring();
    
    _onTrafficChanged = onTrafficChanged;
    
    // 初始化上一次流量统计   getNetworkTrafficStats().then((stats) {
      _previousTrafficStats = stats;
    });
    
    // 设置定时监控    _trafficMonitoringTimer = Timer.periodic(interval, (_) async {
      if (_previousTrafficStats == null) {
        _previousTrafficStats = await getNetworkTrafficStats();
        return;
      }
      
      final currentStats = await getNetworkTrafficStats();
      final rates = <String, Map<String, double>>{};
      
      // 计算各接口的速率
      currentStats.forEach((interfaceName, currentStat) {
        if (_previousTrafficStats!.containsKey(interfaceName)) {
          final previousStat = _previousTrafficStats![interfaceName];
          rates[interfaceName] = {
            'sentRate': currentStat.calculateSentRate(previousStat),
            'receivedRate': currentStat.calculateReceivedRate(previousStat),
          };
        }
      });
      
      // 通知监听器      _onTrafficChanged?.call(rates);
      
      // 更新上一次流量统计      _previousTrafficStats = currentStats;
    });
  }
  
  /// 停止流量监控
  void stopTrafficMonitoring() {
    LogManager.logInfo('停止流量监控', 'NetworkMonitor');
    
    _trafficMonitoringTimer?.cancel();
    _trafficMonitoringTimer = null;
    _previousTrafficStats = null;
    _onTrafficChanged = null;
  }
  
  /// 获取网络接口列表
  Future<List<NetworkInterfaceInfo>> getNetworkInterfaces() async {
    LogManager.logInfo('获取网络接口列表', 'NetworkMonitor');
    
    final interfaces = <NetworkInterfaceInfo>[];
    
    try {
      if (!kIsWeb && io.Platform.isWindows) {
        final windowsInterfaces = await _getWindowsNetworkInterfaces();
        interfaces.addAll(windowsInterfaces);
      } else if (!kIsWeb && io.Platform.isLinux) {
        final linuxInterfaces = await _getLinuxNetworkInterfaces();
        interfaces.addAll(linuxInterfaces);
      } else if (!kIsWeb && io.Platform.isMacOS) {
        final macosInterfaces = await _getMacOSNetworkInterfaces();
        interfaces.addAll(macosInterfaces);
      }
    } catch (e) {
      LogManager.logError('获取网络接口列表错误: $e', 'NetworkMonitor');
    }
    
    return interfaces;
  }
  
  /// 获取Windows网络接口信息
  Future<List<NetworkInterfaceInfo>> _getWindowsNetworkInterfaces() async {
    final interfaces = <NetworkInterfaceInfo>[];
    
    try {
      // 使用PowerShell获取网络适配器信息
      final result = await io.Process.run(
        'powershell',
        [
          '-Command',
          'Get-NetAdapter | Select-Object Name, InterfaceDescription, MacAddress, Status, LinkSpeed, MTU | ConvertTo-Json'
        ],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      
      if (result.exitCode == 0 && result.stdout.isNotEmpty) {
        final jsonData = jsonDecode(result.stdout);
        
        // 处理适配器数据，确保是列表格式        final List<dynamic> adapters;
        if (jsonData is List) {
          adapters = jsonData;
        } else if (jsonData is Map) {
          adapters = [jsonData];
        } else {
          return interfaces;
        }
        
        for (final adapter in adapters) {
          final name = adapter['Name'] ?? '';
          final description = adapter['InterfaceDescription'] ?? '';
          final macAddress = adapter['MacAddress'] ?? '';
          final status = adapter['Status'] ?? '';
          final linkSpeed = adapter['LinkSpeed'] ?? '';
          final mtu = adapter['MTU'] ?? 1500;
          
          // 解析链接速度          int speedMbps = 0;
          final speedMatch = RegExp(r'(\d+)').firstMatch(linkSpeed);
          if (speedMatch != null) {
            speedMbps = int.tryParse(speedMatch.group(1)!) ?? 0;
          }
          
          // 确定接口类型
          NetworkInterfaceType type = NetworkInterfaceType.other;
          final lowerDescription = description.toLowerCase();
          if (lowerDescription.contains('wifi') || lowerDescription.contains('wireless')) {
            type = NetworkInterfaceType.wifi;
          } else if (lowerDescription.contains('ethernet') || lowerDescription.contains('eth')) {
            type = NetworkInterfaceType.ethernet;
          } else if (lowerDescription.contains('bluetooth')) {
            type = NetworkInterfaceType.bluetooth;
          } else if (lowerDescription.contains('loopback') || name.toLowerCase().contains('loopback')) {
            type = NetworkInterfaceType.loopback;
          } else if (lowerDescription.contains('vpn')) {
            type = NetworkInterfaceType.vpn;
          }
          
          // 获取IP地址信息          final ipResult = await io.Process.run(
            'powershell',
            [
              '-Command',
              "Get-NetIPAddress -InterfaceAlias '$name' | Where-Object { \$_.AddressFamily -eq 'IPv4' -or \$_.AddressFamily -eq 'IPv6' } | Select-Object IPAddress, AddressFamily | ConvertTo-Json"
            ],
            stdoutEncoding: utf8,
          );
          
          final ipv4Addresses = <String>[];
          final ipv6Addresses = <String>[];
          
          if (ipResult.exitCode == 0 && ipResult.stdout.isNotEmpty) {
            try {
              final ipJsonData = jsonDecode(ipResult.stdout);
              
              final List<dynamic> ipAddresses;
              if (ipJsonData is List) {
                ipAddresses = ipJsonData;
              } else if (ipJsonData is Map) {
                ipAddresses = [ipJsonData];
              } else {
                ipAddresses = [];
              }
              
              for (final ip in ipAddresses) {
                final address = ip['IPAddress'] ?? '';
                final addressFamily = ip['AddressFamily'] ?? '';
                
                if (addressFamily == 'IPv4') {
                  ipv4Addresses.add(address);
                } else if (addressFamily == 'IPv6') {
                  ipv6Addresses.add(address);
                }
              }
            } catch (e) {
              LogManager.logDebug('解析IP地址错误: $e', 'NetworkMonitor');
            }
          }
          
          interfaces.add(NetworkInterfaceInfo(
            name: name,
            description: description,
            macAddress: macAddress,
            type: type,
            isActive: status == 'Up',
            ipv4Addresses: ipv4Addresses,
            ipv6Addresses: ipv6Addresses,
            speedMbps: speedMbps,
            mtu: mtu,
          ));
        }
      }
    } catch (e) {
      LogManager.logError('获取Windows网络接口信息错误: $e', 'NetworkMonitor');
    }
    
    return interfaces;
  }
  
  /// 获取Linux网络接口信息
  Future<List<NetworkInterfaceInfo>> _getLinuxNetworkInterfaces() async {
    final interfaces = <NetworkInterfaceInfo>[];
    
    try {
      // 使用ifconfig获取网络接口信息      final result = await io.Process.run(
        'ifconfig',
        ['-a'],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      
      if (result.exitCode == 0) {
        final output = result.stdout;
        final interfaceBlocks = output.split('\n\n');
        
        for (final block in interfaceBlocks) {
          if (block.trim().isEmpty) continue;
          
          final lines = block.split('\n');
          if (lines.isEmpty) continue;
          
          // 提取接口名称
          final nameMatch = RegExp(r'^(\S+):').firstMatch(lines[0]);
          if (nameMatch == null) continue;
          
          final name = nameMatch.group(1)!;
          
          // 保留本地回环接口
          // if (name == 'lo') continue;
          
          // 提取MAC地址          String macAddress = '';
          final macMatch = RegExp(r'ether\s+([0-9a-fA-F:]+)').firstMatch(block);
          if (macMatch != null) {
            macAddress = macMatch.group(1)!;
          }
          
          // 提取IPv4地址          final ipv4Addresses = <String>[];
          final ipv4Matches = RegExp(r'inet\s+([0-9.]+)').allMatches(block);
          for (final match in ipv4Matches) {
            if (match.groupCount >= 1) {
              ipv4Addresses.add(match.group(1)!);
            }
          }
          
          // 提取IPv6地址          final ipv6Addresses = <String>[];
          final ipv6Matches = RegExp(r'inet6\s+([a-fA-F0-9:]+)').allMatches(block);
          for (final match in ipv6Matches) {
            if (match.groupCount >= 1) {
              ipv6Addresses.add(match.group(1)!);
            }
          }
          
          // 提取MTU
          int mtu = 1500;
          final mtuMatch = RegExp(r'mtu\s+(\d+)').firstMatch(block);
          if (mtuMatch != null && mtuMatch.groupCount >= 1) {
            mtu = int.tryParse(mtuMatch.group(1)!) ?? 1500;
          }
          
          // 确定接口是否连接
          bool isActive = block.contains('UP');
          
          // 确定接口类型          NetworkInterfaceType type = NetworkInterfaceType.other;
          if (name.startsWith('wlan') || name.startsWith('wl')) {
            type = NetworkInterfaceType.wifi;
          } else if (name.startsWith('eth') || name.startsWith('en')) {
            type = NetworkInterfaceType.ethernet;
          } else if (name.startsWith('lo')) {
            type = NetworkInterfaceType.loopback;
          } else if (name.startsWith('bt')) {
            type = NetworkInterfaceType.bluetooth;
          } else if (name.contains('tun') || name.contains('tap')) {
            type = NetworkInterfaceType.vpn;
          }
          
          // 获取接口描述
          String description = name;
          try {
            final sysClassPath = '/sys/class/net/$name/device/uevent';
            final sysClassFile = io.File(sysClassPath);
            if (await sysClassFile.exists()) {
              final content = await sysClassFile.readAsString();
              final modaliasMatch = RegExp(r'MODALIAS=(\S+)').firstMatch(content);
              if (modaliasMatch != null) {
                description = modaliasMatch.group(1)!;
              }
            }
          } catch (e) {
            LogManager.logDebug('获取Linux接口描述错误: $e', 'NetworkMonitor');
          }
          
          // 获取速度信息
          int speedMbps = 0;
          try {
            final speedFile = io.File('/sys/class/net/$name/speed');
            if (await speedFile.exists()) {
              final speedStr = await speedFile.readAsString();
              speedMbps = int.tryParse(speedStr.trim()) ?? 0;
            }
          } catch (e) {
            LogManager.logDebug('获取Linux接口速度错误: $e', 'NetworkMonitor');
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
    } catch (e) {
      LogManager.logError('获取Linux网络接口信息错误: $e', 'NetworkMonitor');
    }
    
    return interfaces;
  }
  
  /// 获取macOS网络接口信息
  Future<List<NetworkInterfaceInfo>> _getMacOSNetworkInterfaces() async {
    final interfaces = <NetworkInterfaceInfo>[];
    
    try {
      // 使用networksetup获取网络服务列表      final result = await io.Process.run(
        'networksetup',
        ['-listallnetworkservices'],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      
      if (result.exitCode == 0) {
        final output = result.stdout;
        final lines = output.split('\n');
        
        // 跳过标题行，从第三行开始处理
        for (int i = 2; i < lines.length; i++) {
          final name = lines[i].trim();
          if (name.isEmpty) continue;
          
          // 跳过被禁用的服务(以*开头)          if (name.startsWith('*')) continue;
          
          try {
            // 获取硬件端口信息            final hardwareResult = await io.Process.run(
              'networksetup',
              ['-gethardwareport', name],
              stdoutEncoding: utf8,
            );
            
            String deviceName = '';
            final deviceMatch = RegExp(r'Device: (.+)').firstMatch(hardwareResult.stdout);
            if (deviceMatch != null && deviceMatch.groupCount >= 1) {
              deviceName = deviceMatch.group(1)!;
            } else {
              continue;
            }
            
            // 提取MAC地址            String macAddress = '';
            final macResult = await io.Process.run(
              'ifconfig',
              [deviceName],
              stdoutEncoding: utf8,
            );
            
            final macMatch = RegExp(r'ether\s+([0-9a-fA-F:]+)').firstMatch(macResult.stdout);
            if (macMatch != null && macMatch.groupCount >= 1) {
              macAddress = macMatch.group(1)!;
            }
            
            // 确定接口类型            NetworkInterfaceType type = NetworkInterfaceType.other;
            if (deviceName.startsWith('en') && deviceName.length > 2) {
              final thirdChar = deviceName[2];
              if (thirdChar == '0' || thirdChar == '1') {
                // 有线网络                type = NetworkInterfaceType.ethernet;
              } else if (thirdChar == 's') {
                // Thunderbolt
                type = NetworkInterfaceType.ethernet;
              }
            } else if (deviceName.startsWith('en')) {
              type = NetworkInterfaceType.ethernet;
            } else if (deviceName.startsWith('wl')) {
              type = NetworkInterfaceType.wifi;
            } else if (deviceName.startsWith('lo')) {
              type = NetworkInterfaceType.loopback;
            } else if (deviceName.startsWith('utun')) {
              type = NetworkInterfaceType.vpn;
            }
            
            // 閼惧嘲褰囬幒銉ュ經閹诲繗鍫?            String description = name;
            
            // 閹恒儱褰涙槸鍚﹀┑鈧ú?            final statusResult = await io.Process.run(
              'ifconfig',
              [name],
              stdoutEncoding: utf8,
            );
            bool isActive = statusResult.stdout.contains('status: active');
            
            // 閼惧嘲褰嘔P閸︽澘娼?            final ipv4Addresses = <String>[];
            final ipv6Addresses = <String>[];
            
            final ifconfigResult = await io.Process.run(
              'ifconfig',
              [name],
              stdoutEncoding: utf8,
            );
            
            final ifconfigOutput = ifconfigResult.stdout;
            // 閸栧綊鍘Pv4閸︽澘娼?            final ipv4Regex = RegExp(r'inet\s+([\d.]+)');
            final ipv4Matches = ipv4Regex.allMatches(ifconfigOutput);
            for (final match in ipv4Matches) {
              if (match.groupCount >= 1) {
                ipv4Addresses.add(match.group(1)!);
              }
            }
            
            // 閸栧綊鍘Pv6閸︽澘娼?            final ipv6Regex = RegExp(r'inet6\s+([a-fA-F0-9:]+)');
            final ipv6Matches = ipv6Regex.allMatches(ifconfigOutput);
            for (final match in ipv6Matches) {
              if (match.groupCount >= 1) {
                ipv6Addresses.add(match.group(1)!);
              }
            }
            
            // 閼惧嘲褰嘙TU
            int mtu = 1500;
            final mtuRegex = RegExp(r'mtu\s+(\d+)');
            final mtuMatch = mtuRegex.firstMatch(ifconfigOutput);
            if (mtuMatch != null && mtuMatch.groupCount >= 1) {
              mtu = int.tryParse(mtuMatch.group(1)!) ?? 1500;
            }
            
            // 获取网络速度
            int speedMbps = 0;
            try {
              // 使用system_profiler閼惧嘲褰囩純鎴犵捕閹恒儱褰涚拠锔剧矎娣団剝浼?              final spResult = await io.Process.run(
                'system_profiler',
                ['SPNetworkDataType'],
                stdoutEncoding: utf8,
              );
              
              final spOutput = spResult.stdout;
              // 閹垫儳鍩岃ぐ鎾冲閹恒儱褰涢惃鍕偓鐔峰娣団剝浼?              final speedRegex = RegExp(r'Link Speed: ([\d]+) Mbps');
              final sectionRegex = RegExp(r'\b$name\b[\s\S]+?(?=\n\n\S|$)');
              final sectionMatch = sectionRegex.firstMatch(spOutput);
              
              if (sectionMatch != null) {
                final section = sectionMatch.group(0)!;
                final speedMatch = speedRegex.firstMatch(section);
                if (speedMatch != null && speedMatch.groupCount >= 1) {
                  speedMbps = int.tryParse(speedMatch.group(1)!) ?? 0;
                }
              }
              
              // 婵″倹鐏塻ystem_profiler閿欒閿涘苯鐨剧拠鏇氬▏閻⑩暘etworksetup
              if (speedMbps == 0) {
                final nsResult = await io.Process.run(
                  'networksetup',
                  ['-getlinkstatus', name],
                  stdoutEncoding: utf8,
                );
                
                if (nsResult.stdout.contains('Active') && name.startsWith('en')) {
                  // 閺堝鍤庣純鎴犵捕閻ㄥ嫰绮拋銈夆偓鐔峰
                  speedMbps = 1000; // 姒涙顓?Gbps
                } else if (nsResult.stdout.contains('Active') && name.startsWith('wi')) {
                  // 閺冪姷鍤庣純鎴犵捕閻ㄥ嫰绮拋銈夆偓鐔峰
                  speedMbps = 54; // 姒涙顓?4Mbps
                }
              }
            } catch (e) {
              LogManager.logDebug('获取MacOS网络接口速度错误: $e', 'NetworkMonitor');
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
          } catch (e) {
            LogManager.logDebug('处理MacOS接口 $name 错误: $e', 'NetworkMonitor');
            continue;
          }
        }
      }
    } catch (e) {
      LogManager.logError('获取MacOS网络接口信息错误: $e', 'NetworkMonitor');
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
      LogManager.logError('获取网络流量统计信息错误: $e', 'NetworkMonitor');
    }
    
    return stats;
  }
  
  /// 获取Windows网络流量统计
  Future<Map<String, NetworkTrafficStats>> _getWindowsNetworkTrafficStats() async {
    final stats = <String, NetworkTrafficStats>{};
    
    try {
      // 使用PowerShell获取网络适配器统计信息      final result = await io.Process.run(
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
        
        // 婢跺嫮鎮婇崡鏇氶嚋閹恒儱褰涢崪灞筋樋娑擃亝甯撮崣锝囨畱閹懎鍠?        final List<dynamic> adapters;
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
      LogManager.logError('获取Windows网络流量统计错误: $e', 'NetworkMonitor');
    }
    
    return stats;
  }
  
  /// 获取Linux网络流量统计
  Future<Map<String, NetworkTrafficStats>> _getLinuxNetworkTrafficStats() async {
    final stats = <String, NetworkTrafficStats>{};
    
    try {
      // 读取/proc/net/dev文件获取网络适配器统计信息
      final devFile = io.File('/proc/net/dev');
      final content = await devFile.readAsString();
      
      final lines = content.split('\n');
      
      // 跳过标题行      for (int i = 2; i < lines.length; i++) {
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
      LogManager.logError('鑾峰彇Linux缃戠粶娴侀噺缁熻错误: $e', 'NetworkMonitor');
    }
    
    return stats;
  }
  
  /// 閼惧嘲褰嘙acOS缂冩垹绮跺ù渚€鍣虹紒鐔活吀
  Future<Map<String, NetworkTrafficStats>> _getMacOSNetworkTrafficStats() async {
    final stats = <String, NetworkTrafficStats>{};
    
    try {
      // 使用netstat閸涙垝鎶ら懢宄板絿缂冩垹绮跺ù渚€鍣虹紒鐔活吀
      final result = await io.Process.run(
        'netstat',
        ['-ibn'],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      
      if (result.exitCode == 0) {
        final lines = result.stdout.split('\n');
        
        // 閸氬本妞傞柅姘崇箖sysctl閼惧嘲褰囬弴纾嬵嚊缂佸棛娈戦幒銉︽暪閸滃苯褰傞柅浣规殶閹?        final sysctlResult = await io.Process.run(
          'sysctl',
          ['-a'],
          stdoutEncoding: utf8,
        );
        
        final sysctlOutput = sysctlResult.stdout;
        
        // 跳过标题行        for (int i = 1; i < lines.length; i++) {
          final line = lines[i].trim();
          if (line.isEmpty || line.startsWith('--')) continue;
          
          final parts = line.split(RegExp(r'\s+'));
          if (parts.length >= 10) {
            final interfaceName = parts[0];
            
            // 鐏忔繆鐦禒宸梱sctl閼惧嘲褰囬弴鏉戝櫙绾喚娈戦幒銉︽暪閸滃苯褰傞柅渚€鏁婄拠?            int errorsReceived = int.tryParse(parts[2]) ?? 0;
            int errorsSent = errorsReceived; // 姒涙顓绘稉鐑樺复閺€璺哄煂閻ㄥ嫬鈧?            int droppedReceived = 0;
            int droppedSent = 0;
            
            // 娴犲窏ysctl鏉堟挸鍤稉顓″箯閸欐牞顕涚紒鍡欐畱缂佺喕顓告穱鈩冧紖
            final interfaceRegex = RegExp(r'net\.stat\.interface\.$interfaceName\.(.+?)=(\d+)');
            final matches = interfaceRegex.allMatches(sysctlOutput);
            
            for (final match in matches) {
              if (match.groupCount >= 2) {
                final key = match.group(1)!;
                final value = int.tryParse(match.group(2)!) ?? 0;
                
                // 鐏忓敄ysctl闁款喗妲х亸鍕煂鐎电懓绨查惃鍕埠鐠佲€崇摟濞?                if (key == 'ierrors') {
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
      LogManager.logError('获取macOS网络流量统计信息错误: $e', 'NetworkMonitor');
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
      LogManager.logError('获取网络连接信息错误: $e', 'NetworkMonitor');
    }
    
    return connections;
  }
  
  /// 获取Windows网络连接信息  Future<List<NetworkConnectionInfo>> _getWindowsNetworkConnections() async {
    final connections = <NetworkConnectionInfo>[];
    
    try {
      // 使用PowerShell获取TCP连接      final result = await io.Process.run(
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
        
        // 处理JSON数据，可能是单个对象或对象数组        final List<dynamic> tcpConnections;
        if (jsonData is List) {
          tcpConnections = jsonData;
        } else if (jsonData is Map) {
          tcpConnections = [jsonData];
        } else {
          tcpConnections = [];
        }
        
        // 获取进程ID到进程名的映射        final processMap = <int, String>{};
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
        
        // 处理TCP连接        for (final connection in tcpConnections) {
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
        
        // 获取UDP连接        final udpResult = await io.Process.run(
          'powershell',
          [
            '-Command',
            'Get-NetUDPEndpoint | Select-Object LocalAddress, LocalPort, OwningProcess | ConvertTo-Json'
          ],
          stdoutEncoding: utf8,
        );
        
        if (udpResult.exitCode == 0 && udpResult.stdout.isNotEmpty) {
          final udpJsonData = jsonDecode(udpResult.stdout);
          
          // 处理JSON数据，可能是单个对象或对象数组          final List<dynamic> udpEndpoints;
          if (udpJsonData is List) {
            udpEndpoints = udpJsonData;
          } else if (udpJsonData is Map) {
            udpEndpoints = [udpJsonData];
          } else {
            udpEndpoints = [];
          }
          
          // 处理UDP端点          for (final endpoint in udpEndpoints) {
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
      LogManager.logError('获取Windows网络连接信息错误: $e', 'NetworkMonitor');
    }
    
    return connections;
  }
  
  /// 获取Linux网络连接信息  Future<List<NetworkConnectionInfo>> _getLinuxNetworkConnections() async {
    final connections = <NetworkConnectionInfo>[];
    
    try {
      // 使用netstat命令获取网络连接信息
      final result = await io.Process.run(
        'netstat',
        ['-tunapl'],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      
      if (result.exitCode == 0) {
        final lines = result.stdout.split('\n');
        
        // 婢跺嫮鎮婃暟鎹悰?        for (int i = 2; i < lines.length; i++) {
          final line = lines[i].trim();
          if (line.isEmpty) continue;
          
          final parts = line.split(RegExp(r'\s+'));
          if (parts.length >= 7) {
            final protocol = parts[0];
            final localAddress = parts[3];
            final remoteAddress = parts[4];
            final state = protocol == 'udp' ? 'LISTENING' : parts[5];
            
            // 解析本地地址和端口            String localAddr = '0.0.0.0';
            int localPort = 0;
            final localParts = localAddress.split(':');
            if (localParts.length >= 2) {
              localAddr = localParts.sublist(0, localParts.length - 1).join(':');
              localPort = int.tryParse(localParts.last) ?? 0;
            }
            
            // 解析远程地址和端口            String remoteAddr = '';
            int remotePort = 0;
            final remoteParts = remoteAddress.split(':');
            if (remoteParts.length >= 2 && remoteAddress != '*:*') {
              remoteAddr = remoteParts.sublist(0, remoteParts.length - 1).join(':');
              remotePort = int.tryParse(remoteParts.last) ?? 0;
            }
            
            // 提取进程信息            String processInfo = parts.length > 6 ? parts[6] : '';
            int processId = 0;
            String processName = '';
            
            final pidMatch = RegExp(r'(\d+)/').firstMatch(processInfo);
            if (pidMatch != null && pidMatch.groupCount >= 1) {
              processId = int.tryParse(pidMatch.group(1)!) ?? 0;
            }
            
            final nameMatch = RegExp(r'/([^/]+)$').firstMatch(processInfo);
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
      LogManager.logError('获取Linux网络连接信息错误: $e', 'NetworkMonitor');
    }
    
    return connections;
  }
  
  /// 获取macOS网络连接信息  Future<List<NetworkConnectionInfo>> _getMacOSNetworkConnections() async {
    final connections = <NetworkConnectionInfo>[];
    
    try {
      // 使用lsof命令获取网络连接信息
      final result = await io.Process.run(
        'lsof',
        ['-i', '-n', '-P'],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      
      if (result.exitCode == 0) {
        final lines = result.stdout.split('\n');
        
        // 婢跺嫮鎮婃暟鎹悰?        for (int i = 1; i < lines.length; i++) {
          final line = lines[i].trim();
          if (line.isEmpty) continue;
          
          final parts = line.split(RegExp(r'\s+'));
          if (parts.length >= 9) {
            final processName = parts[0];
            final processId = int.tryParse(parts[1]) ?? 0;
            final protocolInfo = parts[8];
            
            // 提取协议类型            final protocolMatch = RegExp(r'^(tcp|udp)').firstMatch(protocolInfo);
            final protocol = protocolMatch != null ? protocolMatch.group(1)!.toUpperCase() : 'UNKNOWN';
            
            // 初始化连接信息            String localAddress = '';
            int localPort = 0;
            String remoteAddress = '';
            int remotePort = 0;
            String state = 'LISTENING';
            
            // 处理TCP连接            if (protocol == 'TCP') {
              final tcpMatch = RegExp(r'(\S+):(\d+)->(\S+):(\d+)\s*(\w+)').firstMatch(protocolInfo);
              if (tcpMatch != null && tcpMatch.groupCount >= 5) {
                localAddress = tcpMatch.group(1)!;
                localPort = int.tryParse(tcpMatch.group(2)!) ?? 0;
                remoteAddress = tcpMatch.group(3)!;
                remotePort = int.tryParse(tcpMatch.group(4)!) ?? 0;
                state = tcpMatch.group(5)!;
              }
            }
            // 处理UDP连接            else if (protocol == 'UDP') {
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
      LogManager.logError('获取MacOS网络连接信息错误: $e', 'NetworkMonitor');
    }
    
    return connections;
  }
  
  /// 获取DNS服务器信息  Future<List<String>> getDnsServers() async {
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
        // 璇诲彇/etc/resolv.conf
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

  /// 运行网络测速  Future<NetworkSpeedTestResult> runNetworkSpeedTest({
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
          // 忽略单次ping错误
          continue;
        }
      }
      
      double latency = successfulPings > 0 ? totalLatency / successfulPings : 0;
      
      // 测量下载速度      final downloadSpeed = await _measureDownloadSpeed(testDuration);
      
      // 测量上传速度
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
        
        // 短暂暂停以防止CPU过载
        await Future.delayed(Duration(milliseconds: 100));
      }
      
      final elapsedSeconds = DateTime.now().difference(startTime).inMilliseconds / 1000.0;
      return elapsedSeconds > 0 ? totalBytes / elapsedSeconds : 0;
    } catch (e) {
      LogManager.logError('测量下载速度错误: $e', 'NetworkMonitor');
      return 0;
    }
  }

  /// 测量上传速度
  Future<double> _measureUploadSpeed(Duration duration) async {
    try {
      // 创建一个1MB的测试数据     final testData = List<int>.filled(1024 * 1024, 0);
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
        
        // 短暂暂停以防止CPU过载
        await Future.delayed(Duration(milliseconds: 100));
      }
      
      final elapsedSeconds = DateTime.now().difference(startTime).inMilliseconds / 1000.0;
      return elapsedSeconds > 0 ? totalBytes / elapsedSeconds : 0;
    } catch (e) {
      LogManager.logError('测量上传速度错误: $e', 'NetworkMonitor');
      return 0;
    }
  }

  /// 释放网络资源
  void dispose() {
    LogManager.logInfo('释放网络监控资源', 'NetworkMonitor');
    stopTrafficMonitoring();
  }
}
\n\n

