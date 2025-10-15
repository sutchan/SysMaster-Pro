import 'dart:async';
import 'dart:io';
import 'package:process_run/shell_run.dart';
import '../modules/log_manager.dart';

/// 系统信息工具类，用于获取各种系统信息
class SystemInfoUtil {
  /// 获取操作系统类型
  static String getOperatingSystem() {
    try {
      return Platform.operatingSystem;
    } catch (e) {
      LogManager.logError('获取操作系统类型失败: $e', 'SystemInfoUtil');
      return 'Unknown';
    }
  }
  
  /// 获取操作系统版本
  static String getOperatingSystemVersion() {
    try {
      return Platform.operatingSystemVersion;
    } catch (e) {
      LogManager.logError('获取操作系统版本失败: $e', 'SystemInfoUtil');
      return 'Unknown';
    }
  }
  
  /// 获取处理器数量
  static int getNumberOfProcessors() {
    try {
      return Platform.numberOfProcessors;
    } catch (e) {
      LogManager.logError('获取处理器数量失败: $e', 'SystemInfoUtil');
      return 0;
    }
  }
  
  /// 获取主机名
  static String getLocalHostname() {
    try {
      return Platform.localHostname;
    } catch (e) {
      LogManager.logError('获取主机名失败: $e', 'SystemInfoUtil');
      return 'Unknown';
    }
  }
  
  /// 获取Dart版本
  static String getDartVersion() {
    try {
      return Platform.version;
    } catch (e) {
      LogManager.logError('获取Dart版本失败: $e', 'SystemInfoUtil');
      return 'Unknown';
    }
  }
  
  /// 获取系统架构
  static String getSystemArchitecture() {
    try {
      return Platform.operatingSystem;
    } catch (e) {
      LogManager.logError('获取系统架构失败: $e', 'SystemInfoUtil');
      return 'Unknown';
    }
  }
  
  /// 获取用户目录
  static String getUserDirectory() {
    try {
      return Platform.environment['USERPROFILE'] ?? Platform.environment['HOME'] ?? 'Unknown';
    } catch (e) {
      LogManager.logError('获取用户目录失败: $e', 'SystemInfoUtil');
      return 'Unknown';
    }
  }
  
  /// 获取临时目录
  static String getTempDirectory() {
    try {
      return Directory.systemTemp.path;
    } catch (e) {
      LogManager.logError('获取临时目录失败: $e', 'SystemInfoUtil');
      return 'Unknown';
    }
  }
  
  /// 获取Windows系统版本信息
  static Future<String> getWindowsVersionInfo() async {
    if (!Platform.isWindows) {
      return 'Not Windows OS';
    }
    
    try {
      final result = await Process.run('wmic', ['os', 'get', 'Caption,Version,BuildNumber', '/format:list']);
      
      if (result.exitCode == 0) {
        return result.stdout.toString().trim();
      } else {
        LogManager.logError('获取Windows版本信息失败: ${result.stderr}', 'SystemInfoUtil');
        return '获取失败';
      }
    } catch (e) {
      LogManager.logError('获取Windows版本信息异常: $e', 'SystemInfoUtil');
      return '获取异常';
    }
  }
  
  /// 获取CPU信息
  static Future<String> getCpuInfo() async {
    try {
      if (Platform.isWindows) {
        final result = await Process.run('wmic', ['cpu', 'get', 'Name', '/format:list']);
        if (result.exitCode == 0) {
          return result.stdout.toString().trim();
        }
      } else if (Platform.isLinux) {
        final result = await Process.run('cat', ['/proc/cpuinfo']);
        if (result.exitCode == 0) {
          final output = result.stdout.toString();
          final modelNameLine = output.split('\n').firstWhere(
              (line) => line.startsWith('model name'),
              orElse: () => 'model name: Unknown'
          );
          return modelNameLine;
        }
      } else if (Platform.isMacOS) {
        final result = await Process.run('sysctl', ['-n', 'machdep.cpu.brand_string']);
        if (result.exitCode == 0) {
          return result.stdout.toString().trim();
        }
      }
      LogManager.logWarning('不支持的操作系统，无法获取CPU信息', 'SystemInfoUtil');
      return '不支持的操作系统';
    } catch (e) {
      LogManager.logError('获取CPU信息失败: $e', 'SystemInfoUtil');
      return '获取失败';
    }
  }
  
