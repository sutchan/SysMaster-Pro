// 缃戠粶鐩戞帶妯″潡
// 鏂囦欢鐗堟湰: 1.0.14
// 鏇存柊鏃ユ湡: 2025-12-27 14:45
// 浣滆€? Sut
// 鍔熻兘: 鐩戞帶缃戠粶娲诲姩
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import '../models/network_monitor.dart';
import '../utils/custom_error.dart';
import '../modules/log_manager.dart';

// 缃戠粶鐩戞帶鏈嶅姟绫?
class NetworkMonitorService {
  static final NetworkMonitorService _instance =
      NetworkMonitorService._internal();
  factory NetworkMonitorService() => _instance;
  NetworkMonitorService._internal();
  // 鏃ュ織绠＄悊鍣ㄥ疄渚?
  final LogManager _logManager = LogManager();
  // 绉佹湁鍙橀噺
  final List<StreamController<NetworkSpeed>> _speedControllers = [];
  Timer? _speedTimer;
  // 鑾峰彇缃戠粶閫熷害
  Future<NetworkSpeed> getNetworkSpeed() async {
    try {
      // 浣跨敤 PowerShell 鑾峰彇缃戠粶閫傞厤鍣ㄤ俊鎭拰娴侀噺
      final result = await Process.run(
        'powershell',
        [
          '-Command',
          r'Get-NetAdapterStatistics | Where-Object { $_.Name -ne "Loopback Pseudo-Interface 1" } | Select-Object Name, ReceivedBytes, SentBytes | ConvertTo-Json'
        ],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      if (result.exitCode != 0) {
        throw CustomError(
          type: ErrorType.systemApi,
          message: '鑾峰彇缃戠粶閫熷害澶辫触',
          details: result.stderr,
          location: 'NetworkMonitorService.getNetworkSpeed',
          solution: '璇锋鏌ョ綉缁滆繛鎺ユ垨绯荤粺API鏉冮檺',
        );
      }
      final json = jsonDecode(result.stdout);
      if (json is List && json.isNotEmpty) {
        final adapter = json[0];
        return NetworkSpeed(
          uploadSpeed: (adapter['SentBytes'] as num).toDouble(),
          downloadSpeed: (adapter['ReceivedBytes'] as num).toDouble(),
          timestamp: DateTime.now(),
          interfaceName: adapter['Name'] as String,
        );
      }
      // 杩斿洖榛樿鍊?
      return NetworkSpeed(
        uploadSpeed: 0,
        downloadSpeed: 0,
        timestamp: DateTime.now(),
        interfaceName: 'Unknown',
      );
    } catch (e) {
      await _logManager.logError(
          'Error getting network speed: $e', 'NetworkMonitorService');
      return NetworkSpeed(
        uploadSpeed: 0,
        downloadSpeed: 0,
        timestamp: DateTime.now(),
        interfaceName: 'Unknown',
      );
    }
  }

  // 鑾峰彇缃戠粶娴侀噺
  Future<NetworkTraffic> getNetworkTraffic(TimeRange range) async {
    try {
      // 鐩墠杩斿洖妯℃嫙鏁版嵁锛屽悗缁渶瑕佸疄鐜扮湡瀹炴祦閲忕粺璁?
      final now = DateTime.now();
      DateTime startTime;
      switch (range) {
        case TimeRange.today:
          startTime = DateTime(now.year, now.month, now.day);
          break;
        case TimeRange.thisWeek:
          startTime = now.subtract(Duration(days: now.weekday - 1));
          break;
        case TimeRange.thisMonth:
          startTime = DateTime(now.year, now.month, 1);
          break;
      }
      return NetworkTraffic(
        totalTraffic: 1073741824, // 1GB
        uploadTraffic: 268435456, // 256MB
        downloadTraffic: 805306368, // 768MB
        startTime: startTime,
        endTime: now,
        interfaceName: 'Ethernet',
      );
    } catch (e) {
      await _logManager.logError(
          'Error getting network traffic: $e', 'NetworkMonitorService');
      return NetworkTraffic(
        totalTraffic: 0,
        uploadTraffic: 0,
        downloadTraffic: 0,
        startTime: DateTime.now(),
        endTime: DateTime.now(),
        interfaceName: 'Unknown',
      );
    }
  }

  // 鑾峰彇缃戠粶杩炴帴鍒楄〃
  Future<List<NetworkConnection>> getNetworkConnections() async {
    try {
      // 浣跨敤 netstat 鍛戒护鑾峰彇缃戠粶杩炴帴
      final result = await Process.run(
        'netstat',
        ['-ano'],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      if (result.exitCode != 0) {
        throw CustomError(
          type: ErrorType.systemApi,
          message: '鑾峰彇缃戠粶杩炴帴澶辫触',
          details: result.stderr,
          location: 'NetworkMonitorService.getNetworkConnections',
          solution: '璇锋鏌ョ綉缁滆繛鎺ユ垨绯荤粺API鏉冮檺',
        );
      }
      final lines = result.stdout.split('\n');
      final connections = <NetworkConnection>[];
      // 璺宠繃鏍囬琛?
      for (int i = 4; i < lines.length; i++) {
        final line = lines[i].trim();
        if (line.isEmpty) continue;
        final parts = line.split(RegExp(r'\s+'));
        if (parts.length < 5) continue;
        // 瑙ｆ瀽鍗忚銆佹湰鍦板湴鍧€銆佹湰鍦扮鍙ｃ€佽繙绋嬪湴鍧€銆佽繙绋嬬鍙ｃ€佺姸鎬併€丳ID
        String protocol = parts[0];
        String localAddress = parts[1].split(':').first;
        int localPort = int.parse(parts[1].split(':').last);
        String remoteAddress = parts[2].split(':').first;
        int remotePort = int.parse(parts[2].split(':').last);
        String state = parts[3];
        int processId = int.parse(parts[4]);
        // 鑾峰彇杩涚▼鍚嶇О
        String processName = 'Unknown';
        try {
          final processResult = await Process.run(
            'tasklist',
            ['/FI', 'PID eq $processId', '/FO', 'CSV', '/NH'],
          );
          if (processResult.exitCode == 0 &&
              processResult.stdout.toString().isNotEmpty) {
            final processLine =
                processResult.stdout.toString().trim().split(',');
            if (processLine.isNotEmpty) {
              processName = processLine[0].replaceAll('"', '');
            }
          }
        } catch (e) {
          // 蹇界暐鑾峰彇杩涚▼鍚嶇О鐨勯敊璇?
        }
        connections.add(NetworkConnection(
          id: '$protocol-$localAddress:$localPort-$remoteAddress:$remotePort',
          protocol: protocol,
          localAddress: localAddress,
          localPort: localPort,
          remoteAddress: remoteAddress,
          remotePort: remotePort,
          state: state,
          processId: processId,
          processName: processName,
          connectTime: DateTime.now(),
          bytesReceived: 0,
          bytesSent: 0,
        ));
      }
      return connections;
    } catch (e) {
      await _logManager.logError(
          'Error getting network connections: $e', 'NetworkMonitorService');
      return [];
    }
  }

  // 鍏抽棴缃戠粶杩炴帴
  Future<bool> closeConnection(NetworkConnection connection) async {
    try {
      // 浣跨敤 PowerShell 鍏抽棴杩炴帴
      final result = await Process.run(
        'powershell',
        [
          '-Command',
          r'$socket = New-Object System.Net.Sockets.TcpClient; $socket.Connect("${connection.remoteAddress}", ${connection.remotePort}); $socket.Close()'
        ],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      return result.exitCode == 0;
    } catch (e) {
      await _logManager.logError(
          'Error closing connection: $e', 'NetworkMonitorService');
      return false;
    }
  }

  // 鑾峰彇缃戠粶閫傞厤鍣ㄥ垪琛?
  Future<List<NetworkAdapter>> getNetworkAdapters() async {
    try {
      // 浣跨敤 PowerShell 鑾峰彇缃戠粶閫傞厤鍣ㄤ俊鎭?
      final result = await Process.run(
        'powershell',
        [
          '-Command',
          r'Get-NetAdapter | Where-Object { $_.Name -ne "Loopback Pseudo-Interface 1" } | Select-Object Name, InterfaceDescription, MacAddress, Status, LinkSpeed, InterfaceType | ConvertTo-Json'
        ],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      if (result.exitCode != 0) {
        throw CustomError(
          type: ErrorType.systemApi,
          message: '鑾峰彇缃戠粶閫傞厤鍣ㄥけ璐?',
          details: result.stderr,
          location: 'NetworkMonitorService.getNetworkAdapters',
          solution: '璇锋鏌ョ綉缁滆繛鎺ユ垨绯荤粺API鏉冮檺',
        );
      }
      final json = jsonDecode(result.stdout);
      final adapters = <NetworkAdapter>[];
      if (json is List) {
        for (final adapter in json) {
          // 鑾峰彇IP鍦板潃鍜孌NS鏈嶅姟鍣?
          final ipResult = await Process.run(
            'powershell',
            [
              '-Command',
              r'Get-NetIPAddress -InterfaceIndex ${adapter["ifIndex"]} | Where-Object { $_.AddressFamily -eq "IPv4" } | Select-Object IPAddress, PrefixLength | ConvertTo-Json'
            ],
            stdoutEncoding: utf8,
          );
          final dnsResult = await Process.run(
            'powershell',
            [
              '-Command',
              r'Get-DnsClientServerAddress -InterfaceIndex ${adapter["ifIndex"]} | Where-Object { $_.AddressFamily -eq "IPv4" } | Select-Object ServerAddresses | ConvertTo-Json'
            ],
            stdoutEncoding: utf8,
          );
          List<String> ipAddresses = [];
          List<String> subnetMasks = [];
          List<String> dnsServers = [];
          if (ipResult.exitCode == 0 && ipResult.stdout.isNotEmpty) {
            final ipJson = jsonDecode(ipResult.stdout);
            if (ipJson is List && ipJson.isNotEmpty) {
              ipAddresses =
                  ipJson.map((ip) => ip['IPAddress'] as String).toList();
              subnetMasks = ipJson
                  .map((ip) => _getSubnetMask(ip['PrefixLength'] as int))
                  .toList();
            }
          }
          if (dnsResult.exitCode == 0 && dnsResult.stdout.isNotEmpty) {
            final dnsJson = jsonDecode(dnsResult.stdout);
            if (dnsJson is List && dnsJson.isNotEmpty) {
              dnsServers =
                  (dnsJson[0]['ServerAddresses'] as List).cast<String>();
            }
          }
          adapters.add(NetworkAdapter(
            id: adapter['Name'] as String,
            name: adapter['Name'] as String,
            description: adapter['InterfaceDescription'] as String,
            macAddress: adapter['MacAddress'] as String,
            ipAddresses: ipAddresses,
            subnetMasks: subnetMasks,
            gateways: [], // 鏆傛椂涓嶅疄鐜拌幏鍙栫綉鍏?
            dnsServers: dnsServers,
            isEnabled: adapter['Status'] == 'Up',
            connectionState: adapter['Status'] as String,
            speed: int.parse(
                (adapter['LinkSpeed'] as String).replaceAll(' Mbps', '')),
            type: _getInterfaceType(adapter['InterfaceType'] as int),
          ));
        }
      }
      return adapters;
    } catch (e) {
      await _logManager.logError(
          'Error getting network adapters: $e', 'NetworkMonitorService');
      return [];
    }
  }

  // 鍚敤/绂佺敤缃戠粶閫傞厤鍣?
  Future<bool> setAdapterEnabled(String adapterId, bool enabled) async {
    try {
      // 浣跨敤 PowerShell 鍚敤/绂佺敤缃戠粶閫傞厤鍣?
      final result = await Process.run(
        'powershell',
        [
          '-Command',
          enabled
              ? r'Enable-NetAdapter -Name "$adapterId" -Confirm:$false'
              : r'Disable-NetAdapter -Name "$adapterId" -Confirm:$false'
        ],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      return result.exitCode == 0;
    } catch (e) {
      await _logManager.logError(
          'Error setting adapter enabled: $e', 'NetworkMonitorService');
      return false;
    }
  }

  // 鎵弿绔彛
  Future<List<PortInfo>> scanPorts(
      String ipAddress, int startPort, int endPort, ScanType type) async {
    final ports = <PortInfo>[];
    // 鏍规嵁鎵弿绫诲瀷璋冩暣绔彛鑼冨洿
    int scanStartPort = startPort;
    int scanEndPort = endPort;
    if (type == ScanType.fast) {
      // 蹇€熸壂鎻忓父鐢ㄧ鍙?
      scanStartPort = 1;
      scanEndPort = 1024;
    } else if (type == ScanType.full) {
      // 鍏ㄩ潰鎵弿鎵€鏈夌鍙?
      scanStartPort = 1;
      scanEndPort = 65535;
    }
    // 绠€鍗曠殑绔彛鎵弿瀹炵幇
    for (int port = scanStartPort; port <= scanEndPort; port++) {
      try {
        final socket = await Socket.connect(ipAddress, port,
            timeout: const Duration(milliseconds: 500));
        socket.close();
        ports.add(PortInfo(
          ipAddress: ipAddress,
          port: port,
          isOpen: true,
          serviceName: _getServiceName(port),
          protocol: 'TCP',
          responseTime: 0,
        ));
      } catch (e) {
        // 绔彛鍏抽棴锛屽拷鐣ラ敊璇?
      }
      // 姣忔壂鎻?00涓鍙ｆ殏鍋滀竴涓嬶紝閬垮厤鍗犵敤杩囧璧勬簮
      if (port % 100 == 0) {
        await Future.delayed(const Duration(milliseconds: 100));
      }
    }
    return ports;
  }

  // 鑾峰彇绔彛鍗犵敤鎯呭喌
  Future<List<PortOccupancy>> getPortOccupancies() async {
    try {
      final result = await Process.run(
        'netstat',
        ['-ano'],
      );
      if (result.exitCode != 0) {
        throw CustomError(
          type: ErrorType.systemApi,
          message: '鑾峰彇绔彛鍗犵敤鎯呭喌澶辫触',
          details: result.stderr,
          location: 'NetworkMonitorService.getPortOccupancies',
          solution: '璇锋鏌ョ郴缁烝PI鏉冮檺鎴栭槻鐏璁剧疆',
        );
      }
      final output = result.stdout.toString();
      final lines = output.split('\n');
      final occupancies = <PortOccupancy>[];
      // 璺宠繃鏍囬琛?
      for (int i = 4; i < lines.length; i++) {
        final line = lines[i].trim();
        if (line.isEmpty) continue;
        final parts = line.split(RegExp(r'\s+'));
        if (parts.length < 5) continue;
        // 瑙ｆ瀽鍗忚銆佹湰鍦板湴鍧€銆佹湰鍦扮鍙ｃ€丳ID
        String protocol = parts[0];
        String localAddress = parts[1].split(':').first;
        int port = int.parse(parts[1].split(':').last);
        int processId = int.parse(parts[4]);
        // 鑾峰彇杩涚▼鍚嶇О
        String processName = 'Unknown';
        try {
          final processResult = await Process.run(
            'tasklist',
            ['/FI', 'PID eq $processId', '/FO', 'CSV', '/NH'],
            stdoutEncoding: utf8,
          );
          if (processResult.exitCode == 0 && processResult.stdout.isNotEmpty) {
            final processLine = processResult.stdout.trim().split(',');
            if (processLine.isNotEmpty) {
              processName = processLine[0].replaceAll('"', '');
            }
          }
        } catch (e) {
          // 蹇界暐鑾峰彇杩涚▼鍚嶇О鐨勯敊璇?
        }
        occupancies.add(PortOccupancy(
          port: port,
          protocol: protocol,
          localAddress: localAddress,
          processId: processId,
          processName: processName,
          occupyTime: DateTime.now(),
        ));
      }
      return occupancies;
    } catch (e) {
      await _logManager.logError(
          'Error getting port occupancies: $e', 'NetworkMonitorService');
      return [];
    }
  }

  // 娴嬭瘯缃戠粶杩為€氭€?
  Future<PingResult> ping(String host, {int count = 4}) async {
    try {
      final result = await Process.run(
        'ping',
        ['-n', '$count', host],
      );
      if (result.exitCode != 0) {
        final output = result.stdout.toString();
        final lines = output.split('\n');
        int received = 0;
        int total = count;
        List<double> latencies = [];
        for (final line in lines) {
          if (line.contains('time=')) {
            received++;
            final timeMatch = RegExp(r'time=(\d+)ms').firstMatch(line);
            if (timeMatch != null) {
              latencies.add(double.parse(timeMatch.group(1)!));
            }
          }
        }
        return PingResult(
          host: host,
          successRate: (received / total) * 100,
          avgLatency: latencies.isNotEmpty
              ? latencies.reduce((a, b) => a + b) / latencies.length
              : 0.0,
          maxLatency: latencies.isNotEmpty
              ? latencies.reduce((a, b) => a > b ? a : b)
              : 0.0,
          minLatency: latencies.isNotEmpty
              ? latencies.reduce((a, b) => a < b ? a : b)
              : 0.0,
          packetLoss: total - received,
          totalPackets: total,
          testTime: DateTime.now(),
        );
      }
      // 瑙ｆ瀽鎴愬姛缁撴灉
      final output = result.stdout;
      final lines = output.split('\n');
      int received = 0;
      int total = count;
      List<double> latencies = [];
      for (final line in lines) {
        if (line.contains('time=')) {
          received++;
          final timeMatch = RegExp(r'time=(\d+)ms').firstMatch(line);
          if (timeMatch != null) {
            latencies.add(double.parse(timeMatch.group(1)!));
          }
        }
      }
      return PingResult(
        host: host,
        successRate: (received / total) * 100,
        avgLatency: latencies.isNotEmpty
            ? latencies.reduce((a, b) => a + b) / latencies.length
            : 0.0,
        maxLatency: latencies.isNotEmpty
            ? latencies.reduce((a, b) => a > b ? a : b)
            : 0.0,
        minLatency: latencies.isNotEmpty
            ? latencies.reduce((a, b) => a < b ? a : b)
            : 0.0,
        packetLoss: total - received,
        totalPackets: total,
        testTime: DateTime.now(),
      );
    } catch (e) {
      await _logManager.logError(
          'Error pinging host: $e', 'NetworkMonitorService');
      return PingResult(
        host: host,
        successRate: 0,
        avgLatency: 0,
        maxLatency: 0,
        minLatency: 0,
        packetLoss: count,
        totalPackets: count,
        testTime: DateTime.now(),
      );
    }
  }

  // 寮€濮嬪疄鏃剁綉缁滈€熷害鐩戞帶
  Stream<NetworkSpeed> startSpeedMonitoring() {
    final controller = StreamController<NetworkSpeed>();
    _speedControllers.add(controller);
    // 濡傛灉瀹氭椂鍣ㄦ湭鍚姩锛屽垯鍚姩
    _speedTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      final speed = await getNetworkSpeed();
      for (final controller in _speedControllers) {
        controller.add(speed);
      }
    });
    return controller.stream;
  }

  // 鍋滄瀹炴椂缃戠粶閫熷害鐩戞帶
  void stopSpeedMonitoring(Stream<NetworkSpeed> stream) {
    _speedControllers.removeWhere((controller) => controller.stream == stream);
    // 濡傛灉娌℃湁鎺у埗鍣ㄤ簡锛屽垯鍋滄瀹氭椂鍣?
    if (_speedControllers.isEmpty) {
      _speedTimer?.cancel();
      _speedTimer = null;
    }
  }

  // 杈呭姪鏂规硶锛氭牴鎹墠缂€闀垮害鑾峰彇瀛愮綉鎺╃爜
  String _getSubnetMask(int prefixLength) {
    final mask = (0xFFFFFFFF << (32 - prefixLength)) & 0xFFFFFFFF;
    return [
      (mask >> 24) & 0xFF,
      (mask >> 16) & 0xFF,
      (mask >> 8) & 0xFF,
      mask & 0xFF
    ].join('.');
  }

  // 杈呭姪鏂规硶锛氭牴鎹帴鍙ｇ被鍨嬭幏鍙栨弿杩?
  String _getInterfaceType(int type) {
    switch (type) {
      case 6: // Ethernet
        return 'Ethernet';
      case 71: // Wireless
        return 'Wireless';
      default:
        return 'Other';
    }
  }

  // 杈呭姪鏂规硶锛氭牴鎹鍙ｅ彿鑾峰彇鏈嶅姟鍚嶇О
  String _getServiceName(int port) {
    final serviceMap = {
      21: 'FTP',
      22: 'SSH',
      23: 'Telnet',
      25: 'SMTP',
      53: 'DNS',
      80: 'HTTP',
      443: 'HTTPS',
      3306: 'MySQL',
      5432: 'PostgreSQL',
      8080: 'HTTP Alternate',
    };
    return serviceMap[port] ?? 'Unknown';
  }

  // 閲婃斁璧勬簮
  void dispose() {
    _speedTimer?.cancel();
    for (final controller in _speedControllers) {
      controller.close();
    }
    _speedControllers.clear();
  }
}

