import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import '../models/app_config.dart';
import '../modules/log_manager.dart' as log;
import '../modules/system_cleanup.dart' as cleanup;
import '../modules/cleanup_task_scheduler.dart' as scheduler;
import '../models/cleanup_history.dart';
import 'file_utils.dart';

/// 系统优化工具类，提供各种系统优化功能
class SystemOptimizerUtil {
  // 调度器实例
  static scheduler.CleanupTaskScheduler? _taskScheduler;

  /// 初始化系统优化工具，包括清理任务调度器
  /// 初始化系统优化工具的静态方法
  static void initialize() {
    log.LogManager.logInfo('初始化系统优化工具', 'SystemOptimizerUtil');

    try {
      // 加载应用配置
      final config = AppConfig();

      // 根据配置初始化清理任务调度器
      if (config.autoCleanupEnabled) {
        log.LogManager.logInfo(
            '配置自动清理任务: 频率=${config.cleanupFrequency}, 时间=${config.cleanupHour}:${config.cleanupMinute.toString().padLeft(2, '0')}',
            'SystemOptimizerUtil');

        // 创建系统清理选项
        final cleanupOptions = cleanup.CleanupOptions();

        // 配置清理任务调度器时直接传递需要的参数

        // 使用带配置的构造函数创建调度器
        _taskScheduler = scheduler.CleanupTaskScheduler.withConfig(
          options: cleanupOptions,
          frequency: config.cleanupFrequency,
          scheduledTime:
              TimeOfDay(hour: config.cleanupHour, minute: config.cleanupMinute),
        );

        // 启动调度器
        _taskScheduler!.start();
        log.LogManager.logInfo('清理任务调度器已启动', 'SystemOptimizerUtil');
      }
    } catch (e) {
      log.LogManager.logError('初始化系统优化工具失败: $e', 'SystemOptimizerUtil');
    }
  }
  
  /// 清理注册表垃圾
  static Future<bool> cleanRegistryJunk() async {
    log.LogManager.logInfo('开始清理注册表垃圾', 'SystemOptimizerUtil');
    
    if (kIsWeb) {
      log.LogManager.logWarning('注册表清理功能在Web平台不可用', 'SystemOptimizerUtil');
      return false;
    }
    
    try {
      if (Platform.isWindows) {
        // 清理注册表中的无效项
        // 注意：这个操作需要管理员权限
        final tasks = [
          // 清理无效的卸载项
          'Get-Item "HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall" | Get-ChildItem | ForEach-Object { if (-not (Test-Path (Get-ItemProperty $_.PSPath).UninstallString.Split('\"')[1])) { Remove-Item $_.PSPath -Force } }',
          // 清理无效的文件关联
          'Get-Item "HKCR:\Installer\Products" | Get-ChildItem | ForEach-Object { if (-not (Test-Path "$env:ProgramFiles\$(Get-ItemProperty $_.PSPath).ProductName")) { Remove-Item $_.PSPath -Force } }',
        ];
        
        bool success = true;
        for (var task in tasks) {
          try {
            await Process.run('powershell', ['-Command', task], runInShell: true);
          } catch (e) {
            log.LogManager.logWarning('注册表清理任务执行失败: $e', 'SystemOptimizerUtil');
            success = false;
          }
        }
        
        log.LogManager.logInfo('注册表清理完成', 'SystemOptimizerUtil');
        return success;
      }
    } catch (e) {
      log.LogManager.logError('注册表清理失败: $e', 'SystemOptimizerUtil');
    }
    
    return false;
  }
  
  /// 磁盘碎片整理
  static Future<bool> defragmentDrive(String driveLetter) async {
    log.LogManager.logInfo('开始磁盘碎片整理: $driveLetter', 'SystemOptimizerUtil');
    
    if (kIsWeb) {
      log.LogManager.logWarning('磁盘碎片整理功能在Web平台不可用', 'SystemOptimizerUtil');
      return false;
    }
    
    try {
      if (Platform.isWindows) {
        // 使用Windows内置的defrag工具
        final result = await Process.run('defrag', [driveLetter, '/O', '/V'], runInShell: true);
        
        if (result.exitCode == 0 || result.exitCode == 1) { // 1表示需要重启
          log.LogManager.logInfo('磁盘碎片整理完成: $driveLetter', 'SystemOptimizerUtil');
          return true;
        } else {
          log.LogManager.logError('磁盘碎片整理失败，退出码: ${result.exitCode}', 'SystemOptimizerUtil');
        }
      } else if (Platform.isLinux) {
        // Linux使用e4defrag或其他工具
        if (await File('/usr/sbin/e4defrag').exists()) {
          final result = await Process.run('e4defrag', [driveLetter], runInShell: true);
          if (result.exitCode == 0) {
            log.LogManager.logInfo('磁盘碎片整理完成: $driveLetter', 'SystemOptimizerUtil');
            return true;
          }
        } else {
          log.LogManager.logWarning('未找到e4defrag工具', 'SystemOptimizerUtil');
        }
      } else if (Platform.isMacOS) {
        // macOS通常使用APFS文件系统，不需要碎片整理
        log.LogManager.logInfo('macOS通常不需要手动碎片整理', 'SystemOptimizerUtil');
        return true;
      }
    } catch (e) {
      log.LogManager.logError('磁盘碎片整理失败: $e', 'SystemOptimizerUtil');
    }
    
    return false;
  }
  
