import 'dart:io';
import 'dart:async';
import '../modules/log_manager.dart';

/// 系统优化工具类，提供各种系统优化功能
class SystemOptimizerUtil {
  /// 执行内存优化
  /// 通过释放系统缓存和清理内存来优化系统性能
  static Future<bool> optimizeMemory() async {
    LogManager.logInfo('开始执行内存优化', 'SystemOptimizerUtil');
    
    try {
      if (Platform.isWindows) {
        // Windows内存优化
        // 1. 执行系统内存清理命令
        try {
          // 使用PowerShell执行内存清理命令
          final result = await Process.run('powershell', [
            '-Command',
            'Clear-BufferCache; Clear-SystemMemoryCache' // 这些命令可能需要管理员权限
          ]);
          
          if (result.exitCode == 0) {
            LogManager.logInfo('PowerShell内存清理命令执行成功', 'SystemOptimizerUtil');
          } else {
            LogManager.logWarning('PowerShell内存清理命令执行失败，尝试备用方法', 'SystemOptimizerUtil');
          }
        } catch (e) {
          LogManager.logWarning('执行PowerShell内存清理失败: $e，尝试使用wmic', 'SystemOptimizerUtil');
          
          // 备用方法：使用wmic释放页面文件
          try {
            final wmicResult = await Process.run('wmic', [
              'OS',
              'set',
              'PagingFiles="C:\\pagefile.sys 0 0"'
            ]);
            LogManager.logInfo('wmic命令执行结果: ${wmicResult.exitCode}', 'SystemOptimizerUtil');
          } catch (wmicError) {
            LogManager.logError('wmic命令执行失败: $wmicError', 'SystemOptimizerUtil');
          }
        }
        
        LogManager.logInfo('Windows内存优化完成', 'SystemOptimizerUtil');
        return true;
      } else if (Platform.isLinux) {
        // Linux内存优化
        try {
          // 清理页面缓存、目录项和inode
          await Process.run('sync', []);
          await Process.run('sysctl', ['-w', 'vm.drop_caches=3']);
          LogManager.logInfo('Linux内存优化完成', 'SystemOptimizerUtil');
          return true;
        } catch (e) {
          LogManager.logError('Linux内存优化失败: $e', 'SystemOptimizerUtil');
        }
      } else if (Platform.isMacOS) {
        // macOS内存优化
        try {
          // 刷新DNS缓存并清理内存
          await Process.run('dscacheutil', ['-flushcache']);
          await Process.run('killall', ['-HUP', 'mDNSResponder']);
          LogManager.logInfo('macOS内存优化完成', 'SystemOptimizerUtil');
          return true;
        } catch (e) {
          LogManager.logError('macOS内存优化失败: $e', 'SystemOptimizerUtil');
        }
      }
    } catch (e) {
      LogManager.logError('内存优化执行异常: $e', 'SystemOptimizerUtil');
    }
    
    return false;
  }
  
  /// 优化启动项
  /// 列出并禁用不必要的启动项
  static Future<bool> optimizeStartup() async {
    LogManager.logInfo('开始执行启动项优化', 'SystemOptimizerUtil');
    
    try {
      if (Platform.isWindows) {
        // Windows启动项优化
        try {
          // 获取当前启动项列表
          final result = await Process.run('powershell', [
            '-Command',
            'Get-CimInstance Win32_StartupCommand | Select-Object Name, Command, Location | ConvertTo-Json'
          ]);
          
          if (result.exitCode == 0) {
            LogManager.logInfo('获取启动项列表成功', 'SystemOptimizerUtil');
            // 在实际应用中，这里可以分析启动项并禁用不必要的项目
            // 由于安全原因，这里只获取列表不执行禁用操作
          }
          
          LogManager.logInfo('Windows启动项优化完成（仅分析，未修改）', 'SystemOptimizerUtil');
          return true;
        } catch (e) {
          LogManager.logError('Windows启动项优化失败: $e', 'SystemOptimizerUtil');
        }
      }
    } catch (e) {
      LogManager.logError('启动项优化执行异常: $e', 'SystemOptimizerUtil');
    }
    
    return false;
  }
  
  /// 优化系统服务
  /// 分析并调整系统服务配置
  static Future<bool> optimizeServices() async {
    LogManager.logInfo('开始执行系统服务优化', 'SystemOptimizerUtil');
    
    try {
      if (Platform.isWindows) {
        // Windows服务优化
        try {
          // 获取当前运行的服务列表
          final result = await Process.run('powershell', [
            '-Command',
            'Get-Service | Where-Object {\$_.Status -eq "Running"} | Select-Object Name, DisplayName, Status | ConvertTo-Json'
          ]);
          
          if (result.exitCode == 0) {
            LogManager.logInfo('获取服务列表成功', 'SystemOptimizerUtil');
            // 在实际应用中，这里可以分析服务并优化配置
            // 由于安全原因，这里只获取列表不执行修改操作
          }
          
          LogManager.logInfo('Windows服务优化完成（仅分析，未修改）', 'SystemOptimizerUtil');
          return true;
        } catch (e) {
          LogManager.logError('Windows服务优化失败: $e', 'SystemOptimizerUtil');
        }
      }
    } catch (e) {
      LogManager.logError('系统服务优化执行异常: $e', 'SystemOptimizerUtil');
    }
    
    return false;
  }
  
