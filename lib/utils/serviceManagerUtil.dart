/// 文件名: serviceManagerUtil.dart
import 'dart:io';
import 'dart:async';
import 'dart:convert';
import '../modules/logManager.dart' as log;

/// Service information model class
class ServiceInfo {
  final String name;          // Service name
  final String displayName;   // Service display name
  final String description;   // Service description
  final String status;        // Service status (Running, Stopped, etc.)
  final String startupType;   // Service startup type (Automatic, Manual, Disabled)
  final int pid;              // Service process ID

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

/// Service management utility class
/// Used to manage system service startup, shutdown and status queries
/// Supports service management on different platforms
class ServiceManagerUtil {
  /// Get system service list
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

  /// Get Windows system services
  static Future<List<ServiceInfo>> _getWindowsServices() async {
    try {
      // Use PowerShell to get Windows system services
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

      log.LogManager.logInfo('Successfully retrieved Windows system services, found ${services.length} services', 'ServiceManagerUtil');
      return services;
    } catch (e) {
      log.LogManager.logError('Error getting Windows system services: $e', 'ServiceManagerUtil');
      return [];
    }
  }

  /// Get services on Linux platform  
  static Future<List<ServiceInfo>> _getLinuxServices() async {
    try {
      // Use systemctl to get service information      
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
        // Log warning if systemctl fails and fallback to alternative method       
        log.LogManager.logWarning('systemctl command failed, falling back to alternative method to get service information', 'ServiceManagerUtil');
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
            
            // Get service description            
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

      log.LogManager.logInfo('Successfully retrieved Linux services: ${services.length} services found', 'ServiceManagerUtil');
      return services;
    } catch (e) {
      log.LogManager.logError('Error getting Linux services: $e', 'ServiceManagerUtil');
      return _getLinuxServicesFallback();
    }
  }

  /// Get services on Linux platform using fallback method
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
      log.LogManager.logError('Error getting Linux services using fallback method: $e', 'ServiceManagerUtil');
      return [];
    }
  }

  /// Get services on macOS platform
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

      log.LogManager.logInfo('Successfully retrieved macOS services: ${services.length} services found', 'ServiceManagerUtil');
      return services;
    } catch (e) {
      log.LogManager.logError('Error getting macOS services: $e', 'ServiceManagerUtil');
      return [];
    }
  }

  /// Start system service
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
      log.LogManager.logError('Failed to start service $serviceName: $e', 'ServiceManagerUtil');
      return false;
    }
  }

  /// Stop system service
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
      log.LogManager.logError('Failed to stop service $serviceName: $e', 'ServiceManagerUtil');
      return false;
    }
  }

  /// Change service startup type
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
      log.LogManager.logError('Failed to change service startup type $serviceName -> $newType: $e', 'ServiceManagerUtil');
      return false;
    }
  }

  /// Start Windows system service
  static Future<bool> _startWindowsService(String serviceName) async {
    final process = await Process.start(
      'powershell',
      ['-Command', 'Start-Service -Name "$serviceName"'],
      runInShell: true,
    );
    
    final exitCode = await process.exitCode;
    return exitCode == 0;
  }

  /// Stop Windows system service
  static Future<bool> _stopWindowsService(String serviceName) async {
    final process = await Process.start(
      'powershell',
      ['-Command', 'Stop-Service -Name "$serviceName" -Force'],
      runInShell: true,
    );
    
    final exitCode = await process.exitCode;
    return exitCode == 0;
  }

  /// Change Windows system service startup type
  static Future<bool> _changeWindowsServiceStartupType(String serviceName, String newType) async {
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
      ['-Command', 'Set-Service -Name "$serviceName" -StartupType $windowsType'],
      runInShell: true,
    );
    
    final exitCode = await process.exitCode;
    return exitCode == 0;
  }

  /// Start Linux system service
  static Future<bool> _startLinuxService(String serviceName) async {
    final process = await Process.start(
      'systemctl',
      ['start', serviceName],
      runInShell: true,
    );
    
    final exitCode = await process.exitCode;
    return exitCode == 0;
  }

  /// Stop Linux system service
  static Future<bool> _stopLinuxService(String serviceName) async {
    final process = await Process.start(
      'systemctl',
      ['stop', serviceName],
      runInShell: true,
    );
    
    final exitCode = await process.exitCode;
    return exitCode == 0;
  }

  /// Change Linux system service startup type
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
        // Linux doesn't have a direct equivalent for Manual, using disable instead
        command = 'disable';
        break;
      default:
        throw ArgumentError('Invalid startup type: $newType');
    }

    final process = await Process.start(
      'systemctl',
      [command, serviceName],
      runInShell: true,
    );
    
    final exitCode = await process.exitCode;
    return exitCode == 0;
  }

  /// Start macOS system service
  static Future<bool> _startMacOSService(String serviceName) async {
    final process = await Process.start(
      'launchctl',
      ['load', serviceName],
      runInShell: true,
    );
    
    final exitCode = await process.exitCode;
    return exitCode == 0;
  }

  /// Stop macOS system service
  static Future<bool> _stopMacOSService(String serviceName) async {
    final process = await Process.start(
      'launchctl',
      ['unload', serviceName],
      runInShell: true,
    );
    
    final exitCode = await process.exitCode;
    return exitCode == 0;
  }

  /// Change macOS system service startup type
  static Future<bool> _changeMacOSServiceStartupType(String serviceName, String newType) async {
    // macOS doesn't support changing service startup type directly
    log.LogManager.logWarning('macOS platform does not support changing service startup type directly', 'ServiceManagerUtil');
    return false;
  }

  /// Get Linux system service description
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

  /// Get Linux system service startup type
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

  /// Map Windows system service startup type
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

  /// Parse JSON string
  static dynamic _parseJson(String jsonString) {
    try {
      return json.decode(jsonString);
    } catch (e) {
      throw FormatException('Invalid JSON format');
    }
  }
}