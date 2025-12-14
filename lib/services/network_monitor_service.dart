/ 文件鍚? network_monitor_service.dart
// 版本: 1.0.8
// 更新日期: 2025-12-02
// 作者? Sut
// 描述: 网络监控服务锛岀敤浜庣洃鎺х綉缁滈€熷害銆佹祦閲忋€佽繛鎺ュ拰閫傞厤器
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import '../models/network_info.dart';
import '../modules/log_manager.dart';
// 网络监控服务锛岀敤浜庣洃鎺у拰绠＄悊网络杩炴帴
// 实现浜嗗崟渚嬫ā寮忥紝鎻愪緵网络速度銆佹祦閲忋€佽繛鎺ュ拰閫傞厤鍣ㄧ殑监控鍔熻兘
class NetworkMonitorService {
  // 鍗曚緥实例
  static final NetworkMonitorService _instance =
      NetworkMonitorService._internal();
  factory NetworkMonitorService() => _instance;
  NetworkMonitorService._internal();
  // 速度更新闂撮殧锛堟绉掞級
  static const int _speedUpdateInterval = 1000;
  // 网络娴侀噺缁熻鍙橀噺
  int _lastUploadBytes = 0;
  int _lastDownloadBytes = 0;
  DateTime _lastUpdateTime = DateTime.now();
  // 网络速度娴佹帶鍒跺櫒
  final StreamController<NetworkSpeed> _networkSpeedController =
      StreamController<NetworkSpeed>.broadcast();
  // 速度更新瀹氭椂器
  Timer? _speedUpdateTimer;
  // 网络速度娴侊紝澶栭儴鍙闃呰幏鍙栧疄鏃剁綉缁滈€熷害
  Stream<NetworkSpeed> get networkSpeedStream => _networkSpeedController.stream;
  // 鑾峰彇褰撳墠网络速度
  // 返回上传鍜屼笅杞介€熷害锛屽崟浣嶄负KB/s
  Future<NetworkSpeed> getNetworkSpeed() async {
    try {
      final now = DateTime.now();
      final elapsed = now.difference(_lastUpdateTime).inMilliseconds / 1000.0;
      // 浣跨敤PowerShell鑾峰彇网络閫傞厤鍣ㄧ粺璁′俊鎭?
      final result = await Process.run('powershell', [
        '-Command',
        'Get-NetAdapterStatistics | Select-Object Name, ReceivedBytes, SentBytes | ConvertTo-Json'
      ]);
      final output = result.stdout.toString().trim();
      if (output.isNotEmpty) {
        // 瑙ｆ瀽JSON杈撳嚭
        final adapters = jsonDecode(output) as List;
        int totalUploadBytes = 0;
        int totalDownloadBytes = 0;
        for (final adapter in adapters) {
          final adapterMap = adapter as Map<String, dynamic>;
          totalUploadBytes += adapterMap['SentBytes'] as int;
          totalDownloadBytes += adapterMap['ReceivedBytes'] as int;
        }
        // 璁＄畻速度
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
      // 濡傛灉鑾峰彇错误锛岃繑鍥為粯璁ゅ€?
      return NetworkSpeed(
        downloadSpeed: 0,
        uploadSpeed: 0,
        timestamp: now,
      );
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('鑾峰彇网络速度错误: $e', 'NetworkMonitorService');
      // 鍙戠敓閿欒鏃惰繑鍥為粯璁ゅ€?
      return NetworkSpeed(
        downloadSpeed: 0,
        uploadSpeed: 0,
        timestamp: DateTime.now(),
      );
    }
  }
  // 鑾峰彇网络娴侀噺缁熻
  // 鏍规嵁鎸囧畾时间鑼冨洿返回网络鎬绘祦閲?
  Future<NetworkTraffic> getNetworkTraffic(TimeRange range) async {
    try {
      // 浣跨敤PowerShell鑾峰彇网络閫傞厤鍣ㄧ粺璁′俊鎭?
      final result = await Process.run('powershell', [
        '-Command',
        'Get-NetAdapterStatistics | Select-Object Name, ReceivedBytes, SentBytes | ConvertTo-Json'
      ]);
      final output = result.stdout.toString().trim();
      if (output.isNotEmpty) {
        // 瑙ｆ瀽JSON杈撳嚭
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
      // 濡傛灉鑾峰彇错误锛岃繑鍥為粯璁ゅ€?
      return NetworkTraffic(
        totalDownload: 0,
        totalUpload: 0,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('鑾峰彇网络娴侀噺错误: $e', 'NetworkMonitorService');
      // 鍙戠敓閿欒鏃惰繑鍥為粯璁ゅ€?
      return NetworkTraffic(
        totalDownload: 0,
        totalUpload: 0,
        timestamp: DateTime.now(),
      );
    }
  }
  // 鑾峰彇网络杩炴帴鍒楄〃
  // 返回褰撳墠系统鎵€鏈夌綉缁滆繛鎺ヤ俊鎭?
  Future<List<NetworkConnection>> getNetworkConnections() async {
    try {
      // 浣跨敤PowerShell鑾峰彇网络杩炴帴信息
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
          // 鑾峰彇进程鍚嶇О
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
                const Duration(minutes: 5)), // 鏆傛椂浣跨敤褰撳墠时间鍑忓幓5鍒嗛挓锛屽悗缁皢鑾峰彇鐪熷疄鐨勮繛鎺ュ缓绔嬫椂闂?
          ));
        }
      }
      return connections;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('鑾峰彇网络杩炴帴错误: $e', 'NetworkMonitorService');
      // 鍙戠敓閿欒鏃惰繑鍥炵┖鍒楄〃
      return [];
    }
  }
  // 鑾峰彇网络閫傞厤鍣ㄥ垪琛?
  // 返回褰撳墠系统鎵€鏈夌綉缁滈€傞厤鍣ㄤ俊鎭?
  Future<List<NetworkAdapter>> getNetworkAdapters() async {
    try {
      // 浣跨敤PowerShell鑾峰彇网络閫傞厤鍣ㄤ俊鎭?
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
          // 鑾峰彇IP鍦板潃信息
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
          // 鑾峰彇DNS服务器
          final dnsResult = await Process.run('powershell', [
            '-Command',
            "Get-DnsClientServerAddress -InterfaceAlias '${adapter['Name']}' -AddressFamily IPv4 | Select-Object ServerAddresses | ConvertTo-Json"
          ]);
          final dnsOutput = dnsResult.stdout.toString().trim();
          List<String> dnsServers = [];
          if (dnsOutput.isNotEmpty) {
            final dnsInfo = jsonDecode(dnsOutput) as Map<String, dynamic>;
            dnsServers = List<String>.from(dnsInfo['ServerAddresses'] as List);
          }
          adapters.add(NetworkAdapter(
            id: (i + 1).toString(),
            name: adapter['Name'] as String,
            description: adapter['InterfaceDescription'] as String,
            macAddress: adapter['MacAddress'] as String? ?? '',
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
            isWireless:
                (adapter['MediaType'] as String?)?.contains('Wireless') ??
                    false,
          ));
        }
      }
      return adapters;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('鑾峰彇网络閫傞厤鍣ㄥけ璐? $e', 'NetworkMonitorService');
      // 鍙戠敓閿欒鏃惰繑鍥炵┖鍒楄〃
      return [];
    }
  }
  // 鍏抽棴网络杩炴帴
  // 鏍规嵁杩炴帴信息鍏抽棴鎸囧畾鐨勭綉缁滆繛鎺?
  Future<bool> closeConnection(NetworkConnection connection) async {
    try {
      // 鍚庣画灏嗛€氳繃Windows API鍏抽棴鐪熷疄网络杩炴帴
      // 鐩墠浣跨敤妯℃嫙实现锛屽悗缁皢閫氳繃ffi璋冪敤Windows API
      final logManager = LogManager();
      await logManager.logInfo(
          '鍏抽棴网络杩炴帴: ${connection.localIp}:${connection.localPort} -> ${connection.remoteIp}:${connection.remotePort}',
          'NetworkMonitorService');
      return true;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('鍏抽棴网络杩炴帴错误: $e', 'NetworkMonitorService');
      return false;
    }
  }
  // 鍚敤鎴栫鐢ㄧ綉缁滈€傞厤器
  // 鏍规嵁閫傞厤鍣↖D设置閫傞厤鍣ㄧ殑鍚敤状态
  Future<bool> setAdapterEnabled(String adapterId, bool enabled) async {
    try {
      // 鍚庣画灏嗛€氳繃Windows API鍚敤鎴栫鐢ㄧ湡瀹炵綉缁滈€傞厤器
      // 鐩墠浣跨敤妯℃嫙实现锛屽悗缁皢閫氳繃ffi璋冪敤Windows API
      final logManager = LogManager();
      await logManager.logInfo(
          '${enabled ? '鍚敤' : '绂佺敤'}网络閫傞厤器 $adapterId', 'NetworkMonitorService');
      return true;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError(
          '${enabled ? '鍚敤' : '绂佺敤'}网络閫傞厤鍣ㄥけ璐? $e', 'NetworkMonitorService');
      return false;
    }
  }
  // 寮€濮嬬綉缁滅洃鎺?
  // 启动瀹氭椂鍣紝瀹氭湡更新网络速度骞堕€氳繃娴佸箍鎾?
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
  // 停止网络监控
  // 取消瀹氭椂鍣紝停止更新网络速度
  void stopMonitoring() {
    _speedUpdateTimer?.cancel();
  }
  // 释放璧勬簮
  // 鍏抽棴瀹氭椂鍣ㄥ拰娴佹帶鍒跺櫒锛岄槻姝㈠唴瀛樻硠婕?
  void dispose() {
    stopMonitoring();
    _networkSpeedController.close();
  }
}