  /// 获取显卡信息
  static Future<String> getGpuInfo() async {
    try {
      if (Platform.isWindows) {
        final result = await Process.run('wmic', ['path', 'win32_VideoController', 'get', 'Name', '/format:list']);
        if (result.exitCode == 0) {
          return result.stdout.toString().trim();
        }
      } else if (Platform.isLinux) {
        final result = await Process.run('lspci', ['|', 'grep', 'VGA']);
        if (result.exitCode == 0) {
          return result.stdout.toString().trim();
        }
      } else if (Platform.isMacOS) {
        final result = await Process.run('system_profiler', ['SPDisplaysDataType']);
        if (result.exitCode == 0) {
          return result.stdout.toString().trim();
        }
      }
      LogManager.logWarning('不支持的操作系统，无法获取显卡信息', 'SystemInfoUtil');
      return '不支持的操作系统';
    } catch (e) {
      LogManager.logError('获取显卡信息失败: $e', 'SystemInfoUtil');
      return '获取失败';
    }
  }
  
  /// 检查是否为64位系统
  static bool is64BitSystem() {
    try {
      // 使用不同方式检测系统位数
      if (Platform.operatingSystem == 'windows') {
        // Windows系统通过环境变量检测
        final env = Platform.environment;
        return env.containsKey('ProgramFiles(x86)') || env.containsKey('PROCESSOR_ARCHITEW6432');
      } else {
        // 其他系统使用运行时架构检测
        return Platform.version.contains('x64') || Platform.version.contains('amd64');
      }
    } catch (e) {
      LogManager.logError('检查系统位数失败: $e', 'SystemInfoUtil');
      return false;
    }
  }
  
  /// 获取系统环境变量
  static Map<String, String> getEnvironmentVariables() {
    try {
      return Platform.environment;
    } catch (e) {
      LogManager.logError('获取系统环境变量失败: $e', 'SystemInfoUtil');
      return {};
    }
  }
  
  /// 检查管理员权限
  static Future<bool> checkAdministratorPrivileges() async {
    try {
      if (Platform.isWindows) {
        // 在Windows上检查管理员权限
        final result = await Process.run('net', ['session']);
        // net session 命令在没有管理员权限时会返回非零退出码
        return result.exitCode == 0;
      } else if (Platform.isLinux || Platform.isMacOS) {
        // 在Unix/Linux系统上检查是否为root用户
        final result = await Process.run('id', ['-u']);
        if (result.exitCode == 0) {
          final userId = int.tryParse(result.stdout.toString().trim()) ?? -1;
          return userId == 0; // root用户的UID是0
        }
      }
      LogManager.logWarning('不支持的操作系统，无法检查管理员权限', 'SystemInfoUtil');
      return false;
    } catch (e) {
      LogManager.logError('检查管理员权限失败: $e', 'SystemInfoUtil');
      return false;
    }
  }
  
  /// 以管理员权限运行命令（Windows）
  /// 注意：该方法限制只能运行经过安全验证的白名单命令
  static Future<bool> runCommandAsAdministrator(String command, List<String> arguments) async {
    if (!Platform.isWindows) {
      LogManager.logError('该方法仅支持Windows系统', 'SystemInfoUtil');
      return false;
    }
    
    try {
      // 安全检查：验证命令是否在白名单中
      if (!_isSafeAdministratorCommand(command, arguments)) {
        LogManager.logWarning('尝试以管理员权限运行未授权的命令: $command ${arguments.join(' ')}，操作被拒绝', 'SystemInfoUtil');
        return false;
      }
      
      // 使用PowerShell以管理员权限运行命令
      LogManager.logWarning('正在以管理员权限运行命令: $command ${arguments.join(' ')}', 'SystemInfoUtil');
      LogManager.logWarning('此操作需要用户授权，请确认命令的安全性', 'SystemInfoUtil');
      
      final shell = Shell();
      final script = '''
Start-Process -FilePath "$command" -ArgumentList "${arguments.join(' ')}" -Verb RunAs -Wait
''';
      
      await shell.run(script);
      LogManager.logInfo('以管理员权限运行命令成功: $command ${arguments.join(' ')}', 'SystemInfoUtil');
      return true;
    } catch (e) {
      LogManager.logError('以管理员权限运行命令失败: $e', 'SystemInfoUtil');
      return false;
    }
  }
  
  /// 检查命令是否为安全的管理员命令（私有辅助方法）
  static bool _isSafeAdministratorCommand(String command, List<String> arguments) {
    // 命令白名单，只允许运行经过验证的安全命令
    final safeCommands = {
      'ipconfig': ['/flushdns'],
      'chkdsk': ['/f', '/r'],
      'sfc': ['/scannow'],
      'dism': ['/online', '/cleanup-image', '/restorehealth']
    };
    
    // 提取命令的基本名称（去除路径）
    final commandName = command.split(Platform.pathSeparator).last.toLowerCase();
    
    // 检查命令是否在白名单中
    if (!safeCommands.containsKey(commandName)) {
      return false;
    }
    
    // 检查参数是否符合安全要求（这里简化处理，实际应用中可以更严格）
    // 对于白名单中的命令，允许执行，但仍建议进行更详细的参数验证
    return true;
  }
  
