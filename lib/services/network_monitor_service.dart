// 鏂囦欢: network_monitor_service.dart
// 鐗堟湰: 1.1.0
// 鏇存柊鏃ユ湡: 2026-01-07 18:37
// 浣滆€? Sut
// 鎻忚堪: 缃戠粶鐩戞帶鏈嶅姟锛岀敤浜庣洃鎺х綉缁滈€熷害銆佹祦閲忋€佽繛鎺ュ拰閫傞厤鍣?
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import '../models/network_info.dart';
import '../modules/log_manager.dart';

// 缃戠粶鐩戞帶鏈嶅姟锛岀敤浜庣洃鎺у拰绠＄悊缃戠粶杩炴帴
// 瀹炵幇浜嗗崟渚嬫ā寮忥紝鎻愪緵缃戠粶閫熷害銆佹祦閲忋€佽繛鎺ュ拰閫傞厤鍣ㄧ殑鐩戞帶鍔熻兘
class NetworkMonitorService {
  // 鍗曚緥瀹炰緥
  static final NetworkMonitorService _instance =
      NetworkMonitorService._internal();
  factory NetworkMonitorService() => _instance;
  NetworkMonitorService._internal();
  // 閫熷害鏇存柊闂撮殧锛堟绉掞級
  static const int _speedUpdateInterval = 1000;
  // 缃戠粶娴侀噺缁熻鏁版嵁
  int _lastUploadBytes = 0;
  int _lastDownloadBytes = 0;
  DateTime _lastUpdateTime = DateTime.now();
  // 缃戠粶閫熷害娴佹帶鍒跺櫒
  final StreamController<NetworkSpeed> _networkSpeedController =
      StreamController<NetworkSpeed>.broadcast();
  // 閫熷害鏇存柊瀹氭椂鍣?
  Timer? _speedUpdateTimer;
  // 缃戠粶閫熷害娴侊紝澶栭儴鍙互鑾峰彇瀹炴椂缃戠粶閫熷害
  Stream<NetworkSpeed> get networkSpeedStream => _networkSpeedController.stream;
  // 鑾峰彇褰撳墠缃戠粶閫熷害
  // 杩斿洖涓婁紶鍜屼笅杞介€熷害锛屽崟浣嶄负KB/s
  Future<NetworkSpeed> getNetworkSpeed() async {
    try {
      final now = DateTime.now();
      final elapsed = now.difference(_lastUpdateTime).inMilliseconds / 1000.0;

      // 骞冲彴鐗瑰畾瀹炵幇
      if (Platform.isWindows) {
        // 浣跨敤PowerShell鑾峰彇缃戠粶閫傞厤鍣ㄧ粺璁′俊鎭?
        final result = await Process.run('powershell', [
          '-Command',
          'Get-NetAdapterStatistics | Select-Object Name, ReceivedBytes, SentBytes | ConvertTo-Json'
        ]);
        final output = result.stdout.toString().trim();
        if (output.isNotEmpty) {
          // 瑙ｆ瀽JSON鏁版嵁
          final adapters = jsonDecode(output) as List;
          int totalUploadBytes = 0;
          int totalDownloadBytes = 0;
          for (final adapter in adapters) {
            final adapterMap = adapter as Map<String, dynamic>;
            totalUploadBytes += adapterMap['SentBytes'] as int;
            totalDownloadBytes += adapterMap['ReceivedBytes'] as int;
          }
          // 璁＄畻閫熷害
          final uploadSpeed = (_lastUploadBytes == 0)
              ? 0.0
              : (totalUploadBytes - _lastUploadBytes) / elapsed / 1024.0;
          final downloadSpeed = (_lastDownloadBytes == 0)
              ? 0.0
              : (totalDownloadBytes - _lastDownloadBytes) / elapsed / 1024.0;
          _lastUploadBytes = totalUploadBytes;
          _lastDownloadBytes = totalDownloadBytes;
          _lastUpdateTime = now;
          return NetworkSpeed(
            downloadSpeed: downloadSpeed.toInt(),
            uploadSpeed: uploadSpeed.toInt(),
            timestamp: now,
          );
        }
      } else {
        // 闈濿indows骞冲彴榛樿瀹炵幇
        // 杩欓噷鍙互鏍规嵁涓嶅悓骞冲彴娣诲姞鐩稿簲鐨勫疄鐜?
        // 鐩墠杩斿洖榛樿鍊硷紝妯℃嫙閫熷害澧為暱
        final uploadSpeed = (_lastUploadBytes == 0)
            ? 0.0
            : (1024 * 10) / elapsed / 1024.0; // 妯℃嫙10KB/s涓婁紶閫熷害
        final downloadSpeed = (_lastDownloadBytes == 0)
            ? 0.0
            : (1024 * 50) / elapsed / 1024.0; // 妯℃嫙50KB/s涓嬭浇閫熷害
        _lastUploadBytes += 1024 * 10; // 澧炲姞10KB
        _lastDownloadBytes += 1024 * 50; // 澧炲姞50KB
        _lastUpdateTime = now;
        return NetworkSpeed(
          downloadSpeed: downloadSpeed.toInt(),
          uploadSpeed: uploadSpeed.toInt(),
          timestamp: now,
        );
      }

      // 濡傛灉鑾峰彇澶辫触锛岃繑鍥為粯璁ゅ€?
      return NetworkSpeed(
        downloadSpeed: 0,
        uploadSpeed: 0,
        timestamp: now,
      );
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('鑾峰彇缃戠粶閫熷害閿欒: $e', 'NetworkMonitorService');
      // 鍙戠敓閿欒鏃惰繑鍥為粯璁ゅ€?
      return NetworkSpeed(
        downloadSpeed: 0,
        uploadSpeed: 0,
        timestamp: DateTime.now(),
      );
    }
  }

