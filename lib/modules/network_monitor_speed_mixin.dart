// part of network_monitor.dart —— 速度/流量采集与实时监控 mixin。
part of 'network_monitor.dart';

/// 网络速度与流量采集、实时监控混入。
mixin NetworkSpeedMixin on NetworkMonitorBase {
  // 获取网络速度
  Future<MonitorNetworkSpeed> getNetworkSpeed() async {
    try {
      // 使用PowerShell获取网络适配器信息和流量
      final result = await CommandExecutor.run(
        'powershell',
        [
          '-Command',
          r'Get-NetAdapterStatistics | Where-Object { $_.Name -ne "Loopback Pseudo-Interface 1" } | Select-Object Name, ReceivedBytes, SentBytes | ConvertTo-Json',
        ],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      if (result.exitCode != 0) {
        throw CustomError(
          type: ErrorType.systemApi,
          message: '获取网络速度失败',
          details: result.stderr,
          location: 'NetworkMonitorService.getNetworkSpeed',
          solution: '请检查网络连接或系统API权限',
        );
      }
      final json = jsonDecode(result.stdout);
      if (json is List && json.isNotEmpty) {
        final adapter = json[0];
        return MonitorNetworkSpeed(
          uploadSpeed: (adapter['SentBytes'] as num? ?? 0).toDouble(),
          downloadSpeed: (adapter['ReceivedBytes'] as num? ?? 0).toDouble(),
          timestamp: DateTime.now(),
          interfaceName: (adapter['Name'] as String?) ?? 'Unknown',
        );
      }
      // 返回默认值
      return MonitorNetworkSpeed(
        uploadSpeed: 0,
        downloadSpeed: 0,
        timestamp: DateTime.now(),
        interfaceName: 'Unknown',
      );
    } on Object catch (e) {
      await _logManager.logError(
        'Error getting network speed: $e',
        'NetworkMonitorService',
      );
      return MonitorNetworkSpeed(
        uploadSpeed: 0,
        downloadSpeed: 0,
        timestamp: DateTime.now(),
        interfaceName: 'Unknown',
      );
    }
  }

  // 获取网络流量统计
  // 说明：Windows 仅提供自计数器启动以来的累计字节数（Get-NetAdapterStatistics），
  // 无法按 today/week/month 精确拆分历史。故返回真实累计总流量（全部适配器求和），
  // 不再伪造固定值（原硬编码 1GB/256MB/768MB 已移除，SEC-013）。
  Future<NetworkTraffic> getNetworkTraffic(TimeRange range) async {
    try {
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

      // 读取所有适配器的累计字节数（排除回环接口）
      final result = await CommandExecutor.run(
        'powershell',
        [
          '-Command',
          r'Get-NetAdapterStatistics | Where-Object { $_.Name -ne "Loopback Pseudo-Interface 1" } | Select-Object Name, ReceivedBytes, SentBytes | ConvertTo-Json',
        ],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      if (result.exitCode != 0) {
        throw CustomError(
          type: ErrorType.systemApi,
          message: '获取网络流量失败',
          details: result.stderr,
          location: 'NetworkMonitorService.getNetworkTraffic',
          solution: '请检查网络连接或系统API权限',
        );
      }

      int totalReceived = 0;
      int totalSent = 0;
      String interfaceName = 'All';
      final decoded = jsonDecode(result.stdout);
      final adapters = decoded is List
          ? decoded
          : [decoded]; // 单适配器时返回 Map 而非 List
      for (final adapter in adapters) {
        if (adapter is! Map) continue;
        totalReceived += (adapter['ReceivedBytes'] as num? ?? 0).toInt();
        totalSent += (adapter['SentBytes'] as num? ?? 0).toInt();
      }

      return NetworkTraffic(
        totalTraffic: totalReceived + totalSent,
        uploadTraffic: totalSent,
        downloadTraffic: totalReceived,
        startTime: startTime,
        endTime: now,
        interfaceName: interfaceName,
      );
    } on Object catch (e) {
      await _logManager.logError(
        'Error getting network traffic: $e',
        'NetworkMonitorService',
      );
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

  // 开始实时网络速度监控
  Stream<MonitorNetworkSpeed> startSpeedMonitoring() {
    final controller = StreamController<MonitorNetworkSpeed>();
    _speedControllers.add(controller);
    // 如果定时器未启动，则启动（用 ??= 避免重复调用时旧 timer 泄漏 + 子进程翻倍）
    _speedTimer ??= Timer.periodic(const Duration(seconds: 1), (timer) async {
      final speed = await getNetworkSpeed();
      for (final controller in _speedControllers) {
        controller.add(speed);
      }
    });
    return controller.stream;
  }

  // 停止实时网络速度监控
  void stopSpeedMonitoring(Stream<MonitorNetworkSpeed> stream) {
    // 移除并关闭对应控制器，避免 StreamController 资源泄漏
    _speedControllers.removeWhere((controller) {
      final isMatch = controller.stream == stream;
      if (isMatch) controller.close();
      return isMatch;
    });
    // 如果没有控制器了，则停止定时器
    if (_speedControllers.isEmpty) {
      _speedTimer?.cancel();
      _speedTimer = null;
    }
  }

  // 释放资源
  void dispose() {
    _speedTimer?.cancel();
    for (final controller in _speedControllers) {
      controller.close();
    }
    _speedControllers.clear();
  }
}