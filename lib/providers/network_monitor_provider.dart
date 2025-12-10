/// 文件名: network_monitor_provider.dart

/// 版本: 1.0.8

/// 更新日期: 2025-12-01

/// 作者: Sut

/// 描述: SysMaster-Pro 模块

import 'package:flutter/foundation.dart';

import '../models/network_info.dart';

import '../services/network_monitor_service.dart';

import '../modules/log_manager.dart';

///

class NetworkMonitorProvider extends ChangeNotifier {

  //

  NetworkSpeed? _networkSpeed;

  //

  NetworkTraffic? _networkTraffic;

  //

  List<NetworkConnection> _networkConnections = [];

  //

  List<NetworkAdapter> _networkAdapters = [];

  //

  bool _isLoading = false;

  //

  final NetworkMonitorService _networkMonitorService = NetworkMonitorService();

  //

  NetworkSpeed? get networkSpeed => _networkSpeed;

  //

  NetworkTraffic? get networkTraffic => _networkTraffic;

  //

  List<NetworkConnection> get networkConnections => _networkConnections;

  //

  List<NetworkAdapter> get networkAdapters => _networkAdapters;

  //

  bool get isLoading => _isLoading;

  ///

  Future<void> initialize() async {

    _isLoading = true;

    notifyListeners();

    try {

      //

      await loadNetworkData();

      //

      _startMonitoring();

    } catch (e) {

      final logManager = LogManager();

      await logManager.logError(': $e', 'NetworkMonitorProvider');

    } finally {

      _isLoading = false;

      notifyListeners();

    }

  }

  ///

  Future<void> loadNetworkData() async {

    try {

      //

      final futures = [

        _networkMonitorService.getNetworkSpeed(),

        _networkMonitorService.getNetworkTraffic(TimeRange.lastHour),

        _networkMonitorService.getNetworkConnections(),

        _networkMonitorService.getNetworkAdapters(),

      ];

      final results = await Future.wait(futures);

      _networkSpeed = results[0] as NetworkSpeed;

      _networkTraffic = results[1] as NetworkTraffic;

      _networkConnections = results[2] as List<NetworkConnection>;

      _networkAdapters = results[3] as List<NetworkAdapter>;

      notifyListeners();

    } catch (e) {

      final logManager = LogManager();

      await logManager.logError(': $e', 'NetworkMonitorProvider');

    }

  }

  ///

  void _startMonitoring() {

    //

    _networkMonitorService.networkSpeedStream.listen((speed) {

      _networkSpeed = speed;

      notifyListeners();

    });

  }

  ///

  Future<bool> closeConnection(NetworkConnection connection) async {

    try {

      final result = await _networkMonitorService.closeConnection(connection);

      if (result) {

        //

        _networkConnections.removeWhere((conn) => conn.id == connection.id);

        notifyListeners();

      }

      return result;

    } catch (e) {

      final logManager = LogManager();

      await logManager.logError(': $e', 'NetworkMonitorProvider');

      return false;

    }

  }

  /// /

  Future<bool> setAdapterEnabled(String adapterId, bool enabled) async {

    try {

      final result =

          await _networkMonitorService.setAdapterEnabled(adapterId, enabled);

      if (result) {

        //

        final index =

            _networkAdapters.indexWhere((adapter) => adapter.id == adapterId);

        if (index != -1) {

          final adapter = _networkAdapters[index];

          _networkAdapters[index] = NetworkAdapter(

            id: adapter.id,

            name: adapter.name,

            description: adapter.description,

            macAddress: adapter.macAddress,

            ipAddresses: adapter.ipAddresses,

            subnetMask: adapter.subnetMask,

            defaultGateway: adapter.defaultGateway,

            dnsServers: adapter.dnsServers,

            status: enabled ? AdapterStatus.enabled : AdapterStatus.disabled,

            speed: adapter.speed,

            isWireless: adapter.isWireless,

          );

          notifyListeners();

        }

      }

      return result;

    } catch (e) {

      final logManager = LogManager();

      await logManager.logError('/: $e', 'NetworkMonitorProvider');

      return false;

    }

  }

  ///

  Future<void> refreshNetworkConnections() async {

    try {

      _networkConnections =

          await _networkMonitorService.getNetworkConnections();

      notifyListeners();

    } catch (e) {

      final logManager = LogManager();

      await logManager.logError(': $e', 'NetworkMonitorProvider');

    }

  }

  ///

  Future<void> refreshNetworkAdapters() async {

    try {

      _networkAdapters = await _networkMonitorService.getNetworkAdapters();

      notifyListeners();

    } catch (e) {

      final logManager = LogManager();

      await logManager.logError(': $e', 'NetworkMonitorProvider');

    }

  }

}
