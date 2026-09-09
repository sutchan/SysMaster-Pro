// part of network_monitor.dart —— 端口扫描/连通性测试 mixin。
part of 'network_monitor.dart';

/// 端口扫描与 ping 连通性测试混入。
mixin NetworkScanMixin on NetworkMonitorBase {
  // 扫描端口
  Future<List<PortInfo>> scanPorts(
    String ipAddress,
    int startPort,
    int endPort,
    ScanType type,
  ) async {
    final ports = <PortInfo>[];
    // 根据扫描类型调整端口范围
    int scanStartPort = startPort;
    int scanEndPort = endPort;
    if (type == ScanType.fast) {
      // 快速扫描常用端口
      scanStartPort = 1;
      scanEndPort = 1024;
    } else if (type == ScanType.full) {
      // 全面扫描所有端口
      scanStartPort = 1;
      scanEndPort = 65535;
    }
    // 简单的端口扫描实现
    for (int port = scanStartPort; port <= scanEndPort; port++) {
      try {
        final socket = await Socket.connect(
          ipAddress,
          port,
          timeout: const Duration(milliseconds: 500),
        );
        socket.close();
        ports.add(
          PortInfo(
            ipAddress: ipAddress,
            port: port,
            isOpen: true,
            serviceName: _getServiceName(port),
            protocol: 'TCP',
            responseTime: 0,
          ),
        );
      } on Object catch (_) {
        // 端口关闭，捕获错误
      }
      // 每扫描100个端口暂停一下，避免占用过多资源
      if (port % 100 == 0) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    }
    return ports;
  }

  // 测试网络连通性
  Future<PingResult> ping(String host, {int count = 4}) async {
    try {
      final result = await CommandExecutor.run('ping', ['-n', '$count', host]);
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
      // 解析成功结果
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
    } on Object catch (e) {
      await _logManager.logError(
        'Error pinging host: $e',
        'NetworkMonitorService',
      );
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

  // 根据端口号获取服务名称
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
}