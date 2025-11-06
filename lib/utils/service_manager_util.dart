import 'dart:io';
import 'dart:async';
import 'dart:convert';
import '../modules/log_manager.dart' as log;

/// 服务信息类，存储服务的详细信息
class ServiceInfo {
  final String name;          // 服务名称
  final String displayName;   // 显示名称
  final String description;   // 服务描述
  final String status;        // 运行状态 (Running, Stopped, 等)
  final String startupType;   // 启动类型 (Automatic, Manual, Disabled)
  final int pid;              // 进程ID，如果服务未运行则为0

  ServiceInfo({
    required this.name,
    required this.displayName,
    required this.description,
    required this.status,
    required this.startupType,
    required this.pid,
  });

  @override
  String toString() {
    return 'ServiceInfo{name: $name, displayName: $displayName, status: $status, startupType: $startupType}';
  }
}

/// 服务管理工具类，提供跨平台的服务管理功能
class ServiceManagerUtil {
  /// 获取系统中的所有服务
  static Future<List<ServiceInfo>> getServices() async {
    try {
      if (Platform.isWindows) {
        return _getWindowsServices();
      } else if (Platform.isLinux) {
        return _getLinuxServices();
      } else if (Platform.isMacOS) {
        return _getMacOSServices();
      } else {
        throw UnsupportedError('当前平台不支持服务管理');
      }
    } catch (e) {
      log.LogManager.logError('获取服务列表失败: $e', 'ServiceManagerUtil');
      return [];
    }
  }

  /// 获取Windows系统的服务列表
  static Future<List<ServiceInfo>> _getWindowsServices() async {
    try {
      // 使用PowerShell获取服务列表（简化版本）
      final process = await Process.start(
        'powershell',
        [
          '-Command',
          'Get-Service | Select-Object Name, DisplayName, Status, StartType, Description | ConvertTo-Json'
        ],
        runInShell: true,
      );

      final output = StringBuffer();
      await process.stdout.transform(SystemEncoding().decoder).forEach((data) {
        output.write(data);
      });

      final errorOutput = StringBuffer();
      await process.stderr.transform(SystemEncoding().decoder).forEach((data) {
        errorOutput.write(data);
      });

      await process.exitCode; // 获取退出码但不使用变量
      // 移除未使用的 exitCode 变量，但保留错误检查
      if (errorOutput.toString().isNotEmpty) {
        throw Exception('PowerShell命令执行失败: ${errorOutput.toString()}');
      }

      // 解析JSON输出
      final services = <ServiceInfo>[];
      final outputStr = output.toString();
      
      if (outputStr.isNotEmpty) {
          try {
            final dynamic result = json.decode(outputStr);
          
          if (result is List) {
            for (var item in result) {
              if (item is Map<String, dynamic>) {
                final service = ServiceInfo(
                  name: item['Name']?.toString() ?? 'Unknown',
                  displayName: item['DisplayName']?.toString() ?? item['Name']?.toString() ?? 'Unknown',
                  description: item['Description']?.toString() ?? '',
                  status: item['Status']?.toString() ?? 'Unknown',
                  startupType: _mapWindowsStartType(item['StartType']?.toString()),
                  pid: 0, // 简化版本不包含 PID 信息
                );
                services.add(service);
              }
            }
          }
        } catch (e) {
          log.LogManager.logError('解析JSON输出失败: $e', 'ServiceManagerUtil');
        }
      }

      log.LogManager.logInfo('成功获取Windows服务列表，共${services.length}个服务', 'ServiceManagerUtil');
      return services;
    } catch (e) {
      log.LogManager.logError('获取Windows服务失败: $e', 'ServiceManagerUtil');
      return [];
    }
  }