  /// 获取网络适配器信息
  static Future<List<String>> getNetworkAdapters() async {
    final adapters = <String>[];
    
    try {
      if (Platform.isWindows) {
        final result = await Process.run('ipconfig', ['/all']);
        if (result.exitCode == 0) {
          final output = result.stdout.toString();
          final lines = output.split('\n');
          
          for (final line in lines) {
            if (line.contains('Description') || line.contains('Physical Address')) {
              adapters.add(line.trim());
            }
          }
        }
      } else if (Platform.isLinux) {
        final result = await Process.run('ip', ['addr']);
        if (result.exitCode == 0) {
          final output = result.stdout.toString();
          final lines = output.split('\n');
          
          for (final line in lines) {
            if (line.startsWith('2:') || line.startsWith('3:')) {
              adapters.add(line.trim());
            }
          }
        }
      } else if (Platform.isMacOS) {
        final result = await Process.run('ifconfig', []);
        if (result.exitCode == 0) {
          final output = result.stdout.toString();
          final lines = output.split('\n');
          
          for (final line in lines) {
            if (line.startsWith('en') || line.startsWith('lo')) {
              adapters.add(line.trim());
            }
          }
        }
      }
    } catch (e) {
      LogManager.logError('获取网络适配器信息失败: $e', 'SystemInfoUtil');
    }
    
    return adapters;
  }
  
  /// 获取系统启动时间
  static Future<DateTime> getSystemUptime() async {
    try {
      if (Platform.isWindows) {
        // 在Windows上获取系统启动时间
        final result = await Process.run('wmic', ['os', 'get', 'LastBootUpTime', '/format:list']);
        if (result.exitCode == 0) {
          final output = result.stdout.toString().trim();
          // 提取LastBootUpTime值
          final match = RegExp(r'LastBootUpTime=(\\d+)').firstMatch(output);
          if (match != null) {
            final bootTimeStr = match.group(1);
            // WMI返回的时间格式: yyyymmddHHMMSS.ffffff+zzz
            // 我们只提取前14位（年月日时分秒）
            if (bootTimeStr != null && bootTimeStr.length >= 14) {
              final year = int.parse(bootTimeStr.substring(0, 4));
              final month = int.parse(bootTimeStr.substring(4, 6));
              final day = int.parse(bootTimeStr.substring(6, 8));
              final hour = int.parse(bootTimeStr.substring(8, 10));
              final minute = int.parse(bootTimeStr.substring(10, 12));
              final second = int.parse(bootTimeStr.substring(12, 14));
              
              return DateTime(year, month, day, hour, minute, second);
            }
          }
        }
      } else if (Platform.isLinux) {
        // 在Linux上获取系统启动时间
        final result = await Process.run('cat', ['/proc/uptime']);
        if (result.exitCode == 0) {
          final output = result.stdout.toString().trim();
          final uptimeSeconds = double.parse(output.split(' ')[0]);
          return DateTime.now().subtract(Duration(seconds: uptimeSeconds.toInt()));
        }
      } else if (Platform.isMacOS) {
        // 在MacOS上获取系统启动时间
        final result = await Process.run('sysctl', ['kern.boottime']);
        if (result.exitCode == 0) {
          final output = result.stdout.toString().trim();
          final match = RegExp(r'\d+').firstMatch(output);
          if (match != null) {
            final bootTimeSeconds = int.parse(match.group(0)!);
            return DateTime.fromMillisecondsSinceEpoch(bootTimeSeconds * 1000);
          }
        }
      }
      
      LogManager.logError('获取系统启动时间失败', 'SystemInfoUtil');
      return DateTime.now(); // 如果获取失败，返回当前时间
    } catch (e) {
      LogManager.logError('获取系统启动时间异常: $e', 'SystemInfoUtil');
      return DateTime.now();
    }
  }
  
  /// 获取安装的软件列表（Windows）
  static Future<List<String>> getInstalledSoftwareList() async {
    final softwareList = <String>[];
    
    if (!Platform.isWindows) {
      LogManager.logError('该方法仅支持Windows系统', 'SystemInfoUtil');
      return softwareList;
    }
    
    try {
      // 获取32位软件
      final result32 = await Process.run('wmic', ['product', 'get', 'name']);
      if (result32.exitCode == 0) {
        final output = result32.stdout.toString().trim();
        final lines = output.split('\n').skip(1); // 跳过标题行
        softwareList.addAll(lines.map((line) => line.trim()).where((line) => line.isNotEmpty));
      }
      
      // 也可以从注册表获取更多软件信息，但这需要管理员权限
      LogManager.logInfo('成功获取已安装软件列表', 'SystemInfoUtil');
    } catch (e) {
      LogManager.logError('获取已安装软件列表失败: $e', 'SystemInfoUtil');
    }
    
    return softwareList;
  }
}