/// 文件名: serviceManagerUtil.dart
/// 
/// 版本: 1.0.3
/// 更新日期: 2025-11-22
/// 描述: 系统服务管理工具类，提供系统服务的启动、停止和状态查询功能
/// 支持Windows、Linux和macOS平台的服务管理

import 'dart:io';
import 'dart:async';
import 'dart:convert';
import '../modules/logManager.dart' as log;

/// 服务信息模型类
/// 
/// 用于存储系统服务的基本信息，包括名称、显示名称、描述、状态、启动类型和进程ID
class ServiceInfo {
  /// 服务名称
  final String name;          
  /// 服务显示名称
  final String displayName;   
  /// 服务描述
  final String description;   
  /// 服务状态（Running、Stopped等）
  final String status;        
  /// 服务启动类型（Automatic、Manual、Disabled）
  final String startupType;   
  /// 服务进程ID
  final int pid;              

  /// 创建服务信息对象
  /// 
  /// [name] 服务名称
  /// [displayName] 服务显示名称
  /// [description] 服务描述
  /// [status] 服务状态
  /// [startupType] 服务启动类型
  /// [pid] 服务进程ID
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

/// 服务管理工具类
/// 
/// 用于管理系统服务的启动、停止和状态查询
/// 支持Windows、Linux和macOS平台的服务管理
class ServiceManagerUtil {
  /// 获取系统服务列表
  /// 
  /// 返回当前系统中的所有服务信息列表
  /// 根据不同平台调用相应的实现方法
  static Future<List<ServiceInfo>> getServices() async {
    try {
      if (Platform.isWindows) {
        return _getWindowsServices();
      } else if (Platform.isLinux) {
        return _getLinuxServices();
      } else if (Platform.isMacOS) {
        return _getMacOSServices();
      } else {
        throw UnsupportedError('Unsupported platform');
      }
    } catch (e) {
      log.LogManager.logError('Error getting system services: $e', 'ServiceManagerUtil');
      return [];
    }
  }