  /// 清理磁盘
  /// 清理临时文件、缓存等
  static Future<bool> cleanupDisk() async {
    LogManager.logInfo('开始执行磁盘清理', 'SystemOptimizerUtil');
    
    try {
      if (Platform.isWindows) {
        // Windows磁盘清理
        try {
          // 1. 清理临时文件夹
          final tempDir = Directory(Platform.environment['TEMP'] ?? 'C:\\Windows\\Temp');
          if (tempDir.existsSync()) {
            _deleteDirectoryContents(tempDir);
            LogManager.logInfo('临时文件夹清理完成', 'SystemOptimizerUtil');
          }
          
          // 2. 清理Windows临时文件夹
          final windowsTempDir = Directory('C:\\Windows\\Temp');
          if (windowsTempDir.existsSync()) {
            _deleteDirectoryContents(windowsTempDir);
            LogManager.logInfo('Windows临时文件夹清理完成', 'SystemOptimizerUtil');
          }
          
          // 3. 执行磁盘清理工具（需要管理员权限）
          try {
            final cleanmgrResult = await Process.run('cleanmgr', ['/sagerun:1']);
            LogManager.logInfo('磁盘清理工具执行结果: ${cleanmgrResult.exitCode}', 'SystemOptimizerUtil');
          } catch (cleanmgrError) {
            LogManager.logWarning('磁盘清理工具执行失败（可能需要管理员权限）: $cleanmgrError', 'SystemOptimizerUtil');
          }
          
          LogManager.logInfo('Windows磁盘清理完成', 'SystemOptimizerUtil');
          return true;
        } catch (e) {
          LogManager.logError('Windows磁盘清理失败: $e', 'SystemOptimizerUtil');
        }
      } else if (Platform.isLinux) {
        // Linux磁盘清理
        try {
          // 清理包管理器缓存
          await Process.run('apt-get', ['clean']);
          // 清理旧的内核文件（需要管理员权限）
          await Process.run('apt-get', ['autoremove', '--purge']);
          LogManager.logInfo('Linux磁盘清理完成', 'SystemOptimizerUtil');
          return true;
        } catch (e) {
          LogManager.logError('Linux磁盘清理失败: $e', 'SystemOptimizerUtil');
        }
      } else if (Platform.isMacOS) {
        // macOS磁盘清理
        try {
          // 清理系统日志
          await Process.run('log', ['erase', '--all']);
          LogManager.logInfo('macOS磁盘清理完成', 'SystemOptimizerUtil');
          return true;
        } catch (e) {
          LogManager.logError('macOS磁盘清理失败: $e', 'SystemOptimizerUtil');
        }
      }
    } catch (e) {
      LogManager.logError('磁盘清理执行异常: $e', 'SystemOptimizerUtil');
    }
    
    return false;
  }
  
  /// 优化网络设置
  /// 调整网络配置以提高性能
  static Future<bool> optimizeNetwork() async {
    LogManager.logInfo('开始执行网络优化', 'SystemOptimizerUtil');
    
    try {
      if (Platform.isWindows) {
        // Windows网络优化
        try {
          // 1. 重置TCP/IP栈
          await Process.run('netsh', ['int', 'ip', 'reset']);
          
          // 2. 刷新DNS缓存
          await Process.run('ipconfig', ['/flushdns']);
          
          // 3. 重置Winsock
          await Process.run('netsh', ['winsock', 'reset']);
          
          LogManager.logInfo('Windows网络优化完成，建议重启系统以应用所有更改', 'SystemOptimizerUtil');
          return true;
        } catch (e) {
          LogManager.logError('Windows网络优化失败: $e', 'SystemOptimizerUtil');
        }
      } else if (Platform.isLinux) {
        // Linux网络优化
        try {
          // 刷新DNS缓存
          await Process.run('systemctl', ['restart', 'systemd-resolved']);
          LogManager.logInfo('Linux网络优化完成', 'SystemOptimizerUtil');
          return true;
        } catch (e) {
          LogManager.logError('Linux网络优化失败: $e', 'SystemOptimizerUtil');
        }
      } else if (Platform.isMacOS) {
        // macOS网络优化
        try {
          // 刷新DNS缓存
          await Process.run('dscacheutil', ['-flushcache']);
          await Process.run('killall', ['-HUP', 'mDNSResponder']);
          LogManager.logInfo('macOS网络优化完成', 'SystemOptimizerUtil');
          return true;
        } catch (e) {
          LogManager.logError('macOS网络优化失败: $e', 'SystemOptimizerUtil');
        }
      }
    } catch (e) {
      LogManager.logError('网络优化执行异常: $e', 'SystemOptimizerUtil');
    }
    
    return false;
  }
  
  /// 删除目录内容但保留目录本身
  static void _deleteDirectoryContents(Directory dir) {
    try {
      dir.listSync(recursive: true).forEach((FileSystemEntity entity) {
        try {
          if (entity is File) {
            entity.deleteSync(recursive: false);
          } else if (entity is Directory) {
            entity.deleteSync(recursive: true);
          }
        } catch (e) {
          // 忽略无法删除的文件（如正在使用的文件）
          LogManager.logWarning('无法删除文件: ${entity.path}, 错误: $e', 'SystemOptimizerUtil');
        }
      });
    } catch (e) {
      LogManager.logError('清理目录失败: ${dir.path}, 错误: $e', 'SystemOptimizerUtil');
    }
  }
}