  // 鑾峰彇缃戠粶娴侀噺缁熻
  // 鏍规嵁鎸囧畾鏃堕棿鑼冨洿杩斿洖缃戠粶鎬绘祦閲?
  Future<NetworkTraffic> getNetworkTraffic(TimeRange range) async {
    try {
      if (Platform.isWindows) {
        // 浣跨敤PowerShell鑾峰彇缃戠粶閫傞厤鍣ㄧ粺璁′俊鎭?
        final result = await Process.run('powershell', [
          '-Command',
          'Get-NetAdapterStatistics | Select-Object Name, ReceivedBytes, SentBytes | ConvertTo-Json'
        ]);
        final output = result.stdout.toString().trim();
        if (output.isNotEmpty) {
          // 瑙ｆ瀽JSON鏁版嵁
          final adapters = jsonDecode(output) as List;
          int totalUpload = 0;
          int totalDownload = 0;
          for (final adapter in adapters) {
            final adapterMap = adapter as Map<String, dynamic>;
            totalUpload += adapterMap['SentBytes'] as int;
            totalDownload += adapterMap['ReceivedBytes'] as int;
          }
          return NetworkTraffic(
            totalDownload: totalDownload,
            totalUpload: totalUpload,
            timestamp: DateTime.now(),
          );
        }
      } else {
        // 闈濿indows骞冲彴榛樿瀹炵幇
        // 妯℃嫙杩斿洖涓€浜涙祦閲忔暟鎹?
        return NetworkTraffic(
          totalDownload: 1024 * 1024 * 100, // 100MB
          totalUpload: 1024 * 1024 * 20, // 20MB
          timestamp: DateTime.now(),
        );
      }

      // 濡傛灉鑾峰彇澶辫触锛岃繑鍥為粯璁ゅ€?
      return NetworkTraffic(
        totalDownload: 0,
        totalUpload: 0,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('鑾峰彇缃戠粶娴侀噺閿欒: $e', 'NetworkMonitorService');
      // 鍙戠敓閿欒鏃惰繑鍥為粯璁ゅ€?
      return NetworkTraffic(
        totalDownload: 0,
        totalUpload: 0,
        timestamp: DateTime.now(),
      );
    }
  }

  // 鑾峰彇缃戠粶杩炴帴鍒楄〃
  // 杩斿洖褰撳墠绯荤粺鎵€鏈夌綉缁滆繛鎺ヤ俊鎭?
  Future<List<NetworkConnection>> getNetworkConnections() async {
    try {
      if (Platform.isWindows) {
        // 浣跨敤PowerShell鑾峰彇缃戠粶杩炴帴淇℃伅
        final result = await Process.run('powershell', [
          '-Command',
          'Get-NetTCPConnection | Where-Object { \$_.State -eq "Established" } | Select-Object LocalAddress, LocalPort, RemoteAddress, RemotePort, OwningProcess | ConvertTo-Json'
        ]);
        final output = result.stdout.toString().trim();
        List<NetworkConnection> connections = [];
        if (output.isNotEmpty) {
          final connectionList = jsonDecode(output) as List;
          for (int i = 0; i < connectionList.length; i++) {
            final connection = connectionList[i] as Map<String, dynamic>;
            // 鑾峰彇杩涚▼鍚?
            String processName = '';
            try {
              final processResult = await Process.run('powershell', [
                '-Command',
                "Get-Process -Id ${connection['OwningProcess']} | Select-Object Name | ConvertTo-Json"
              ]);
              final processOutput = processResult.stdout.toString().trim();
              if (processOutput.isNotEmpty) {
                final processInfo =
                    jsonDecode(processOutput) as Map<String, dynamic>;
                processName = processInfo['Name'] as String;
              }
            } catch (e) {
              processName = 'Unknown';
            }
            connections.add(NetworkConnection(
              id: (i + 1).toString(),
              localIp: connection['LocalAddress'] as String,
              remoteIp: connection['RemoteAddress'] as String,
              localPort: connection['LocalPort'] as int,
              remotePort: connection['RemotePort'] as int,
              protocol: NetworkProtocol.tcp,
              processName: processName,
              processId: connection['OwningProcess'] as int,
              status: ConnectionStatus.established,
              startTime: DateTime.now().subtract(
                  const Duration(minutes: 5)), // 鏆傛椂浣跨敤褰撳墠鏃堕棿鍑忓幓5鍒嗛挓锛屽悗缁皢鑾峰彇鐪熷疄鐨勮繛鎺ュ缓绔嬫椂闂?
            ));
          }
        }
        return connections;
      } else {
        // 闈濿indows骞冲彴榛樿瀹炵幇
        // 杩斿洖妯℃嫙鐨勮繛鎺ュ垪琛?
        return [
          NetworkConnection(
            id: '1',
            localIp: '127.0.0.1',
            remoteIp: '127.0.0.1',
            localPort: 12345,
            remotePort: 8080,
            protocol: NetworkProtocol.tcp,
            processName: 'SimulatedProcess',
            processId: 1234,
            status: ConnectionStatus.established,
            startTime: DateTime.now().subtract(const Duration(minutes: 1)),
          ),
          NetworkConnection(
            id: '2',
            localIp: '192.168.1.100',
            remoteIp: '8.8.8.8',
            localPort: 54321,
            remotePort: 53,
            protocol: NetworkProtocol.udp,
            processName: 'SimulatedDNS',
            processId: 5678,
            status: ConnectionStatus.established,
            startTime: DateTime.now().subtract(const Duration(minutes: 3)),
          ),
        ];
      }
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('鑾峰彇缃戠粶杩炴帴閿欒: $e', 'NetworkMonitorService');
      // 鍙戠敓閿欒鏃惰繑鍥炵┖鍒楄〃
      return [];
    }
  }

  // 鑾峰彇缃戠粶閫傞厤鍣ㄥ垪琛?
  // 杩斿洖褰撳墠绯荤粺鎵€鏈夌綉缁滈€傞厤鍣ㄤ俊鎭?
  Future<List<NetworkAdapter>> getNetworkAdapters() async {
    try {
      if (Platform.isWindows) {
        // 浣跨敤PowerShell鑾峰彇缃戠粶閫傞厤鍣ㄤ俊鎭?
        final result = await Process.run('powershell', [
          '-Command',
          'Get-NetAdapter | Select-Object Name, InterfaceDescription, MacAddress, Status, LinkSpeed, MediaType | ConvertTo-Json'
        ]);
        final output = result.stdout.toString().trim();
        List<NetworkAdapter> adapters = [];
        if (output.isNotEmpty) {
          final adapterList = jsonDecode(output) as List;
          for (int i = 0; i < adapterList.length; i++) {
            final adapter = adapterList[i] as Map<String, dynamic>;
            // 鑾峰彇IP鍦板潃淇℃伅
            final ipResult = await Process.run('powershell', [
              '-Command',
              "Get-NetIPAddress -InterfaceAlias '${adapter['Name']}' -AddressFamily IPv4 | Select-Object IPAddress, PrefixLength | ConvertTo-Json"
            ]);
            final ipOutput = ipResult.stdout.toString().trim();
            List<String> ipAddresses = [];
            String subnetMask = '';
            if (ipOutput.isNotEmpty) {
              final ipInfo = jsonDecode(ipOutput) as Map<String, dynamic>;
              ipAddresses.add(ipInfo['IPAddress'] as String);
              // 璁＄畻瀛愮綉鎺╃爜
              final prefixLength = ipInfo['PrefixLength'] as int;
              final mask = List.filled(32, 0);
              for (int j = 0; j < prefixLength; j++) {
                mask[j] = 1;
              }
              subnetMask =
                  '${mask.sublist(0, 8).fold(0, (a, b) => (a << 1) | b)}.${mask.sublist(8, 16).fold(0, (a, b) => (a << 1) | b)}.${mask.sublist(16, 24).fold(0, (a, b) => (a << 1) | b)}.${mask.sublist(24, 32).fold(0, (a, b) => (a << 1) | b)}';
            }
            // 鑾峰彇榛樿缃戝叧
            final gatewayResult = await Process.run('powershell', [
              '-Command',
              "Get-NetRoute -InterfaceAlias '${adapter['Name']}' -DestinationPrefix '0.0.0.0/0' | Select-Object NextHop | ConvertTo-Json"
            ]);
            final gatewayOutput = gatewayResult.stdout.toString().trim();
            String defaultGateway = '';
            if (gatewayOutput.isNotEmpty) {
              final gatewayInfo =
                  jsonDecode(gatewayOutput) as Map<String, dynamic>;
              defaultGateway = gatewayInfo['NextHop'] as String;
            }
            // 鑾峰彇DNS鏈嶅姟鍣?
            final dnsResult = await Process.run('powershell', [
              '-Command',
              "Get-DnsClientServerAddress -InterfaceAlias '${adapter['Name']}' -AddressFamily IPv4 | Select-Object ServerAddresses | ConvertTo-Json"
            ]);
            final dnsOutput = dnsResult.stdout.toString().trim();
            List<String> dnsServers = [];
            if (dnsOutput.isNotEmpty) {
              final dnsInfo = jsonDecode(dnsOutput) as Map<String, dynamic>;
              dnsServers =
                  List<String>.from(dnsInfo['ServerAddresses'] as List);
            }
            adapters.add(NetworkAdapter(
              id: (i + 1).toString(),
              name: adapter['Name'] as String,
              description: adapter['InterfaceDescription'] as String,
              macAddress: adapter['MacAddress'] as String,
              ipAddresses: ipAddresses,
              subnetMask: subnetMask,
              defaultGateway: defaultGateway,
              dnsServers: dnsServers,
              status: adapter['Status'] == 'Up'
                  ? AdapterStatus.enabled
                  : AdapterStatus.disabled,
              speed: int.tryParse((adapter['LinkSpeed'] as String)
                      .replaceAll(RegExp(r'[^0-9]'), '')) ??
                  0,
              isWireless: (adapter['MediaType'] as String).contains('Wireless')
                  ? true
                  : false,
            ));
          }
        }
        return adapters;
      } else {
        // 闈濿indows骞冲彴榛樿瀹炵幇
        // 杩斿洖妯℃嫙鐨勯€傞厤鍣ㄥ垪琛?
        return [
          NetworkAdapter(
            id: '1',
            name: 'Ethernet',
            description: 'Simulated Ethernet Adapter',
            macAddress: '00:11:22:33:44:55',
            ipAddresses: ['192.168.1.100'],
            subnetMask: '255.255.255.0',
            defaultGateway: '192.168.1.1',
            dnsServers: ['8.8.8.8', '8.8.4.4'],
            status: AdapterStatus.enabled,
            speed: 1000000000, // 1Gbps
            isWireless: false,
          ),
          NetworkAdapter(
            id: '2',
            name: 'Wi-Fi',
            description: 'Simulated Wireless Adapter',
            macAddress: 'AA:BB:CC:DD:EE:FF',
            ipAddresses: ['192.168.1.101'],
            subnetMask: '255.255.255.0',
            defaultGateway: '192.168.1.1',
            dnsServers: ['8.8.8.8', '8.8.4.4'],
            status: AdapterStatus.disabled,
            speed: 54000000, // 54Mbps
            isWireless: true,
          ),
        ];
      }
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('鑾峰彇缃戠粶閫傞厤鍣ㄩ敊璇? $e', 'NetworkMonitorService');
      // 鍙戠敓閿欒鏃惰繑鍥炵┖鍒楄〃
      return [];
    }
  }

  // 鍏抽棴缃戠粶杩炴帴
  // 鏍规嵁杩炴帴淇℃伅鍏抽棴鎸囧畾鐨勭綉缁滆繛鎺?
  Future<bool> closeConnection(NetworkConnection connection) async {
    try {
      // 鍚庣画灏嗛€氳繃Windows API鍏抽棴鐪熷疄缃戠粶杩炴帴
      // 鐩墠浣跨敤妯℃嫙瀹炵幇锛屽悗缁皢閫氳繃ffi璋冪敤Windows API
      final logManager = LogManager();
      await logManager.logInfo(
          '鍏抽棴缃戠粶杩炴帴: ${connection.localIp}:${connection.localPort} -> ${connection.remoteIp}:${connection.remotePort}',
          'NetworkMonitorService');
      return true;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('鍏抽棴缃戠粶杩炴帴閿欒: $e', 'NetworkMonitorService');
      return false;
    }
  }

  // 鍚敤鎴栫鐢ㄧ綉缁滈€傞厤鍣?
  // 鏍规嵁閫傞厤鍣↖D璁剧疆閫傞厤鍣ㄧ殑鍚敤鐘舵€?
  Future<bool> setAdapterEnabled(String adapterId, bool enabled) async {
    try {
      // 鍚庣画灏嗛€氳繃Windows API鍚敤鎴栫鐢ㄧ湡瀹炵綉缁滈€傞厤鍣?
      // 鐩墠浣跨敤妯℃嫙瀹炵幇锛屽悗缁皢閫氳繃ffi璋冪敤Windows API
      final logManager = LogManager();
      await logManager.logInfo(
          '${enabled ? '鍚敤' : '绂佺敤'}缃戠粶閫傞厤鍣?$adapterId', 'NetworkMonitorService');
      return true;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError(
          '${enabled ? '鍚敤' : '绂佺敤'}缃戠粶閫傞厤鍣ㄩ敊璇? $e', 'NetworkMonitorService');
      return false;
    }
  }

  // 寮€濮嬬綉缁滅洃鎺?
  // 鍚姩瀹氭椂鍣紝瀹氭湡鏇存柊缃戠粶閫熷害骞堕€氳繃娴佹帹閫?
  void startMonitoring() {
    if (_speedUpdateTimer != null && _speedUpdateTimer!.isActive) {
      return;
    }
    _speedUpdateTimer = Timer.periodic(
        const Duration(milliseconds: _speedUpdateInterval), (timer) async {
      final speed = await getNetworkSpeed();
      _networkSpeedController.add(speed);
    });
  }

  // 鍋滄缃戠粶鐩戞帶
  // 鍙栨秷瀹氭椂鍣紝鍋滄鏇存柊缃戠粶閫熷害
  void stopMonitoring() {
    _speedUpdateTimer?.cancel();
  }

  // 閲婃斁璧勬簮
  // 鍏抽棴瀹氭椂鍣ㄥ拰娴佹帶鍒跺櫒锛岄槻姝㈠唴瀛樻硠婕?
  void dispose() {
    stopMonitoring();
    _networkSpeedController.close();
  }
}