  /// 获取Windows系统服务
  /// 
  /// 使用PowerShell命令获取Windows系统服务信息
  /// 解析JSON输出并转换为ServiceInfo对象列表
  /// 返回Windows系统服务列表
  static Future<List<ServiceInfo>> _getWindowsServices() async {
    try {
      // Use PowerShell to get Windows system services
      final process = await Process.start(
        'powershell',
        [
          '-Command',
          'Get-Service | Select-Object Name, DisplayName, Status, '
          'StartType, Description, ProcessId | ConvertTo-Json'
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

      await process.exitCode; // Wait for the process to complete using the process waiter
      // Handle exitCode result
      if (errorOutput.toString().isNotEmpty) {
        throw Exception('PowerShell execution error: ${errorOutput.toString()}');
      }

      // Parse JSON result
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
                  pid: 0, // Windows system services don't provide PID directly
                );
                services.add(service);
              }
            }
          }
        } catch (e) {
          log.LogManager.logError('Error parsing JSON: $e', 'ServiceManagerUtil');
        }
      }

      log.LogManager.logInfo(
        'Successfully retrieved Windows system services, '
        'found ${services.length} services',
        'ServiceManagerUtil'
      );
      return services;
    } catch (e) {
      log.LogManager.logError('Error getting Windows system services: $e', 'ServiceManagerUtil');
      return [];
    }
  }

  /// 获取Linux平台的服务
  /// 
  /// 使用systemctl命令获取Linux系统服务信息
  /// 解析JSON输出并转换为ServiceInfo对象列表
  /// 如果systemctl命令失败，将使用备用方法获取服务信息
  /// 返回Linux系统服务列表
  static Future<List<ServiceInfo>> _getLinuxServices() async {
    try {
      // Use systemctl to get service information      
      final process = await Process.start(
        'systemctl',
        [
          'list-units',
          '--type=service',
          '--all',
          '--output=json'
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

      final exitCode = await process.exitCode;
      if (exitCode != 0) {
        // Log warning if systemctl fails and fallback to alternative method
        log.LogManager.logWarning(
          'systemctl command failed, falling back to alternative method '
          'to get service information',
          'ServiceManagerUtil'
        );
        return _getLinuxServicesFallback();
      }

      // Parse JSON output      
      final services = <ServiceInfo>[];
      final dynamic result = _parseJson(output.toString());
      
      if (result is List) {
        for (var item in result) {
          if (item is Map<String, dynamic>) {
            final serviceName = item['unit']?.toString() ?? 'Unknown';
            final status = item['active_state']?.toString() ?? 'Unknown';
            
            // Get service description and startup type            
            final description = await _getLinuxServiceDescription(serviceName);
            final startupType = await _getLinuxServiceStartupType(serviceName);
            
            final service = ServiceInfo(
              name: serviceName,
              displayName: serviceName,
              description: description,
              status: status == 'active' ? 'Running' : 'Stopped',
              startupType: startupType,
              pid: 0,
            );
            services.add(service);
          }
        }
      }

      log.LogManager.logInfo(
        'Successfully retrieved Linux services: ${services.length} services found',
        'ServiceManagerUtil'
      );
      return services;
    } catch (e) {
      log.LogManager.logError('Error getting Linux services: $e', 'ServiceManagerUtil');
      return _getLinuxServicesFallback();
    }
  }

  /// 使用备用方法获取Linux平台的服务
  /// 
  /// 当systemctl命令不可用时，使用service命令获取服务信息
  /// 解析命令输出并转换为ServiceInfo对象列表
  /// 返回Linux系统服务列表
  static Future<List<ServiceInfo>> _getLinuxServicesFallback() async {
    try {
      // Use service command to get service information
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
            
            // Get service description
            final description = await _getLinuxServiceDescription(serviceName);
            
            final service = ServiceInfo(
              name: serviceName,
              displayName: serviceName,
              description: description,
              status: statusChar == '+' ? 'Running' : statusChar == '-' ? 'Stopped' : 'Unknown',
              startupType: 'Unknown', // Linux service startup type not available through this method
              pid: 0,
            );
            services.add(service);
          }
        }
      }

      return services;
    } catch (e) {
      log.LogManager.logError(
        'Error getting Linux services using fallback method: $e',
        'ServiceManagerUtil'
      );
      return [];
    }
  }

  /// 获取macOS平台的服务
  /// 
  /// 使用launchctl命令获取macOS系统服务信息
  /// 解析命令输出并转换为ServiceInfo对象列表
  /// 返回macOS系统服务列表
  static Future<List<ServiceInfo>> _getMacOSServices() async {
    try {
      // Use launchctl to get service information
      final process = await Process.run(
        'launchctl',
        ['list'],
        runInShell: true,
      );

      final output = StringBuffer();
      await process.stdout.transform(SystemEncoding().decoder).forEach((data) {
        output.write(data);
      });

      final services = <ServiceInfo>[];
      final lines = output.toString().split('\n').skip(1); // Skip header line
      for (var line in lines) {
        if (line.trim().isNotEmpty) {
          final parts = line.trim().split(RegExp('\\s+'));
          if (parts.length >= 3) {
            final pid = int.tryParse(parts[0]) ?? 0;
            // Parse status from PID
            final serviceName = parts[2];
            
            final service = ServiceInfo(
              name: serviceName,
              displayName: serviceName,
              description: '', // Description not available through this method
              status: pid > 0 ? 'Running' : 'Stopped',
              startupType: 'Automatic', // Startup type defaults to Automatic for macOS services
              pid: pid,
            );
            services.add(service);
          }
        }
      }

      log.LogManager.logInfo(
        'Successfully retrieved macOS services: ${services.length} services found',
        'ServiceManagerUtil'
      );
      return services;
    } catch (e) {
      log.LogManager.logError('Error getting macOS services: $e', 'ServiceManagerUtil');
      return [];
    }
  }

  /// 启动系统服务
  /// 
  /// 根据当前平台调用相应的服务启动方法
  /// [serviceName] 要启动的服务名称
  /// 返回true表示启动成功，false表示启动失败
  static Future<bool> startService(String serviceName) async {
    try {
      if (Platform.isWindows) {
        return _startWindowsService(serviceName);
      } else if (Platform.isLinux) {
        return _startLinuxService(serviceName);
      } else if (Platform.isMacOS) {
        return _startMacOSService(serviceName);
      } else {
        throw UnsupportedError('Unsupported platform');
      }
    } catch (e) {
      log.LogManager.logError(
        'Failed to start service $serviceName: $e',
        'ServiceManagerUtil'
      );
      return false;
    }
  }

  /// 停止系统服务
  /// 
  /// 根据当前平台调用相应的服务停止方法
  /// [serviceName] 要停止的服务名称
  /// 返回true表示停止成功，false表示停止失败
  static Future<bool> stopService(String serviceName) async {
    try {
      if (Platform.isWindows) {
        return _stopWindowsService(serviceName);
      } else if (Platform.isLinux) {
        return _stopLinuxService(serviceName);
      } else if (Platform.isMacOS) {
        return _stopMacOSService(serviceName);
      } else {
        throw UnsupportedError('Unsupported platform');
      }
    } catch (e) {
      log.LogManager.logError(
        'Failed to stop service $serviceName: $e',
        'ServiceManagerUtil'
      );
      return false;
    }
  }

  /// 更改服务启动类型
  /// 
  /// 根据当前平台调用相应的服务启动类型更改方法
  /// [serviceName] 要更改的服务名称
  /// [newType] 新的启动类型（Automatic、Manual、Disabled）
  /// 返回true表示更改成功，false表示更改失败
  static Future<bool> changeServiceStartupType(String serviceName, String newType) async {
    try {
      if (Platform.isWindows) {
        return _changeWindowsServiceStartupType(serviceName, newType);
      } else if (Platform.isLinux) {
        return _changeLinuxServiceStartupType(serviceName, newType);
      } else if (Platform.isMacOS) {
        return _changeMacOSServiceStartupType(serviceName, newType);
      } else {
        throw UnsupportedError('Unsupported platform');
      }
    } catch (e) {
      log.LogManager.logError(
        'Failed to change service startup type $serviceName -> $newType: $e',
        'ServiceManagerUtil'
      );
      return false;
    }
  }

  /// 启动Windows系统服务
  /// 
  /// 使用PowerShell命令启动指定的Windows服务
  /// [serviceName] 要启动的服务名称
  /// 返回true表示启动成功，false表示启动失败
  static Future<bool> _startWindowsService(String serviceName) async {
    final process = await Process.start(
      'powershell',
      ['-Command', 'Start-Service -Name "$serviceName"'],
      runInShell: true,
    );
    
    final exitCode = await process.exitCode;
    return exitCode == 0;
  }

  /// 停止Windows系统服务
  /// 
  /// 使用PowerShell命令停止指定的Windows服务
  /// [serviceName] 要停止的服务名称
  /// 返回true表示停止成功，false表示停止失败
  static Future<bool> _stopWindowsService(String serviceName) async {
    final process = await Process.start(
      'powershell',
      ['-Command', 'Stop-Service -Name "$serviceName" -Force'],
      runInShell: true,
    );
    
    final exitCode = await process.exitCode;
    return exitCode == 0;
  }

  /// 更改Windows系统服务启动类型
  /// 
  /// 使用PowerShell命令更改指定Windows服务的启动类型
  /// [serviceName] 要更改的服务名称
  /// [newType] 新的启动类型（Automatic、Manual、Disabled）
  /// 返回true表示更改成功，false表示更改失败
  static Future<bool> _changeWindowsServiceStartupType(
    String serviceName, 
    String newType
  ) async {
    // Map startup type to Windows equivalent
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
        throw ArgumentError('Invalid startup type: $newType');
    }

    final process = await Process.start(
      'powershell',
      [
        '-Command', 
        'Set-Service -Name "$serviceName" -StartupType $windowsType'
      ],
      runInShell: true,
    );
    
    final exitCode = await process.exitCode;
    return exitCode == 0;
  }

  /// 启动Linux系统服务
  /// 
  /// 使用systemctl命令启动指定的Linux服务
  /// [serviceName] 要启动的服务名称
  /// 返回true表示启动成功，false表示启动失败
  static Future<bool> _startLinuxService(String serviceName) async {
    final process = await Process.start(
      'systemctl',
      [
        'start', 
        serviceName
      ],
      runInShell: true,
    );
    
    final exitCode = await process.exitCode;
    return exitCode == 0;
  }

  /// 停止Linux系统服务
  /// 
  /// 使用systemctl命令停止指定的Linux服务
  /// [serviceName] 要停止的服务名称
  /// 返回true表示停止成功，false表示停止失败
  static Future<bool> _stopLinuxService(String serviceName) async {
    final process = await Process.start(
      'systemctl',
      [
        'stop', 
        serviceName
      ],
      runInShell: true,
    );
    
    final exitCode = await process.exitCode;
    return exitCode == 0;
  }

  /// 更改Linux系统服务启动类型
  /// 
  /// 使用systemctl命令更改指定Linux服务的启动类型
  /// [serviceName] 要更改的服务名称
  /// [newType] 新的启动类型（Automatic、Manual、Disabled）
  /// 返回true表示更改成功，false表示更改失败
  static Future<bool> _changeLinuxServiceStartupType(
    String serviceName, 
    String newType
  ) async {
    String command;
    switch (newType) {
      case 'Automatic':
        command = 'enable';
        break;
      case 'Disabled':
        command = 'disable';
        break;
      case 'Manual':
        // Linux doesn't have a direct equivalent for Manual, using disable instead
        command = 'disable';
        break;
      default:
        throw ArgumentError('Invalid startup type: $newType');
    }

    final process = await Process.start(
      'systemctl',
      [
        command, 
        serviceName
      ],
      runInShell: true,
    );
    
    final exitCode = await process.exitCode;
    return exitCode == 0;
  }

  /// 启动macOS系统服务
  /// 
  /// 使用launchctl命令启动指定的macOS服务
  /// [serviceName] 要启动的服务名称
  /// 返回true表示启动成功，false表示启动失败
  static Future<bool> _startMacOSService(String serviceName) async {
    final process = await Process.start(
      'launchctl',
      ['load', serviceName],
      runInShell: true,
    );
    
    final exitCode = await process.exitCode;
    return exitCode == 0;
  }

  /// 停止macOS系统服务
  /// 
  /// 使用launchctl命令停止指定的macOS服务
  /// [serviceName] 要停止的服务名称
  /// 返回true表示停止成功，false表示停止失败
  static Future<bool> _stopMacOSService(String serviceName) async {
    final process = await Process.start(
      'launchctl',
      ['unload', serviceName],
      runInShell: true,
    );
    
    final exitCode = await process.exitCode;
    return exitCode == 0;
  }

  /// 更改macOS系统服务启动类型
  /// 
  /// macOS平台不支持直接更改服务启动类型
  /// [serviceName] 要更改的服务名称
  /// [newType] 新的启动类型
  /// 返回false表示不支持此操作
  static Future<bool> _changeMacOSServiceStartupType(
    String serviceName, 
    String newType
  ) async {
    // macOS doesn't support changing service startup type directly
    log.LogManager.logWarning(
      'macOS platform does not support changing service startup type directly',
      'ServiceManagerUtil'
    );
    return false;
  }

  /// 获取Linux系统服务描述
  /// 
  /// 使用systemctl命令获取指定Linux服务的描述信息
  /// [serviceName] 服务名称
  /// 返回服务描述文本，获取失败返回空字符串
  static Future<String> _getLinuxServiceDescription(String serviceName) async {
    try {
      final process = await Process.start(
        'systemctl',
        [
          'show', 
          serviceName, 
          '--property=Description'
        ],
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

  /// 获取Linux系统服务启动类型
  /// 
  /// 使用systemctl命令获取指定Linux服务的启动类型
  /// [serviceName] 服务名称
  /// 返回启动类型（Automatic、Manual、Disabled），获取失败返回Unknown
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

  /// 映射Windows系统服务启动类型
  /// 
  /// 将Windows系统服务的原始启动类型转换为标准化的启动类型
  /// [startType] Windows系统服务的原始启动类型
  /// 返回标准化的启动类型（Automatic、Manual、Disabled或Unknown）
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
  /// 
  /// 将JSON字符串解析为Dart对象
  /// [jsonString] 要解析的JSON字符串
  /// 返回解析后的Dart对象，解析失败抛出FormatException异常
  static dynamic _parseJson(String jsonString) {
    try {
      return json.decode(jsonString);
    } catch (e) {
      throw FormatException('Invalid JSON format');
    }
  }
}