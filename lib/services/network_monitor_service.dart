// 鏂囦欢鍚? network_monitor_service.dart
// 鐗堟湰鍙? 1.0.6
// 鏇存柊鏃ユ湡: 2025-11-30
// 浣滆€? Sut
// 鎻忚堪: 缃戠粶鐩戞帶鏈嶅姟锛屾彁渚涚綉缁滈€熷害銆佹祦閲忋€佽繛鎺ュ拰閫傞厤鍣ㄧ洃鎺у姛鑳?
import 'dart:async';
import 'package:sysmaster_pro/models/network_info.dart';

/// 缃戠粶鐩戞帶鏈嶅姟绫?class NetworkMonitorService {
  // 鍗曚緥瀹炰緥
  static final NetworkMonitorService _instance = NetworkMonitorService._internal();
  factory NetworkMonitorService() => _instance;
  NetworkMonitorService._internal();

  // 缃戠粶閫熷害鏇存柊棰戠巼锛堟绉掞級
  static const int _speedUpdateInterval = 1000;
  
  // 涓婃鑾峰彇鐨勭綉缁滃瓧鑺傛暟
  int _lastUploadBytes = 0;
  int _lastDownloadBytes = 0;
  DateTime _lastUpdateTime = DateTime.now();

  /// 鑾峰彇缃戠粶閫熷害
  Future<NetworkSpeed> getNetworkSpeed() async {
    try {
      // 杩欓噷搴旇璋冪敤 Windows API 鑾峰彇瀹為檯鐨勭綉缁滈€熷害鏁版嵁
      // 鐩墠杩斿洖妯℃嫙鏁版嵁锛屽疄闄呭疄鐜伴渶瑕佷娇鐢?ffi 璋冪敤 Windows API
      final now = DateTime.now();
      final elapsed = now.difference(_lastUpdateTime).inMilliseconds / 1000.0;
      
      // 妯℃嫙鏁版嵁锛氶殢鏈虹敓鎴愪笂浼犲拰涓嬭浇閫熷害
      final uploadBytes = _lastUploadBytes + (100000 + (DateTime.now().millisecondsSinceEpoch % 500000)).toInt();
      final downloadBytes = _lastDownloadBytes + (200000 + (DateTime.now().millisecondsSinceEpoch % 1000000)).toInt();
      
      final uploadSpeed = (uploadBytes - _lastUploadBytes) / elapsed / 1024.0;
      final downloadSpeed = (downloadBytes - _lastDownloadBytes) / elapsed / 1024.0;
      
      _lastUploadBytes = uploadBytes;
      _lastDownloadBytes = downloadBytes;
      _lastUpdateTime = now;
      
      return NetworkSpeed(
        uploadSpeed: uploadSpeed,
        downloadSpeed: downloadSpeed,
        uploadBytes: uploadBytes,
        downloadBytes: downloadBytes,
        timestamp: now,
      );
    } catch (e) {
      print('鑾峰彇缃戠粶閫熷害澶辫触: $e');
      // 杩斿洖榛樿鍊?      return NetworkSpeed(
        uploadSpeed: 0,
        downloadSpeed: 0,
        uploadBytes: 0,
        downloadBytes: 0,
        timestamp: DateTime.now(),
      );
    }
  }

  /// 鑾峰彇缃戠粶娴侀噺
  Future<NetworkTraffic> getNetworkTraffic(TimeRange range) async {
    try {
      // 杩欓噷搴旇璋冪敤 Windows API 鑾峰彇瀹為檯鐨勭綉缁滄祦閲忔暟鎹?      // 鐩墠杩斿洖妯℃嫙鏁版嵁锛屽疄闄呭疄鐜伴渶瑕佷娇鐢?ffi 璋冪敤 Windows API
      final now = DateTime.now();
      List<NetworkSpeed> historicalData = [];
      
      // 鏍规嵁鏃堕棿鑼冨洿鐢熸垚妯℃嫙鍘嗗彶鏁版嵁
      int dataPoints = range == TimeRange.day ? 24 : range == TimeRange.week ? 7 : 30;
      
      for (int i = 0; i < dataPoints; i++) {
        final timestamp = now.subtract(Duration(
          hours: range == TimeRange.day ? i : 0,
          days: range == TimeRange.week || range == TimeRange.month ? i : 0,
        ));
        
        historicalData.add(NetworkSpeed(
          uploadSpeed: 50 + (i * 10) + (DateTime.now().millisecondsSinceEpoch % 100),
          downloadSpeed: 100 + (i * 20) + (DateTime.now().millisecondsSinceEpoch % 200),
          uploadBytes: (50 + (i * 10)) * 1024,
          downloadBytes: (100 + (i * 20)) * 1024,
          timestamp: timestamp,
        ));
      }
      
      // 璁＄畻鎬绘祦閲?      int totalUpload = historicalData.fold(0, (sum, item) => sum + item.uploadBytes);
      int totalDownload = historicalData.fold(0, (sum, item) => sum + item.downloadBytes);
      
      return NetworkTraffic(
        totalUpload: totalUpload ~/ 1024,
        totalDownload: totalDownload ~/ 1024,
        totalTraffic: (totalUpload + totalDownload) ~/ 1024,
        historicalData: historicalData,
        timeRange: range,
      );
    } catch (e) {
      print('鑾峰彇缃戠粶娴侀噺澶辫触: $e');
      // 杩斿洖榛樿鍊?      return NetworkTraffic(
        totalUpload: 0,
        totalDownload: 0,
        totalTraffic: 0,
        historicalData: [],
        timeRange: range,
      );
    }
  }

  /// 鑾峰彇缃戠粶杩炴帴
  Future<List<NetworkConnection>> getNetworkConnections() async {
    try {
      // 杩欓噷搴旇璋冪敤 Windows API 鑾峰彇瀹為檯鐨勭綉缁滆繛鎺ユ暟鎹?      // 鐩墠杩斿洖妯℃嫙鏁版嵁锛屽疄闄呭疄鐜伴渶瑕佷娇鐢?ffi 璋冪敤 Windows API
      List<NetworkConnection> connections = [];
      
      // 妯℃嫙 TCP 杩炴帴鏁版嵁
      connections.add(NetworkConnection(
        pid: 1234,
        processName: 'chrome.exe',
        protocol: NetworkProtocol.tcp,
        localAddress: '192.168.1.100',
        localPort: 54321,
        remoteAddress: '104.26.10.129',
        remotePort: 443,
        status: ConnectionStatus.established,
        startTime: DateTime.now().subtract(const Duration(minutes: 30)),
      ));
      
      connections.add(NetworkConnection(
        pid: 5678,
        processName: 'firefox.exe',
        protocol: NetworkProtocol.tcp,
        localAddress: '192.168.1.100',
        localPort: 65432,
        remoteAddress: '91.198.174.192',
        remotePort: 443,
        status: ConnectionStatus.established,
        startTime: DateTime.now().subtract(const Duration(minutes: 15)),
      ));
      
      connections.add(NetworkConnection(
        pid: 9012,
        processName: 'system',
        protocol: NetworkProtocol.tcp,
        localAddress: '0.0.0.0',
        localPort: 80,
        remoteAddress: '0.0.0.0',
        remotePort: 0,
        status: ConnectionStatus.listening,
        startTime: DateTime.now().subtract(const Duration(hours: 2)),
      ));
      
      // 妯℃嫙 UDP 杩炴帴鏁版嵁
      connections.add(NetworkConnection(
        pid: 3456,
        processName: 'discord.exe',
        protocol: NetworkProtocol.udp,
        localAddress: '192.168.1.100',
        localPort: 50000,
        remoteAddress: '162.159.136.233',
        remotePort: 5000,
        status: ConnectionStatus.established,
        startTime: DateTime.now().subtract(const Duration(minutes: 45)),
      ));
      
      return connections;
    } catch (e) {
      print('鑾峰彇缃戠粶杩炴帴澶辫触: $e');
      return [];
    }
  }

  /// 鍏抽棴缃戠粶杩炴帴
  Future<bool> closeConnection(NetworkConnection connection) async {
    try {
      // 杩欓噷搴旇璋冪敤 Windows API 鍏抽棴瀹為檯鐨勭綉缁滆繛鎺?      // 鐩墠杩斿洖妯℃嫙缁撴灉锛屽疄闄呭疄鐜伴渶瑕佷娇鐢?ffi 璋冪敤 Windows API
      print('鍏抽棴缃戠粶杩炴帴: ${connection.localAddress}:${connection.localPort} -> ${connection.remoteAddress}:${connection.remotePort}');
      return true;
    } catch (e) {
      print('鍏抽棴缃戠粶杩炴帴澶辫触: $e');
      return false;
    }
  }

  /// 鑾峰彇缃戠粶閫傞厤鍣?  Future<List<NetworkAdapter>> getNetworkAdapters() async {
    try {
      // 杩欓噷搴旇璋冪敤 Windows API 鑾峰彇瀹為檯鐨勭綉缁滈€傞厤鍣ㄦ暟鎹?      // 鐩墠杩斿洖妯℃嫙鏁版嵁锛屽疄闄呭疄鐜伴渶瑕佷娇鐢?ffi 璋冪敤 Windows API
      List<NetworkAdapter> adapters = [];
      
      adapters.add(NetworkAdapter(
        id: 'Ethernet0',
        name: '浠ュお缃?,
        description: 'Intel(R) Ethernet Connection (7) I219-V',
        status: AdapterStatus.up,
        speed: 1000,
        macAddress: '00:11:22:33:44:55',
        ipAddresses: ['192.168.1.100', 'fe80::1234:5678:9abc:def0'],
        dnsServers: ['8.8.8.8', '8.8.4.4'],
        gateway: '192.168.1.1',
        subnetMask: '255.255.255.0',
      ));
      
      adapters.add(NetworkAdapter(
        id: 'Wi-Fi0',
        name: 'Wi-Fi',
        description: 'Intel(R) Dual Band Wireless-AC 8265',
        status: AdapterStatus.down,
        speed: 0,
        macAddress: '66:77:88:99:AA:BB',
        ipAddresses: [],
        dnsServers: [],
        gateway: '',
        subnetMask: '',
      ));
      
      adapters.add(NetworkAdapter(
        id: 'Loopback0',
        name: '鏈湴杩炴帴* 1',
        description: 'Microsoft Loopback Adapter',
        status: AdapterStatus.up,
        speed: 10000,
        macAddress: 'CC:DD:EE:FF:00:11',
        ipAddresses: ['127.0.0.1', '::1'],
        dnsServers: [],
        gateway: '',
        subnetMask: '255.0.0.0',
      ));
      
      return adapters;
    } catch (e) {
      print('鑾峰彇缃戠粶閫傞厤鍣ㄥけ璐? $e');
      return [];
    }
  }

  /// 鍚敤/绂佺敤缃戠粶閫傞厤鍣?  Future<bool> setAdapterEnabled(String adapterId, bool enabled) async {
    try {
      // 杩欓噷搴旇璋冪敤 Windows API 鍚敤/绂佺敤瀹為檯鐨勭綉缁滈€傞厤鍣?      // 鐩墠杩斿洖妯℃嫙缁撴灉锛屽疄闄呭疄鐜伴渶瑕佷娇鐢?ffi 璋冪敤 Windows API
      print('${enabled ? '鍚敤' : '绂佺敤'}缃戠粶閫傞厤鍣? $adapterId');
      return true;
    } catch (e) {
      print('${enabled ? '鍚敤' : '绂佺敤'}缃戠粶閫傞厤鍣ㄥけ璐? $e');
      return false;
    }
  }

  /// 鐩戝惉缃戠粶閫熷害鍙樺寲
  Stream<NetworkSpeed> get networkSpeedStream {
    return Stream.periodic(
      Duration(milliseconds: _speedUpdateInterval),
      (_) => getNetworkSpeed(),
    ).asyncMap((future) => future);
  }
}