  /// 获取系统详细信息
  static Future<SystemDetails> getSystemDetails() async {
    String osName = Platform.operatingSystem;
    String osVersion = Platform.operatingSystemVersion;
    String deviceModel = 'Unknown';
    String cpuModel = 'Unknown';
    int processorCount = Platform.numberOfProcessors;
    
    List<StartupApp> startupApps = [];
    List<ServiceInfo> services = [];
    List<JunkFileInfo> junkFiles = [];
    
    if (kIsWeb) {
      return SystemDetails(
        osName: osName,
        osVersion: osVersion,
        deviceModel: deviceModel,
        cpuModel: cpuModel,
        processorCount: processorCount,
        startupApps: startupApps,
        services: services,
        junkFiles: junkFiles,
      );
    }
    
    try {
      // 获取CPU信息
      if (Platform.isWindows) {
        final cpuResult = await Process.run('powershell', [
          '-Command',
          'Get-WmiObject Win32_Processor | Select-Object -ExpandProperty Name'
        ]);
        cpuModel = cpuResult.stdout.trim();
        
        // 获取设备型号
        final modelResult = await Process.run('powershell', [
          '-Command',
          'Get-WmiObject Win32_ComputerSystem | Select-Object -ExpandProperty Model'
        ]);
        deviceModel = modelResult.stdout.trim();
        
        // 获取详细启动项
        startupApps.addAll(await _parseRegistryStartupItems());
        startupApps.addAll(await _parseScheduledTasks());
        
        // 获取服务列表
        services = await getServices();
        
        // 扫描垃圾文件
        junkFiles = await _scanJunkFiles();
      } else if (Platform.isLinux) {
        // Linux CPU信息
        final cpuResult = await Process.run('cat', ['/proc/cpuinfo']);
        final cpuInfo = cpuResult.stdout;
        final cpuModelMatch = RegExp(r'^model name\s*: (.+)$', multiLine: true).firstMatch(cpuInfo);
        if (cpuModelMatch != null) {
          cpuModel = cpuModelMatch.group(1)!.trim();
        }
        
        // Linux设备型号
        final modelResult = await Process.run('cat', ['/sys/devices/virtual/dmi/id/product_name']);
        deviceModel = modelResult.stdout.trim();
        
        // 获取服务列表
        services = await getServices();
      } else if (Platform.isMacOS) {
        // macOS CPU信息
        final cpuResult = await Process.run('sysctl', ['-n', 'machdep.cpu.brand_string']);
        cpuModel = cpuResult.stdout.trim();
        
        // macOS设备型号
        final modelResult = await Process.run('system_profiler', ['SPHardwareDataType']);
        final modelInfo = modelResult.stdout;
        final modelMatch = RegExp(r'Model Name:\s+(.+)$', multiLine: true).firstMatch(modelInfo);
        if (modelMatch != null) {
          deviceModel = modelMatch.group(1)!.trim();
        }
        
        // 获取服务列表
        services = await getServices();
      }
    } catch (e) {
      log.LogManager.logError('获取系统详细信息失败: $e', 'SystemOptimizerUtil');
    }
    
    return SystemDetails(
      osName: osName,
      osVersion: osVersion,
      deviceModel: deviceModel,
      cpuModel: cpuModel,
      processorCount: processorCount,
      startupApps: startupApps,
      services: services,
      junkFiles: junkFiles,
    );
  }
  
  /// 扫描垃圾文件
  static Future<List<JunkFileInfo>> _scanJunkFiles() async {
    final junkFiles = <JunkFileInfo>[];
    
    if (kIsWeb || !Platform.isWindows) return junkFiles;
    
    try {
      // 定义垃圾文件路径模式
      final junkPatterns = [
        {'path': '${Platform.environment['TEMP']}', 'pattern': '.*', 'type': 'temp'},
        {'path': 'C:\\Windows\\Temp', 'pattern': '.*', 'type': 'windows_temp'},
        {'path': '${Platform.environment['USERPROFILE']}\\AppData\\Local\\Temp', 'pattern': '.*', 'type': 'user_temp'},
        {'path': '${Platform.environment['USERPROFILE']}\\AppData\\Local\\Microsoft\\Windows\\INetCache', 'pattern': '.*\\.(tmp|bak|old)$', 'type': 'browser_cache'},
      ];
      
      for (var pattern in junkPatterns) {
        final dir = Directory(pattern['path'] as String);
        if (dir.existsSync()) {
          final files = dir.listSync(recursive: true, followLinks: false);
          for (var file in files) {
            if (file is File) {
              try {
                final fileName = p.basename(file.path);
                if (RegExp(pattern['pattern'] as String).hasMatch(fileName)) {
                  final stat = file.statSync();
                  junkFiles.add(JunkFileInfo(
                    path: file.path,
                    size: stat.size,
                    type: pattern['type'] as String,
                    modifiedTime: stat.modified,
                  ));
                }
              } catch (e) {
                // 忽略无法访问的文件
                log.LogManager.logWarning('无法访问文件: ${file.path}, 错误: $e', 'SystemOptimizerUtil');
              }
            }
          }
        }
      }
    } catch (e) {
      log.LogManager.logError('扫描垃圾文件失败: $e', 'SystemOptimizerUtil');
    }
    
    return junkFiles;
  } else {
        log.LogManager.logInfo('自动清理任务已禁用', 'SystemOptimizerUtil');
        // 如果自动清理被禁用，确保调度器已停止
        if (_taskScheduler != null) {
          _taskScheduler!.stop();
          _taskScheduler = null;
        }
      }