  /// 获取Linux系统的服务列表
  static Future<List<ServiceInfo>> _getLinuxServices() async {
    try {
      // 使用systemctl获取服务列表
      final process = await Process.start(
        'systemctl',
        ['list-units', '--type=service', '--all', '--output=json'],
        runInShell: true,
      );

      final output = StringBuffer();
      await process.stdout.transform(SystemEncoding().decoder).forEach((data) {
        output.write(data);
      });

      final errorOutput = StringBuffer();
      await process.stderr.transform(SystemEncoding().decoder).forEach((data) {
        errorOutput.write(data);
      });

      final exitCode = await process.exitCode;
      if (exitCode != 0) {
        // 如果systemctl失败，尝试使用service命令作为备选
        log.LogManager.logWarning('systemctl命令执行失败，尝试使用service命令', 'ServiceManagerUtil');
        return _getLinuxServicesFallback();
      }

      // 解析JSON输出
      final services = <ServiceInfo>[];
      final dynamic result = _parseJson(output.toString());
      
      if (result is List) {
        for (var item in result) {
          if (item is Map<String, dynamic>) {
            final serviceName = item['unit']?.toString() ?? 'Unknown';
            final status = item['active_state']?.toString() ?? 'Unknown';
            
            // 获取服务描述和启动类型（需要额外命令）
            final description = await _getLinuxServiceDescription(serviceName);
            final startupType = await _getLinuxServiceStartupType(serviceName);
            
            final service = ServiceInfo(
              name: serviceName,
              displayName: serviceName,
              description: description,
              status: status == 'active' ? 'Running' : 'Stopped',
              startupType: startupType,
              pid: 0, // Linux服务PID获取需要额外处理
            );
            services.add(service);
          }
        }
      }

      log.LogManager.logInfo('成功获取Linux服务列表，共${services.length}个服务', 'ServiceManagerUtil');
      return services;
    } catch (e) {
      log.LogManager.logError('获取Linux服务失败: $e', 'ServiceManagerUtil');
      return _getLinuxServicesFallback();
    }
  }

  /// Linux服务获取的备选方法
  static Future<List<ServiceInfo>> _getLinuxServicesFallback() async {
    try {
      // 使用service命令获取服务列表
      final process = await Process.start(
        'service',
        ['--status-all'],
        runInShell: true,
      );

      final output = StringBuffer();
      await process.stdout.transform(SystemEncoding().decoder).forEach((data) {
        output.write(data);
      });

      final services = <ServiceInfo>[];
      final lines = output.toString().split('\n');
      
      for (var line in lines) {
        if (line.trim().isNotEmpty) {
          final parts = line.trim().split(' ');
          if (parts.length >= 2) {
            final statusChar = parts[0].trim();
            final serviceName = parts[1].trim();
            
            // 获取服务描述
            final description = await _getLinuxServiceDescription(serviceName);
            
            final service = ServiceInfo(
              name: serviceName,
              displayName: serviceName,
              description: description,
              status: statusChar == '+' ? 'Running' : statusChar == '-' ? 'Stopped' : 'Unknown',
              startupType: 'Unknown', // 无法通过简单命令获取
              pid: 0,
            );
            services.add(service);
          }
        }
      }

      return services;
    } catch (e) {
      log.LogManager.logError('Linux服务备选方法也失败: $e', 'ServiceManagerUtil');
      return [];
    }
  }

  /// 获取macOS系统的服务列表
  static Future<List<ServiceInfo>> _getMacOSServices() async {
    try {
      // 使用launchctl获取服务列表
      final process = await Process.start(
        'launchctl',
        ['list'],
        runInShell: true,
      );

      final output = StringBuffer();
      await process.stdout.transform(SystemEncoding().decoder).forEach((data) {
        output.write(data);
      });

      final services = <ServiceInfo>[];
      final lines = output.toString().split('\n').skip(1); // 跳过标题行
      
      for (var line in lines) {
        if (line.trim().isNotEmpty) {
          final parts = line.trim().split(RegExp('\\s+'));
          if (parts.length >= 3) {
            final pid = int.tryParse(parts[0]) ?? 0;
            // 移除未使用的 status 变量
            final serviceName = parts[2];
            
            final service = ServiceInfo(
              name: serviceName,
              displayName: serviceName,
              description: '', // 简化处理
              status: pid > 0 ? 'Running' : 'Stopped',
              startupType: 'Automatic', // 简化处理
              pid: pid,
            );
            services.add(service);
          }
        }
      }

      log.LogManager.logInfo('成功获取macOS服务列表，共${services.length}个服务', 'ServiceManagerUtil');
      return services;
    } catch (e) {
      log.LogManager.logError('获取macOS服务失败: $e', 'ServiceManagerUtil');
      return [];
    }
  }

