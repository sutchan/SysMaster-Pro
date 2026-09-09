// part of network_monitor.dart —— 适配器信息/启用禁用 mixin。
part of 'network_monitor.dart';

/// 网络适配器列表、启用/禁用与字段解析混入。
mixin NetworkAdapterMixin on NetworkMonitorBase {
  // 获取网络适配器列表
  Future<List<MonitorNetworkAdapter>> getNetworkAdapters() async {
    try {
      // 使用PowerShell获取网络适配器信息
      final result = await CommandExecutor.run(
        'powershell',
        [
          '-Command',
          r'Get-NetAdapter | Where-Object { $_.Name -ne "Loopback Pseudo-Interface 1" } | Select-Object ifIndex, Name, InterfaceDescription, MacAddress, Status, LinkSpeed, InterfaceType | ConvertTo-Json',
        ],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      if (result.exitCode != 0) {
        throw CustomError(
          type: ErrorType.systemApi,
          message: '获取网络适配器失败',
          details: result.stderr,
          location: 'NetworkMonitorService.getNetworkAdapters',
          solution: '请检查网络连接或系统API权限',
        );
      }
      final json = jsonDecode(result.stdout);
      final adapters = <MonitorNetworkAdapter>[];
      if (json is List) {
        for (final adapter in json) {
          // 获取IP地址和DNS服务器
          final ipResult = await CommandExecutor.run('powershell', [
            '-Command',
            'Get-NetIPAddress -InterfaceIndex ${adapter["ifIndex"]} | Where-Object { \$_.AddressFamily -eq "IPv4" } | Select-Object IPAddress, PrefixLength | ConvertTo-Json',
          ], stdoutEncoding: utf8);
          final dnsResult = await CommandExecutor.run('powershell', [
            '-Command',
            'Get-DnsClientServerAddress -InterfaceIndex ${adapter["ifIndex"]} | Where-Object { \$_.AddressFamily -eq "IPv4" } | Select-Object ServerAddresses | ConvertTo-Json',
          ], stdoutEncoding: utf8);
          List<String> ipAddresses = [];
          List<String> subnetMasks = [];
          List<String> dnsServers = [];
          if (ipResult.exitCode == 0 && ipResult.stdout.isNotEmpty) {
            final ipJson = jsonDecode(ipResult.stdout);
            if (ipJson is List && ipJson.isNotEmpty) {
              ipAddresses = ipJson
                  .map((ip) => _extractFirstString(ip['IPAddress']))
                  .toList();
              subnetMasks = ipJson
                  .map((ip) => _getSubnetMask(ip['PrefixLength'] as int? ?? 24))
                  .toList();
            }
          }
          if (dnsResult.exitCode == 0 && dnsResult.stdout.isNotEmpty) {
            final dnsJson = jsonDecode(dnsResult.stdout);
            if (dnsJson is List && dnsJson.isNotEmpty) {
              final servers = dnsJson[0]['ServerAddresses'];
              dnsServers = servers is List
                  ? servers.whereType<String>().toList()
                  : (servers != null ? [servers.toString()] : <String>[]);
            }
          }
          adapters.add(
            MonitorNetworkAdapter(
              id: (adapter['Name'] as String?) ?? '',
              name: (adapter['Name'] as String?) ?? '',
              description: (adapter['InterfaceDescription'] as String?) ?? '',
              macAddress: (adapter['MacAddress'] as String?) ?? '',
              ipAddresses: ipAddresses,
              subnetMasks: subnetMasks,
              gateways: [], // 暂时不实现获取网关
              dnsServers: dnsServers,
              isEnabled: (adapter['Status'] as String? ?? '') == 'Up',
              connectionState: (adapter['Status'] as String?) ?? 'Unknown',
              speed: _parseLinkSpeed(adapter['LinkSpeed']),
              type: _getInterfaceType(adapter['InterfaceType'] as int? ?? 0),
            ),
          );
        }
      }
      return adapters;
    } on Object catch (e) {
      await _logManager.logError(
        'Error getting network adapters: $e',
        'NetworkMonitorService',
      );
      return [];
    }
  }

  // 启用/禁用网络适配器
  Future<bool> setAdapterEnabled(String adapterId, bool enabled) async {
    try {
      // 使用PowerShell启用/禁用网络适配器
      final result = await CommandExecutor.run(
        'powershell',
        [
          '-Command',
          enabled
              ? 'Enable-NetAdapter -Name "$adapterId" -Confirm:\$false'
              : 'Disable-NetAdapter -Name "$adapterId" -Confirm:\$false',
        ],
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      return result.exitCode == 0;
    } on Object catch (e) {
      await _logManager.logError(
        'Error setting adapter enabled: $e',
        'NetworkMonitorService',
      );
      return false;
    }
  }

  // 将 PowerShell 返回的 IP 地址字段安全转为字符串：多 IP 时为 List，取首个
  String _extractFirstString(Object? value) {
    if (value is String) return value;
    if (value is List && value.isNotEmpty) {
      return value.first?.toString() ?? '';
    }
    return value?.toString() ?? '';
  }

  // 将 LinkSpeed 安全转为 Mbps 整数：PowerShell 返回 long 或 "xxxx Mbps" 字符串
  int _parseLinkSpeed(Object? value) {
    if (value == null) return 0;
    if (value is num) return value.toInt();
    final digits = value.toString().replaceAll(RegExp(r'[^0-9.]'), '');
    return int.tryParse(digits) ?? 0;
  }

  // 根据前缀长度获取子网掩码
  String _getSubnetMask(int prefixLength) {
    final mask = (0xFFFFFFFF << (32 - prefixLength)) & 0xFFFFFFFF;
    return [
      (mask >> 24) & 0xFF,
      (mask >> 16) & 0xFF,
      (mask >> 8) & 0xFF,
      mask & 0xFF,
    ].join('.');
  }

  // 根据接口类型获取描述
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
}