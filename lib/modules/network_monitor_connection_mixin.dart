// part of network_monitor.dart —— 连接/端口/关闭连接 mixin。
part of 'network_monitor.dart';

/// 网络连接与端口占用采集、关闭连接混入。
mixin NetworkConnectionMixin on NetworkMonitorBase {
  // 获取网络连接列表
  Future<List<NetworkConnection>> getNetworkConnections() async {
    try {
      // 使用netstat命令获取网络连接
      final result = await CommandExecutor.run(
        'netstat',
        ['-ano'],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      if (result.exitCode != 0) {
        throw CustomError(
          type: ErrorType.systemApi,
          message: '获取网络连接失败',
          details: result.stderr,
          location: 'NetworkMonitorService.getNetworkConnections',
          solution: '请检查网络连接或系统API权限',
        );
      }
      final lines = result.stdout.split('\n');
      final connections = <NetworkConnection>[];
      // 跳过标题行
      for (int i = 4; i < lines.length; i++) {
        final line = lines[i].trim();
        if (line.isEmpty) continue;
        final parts = line.split(RegExp(r'\s+'));
        if (parts.length < 5) continue;
        // 解析协议、本地地址、本地端口、远程地址、远程端口、状态、PID
        String protocol = parts[0];
        String localAddress = parts[1].split(':').first;
        int localPort = int.parse(parts[1].split(':').last);
        String remoteAddress = parts[2].split(':').first;
        int remotePort = int.parse(parts[2].split(':').last);
        String state = parts[3];
        int processId = int.parse(parts[4]);
        // 获取进程名称
        String processName = 'Unknown';
        try {
          final processResult = await CommandExecutor.run('tasklist', [
            '/FI',
            'PID eq $processId',
            '/FO',
            'CSV',
            '/NH',
          ]);
          if (processResult.exitCode == 0 &&
              processResult.stdout.toString().isNotEmpty) {
            final processLine = processResult.stdout.toString().trim().split(
              ',',
            );
            if (processLine.isNotEmpty) {
              processName = processLine[0].replaceAll('"', '');
            }
          }
        } on Object catch (_) {
          // 忽略获取进程名称的错误
        }
        connections.add(
          NetworkConnection(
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
          ),
        );
      }
      return connections;
    } on Object catch (e) {
      await _logManager.logError(
        'Error getting network connections: $e',
        'NetworkMonitorService',
      );
      return [];
    }
  }

  // 关闭网络连接
  Future<bool> closeConnection(NetworkConnection connection) async {
    try {
      // 安全校验：remotePort 必须为合法端口，remoteAddress 必须为 IP 格式，
      // 否则拒绝执行，避免外部数据注入 PowerShell（SEC-012）。
      final port = connection.remotePort;
      if (port < 1 || port > 65535) return false;
      final addr = connection.remoteAddress.trim();
      final ipReg = RegExp(r'^[0-9A-Fa-f:.]+$');
      if (!ipReg.hasMatch(addr) || addr.contains('"') || addr.contains('\$')) {
        return false;
      }
      // 使用 PowerShell 脚本块 + -ArgumentList 参数化绑定，避免字符串插值注入
      final result = await CommandExecutor.run(
        'powershell',
        [
          '-Command',
          r'param($addr,$port) $socket = New-Object System.Net.Sockets.TcpClient; $socket.Connect($addr, [int]$port); $socket.Close()',
          '-ArgumentList',
          addr,
          port.toString(),
        ],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      return result.exitCode == 0;
    } on Object catch (e) {
      await _logManager.logError(
        'Error closing connection: $e',
        'NetworkMonitorService',
      );
      return false;
    }
  }

  // 获取端口占用情况
  Future<List<PortOccupancy>> getPortOccupancies() async {
    try {
      final result = await CommandExecutor.run('netstat', ['-ano']);
      if (result.exitCode != 0) {
        throw CustomError(
          type: ErrorType.systemApi,
          message: '获取端口占用情况失败',
          details: result.stderr,
          location: 'NetworkMonitorService.getPortOccupancies',
          solution: '请检查系统API权限或防火墙设置',
        );
      }
      final output = result.stdout.toString();
      final lines = output.split('\n');
      final occupancies = <PortOccupancy>[];
      // 跳过标题行
      for (int i = 4; i < lines.length; i++) {
        final line = lines[i].trim();
        if (line.isEmpty) continue;
        final parts = line.split(RegExp(r'\s+'));
        if (parts.length < 5) continue;
        // 解析协议、本地地址、本地端口、PID
        String protocol = parts[0];
        String localAddress = parts[1].split(':').first;
        int port = int.parse(parts[1].split(':').last);
        int processId = int.parse(parts[4]);
        // 获取进程名称
        String processName = 'Unknown';
        try {
          final processResult = await CommandExecutor.run('tasklist', [
            '/FI',
            'PID eq $processId',
            '/FO',
            'CSV',
            '/NH',
          ], stdoutEncoding: utf8);
          if (processResult.exitCode == 0 && processResult.stdout.isNotEmpty) {
            final processLine = processResult.stdout.trim().split(',');
            if (processLine.isNotEmpty) {
              processName = processLine[0].replaceAll('"', '');
            }
          }
        } on Object catch (_) {
          // 忽略获取进程名称的错误
        }
        occupancies.add(
          PortOccupancy(
            port: port,
            protocol: protocol,
            localAddress: localAddress,
            processId: processId,
            processName: processName,
            occupyTime: DateTime.now(),
          ),
        );
      }
      return occupancies;
    } on Object catch (e) {
      await _logManager.logError(
        'Error getting port occupancies: $e',
        'NetworkMonitorService',
      );
      return [];
    }
  }
}