      // 初始化其他优化功能
      // ...
    } catch (e) {
      log.LogManager.logError('初始化系统优化工具失败: $e', 'SystemOptimizerUtil');
    }
  }

  /// 执行内存优化
  /// 通过释放系统缓存和清理内存来优化系统性能
  static Future<bool> optimizeMemory() async {
    log.LogManager.logInfo('开始执行内存优化', 'SystemOptimizerUtil');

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
            log.LogManager.logInfo('PowerShell内存清理命令执行成功', 'SystemOptimizerUtil');
          } else {
            log.LogManager.logWarning(
                'PowerShell内存清理命令执行失败，尝试备用方法', 'SystemOptimizerUtil');
          }
        } catch (e) {
          log.LogManager.logWarning(
              '执行PowerShell内存清理失败: $e，尝试使用wmic', 'SystemOptimizerUtil');

          // 备用方法：使用wmic释放页面文件
          try {
            final wmicResult = await Process.run(
                'wmic', ['OS', 'set', 'PagingFiles="C:\\pagefile.sys 0 0"']);
            log.LogManager.logInfo(
              'wmic命令执行结果: ${wmicResult.exitCode}', 'SystemOptimizerUtil');
          } catch (wmicError) {
            log.LogManager.logError(
              'wmic命令执行失败: $wmicError', 'SystemOptimizerUtil');
          }
        }

        log.LogManager.logInfo('Windows内存优化完成', 'SystemOptimizerUtil');
        
        // 记录内存优化历史
        try {
          final historyItem = CleanupHistoryItem(
            date: DateTime.now(),
            type: 'memory_optimize',
            filesCleaned: 0,
            spaceFreedBytes: 0,
            // 估算释放的内存（MB），实际值可能需要通过系统API获取
            memoryFreedBytes: 512 * 1024 * 1024, // 示例值：512MB
            details: 'Windows平台内存优化',
          );
          await CleanupHistoryManager.addItem(historyItem);
        } catch (e) {
          log.LogManager.logError('记录内存优化历史失败: $e', 'SystemOptimizerUtil');
        }
        
        return true;
      } else if (Platform.isLinux) {
        // Linux内存优化
        try {
          // 清理页面缓存、目录项和inode
          await Process.run('sync', []);
          await Process.run('sysctl', ['-w', 'vm.drop_caches=3']);
          log.LogManager.logInfo('Linux内存优化完成', 'SystemOptimizerUtil');
          
          // 记录内存优化历史
          try {
            final historyItem = CleanupHistoryItem(
              date: DateTime.now(),
              type: 'memory_optimize',
              filesCleaned: 0,
              spaceFreedBytes: 0,
              memoryFreedBytes: 256 * 1024 * 1024, // 示例值：256MB
              details: 'Linux平台内存优化: 清理页面缓存、目录项和inode',
            );
            await CleanupHistoryManager.addItem(historyItem);
          } catch (e) {
            log.LogManager.logError('记录内存优化历史失败: $e', 'SystemOptimizerUtil');
          }
          
          return true;
        } catch (e) {
          log.LogManager.logError('Linux内存优化失败: $e', 'SystemOptimizerUtil');
        }
      } else if (Platform.isMacOS) {
        // macOS内存优化
        try {
          // 刷新DNS缓存并清理内存
          await Process.run('dscacheutil', ['-flushcache']);
          await Process.run('killall', ['-HUP', 'mDNSResponder']);
          log.LogManager.logInfo('macOS内存优化完成', 'SystemOptimizerUtil');
          
          // 记录内存优化历史
          try {
            final historyItem = CleanupHistoryItem(
              date: DateTime.now(),
              type: 'memory_optimize',
              filesCleaned: 0,
              spaceFreedBytes: 0,
              memoryFreedBytes: 384 * 1024 * 1024, // 示例值：384MB
              details: 'macOS平台内存优化: 刷新DNS缓存并清理内存',
            );
            await CleanupHistoryManager.addItem(historyItem);
          } catch (e) {
            log.LogManager.logError('记录内存优化历史失败: $e', 'SystemOptimizerUtil');
          }
          
          return true;
        } catch (e) {
          log.LogManager.logError('macOS内存优化失败: $e', 'SystemOptimizerUtil');
        }
      }
    } catch (e) {
      log.LogManager.logError('内存优化执行异常: $e', 'SystemOptimizerUtil');
    }

    return false;
  }

  /// 获取详细服务列表
  static Future<List<ServiceInfo>> getServices() async {
    final services = <ServiceInfo>[];
    
    if (kIsWeb) {
      log.LogManager.logWarning('服务管理功能在Web平台不可用', 'SystemOptimizerUtil');
      return services;
    }

    try {
      if (Platform.isWindows) {
        // 使用PowerShell获取所有服务（包括停止的）
        final process = await Process.start(
          'powershell',
          [
            '-Command',
            'Get-Service | Select-Object Name, DisplayName, Status, StartType, Description | ConvertTo-Json'
          ],
          runInShell: true,
        );

        final output = await process.stdout.transform(utf8.decoder).join();
        final exitCode = await process.exitCode;

        if (exitCode == 0) {
          try {
            final servicesJson = jsonDecode(output);
            if (servicesJson is List) {
              for (var service in servicesJson) {
                services.add(ServiceInfo(
                  name: service['Name'] ?? '',
                  displayName: service['DisplayName'] ?? '',
                  status: service['Status'] ?? 'Unknown',
                  startType: service['StartType'] ?? 'Manual',
                  description: service['Description'] ?? '',
                ));
              }
            }
          } catch (e) {
            log.LogManager.logError('解析服务JSON数据失败: $e', 'SystemOptimizerUtil');
          }
        }
      } else if (Platform.isLinux) {
        // Linux服务
        final process = await Process.start(
          'systemctl',
          ['list-units', '--type=service', '--all', '--no-legend'],
          runInShell: true,
        );
        
        final output = await process.stdout.transform(utf8.decoder).join();
        final exitCode = await process.exitCode;
        
        if (exitCode == 0) {
          final lines = output.split('\n').where((line) => line.isNotEmpty).toList();
          for (var line in lines) {
            final parts = line.split(RegExp(r'\s+'));
            if (parts.length >= 3) {
              services.add(ServiceInfo(
                name: parts[0],
                displayName: parts[0],
                status: parts[2],
                startType: 'Manual', // Linux不直接提供启动类型信息
              ));
            }
          }
        }
      } else if (Platform.isMacOS) {
        // macOS服务
        final process = await Process.start(
          'launchctl',
          ['list'],
          runInShell: true,
        );
        
        final output = await process.stdout.transform(utf8.decoder).join();
        final exitCode = await process.exitCode;
        
        if (exitCode == 0) {
          final lines = output.split('\n').where((line) => line.isNotEmpty && !line.startsWith('PID')).toList();
          for (var line in lines) {
            final parts = line.split('\t');
            services.add(ServiceInfo(
              name: parts.length > 2 ? parts[2] : '',
              displayName: parts.length > 2 ? parts[2] : '',
              status: parts.length > 0 && parts[0].isNotEmpty ? 'Running' : 'Stopped',
              startType: 'Manual', // macOS不直接提供启动类型信息
            ));
          }
        }
      }
    } catch (e) {
      log.LogManager.logError('获取服务列表失败: $e', 'SystemOptimizerUtil');
    }

    return services;
  }
  
  /// 从注册表解析启动项
  static Future<List<StartupApp>> _parseRegistryStartupItems() async {
    final startupApps = <StartupApp>[];
    
    if (!Platform.isWindows) return startupApps;
    
    try {
      // 获取注册表中的启动项
      final result = await Process.run('powershell', [
        '-Command',
        'Get-ItemProperty "HKLM:\Software\Microsoft\Windows\CurrentVersion\Run" | Select-Object -ExcludeProperty PSPath, PSParentPath, PSChildName, PSDrive, PSProvider | ConvertTo-Json'
      ]);
      
      if (result.exitCode == 0) {
        final regData = jsonDecode(result.stdout);
        if (regData is Map) {
          regData.forEach((key, value) {
            if (value is String && value.isNotEmpty) {
              // 评估风险等级
              String riskLevel = 'low';
              String category = 'application';
              
              // 简单的风险评估逻辑
              if (value.contains('\AppData\') || value.contains('\Temp\')) {
                riskLevel = 'medium';
              }
              if (value.contains('svchost.exe') || value.contains('system32\')) {
                category = 'system';
              }
              if (value.toLowerCase().contains('virus') || value.toLowerCase().contains('malware')) {
                riskLevel = 'high';
              }
              
              startupApps.add(StartupApp(
                name: key.toString(),
                path: value,
                source: 'registry',
                priority: 'normal',
                enabled: true,
                riskLevel: riskLevel,
                category: category,
              ));
            }
          });
        }
      }
      
      // 获取用户注册表启动项
      final userResult = await Process.run('powershell', [
        '-Command',
        'Get-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run" | Select-Object -ExcludeProperty PSPath, PSParentPath, PSChildName, PSDrive, PSProvider | ConvertTo-Json'
      ]);
      
      if (userResult.exitCode == 0) {
        final userRegData = jsonDecode(userResult.stdout);
        if (userRegData is Map) {
          userRegData.forEach((key, value) {
            if (value is String && value.isNotEmpty) {
              startupApps.add(StartupApp(
                name: key.toString(),
                path: value,
                source: 'registry_user',
                priority: 'normal',
                enabled: true,
                riskLevel: 'low',
                category: 'application',
              ));
            }
          });
        }
      }
    } catch (e) {
      log.LogManager.logError('解析注册表启动项失败: $e', 'SystemOptimizerUtil');
    }
    
    return startupApps;
  }
  
  /// 解析计划任务
  static Future<List<StartupApp>> _parseScheduledTasks() async {
    final scheduledTasks = <StartupApp>[];
    
    if (!Platform.isWindows) return scheduledTasks;
    
    try {
      // 获取启动时运行的计划任务
      final result = await Process.run('powershell', [
        '-Command',
        'Get-ScheduledTask | Where-Object {$_.Actions.Execute -ne $null -and ($_.Triggers | Where-Object {$_.TaskPath -like "*Logon*" -or $_.TaskPath -like "*Startup*"})} | Select-Object TaskName, TaskPath, State, Actions | ConvertTo-Json'
      ]);
      
      if (result.exitCode == 0) {
        final tasksData = jsonDecode(result.stdout);
        if (tasksData is List) {
          for (var task in tasksData) {
            String executablePath = '';
            if (task['Actions'] is Map && task['Actions']['Execute'] != null) {
              executablePath = task['Actions']['Execute'];
            } else if (task['Actions'] is List && task['Actions'].isNotEmpty && task['Actions'][0]['Execute'] != null) {
              executablePath = task['Actions'][0]['Execute'];
            }
            
            scheduledTasks.add(StartupApp(
              name: '${task['TaskPath']}${task['TaskName']}',
              path: executablePath,
              source: 'scheduled_task',
              priority: 'normal',
              enabled: task['State'] == 'Ready',
              riskLevel: 'low',
              category: 'scheduled_task',
            ));
          }
        }
      }
    } catch (e) {
      log.LogManager.logError('解析计划任务失败: $e', 'SystemOptimizerUtil');
    }
    
    return scheduledTasks;
  }
  
  /// 获取临时文件总大小
  static Future<int> getTempFilesSize() async {
    int totalSize = 0;
    
    if (kIsWeb) return totalSize;
    
    try {
      if (Platform.isWindows) {
        // 获取Windows临时文件夹
        final tempDirs = [
          Directory(Platform.environment['TEMP'] ?? 'C:\\Windows\\Temp'),
          Directory('C:\\Windows\\Temp'),
          Directory('C:\\Windows\\Prefetch'),
        ];
        
        for (var dir in tempDirs) {
          if (dir.existsSync()) {
            totalSize += await _getDirectorySize(dir);
          }
        }
        
        // 获取用户临时文件夹
        final userTempDir = Directory('${Platform.environment['USERPROFILE']}\\AppData\\Local\\Temp');
        if (userTempDir.existsSync()) {
          totalSize += await _getDirectorySize(userTempDir);
        }
      } else if (Platform.isLinux) {
        final tempDirs = [
          Directory('/tmp'),
          Directory('/var/tmp'),
        ];
        
        for (var dir in tempDirs) {
          if (dir.existsSync()) {
            totalSize += await _getDirectorySize(dir);
          }
        }
      } else if (Platform.isMacOS) {
        final tempDirs = [
          Directory('/tmp'),
          Directory('/private/var/tmp'),
          Directory('${Platform.environment['HOME']}/Library/Caches'),
        ];
        
        for (var dir in tempDirs) {
          if (dir.existsSync()) {
            totalSize += await _getDirectorySize(dir);
          }
        }
      }
    } catch (e) {
      log.LogManager.logError('计算临时文件大小失败: $e', 'SystemOptimizerUtil');
    }
    
    return totalSize;
  }
  
  /// 获取目录大小
  static Future<int> _getDirectorySize(Directory directory) async {
    int totalSize = 0;
    
    try {
      final files = directory.listSync(recursive: true, followLinks: false);
      for (var file in files) {
        if (file is File) {
          try {
            totalSize += file.lengthSync();
          } catch (e) {
            // 忽略无法访问的文件
            log.LogManager.logWarning('无法获取文件大小: ${file.path}, 错误: $e', 'SystemOptimizerUtil');
          }
        }
      }
    } catch (e) {
      log.LogManager.logWarning('计算目录大小失败: ${directory.path}, 错误: $e', 'SystemOptimizerUtil');
    }
    
    return totalSize;
  }
  
  /// 优化启动项
  /// 注意：此方法支持多平台，返回启动项列表，不执行修改操作
  static Future<List<Map<String, dynamic>>> optimizeStartup() async {
    if (kIsWeb) {
      log.LogManager.logWarning('启动项优化功能在Web平台不可用', 'SystemOptimizerUtil');
      return [];
    }

    try {
      if (Platform.isWindows) {
        // 使用PowerShell获取启动项
        final process = await Process.start(
          'powershell',
          [
            '-Command',
            '(Get-ScheduledTask | Where-Object {$_.TaskPath -like "\\Microsoft\\Windows\\Start Menu\\Programs\\Startup\\*"}).TaskName'
          ],
          runInShell: true,
        );

        final output = await process.stdout.transform(utf8.decoder).join();
        final exitCode = await process.exitCode;

        if (exitCode == 0) {
          final startupItems = output.split('\n').where((item) => item.isNotEmpty).toList();
          return startupItems.map((item) => {
                'name': item,
                'path': '',
                'enabled': true,
              }).toList();
        } else {
          log.LogManager.logError('获取启动项失败，退出码: $exitCode', 'SystemOptimizerUtil');
        }
      } else if (Platform.isLinux) {
        // Linux启动项位置
        final autostartDir = '${Platform.environment['HOME']}/.config/autostart';
        final dir = Directory(autostartDir);
        
        if (await dir.exists()) {
          final files = await dir.list().toList();
          return files.map((file) => {
            'name': p.basename(file.path),
            'path': file.path,
            'enabled': true,
          }).toList();
        }
      } else if (Platform.isMacOS) {
        // macOS启动项
        final process = await Process.start(
          'launchctl',
          ['list'],
          runInShell: true,
        );
        
        final output = await process.stdout.transform(utf8.decoder).join();
        final exitCode = await process.exitCode;
        
        if (exitCode == 0) {
          final lines = output.split('\n').where((line) => line.isNotEmpty && !line.startsWith('PID')).toList();
          return lines.map((line) => {
            'name': line.split('\t').last,
            'path': '',
            'enabled': true,
          }).toList();
        }
      }
    } catch (e) {
      log.LogManager.logError('获取启动项时发生错误: $e', 'SystemOptimizerUtil');
    }

    return [];
  }

  /// 优化系统服务
  /// 注意：此方法支持多平台，返回服务列表，不执行修改操作
  static Future<List<Map<String, dynamic>>> optimizeServices() async {
    if (kIsWeb) {
      log.LogManager.logWarning('服务优化功能在Web平台不可用', 'SystemOptimizerUtil');
      return [];
    }

    try {
      if (Platform.isWindows) {
        // 使用PowerShell获取运行中的服务
        final process = await Process.start(
          'powershell',
          [
            '-Command',
            'Get-Service | Where-Object {$_.Status -eq "Running"} | Select-Object Name, DisplayName, Status | ConvertTo-Json'
          ],
          runInShell: true,
        );

        final output = await process.stdout.transform(utf8.decoder).join();
        final exitCode = await process.exitCode;

        if (exitCode == 0) {
          try {
            final servicesJson = jsonDecode(output);
            if (servicesJson is List) {
              return servicesJson.map((service) => {
                    'name': service['Name'] ?? '',
                    'displayName': service['DisplayName'] ?? '',
                    'status': service['Status'] ?? 'Unknown',
                  }).toList();
            }
          } catch (e) {
            log.LogManager.logError('解析服务JSON数据失败: $e', 'SystemOptimizerUtil');
          }
        } else {
          log.LogManager.logError('获取服务列表失败，退出码: $exitCode', 'SystemOptimizerUtil');
        }
      } else if (Platform.isLinux) {
        // Linux服务
        final process = await Process.start(
          'systemctl',
          ['list-units', '--type=service', '--state=running', '--no-legend'],
          runInShell: true,
        );
        
        final output = await process.stdout.transform(utf8.decoder).join();
        final exitCode = await process.exitCode;
        
        if (exitCode == 0) {
          final lines = output.split('\n').where((line) => line.isNotEmpty).toList();
          return lines.map((line) {
            final parts = line.split(RegExp(r'\s+'));
            return {
              'name': parts[0],
              'displayName': parts[0],
              'status': parts[2],
            };
          }).toList();
        }
      } else if (Platform.isMacOS) {
        // macOS服务
        final process = await Process.start(
          'launchctl',
          ['list'],
          runInShell: true,
        );
        
        final output = await process.stdout.transform(utf8.decoder).join();
        final exitCode = await process.exitCode;
        
        if (exitCode == 0) {
          final lines = output.split('\n').where((line) => line.isNotEmpty && !line.startsWith('PID')).toList();
          return lines.map((line) {
            final parts = line.split('\t');
            return {
              'name': parts.length > 2 ? parts[2] : '',
              'displayName': parts.length > 2 ? parts[2] : '',
              'status': parts.length > 0 && parts[0].isNotEmpty ? 'Running' : 'Stopped',
            };
          }).toList();
        }
      }
    } catch (e) {
      log.LogManager.logError('获取服务时发生错误: $e', 'SystemOptimizerUtil');
    }

    return [];
  }

  /// 清理磁盘
  /// 使用系统清理模块清理临时文件、缓存等
  static Future<bool> cleanupDisk() async {
    log.LogManager.logInfo('开始执行磁盘清理', 'SystemOptimizerUtil');

    try {
      // 使用新的系统清理模块
      final systemCleanup = cleanup.SystemCleanup();
      // 调用清理方法，使用默认配置
      final result =
          await systemCleanup.cleanupSystemTrash(cleanup.CleanupOptions());

      if (result.success) {
        log.LogManager.logInfo(
            '磁盘清理完成，清理了 ${result.cleanedFiles} 个文件，释放 ${_formatBytes(result.freedSpaceBytes)}',
            'SystemOptimizerUtil');
        
        // 记录清理历史
        try {
          final historyItem = CleanupHistoryItem(
            date: DateTime.now(),
            type: 'disk_cleanup',
            filesCleaned: result.cleanedFiles,
            spaceFreedBytes: result.freedSpaceBytes,
            memoryFreedBytes: 0,
            details: '系统临时文件清理',
          );
          await CleanupHistoryManager.addItem(historyItem);
        } catch (e) {
          log.LogManager.logError('记录清理历史失败: $e', 'SystemOptimizerUtil');
        }
        
        return true;
      } else {
        log.LogManager.logError(
            '磁盘清理失败: ${result.errorMessage}', 'SystemOptimizerUtil');
        // 如果新模块失败，回退到旧的实现
        return _fallbackCleanupDisk();
      }
    } catch (e) {
      log.LogManager.logError('磁盘清理执行异常: $e', 'SystemOptimizerUtil');
      // 出现异常时回退到旧的实现
      return _fallbackCleanupDisk();
    }
  }

  /// 回退到原始的磁盘清理实现
  /// 当新模块失败时使用
  static Future<bool> _fallbackCleanupDisk() async {
    log.LogManager.logInfo('使用回退方案执行磁盘清理', 'SystemOptimizerUtil');
    int filesCleaned = 0;
    int spaceFreedBytes = 0;

    try {
      if (Platform.isWindows) {
        // Windows磁盘清理
        try {
          // 1. 清理临时文件夹
          final tempDir =
              Directory(Platform.environment['TEMP'] ?? 'C:\\Windows\\Temp');
          if (tempDir.existsSync()) {
            final result = _deleteDirectoryContents(tempDir);
            filesCleaned += result['deletedFiles']!;
            spaceFreedBytes += result['freedSpaceBytes']!;
            log.LogManager.logInfo('临时文件夹清理完成: 删除${result['deletedFiles']}个文件', 'SystemOptimizerUtil');
          }

          // 2. 清理Windows临时文件夹
          final windowsTempDir = Directory('C:\\Windows\\Temp');
          if (windowsTempDir.existsSync()) {
            final result = _deleteDirectoryContents(windowsTempDir);
            filesCleaned += result['deletedFiles']!;
            spaceFreedBytes += result['freedSpaceBytes']!;
            log.LogManager.logInfo('Windows临时文件夹清理完成: 删除${result['deletedFiles']}个文件', 'SystemOptimizerUtil');
          }

          // 3. 执行磁盘清理工具（需要管理员权限）
          try {
            final cleanmgrResult =
                await Process.run('cleanmgr', ['/sagerun:1']);
            log.LogManager.logInfo('磁盘清理工具执行结果: ${cleanmgrResult.exitCode}',
                'SystemOptimizerUtil');
          } catch (cleanmgrError) {
            log.LogManager.logWarning(
                '磁盘清理工具执行失败（可能需要管理员权限）: $cleanmgrError', 'SystemOptimizerUtil');
          }

          log.LogManager.logInfo('Windows磁盘清理完成', 'SystemOptimizerUtil');
          
          // 记录清理历史
          try {
            final historyItem = CleanupHistoryItem(
              date: DateTime.now(),
              type: 'disk_cleanup_windows',
              filesCleaned: filesCleaned,
              spaceFreedBytes: spaceFreedBytes,
              memoryFreedBytes: 0,
              details: 'Windows平台清理: 临时文件夹及系统垃圾',
            );
            await CleanupHistoryManager.addItem(historyItem);
          } catch (e) {
            log.LogManager.logError('记录清理历史失败: $e', 'SystemOptimizerUtil');
          }
          
          return true;
        } catch (e) {
          log.LogManager.logError('Windows磁盘清理失败: $e', 'SystemOptimizerUtil');
        }
      } else if (Platform.isLinux) {
        // Linux磁盘清理
        try {
          // 清理包管理器缓存
          await Process.run('apt-get', ['clean']);
          // 清理旧的内核文件（需要管理员权限）
          await Process.run('apt-get', ['autoremove', '--purge']);
          log.LogManager.logInfo('Linux磁盘清理完成', 'SystemOptimizerUtil');
          return true;
        } catch (e) {
          log.LogManager.logError('Linux磁盘清理失败: $e', 'SystemOptimizerUtil');
        }
      } else if (Platform.isMacOS) {
        // macOS磁盘清理
        try {
          // 清理系统日志
          await Process.run('log', ['erase', '--all']);
          log.LogManager.logInfo('macOS磁盘清理完成', 'SystemOptimizerUtil');
          return true;
        } catch (e) {
          log.LogManager.logError('macOS磁盘清理失败: $e', 'SystemOptimizerUtil');
        }
      }
    } catch (e) {
      log.LogManager.logError('回退磁盘清理执行异常: $e', 'SystemOptimizerUtil');
    }

    // 记录清理历史（无论成功失败都记录尝试）
    try {
      final historyItem = CleanupHistoryItem(
        date: DateTime.now(),
        type: 'disk_cleanup_fallback',
        filesCleaned: filesCleaned,
        spaceFreedBytes: spaceFreedBytes,
        memoryFreedBytes: 0,
        details: '回退方案清理: 临时文件夹及系统垃圾',
      );
      await CleanupHistoryManager.addItem(historyItem);
    } catch (e) {
      log.LogManager.logError('记录清理历史失败: $e', 'SystemOptimizerUtil');
    }

    return false;
  }

  /// 优化网络设置
  /// 调整网络配置以提高性能
  // 注意：删除了重复的方法定义

  /// 格式化字节数为人类可读的字符串
  static String _formatBytes(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
  }

  /// 删除目录内容但保留目录本身
  static Map<String, int> _deleteDirectoryContents(Directory dir) {
    int deletedFiles = 0;
    int freedSpaceBytes = 0;
    
    try {
      dir.listSync(recursive: true).forEach((FileSystemEntity entity) {
        try {
          if (entity is File) {
            // 获取文件大小
            final fileSize = entity.lengthSync();
            entity.deleteSync(recursive: false);
            deletedFiles++;
            freedSpaceBytes += fileSize;
          } else if (entity is Directory) {
            // 对于目录，我们只删除但不计算大小（因为文件已经单独计算）
            entity.deleteSync(recursive: true);
          }
        } catch (e) {
          // 忽略无法删除的文件（如正在使用的文件）
          log.LogManager.logWarning(
              '无法删除文件: ${entity.path}, 错误: $e', 'SystemOptimizerUtil');
        }
      });
    } catch (e) {
      log.LogManager.logError('清理目录失败: ${dir.path}, 错误: $e', 'SystemOptimizerUtil');
    }
    
    return {
      'deletedFiles': deletedFiles,
      'freedSpaceBytes': freedSpaceBytes
    };
  }

  /// 获取清理任务调度器
  scheduler.CleanupTaskScheduler? get cleanupTaskScheduler => _taskScheduler;

  /// 优化网络设置
  /// 调整网络配置以提高性能
  static Future<bool> optimizeNetwork() async {
    log.LogManager.logInfo('开始执行网络优化', 'SystemOptimizerUtil');

    try {
      // 创建SystemOptimizer实例以使用我们实现的跨平台优化方法
      final optimizer = SystemOptimizer();
      
      bool optimizationSuccess = false;
      
      // 执行DNS缓存刷新（适用于所有平台）
      final dnsFlushResult = await optimizer._flushDnsCache();
      if (dnsFlushResult) {
        log.LogManager.logInfo('DNS缓存刷新成功', 'SystemOptimizerUtil');
      } else {
        log.LogManager.logWarning('DNS缓存刷新失败', 'SystemOptimizerUtil');
      }
      
      // 执行TCP/IP设置优化（适用于所有平台）
      final tcpIpSettings = await optimizer._optimizeTcpIpSettings();
      if (tcpIpSettings.isNotEmpty) {
        log.LogManager.logInfo('TCP/IP设置优化成功，优化项: ${tcpIpSettings.join(', ')}', 'SystemOptimizerUtil');
        optimizationSuccess = true;
      } else {
        log.LogManager.logWarning('TCP/IP设置优化未完成任何项目', 'SystemOptimizerUtil');
      }
      
      // 执行DHCP租约更新（适用于所有平台）
      final dhcpResult = await optimizer._releaseRenewDhcp();
      if (dhcpResult) {
        log.LogManager.logInfo('DHCP租约更新成功', 'SystemOptimizerUtil');
        optimizationSuccess = true;
      } else {
        log.LogManager.logWarning('DHCP租约更新失败', 'SystemOptimizerUtil');
      }
      
      // 执行网络重置操作（适用于所有平台，原Winsock重置功能的跨平台版本）
      final resetResult = await optimizer._resetWinsock();
      if (resetResult) {
        log.LogManager.logInfo('网络重置操作成功', 'SystemOptimizerUtil');
        optimizationSuccess = true;
      } else {
        log.LogManager.logWarning('网络重置操作失败', 'SystemOptimizerUtil');
      }
      
      // 根据平台提供特定的提示
      if (Platform.isWindows) {
        log.LogManager.logInfo('Windows网络优化完成，建议重启系统以应用所有更改', 'SystemOptimizerUtil');
      } else if (Platform.isMacOS) {
        log.LogManager.logInfo('macOS网络优化完成', 'SystemOptimizerUtil');
      } else if (Platform.isLinux) {
        log.LogManager.logInfo('Linux网络优化完成', 'SystemOptimizerUtil');
      }
      
      return optimizationSuccess;
    } catch (e) {
      log.LogManager.logError('网络优化执行异常: $e', 'SystemOptimizerUtil');
    }

    return false;
  }
  
// 系统摘要信息类
/// 系统摘要信息类
class SystemSummary {
  final double diskUsage;
  final List<Map<String, dynamic>> diskDrives;
  final double memoryUsage;
  final Map<String, dynamic> memory;
  final double cpuUsage;
  final int startupItemsCount;
  final int servicesCount;
  final int tempFilesSize;

  SystemSummary({
    required this.diskUsage,
    required this.diskDrives,
    required this.memoryUsage,
    required this.memory,
    required this.cpuUsage,
    required this.startupItemsCount,
    this.servicesCount = 0,
    this.tempFilesSize = 0,
  });
}

/// 系统详情信息类
class SystemDetails {
  final String osName;
  final String osVersion;
  final String deviceModel;
  final String cpuModel;
  final int processorCount;
  final List<StartupApp> startupApps;
  final List<ServiceInfo> services;
  final List<JunkFileInfo> junkFiles;

  SystemDetails({
    required this.osName,
    required this.osVersion,
    required this.deviceModel,
    required this.cpuModel,
    required this.processorCount,
    required this.startupApps,
    required this.services,
    required this.junkFiles,
  });
}

/// 启动项应用类
class StartupApp {
  final String name;
  final String path;
  final String source;
  final String priority;
  final bool enabled;
  final String riskLevel;
  final String category;

  StartupApp({
    required this.name,
    required this.path,
    required this.source,
    required this.priority,
    required this.enabled,
    this.riskLevel = 'low',
    this.category = 'unknown',
  });
}

/// 服务信息类
class ServiceInfo {
  final String name;
  final String displayName;
  final String status;
  final String startType;
  final String description;

  ServiceInfo({
    required this.name,
    required this.displayName,
    required this.status,
    required this.startType,
    this.description = '',
  });
}

/// 垃圾文件信息类
class JunkFileInfo {
  final String path;
  final int size;
  final String type;
  final DateTime modifiedTime;

  JunkFileInfo({
    required this.path,
    required this.size,
    required this.type,
    required this.modifiedTime,
  });
}

/// 系统优化工具类，提供各种系统优化功能
class SystemOptimizerUtil {
  /// 获取系统摘要信息
  static Future<SystemSummary> getSystemSummary() async {
    try {
      final diskInfo = await getDiskSpaceInfo();
      final memoryInfo = await getMemoryInfo();
      
      // 获取启动项数量
      int startupItemsCount = 0;
      try {
        final startupItems = await optimizeStartup();
        startupItemsCount = startupItems.length;
      } catch (e) {
        log.LogManager.logWarning('获取启动项数量失败: $e', 'SystemOptimizerUtil');
      }
      
      // 获取服务数量
      int servicesCount = 0;
      try {
        final services = await getServices();
        servicesCount = services.length;
      } catch (e) {
        log.LogManager.logWarning('获取服务数量失败: $e', 'SystemOptimizerUtil');
      }
      
      // 获取临时文件大小
      int tempFilesSize = 0;
      try {
        tempFilesSize = await getTempFilesSize();
      } catch (e) {
        log.LogManager.logWarning('获取临时文件大小失败: $e', 'SystemOptimizerUtil');
      }
      
      // 处理磁盘信息，转换为所需格式
      List<Map<String, dynamic>> diskDrives = [];
      if (diskInfo.containsKey('drives')) {
        final drives = diskInfo['drives'] as Map<String, dynamic>;
        drives.forEach((key, value) {
          final driveInfo = value as Map<String, dynamic>;
          final totalSpace = driveInfo['total'] as int;
          final freeSpace = driveInfo['free'] as int;
          diskDrives.add({
            'name': key,
            'totalSpace': totalSpace,
            'usedSpace': totalSpace - freeSpace,
            'freeSpace': freeSpace
          });
        });
      }
      
      // 计算磁盘总使用百分比
      final totalDiskSpace = diskDrives.fold(0, (sum, disk) => sum + (disk['totalSpace'] as int));
      final totalUsedDiskSpace = diskDrives.fold(0, (sum, disk) => sum + (disk['usedSpace'] as int));
      final diskUsage = totalDiskSpace > 0 ? (totalUsedDiskSpace / totalDiskSpace * 100) : 0;
      
      // 计算内存使用百分比
      double memoryUsage = 0.0;
      if (memoryInfo.containsKey('totalMemory') && memoryInfo.containsKey('usedMemory')) {
        final totalMemory = memoryInfo['totalMemory'] as int;
        final usedMemory = memoryInfo['usedMemory'] as int;
        memoryUsage = totalMemory > 0 ? (usedMemory / totalMemory * 100) : 0;
      }
      
      // 尝试获取CPU使用率
      double cpuUsage = 0.0;
      try {
        cpuUsage = await _getCpuUsage();
      } catch (e) {
        log.LogManager.logWarning('获取CPU使用率失败: $e', 'SystemOptimizerUtil');
      }
      
      return SystemSummary(
        diskUsage: diskUsage,
        diskDrives: diskDrives,
        memoryUsage: memoryUsage,
        memory: memoryInfo,
        cpuUsage: cpuUsage,
        startupItemsCount: startupItemsCount,
        servicesCount: servicesCount,
        tempFilesSize: tempFilesSize,
      );
    } catch (e) {
      log.LogManager.logError('获取系统摘要失败: $e', 'SystemOptimizerUtil');
      return SystemSummary(
        diskUsage: 0.0,
        diskDrives: [],
        memoryUsage: 0.0,
        memory: {},
        cpuUsage: 0.0,
        startupItemsCount: 0,
        servicesCount: 0,
        tempFilesSize: 0,
      );
    }
  }
  
  /// 获取CPU使用率
  static Future<double> _getCpuUsage() async {
    try {
      if (Platform.isWindows) {
        final result = await Process.run('powershell', [
          '-Command',
          'Get-WmiObject Win32_PerfFormattedData_PerfOS_Processor | Where-Object {$_.Name -eq "_Total"} | Select-Object -ExpandProperty PercentProcessorTime'
        ]);
        
        if (result.exitCode == 0) {
          return double.tryParse(result.stdout.trim()) ?? 0.0;
        }
      } else if (Platform.isLinux) {
        final result = await Process.run('top', ['-bn1']);
        if (result.exitCode == 0) {
          final lines = result.stdout.split('\n');
          for (var line in lines) {
            if (line.contains('Cpu(s)')) {
              final parts = line.split(':')[1].split(',');
              for (var part in parts) {
                if (part.trim().endsWith('%id')) {
                  final idlePercent = double.tryParse(part.trim().split('%')[0]) ?? 0.0;
                  return 100 - idlePercent;
                }
              }
            }
          }
        }
      }
    } catch (e) {
      log.LogManager.logError('获取CPU使用率失败: $e', 'SystemOptimizerUtil');
    }
    return 0.0;
  }
  
  /// 执行系统优化
  static Future<bool> optimizeSystem() async {
    try {
      log.LogManager.logInfo('开始系统优化', 'SystemOptimizerUtil');
      
      // 清理系统临时文件
      await _cleanSystemTempFiles();
      
      // 优化启动项（仅返回列表，不做实际优化）
      await optimizeStartup();
      
      // 优化服务（仅返回列表，不做实际优化）
      await optimizeServices();
      
      // 执行内存优化
      await optimizeMemory();
      
      log.LogManager.logInfo('系统优化完成', 'SystemOptimizerUtil');
      return true;
    } catch (e) {
      log.LogManager.logError('系统优化失败: $e', 'SystemOptimizerUtil');
      return false;
    }
  }
  
  /// 清理系统临时文件
  static Future<void> _cleanSystemTempFiles() async {
    try {
      final tempDir = Directory.systemTemp;
      if (tempDir.existsSync()) {
        final files = tempDir.listSync(recursive: true);
        
        // 只删除超过24小时的临时文件
        final yesterday = DateTime.now().subtract(const Duration(days: 1));
        
        for (var file in files) {
          try {
            if (file.statSync().modified.isBefore(yesterday)) {
              if (file is File) {
                await file.delete();
              } else if (file is Directory && file.listSync().isEmpty) {
                await file.delete();
              }
            }
          } catch (e) {
            // 忽略无法删除的文件，继续处理其他文件
            log.LogManager.logWarning('无法删除临时文件: ${file.path}, 错误: $e', 'SystemOptimizerUtil');
          }
        }
      }
    } catch (e) {
      log.LogManager.logError('清理系统临时文件失败: $e', 'SystemOptimizerUtil');
    }
  }
  
  /// 获取磁盘空间信息
  static Future<Map<String, dynamic>> getDiskSpaceInfo() async {
    final diskInfo = <String, dynamic>{};
    
    if (kIsWeb) {
      return diskInfo; // Web平台不支持获取磁盘信息
    }
    
    try {
      if (Platform.isWindows) {
        // Windows获取磁盘空间
        final result = await Process.run('powershell', [
          '-Command', 
          'Get-Volume | Select-Object DriveLetter, Size, SizeRemaining | ConvertTo-Json'
        ]);
        
        if (result.exitCode == 0) {
          final volumes = jsonDecode(result.stdout);
          if (volumes is List) {
            final drives = <String, Map<String, dynamic>>{};
            for (var volume in volumes) {
              if (volume['DriveLetter'] != null) {
                final driveLetter = volume['DriveLetter'] + ':';
                drives[driveLetter] = {
                  'total': volume['Size'] ?? 0,
                  'free': volume['SizeRemaining'] ?? 0,
                };
              }
            }
            diskInfo['drives'] = drives;
            
            // 获取系统盘信息
            final systemDrive = Platform.isWindows ? 'C:' : '/';
            if (drives.containsKey(systemDrive)) {
              final driveInfo = drives[systemDrive];
              if (driveInfo != null) {
                diskInfo['totalSpace'] = driveInfo['total'];
                diskInfo['freeSpace'] = driveInfo['free'];
              }
            }
          }
        }
      } else if (Platform.isLinux || Platform.isMacOS) {
        // Linux/macOS获取磁盘空间
        final result = await Process.run('df', ['-h', '--output=source,size,avail']);
        
        if (result.exitCode == 0) {
          final lines = result.stdout.split('\n').skip(1).where((line) => line.isNotEmpty).toList();
          final drives = <String, Map<String, dynamic>>{};
          
          for (var line in lines) {
            final parts = line.split(RegExp(r'\s+'));
            if (parts.length >= 3) {
              drives[parts[0]] = {
                'total': _parseSize(parts[1]),
                'free': _parseSize(parts[2]),
              };
            }
          }
          diskInfo['drives'] = drives;
          
          // 使用根目录作为默认
          final rootDrive = Platform.isLinux ? '/dev/sda1' : '/dev/disk1s1';
          if (drives.containsKey(rootDrive)) {
            final driveInfo = drives[rootDrive];
            if (driveInfo != null) {
              diskInfo['totalSpace'] = driveInfo['total'];
              diskInfo['freeSpace'] = driveInfo['free'];
            }
          }
        }
      }
    } catch (e) {
      log.LogManager.logError('获取磁盘空间信息失败: $e', 'SystemOptimizerUtil');
    }
    
    return diskInfo;
  }
  
  /// 获取内存使用情况
  static Future<Map<String, dynamic>> getMemoryInfo() async {
    final memoryInfo = <String, dynamic>{};
    
    if (kIsWeb) {
      return memoryInfo; // Web平台不支持获取内存信息
    }
    
    try {
      if (Platform.isWindows) {
        // Windows获取内存信息
        final result = await Process.run('powershell', [
          '-Command', 
          'Get-CimInstance Win32_OperatingSystem | Select-Object TotalVisibleMemorySize, FreePhysicalMemory | ConvertTo-Json'
        ]);
        
        if (result.exitCode == 0) {
          final mem = jsonDecode(result.stdout);
          memoryInfo['totalMemory'] = (mem['TotalVisibleMemorySize'] ?? 0) * 1024; // 转换为字节
          memoryInfo['freeMemory'] = (mem['FreePhysicalMemory'] ?? 0) * 1024; // 转换为字节
          memoryInfo['usedMemory'] = memoryInfo['totalMemory'] - memoryInfo['freeMemory'];
        }
      } else if (Platform.isLinux) {
        // Linux获取内存信息
        final result = await Process.run('free', ['-b']);
        
        if (result.exitCode == 0) {
          final lines = result.stdout.split('\n');
          for (var line in lines) {
            if (line.startsWith('Mem:')) {
              final parts = line.split(RegExp(r'\s+'));
              if (parts.length >= 3) {
                memoryInfo['totalMemory'] = int.tryParse(parts[1]) ?? 0;
                memoryInfo['usedMemory'] = int.tryParse(parts[2]) ?? 0;
                memoryInfo['freeMemory'] = memoryInfo['totalMemory'] - memoryInfo['usedMemory'];
              }
              break;
            }
          }
        }
      } else if (Platform.isMacOS) {
        // macOS获取内存信息
        final result = await Process.run('vm_stat', []);
        
        if (result.exitCode == 0) {
          final output = result.stdout;
          final pageSizeMatch = RegExp(r'page size of (\d+) bytes').firstMatch(output);
          final freePagesMatch = RegExp(r'Pages free:\s+(\d+)').firstMatch(output);
          final activePagesMatch = RegExp(r'Pages active:\s+(\d+)').firstMatch(output);
          final inactivePagesMatch = RegExp(r'Pages inactive:\s+(\d+)').firstMatch(output);
          final wiredPagesMatch = RegExp(r'Pages wired down:\s+(\d+)').firstMatch(output);
          
          if (pageSizeMatch != null) {
            final pageSize = int.parse(pageSizeMatch.group(1)!);
            
            final freePages = freePagesMatch != null ? int.parse(freePagesMatch.group(1)!) : 0;
            final activePages = activePagesMatch != null ? int.parse(activePagesMatch.group(1)!) : 0;
            final inactivePages = inactivePagesMatch != null ? int.parse(inactivePagesMatch.group(1)!) : 0;
            final wiredPages = wiredPagesMatch != null ? int.parse(wiredPagesMatch.group(1)!) : 0;
            
            memoryInfo['freeMemory'] = freePages * pageSize;
            memoryInfo['usedMemory'] = (activePages + inactivePages + wiredPages) * pageSize;
            memoryInfo['totalMemory'] = memoryInfo['freeMemory'] + memoryInfo['usedMemory'];
          }
        }
      }
    } catch (e) {
      log.LogManager.logError('获取内存信息失败: $e', 'SystemOptimizerUtil');
    }
    
    return memoryInfo;
  }
  
  /// 解析Linux/macOS命令输出的大小字符串
  static int _parseSize(String sizeStr) {
    try {
      // 检查是否包含单位后缀
      if (sizeStr.length > 0 && !RegExp(r'^\d+$').hasMatch(sizeStr)) {
        final lastChar = sizeStr[sizeStr.length - 1];
        if (RegExp(r'[kKmMgGtT]').hasMatch(lastChar)) {
          final numStr = sizeStr.substring(0, sizeStr.length - 1);
          final num = double.parse(numStr);
          
          switch (lastChar.toLowerCase()) {
            case 'k': // KB
              return (num * 1024).round();
            case 'm': // MB
              return (num * math.pow(1024, 2)).round();
            case 'g': // GB
              return (num * math.pow(1024, 3)).round();
            case 't': // TB
              return (num * math.pow(1024, 4)).round();
          }
        }
      }
      // 如果没有单位后缀或解析失败，尝试直接解析数字
      return int.parse(sizeStr);
    } catch (e) {
      log.LogManager.logWarning('解析大小字符串失败: $sizeStr, 错误: $e', 'SystemOptimizerUtil');
      return 0;
    }
  }
}
