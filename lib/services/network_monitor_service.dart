/// : network_monitor_service.dart
/// : 1.0.8
/// : 2025-12-01
/// : Sut
/// : 

import 'dart:async';
import '../models/network_info.dart';
import '../modules/log_manager.dart';

/// 
class NetworkMonitorService {
  // 
  static final NetworkMonitorService _instance = NetworkMonitorService._internal();
  factory NetworkMonitorService() => _instance;
  NetworkMonitorService._internal();

  // ()
  static const int _speedUpdateInterval = 1000;
  
  // 
  int _lastUploadBytes = 0;
  int _lastDownloadBytes = 0;
  DateTime _lastUpdateTime = DateTime.now();

  // 
  final StreamController<NetworkSpeed> _networkSpeedController = StreamController<NetworkSpeed>.broadcast();
  
  // 
  Timer? _speedUpdateTimer;

  /// 
  Stream<NetworkSpeed> get networkSpeedStream => _networkSpeedController.stream;

  /// 
  Future<NetworkSpeed> getNetworkSpeed() async {
    try {
      //  Windows API 
      //  ffi  Windows API
      final now = DateTime.now();
      final elapsed = now.difference(_lastUpdateTime).inMilliseconds / 1000.0;
      
      // 
      final uploadBytes = _lastUploadBytes + (100000 + (DateTime.now().millisecondsSinceEpoch % 500000)).toInt();
      final downloadBytes = _lastDownloadBytes + (200000 + (DateTime.now().millisecondsSinceEpoch % 1000000)).toInt();
      
      final uploadSpeed = (uploadBytes - _lastUploadBytes) / elapsed / 1024.0;
      final downloadSpeed = (downloadBytes - _lastDownloadBytes) / elapsed / 1024.0;
      
      _lastUploadBytes = uploadBytes;
      _lastDownloadBytes = downloadBytes;
      _lastUpdateTime = now;
      
      return NetworkSpeed(
        downloadSpeed: downloadSpeed.toInt(),
        uploadSpeed: uploadSpeed.toInt(),
        timestamp: now,
      );
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError(': $e', 'NetworkMonitorService');
      // 
      return NetworkSpeed(
        downloadSpeed: 0,
        uploadSpeed: 0,
        timestamp: DateTime.now(),
      );
    }
  }

  /// 
  Future<NetworkTraffic> getNetworkTraffic(TimeRange range) async {
    try {
      //  Windows API 
      //  ffi  Windows API
      final now = DateTime.now();
      
      // 
      final totalUpload = (1000000 + (DateTime.now().millisecondsSinceEpoch % 5000000)).toInt();
      final totalDownload = (2000000 + (DateTime.now().millisecondsSinceEpoch % 10000000)).toInt();
      
      return NetworkTraffic(
        totalDownload: totalDownload,
        totalUpload: totalUpload,
        timestamp: now,
      );
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError(': $e', 'NetworkMonitorService');
      // 
      return NetworkTraffic(
        totalDownload: 0,
        totalUpload: 0,
        timestamp: DateTime.now(),
      );
    }
  }

  /// 
  Future<List<NetworkConnection>> getNetworkConnections() async {
    try {
      //  Windows API 
      //  ffi  Windows API
      List<NetworkConnection> connections = [];
      
      //  TCP 
      connections.add(NetworkConnection(
        id: '1',
        localIp: '192.168.1.100',
        remoteIp: '104.26.10.129',
        localPort: 54321,
        remotePort: 443,
        protocol: NetworkProtocol.tcp,
        processName: 'Chrome',
        processId: 1234,
        status: ConnectionStatus.established,
        startTime: DateTime.now().subtract(const Duration(minutes: 5)),
      ));
      
      connections.add(NetworkConnection(
        id: '2',
        localIp: '192.168.1.100',
        remoteIp: '103.235.46.195',
        localPort: 54322,
        remotePort: 443,
        protocol: NetworkProtocol.tcp,
        processName: 'Firefox',
        processId: 5678,
        status: ConnectionStatus.established,
        startTime: DateTime.now().subtract(const Duration(minutes: 10)),
      ));
      
      return connections;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError(': $e', 'NetworkMonitorService');
      // 
      return [];
    }
  }

  /// 
  Future<List<NetworkAdapter>> getNetworkAdapters() async {
    try {
      //  Windows API 
      //  ffi  Windows API
      List<NetworkAdapter> adapters = [];
      
      // 
      adapters.add(NetworkAdapter(
        id: '1',
        name: '',
        description: 'Intel(R) Ethernet Connection (7) I219-V',
        macAddress: '00:1A:2B:3C:4D:5E',
        ipAddresses: ['192.168.1.100'],
        subnetMask: '255.255.255.0',
        defaultGateway: '192.168.1.1',
        dnsServers: ['8.8.8.8', '1.1.1.1'],
        status: AdapterStatus.enabled,
        speed: 1000000000,
        isWireless: false,
      ));
      
      // 
      adapters.add(NetworkAdapter(
        id: '2',
        name: 'Wi-Fi',
        description: 'Intel(R) Wireless-AC 9560 160MHz',
        macAddress: '00:1A:2B:3C:4D:5F',
        ipAddresses: [],
        subnetMask: '',
        defaultGateway: '',
        dnsServers: [],
        status: AdapterStatus.disabled,
        speed: 867000000,
        isWireless: true,
      ));
      
      return adapters;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError(': $e', 'NetworkMonitorService');
      // 
      return [];
    }
  }

  /// 
  Future<bool> closeConnection(NetworkConnection connection) async {
    try {
      //  Windows API 
      //  ffi  Windows API
      final logManager = LogManager();
      await logManager.logInfo(': ${connection.localIp}:${connection.localPort} -> ${connection.remoteIp}:${connection.remotePort}', 'NetworkMonitorService');
      return true;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError(': $e', 'NetworkMonitorService');
      return false;
    }
  }

  /// /
  Future<bool> setAdapterEnabled(String adapterId, bool enabled) async {
    try {
      //  Windows API /
      //  ffi  Windows API
      final logManager = LogManager();
      await logManager.logInfo('${enabled ? '' : ''}: $adapterId', 'NetworkMonitorService');
      return true;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('${enabled ? '' : ''}: $e', 'NetworkMonitorService');
      return false;
    }
  }

  /// 
  void startMonitoring() {
    if (_speedUpdateTimer != null && _speedUpdateTimer!.isActive) {
      return;
    }
    
    _speedUpdateTimer = Timer.periodic(const Duration(milliseconds: _speedUpdateInterval), (timer) async {
      final speed = await getNetworkSpeed();
      _networkSpeedController.add(speed);
    });
  }

  /// 
  void stopMonitoring() {
    _speedUpdateTimer?.cancel();
  }

  /// 
  void dispose() {
    stopMonitoring();
    _networkSpeedController.close();
  }
}