  /// 启动指定服务
  static Future<bool> startService(String serviceName) async {
    try {
      if (Platform.isWindows) {
        return _startWindowsService(serviceName);
      } else if (Platform.isLinux) {
        return _startLinuxService(serviceName);
      } else if (Platform.isMacOS) {
        return _startMacOSService(serviceName);
      } else {
        throw UnsupportedError('当前平台不支持服务管理');
      }
    } catch (e) {
      log.LogManager.logError('启动服务失败 $serviceName: $e', 'ServiceManagerUtil');
      return false;
    }
  }

  /// 停止指定服务
  static Future<bool> stopService(String serviceName) async {
    try {
      if (Platform.isWindows) {
        return _stopWindowsService(serviceName);
      } else if (Platform.isLinux) {
        return _stopLinuxService(serviceName);
      } else if (Platform.isMacOS) {
        return _stopMacOSService(serviceName);
      } else {
        throw UnsupportedError('当前平台不支持服务管理');
      }
    } catch (e) {
      log.LogManager.logError('停止服务失败 $serviceName: $e', 'ServiceManagerUtil');
      return false;
    }
  }

  /// 更改服务的启动类型
  static Future<bool> changeServiceStartupType(String serviceName, String newType) async {
    try {
      if (Platform.isWindows) {
        return _changeWindowsServiceStartupType(serviceName, newType);
      } else if (Platform.isLinux) {
        return _changeLinuxServiceStartupType(serviceName, newType);
      } else if (Platform.isMacOS) {
        return _changeMacOSServiceStartupType(serviceName, newType);
      } else {
        throw UnsupportedError('当前平台不支持服务管理');
      }
    } catch (e) {
      log.LogManager.logError('更改服务启动类型失败 $serviceName -> $newType: $e', 'ServiceManagerUtil');
      return false;
    }
  }

  /// Windows平台启动服务
  static Future<bool> _startWindowsService(String serviceName) async {
    final process = await Process.start(
      'powershell',
      ['-Command', 'Start-Service -Name "$serviceName"'],
      runInShell: true,
    );
    
    final exitCode = await process.exitCode;
    return exitCode == 0;
  }

  /// Windows平台停止服务
  static Future<bool> _stopWindowsService(String serviceName) async {
    final process = await Process.start(
      'powershell',
      ['-Command', 'Stop-Service -Name "$serviceName" -Force'],
      runInShell: true,
    );
    
    final exitCode = await process.exitCode;
    return exitCode == 0;
  }

  /// Windows平台更改服务启动类型
  static Future<bool> _changeWindowsServiceStartupType(String serviceName, String newType) async {
    // 将通用类型映射到Windows特定类型
    String windowsType;
    switch (newType) {
      case 'Automatic':
        windowsType = 'Automatic';
        break;
      case 'Manual':
        windowsType = 'Manual';
        break;
      case 'Disabled':
        windowsType = 'Disabled';
        break;
      default:
        throw ArgumentError('不支持的启动类型: $newType');
    }

    final process = await Process.start(
      'powershell',
      ['-Command', 'Set-Service -Name "$serviceName" -StartupType $windowsType'],
      runInShell: true,
    );
    
    final exitCode = await process.exitCode;
    return exitCode == 0;
  }

  /// Linux平台启动服务
  static Future<bool> _startLinuxService(String serviceName) async {
    final process = await Process.start(
      'systemctl',
      ['start', serviceName],
      runInShell: true,
    );
    
    final exitCode = await process.exitCode;
    return exitCode == 0;
  }

  /// Linux平台停止服务
  static Future<bool> _stopLinuxService(String serviceName) async {
    final process = await Process.start(
      'systemctl',
      ['stop', serviceName],
      runInShell: true,
    );
    
    final exitCode = await process.exitCode;
    return exitCode == 0;
  }

  /// Linux平台更改服务启动类型
  static Future<bool> _changeLinuxServiceStartupType(String serviceName, String newType) async {
    String command;
    switch (newType) {
      case 'Automatic':
        command = 'enable';
        break;
      case 'Disabled':
        command = 'disable';
        break;
      case 'Manual':
        // Linux没有直接对应的Manual类型，这里简化处理为disable
        command = 'disable';
        break;
      default:
        throw ArgumentError('不支持的启动类型: $newType');
    }

    final process = await Process.start(
      'systemctl',
      [command, serviceName],
      runInShell: true,
    );
    
    final exitCode = await process.exitCode;
    return exitCode == 0;
  }

  /// macOS平台启动服务
  static Future<bool> _startMacOSService(String serviceName) async {
    final process = await Process.start(
      'launchctl',
      ['load', serviceName],
      runInShell: true,
    );
    
    final exitCode = await process.exitCode;
    return exitCode == 0;
  }

  /// macOS平台停止服务
  static Future<bool> _stopMacOSService(String serviceName) async {
    final process = await Process.start(
      'launchctl',
      ['unload', serviceName],
      runInShell: true,
    );
    
    final exitCode = await process.exitCode;
    return exitCode == 0;
  }

  /// macOS平台更改服务启动类型
  static Future<bool> _changeMacOSServiceStartupType(String serviceName, String newType) async {
    // macOS的服务管理比较复杂，这里简化处理
    log.LogManager.logWarning('macOS平台服务启动类型更改功能尚未完全实现', 'ServiceManagerUtil');
    return false;
  }

  /// 获取Linux服务描述
  static Future<String> _getLinuxServiceDescription(String serviceName) async {
    try {
      final process = await Process.start(
        'systemctl',
        ['show', serviceName, '--property=Description'],
        runInShell: true,
      );

      final output = StringBuffer();
      await process.stdout.transform(SystemEncoding().decoder).forEach((data) {
        output.write(data);
      });

      final line = output.toString().trim();
      if (line.startsWith('Description=')) {
        return line.substring('Description='.length);
      }
      return '';
    } catch (e) {
      return '';
    }
  }

  /// 获取Linux服务启动类型
  static Future<String> _getLinuxServiceStartupType(String serviceName) async {
    try {
      final process = await Process.start(
        'systemctl',
        ['is-enabled', serviceName],
        runInShell: true,
      );

      final output = StringBuffer();
      await process.stdout.transform(SystemEncoding().decoder).forEach((data) {
        output.write(data);
      });

      final result = output.toString().trim();
      if (result == 'enabled') return 'Automatic';
      if (result == 'disabled') return 'Disabled';
      return 'Manual';
    } catch (e) {
      return 'Unknown';
    }
  }

  /// 映射Windows服务启动类型
  static String _mapWindowsStartType(String? startType) {
    switch (startType) {
      case 'Automatic':
      case 'AutomaticDelayedStart':
        return 'Automatic';
      case 'Manual':
        return 'Manual';
      case 'Disabled':
        return 'Disabled';
      default:
        return 'Unknown';
    }
  }

  /// 解析JSON字符串
  static dynamic _parseJson(String jsonString) {
      try {
        return json.decode(jsonString);
    } catch (e) {
      throw FormatException('无效的JSON格式');
    }
  }
}