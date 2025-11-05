// 系统监控工具类
import 'dart:async';
import 'dart:convert';
// 导入基础库
import 'package:flutter/foundation.dart' show kIsWeb;

import '../modules/log_manager.dart' as log;

// 对于非web平台使用dart:io
import 'dart:io' as io;

// 平台工具类 - 使用条件导入不同平台的实现
import 'platform_utils.dart' as platform_utils;

// 不再直接导入dart:html，所有平台相关功能都通过platform_utils提供

// 平台特定代码通过条件检查实现，避免直接导入web-only库

/// 系统监控工具类，提供系统各项指标的监控功能
class SystemMonitorUtil {
  // 性能监控相关
  static final Map<String, double> _previousCpuTimes = {};
  static DateTime? _lastCpuTimeUpdate;

  /// 获取当前CPU使用率
  static Future<double> getCpuUsage() async {
    try {
      if (!kIsWeb && io.Platform.isWindows) {
        try {
          // 在Windows上获取CPU使用率
          final result = await io.Process.run(
              'wmic', ['cpu', 'get', 'LoadPercentage', '/format:list']);
          if (result.exitCode == 0) {
            final output = result.stdout.toString().trim();
            final match = RegExp(r'LoadPercentage=(\d+)').firstMatch(output);
            if (match != null && match.group(1) != null) {
              final value = double.tryParse(match.group(1)!);
              if (value != null && value >= 0 && value <= 100) {
                return value;
              }
            }
          }
        } catch (e) {
          log.LogManager.logError('Windows获取CPU使用率失败: $e', 'SystemMonitorUtil');
          // 备用方法：使用PowerShell
          try {
            final result = await io.Process.run('powershell', [
              '-Command',
              '(Get-Counter "\\Processor(_Total)\\% Processor Time").CounterSamples.CookedValue'
            ]);
            if (result.exitCode == 0) {
              final output = result.stdout.toString().trim();
              final value = double.tryParse(output);
              if (value != null && value >= 0) {
                return value.clamp(0.0, 100.0);
              }
            }
          } catch (psError) {
            log.LogManager.logError(
                'PowerShell获取CPU使用率失败: $psError', 'SystemMonitorUtil');
          }
        }
      } else if (!kIsWeb && io.Platform.isLinux) {
        try {
          // 在Linux上获取CPU使用率
          return await _calculateLinuxCpuUsage();
        } catch (e) {
          log.LogManager.logError('Linux获取CPU使用率失败: $e', 'SystemMonitorUtil');
        }
      } else if (!kIsWeb && io.Platform.isMacOS) {
        try {
          // 在macOS上获取CPU使用率
          final result = await io.Process.run('top', ['-l', '1', '-n', '0']);
          if (result.exitCode == 0) {
            final output = result.stdout.toString();
            final match = RegExp(
                    r'CPU usage:\s+(\d+(?:\.\d+)?)%\s+user,\s+(\d+(?:\.\d+)?)%\s+sys,\s+(\d+(?:\.\d+)?)%\s+idle')
                .firstMatch(output);
            if (match != null && match.group(3) != null) {
              final idle = double.tryParse(match.group(3)!) ?? 0;
              final usage = 100.0 - idle;
              if (usage >= 0 && usage <= 100) {
                return usage;
              }
            }
          }
        } catch (e) {
          log.LogManager.logError('MacOS获取CPU使用率失败: $e', 'SystemMonitorUtil');
        }
      } else if (kIsWeb) {
        // Web平台特殊处理 - Web平台无法直接获取CPU使用率
        // 在Web平台上提供模拟数据或空值
        log.LogManager.logInfo('Web平台不支持CPU使用率监控', 'SystemMonitorUtil');
        return 0.0;
      }

      // 如果无法获取CPU使用率，返回默认值
      log.LogManager.logWarning('无法获取CPU使用率，返回默认值', 'SystemMonitorUtil');
      return 0.0;
    } catch (e) {
      log.LogManager.logError('获取CPU使用率异常: $e', 'SystemMonitorUtil');
      return 0.0;
    }
  }

  /// 计算Linux系统的CPU使用率
  static Future<double> _calculateLinuxCpuUsage() async {
    try {
      final result = await io.Process.run('cat', ['/proc/stat']);
      if (result.exitCode == 0 && result.stdout != null) {
        final output = result.stdout.toString();
        final cpuLine = output
            .split('\n')
            .firstWhere((line) => line.startsWith('cpu '), orElse: () => '');
        if (cpuLine.isNotEmpty) {
          final parts = cpuLine.split(RegExp('\\s+'));
          if (parts.length >= 5) {
            final user = double.tryParse(parts[1]) ?? 0;
            final nice = double.tryParse(parts[2]) ?? 0;
            final system = double.tryParse(parts[3]) ?? 0;
            final idle = double.tryParse(parts[4]) ?? 0;
            // 计算总的CPU时间
            final total = user + nice + system + idle;

            // 获取上次的CPU时间记录
            final previousTotal = _previousCpuTimes['total'] ?? 0;
            final previousIdle = _previousCpuTimes['idle'] ?? 0;

            // 计算差值
            final totalDiff = total - previousTotal;
            final idleDiff = idle - previousIdle;

            // 更新记录
            _previousCpuTimes['total'] = total;
            _previousCpuTimes['idle'] = idle;
            _lastCpuTimeUpdate = DateTime.now();

            // 计算CPU使用率
            if (totalDiff > 0) {
              final cpuUsage = (1.0 - idleDiff / totalDiff) * 100.0;
              return cpuUsage.clamp(0.0, 100.0);
            }
          }
        }
      }
      return 0.0;
    } catch (e) {
      log.LogManager.logError('计算Linux CPU使用率失败: $e', 'SystemMonitorUtil');
      return 0.0;
    }
  }

  /// 获取内存使用信息
  static Future<Map<String, dynamic>> getMemoryInfo() async {
    final memoryInfo = <String, dynamic>{};

    try {
      // Web平台特殊处理
      if (kIsWeb) {
        // Web平台无法直接获取内存信息
        // 在Web平台上提供模拟数据或空值
        memoryInfo['totalMemory'] = 8 * 1024 * 1024 * 1024; // 8GB默认内存
        memoryInfo['usedMemory'] = 4 * 1024 * 1024 * 1024; // 4GB已用内存
        memoryInfo['freeMemory'] = 4 * 1024 * 1024 * 1024; // 4GB可用内存
        memoryInfo['usagePercentage'] = 50.0;
        log.LogManager.logInfo('Web平台使用默认内存信息', 'SystemMonitorUtil');
        return memoryInfo;
      }

      // Windows平台
      if (io.Platform.isWindows) {
        try {
          // 在Windows上获取内存信息
          final result = await io.Process.run('wmic', [
            'OS',
            'get',
            'TotalVisibleMemorySize,FreePhysicalMemory',
            '/format:list'
          ]);
          if (result.exitCode == 0 && result.stdout != null) {
            final output = result.stdout.toString();

            // 解析输出获取总内存和可用内存
            final totalMatch =
                RegExp(r'TotalVisibleMemorySize=(\d+)').firstMatch(output);
            final freeMatch =
                RegExp(r'FreePhysicalMemory=(\d+)').firstMatch(output);

            if (totalMatch != null &&
                freeMatch != null &&
                totalMatch.group(1) != null &&
                freeMatch.group(1) != null) {
              final totalMemory = int.tryParse(totalMatch.group(1)!) ?? 0;
              final freeMemory = int.tryParse(freeMatch.group(1)!) ?? 0;

              // 转换为字节
              final totalMemoryBytes = totalMemory * 1024;
              final freeMemoryBytes = freeMemory * 1024;
              final usedMemoryBytes = totalMemoryBytes - freeMemoryBytes;

              memoryInfo['totalMemory'] = totalMemoryBytes;
              memoryInfo['usedMemory'] = usedMemoryBytes;
              memoryInfo['freeMemory'] = freeMemoryBytes;
              memoryInfo['usagePercentage'] = (totalMemory > 0)
                  ? (usedMemoryBytes / totalMemoryBytes * 100).clamp(0.0, 100.0)
                  : 0.0;
            }
          }
        } catch (e) {
          log.LogManager.logError('Windows获取内存信息失败: $e', 'SystemMonitorUtil');
          // 备用方法：使用PowerShell
          try {
            final psResult = await io.Process.run('powershell', [
              '-Command',
              '(Get-CimInstance Win32_OperatingSystem | Select-Object TotalVisibleMemorySize, FreePhysicalMemory | ConvertTo-Json)'
            ]);
            if (psResult.exitCode == 0 && psResult.stdout != null) {
              try {
                final jsonResult = jsonDecode(psResult.stdout.toString());
                if (jsonResult is Map<String, dynamic>) {
                  final totalMemory =
                      jsonResult['TotalVisibleMemorySize'] as int? ?? 0;
                  final freeMemory =
                      jsonResult['FreePhysicalMemory'] as int? ?? 0;

                  // 转换为字节
                  final totalMemoryBytes = totalMemory * 1024;
                  final freeMemoryBytes = freeMemory * 1024;
                  final usedMemoryBytes = totalMemoryBytes - freeMemoryBytes;

                  memoryInfo['totalMemory'] = totalMemoryBytes;
                  memoryInfo['usedMemory'] = usedMemoryBytes;
                  memoryInfo['freeMemory'] = freeMemoryBytes;
                  memoryInfo['usagePercentage'] = (totalMemory > 0)
                      ? (usedMemoryBytes / totalMemoryBytes * 100)
                          .clamp(0.0, 100.0)
                      : 0.0;
                }
              } catch (parseError) {
                log.LogManager.logError(
                    '解析PowerShell内存信息失败: $parseError', 'SystemMonitorUtil');
              }
            }
          } catch (psError) {
            log.LogManager.logError(
                'PowerShell获取内存信息失败: $psError', 'SystemMonitorUtil');
          }
        }
      } else if (io.Platform.isLinux) {
        try {
          // 在Linux上获取内存信息
          final result = await io.Process.run('cat', ['/proc/meminfo']);
          if (result.exitCode == 0 && result.stdout != null) {
            final output = result.stdout.toString();

            // 解析输出获取内存信息
            final totalMatch = RegExp(r'MemTotal:\s+(\d+)').firstMatch(output);
            final freeMatch = RegExp(r'MemFree:\s+(\d+)').firstMatch(output);
            final buffersMatch = RegExp(r'Buffers:\s+(\d+)').firstMatch(output);
            final cachedMatch = RegExp(r'Cached:\s+(\d+)').firstMatch(output);

            if (totalMatch != null && totalMatch.group(1) != null) {
              final totalMemory = int.tryParse(totalMatch.group(1)!) ?? 0;
              final freeMemory = freeMatch != null && freeMatch.group(1) != null
                  ? int.tryParse(freeMatch.group(1)!) ?? 0
                  : 0;
              final buffers =
                  buffersMatch != null && buffersMatch.group(1) != null
                      ? int.tryParse(buffersMatch.group(1)!) ?? 0
                      : 0;
              final cached = cachedMatch != null && cachedMatch.group(1) != null
                  ? int.tryParse(cachedMatch.group(1)!) ?? 0
                  : 0;

              // 转换为字节
              final totalMemoryBytes = totalMemory * 1024;
              final freeMemoryBytes = freeMemory * 1024;
              final buffersBytes = buffers * 1024;
              final cachedBytes = cached * 1024;

              // 计算实际可用内存（Linux中free+buffers+cached）
              final availableMemoryBytes =
                  freeMemoryBytes + buffersBytes + cachedBytes;
              final usedMemoryBytes = totalMemoryBytes - availableMemoryBytes;

              memoryInfo['totalMemory'] = totalMemoryBytes;
              memoryInfo['usedMemory'] = usedMemoryBytes;
              memoryInfo['freeMemory'] = availableMemoryBytes;
              memoryInfo['buffers'] = buffersBytes;
              memoryInfo['cached'] = cachedBytes;
              memoryInfo['usagePercentage'] = (totalMemory > 0)
                  ? (usedMemoryBytes / totalMemoryBytes * 100).clamp(0.0, 100.0)
                  : 0.0;
            }
          }
        } catch (e) {
          log.LogManager.logError('Linux获取内存信息失败: $e', 'SystemMonitorUtil');
        }
      } else if (io.Platform.isMacOS) {
        try {
          // 在MacOS上获取内存信息
          final sysctlResult = await io.Process.run('sysctl', ['hw.memsize']);
          final totalMemory =
              sysctlResult.exitCode == 0 && sysctlResult.stdout != null
                  ? int.tryParse(RegExp(r'\d+')
                              .firstMatch(sysctlResult.stdout.toString())
                              ?.group(0) ??
                          '0') ??
                      0
                  : 0;

          if (totalMemory > 0) {
            final vmResult = await io.Process.run('vm_stat', []);
            if (vmResult.exitCode == 0 && vmResult.stdout != null) {
              final output = vmResult.stdout.toString();

              // vm_stat输出的是页面数，每个页面4KB
              const int pageSize = 4096;

              final freePagesMatch =
                  RegExp(r'Pages free:\s+(\d+)').firstMatch(output);
              final freePages =
                  freePagesMatch != null && freePagesMatch.group(1) != null
                      ? int.tryParse(freePagesMatch.group(1)!) ?? 0
                      : 0;

              final freeMemory = freePages * pageSize;
              final usedMemory = totalMemory - freeMemory;

              memoryInfo['totalMemory'] = totalMemory;
              memoryInfo['usedMemory'] = usedMemory;
              memoryInfo['freeMemory'] = freeMemory;
              memoryInfo['usagePercentage'] =
                  (usedMemory / totalMemory * 100).clamp(0.0, 100.0);
            }
          }
        } catch (e) {
          log.LogManager.logError('MacOS获取内存信息失败: $e', 'SystemMonitorUtil');
        }
      }

      // 如果没有获取到任何数据，提供默认值
      if (memoryInfo.isEmpty) {
        log.LogManager.logWarning('未获取到内存信息，使用默认值', 'SystemMonitorUtil');
        // 提供合理的默认值
        memoryInfo['totalMemory'] = 8 * 1024 * 1024 * 1024; // 8GB默认内存
        memoryInfo['usedMemory'] = 4 * 1024 * 1024 * 1024; // 4GB已用内存
        memoryInfo['freeMemory'] = 4 * 1024 * 1024 * 1024; // 4GB可用内存
        memoryInfo['usagePercentage'] = 50.0;
      }

      log.LogManager.logInfo('获取内存信息成功', 'SystemMonitorUtil');
    } catch (e) {
      log.LogManager.logError('获取内存信息异常: $e', 'SystemMonitorUtil');
      // 发生异常时提供默认值，确保应用不会崩溃
      memoryInfo['totalMemory'] = 8 * 1024 * 1024 * 1024; // 8GB默认内存
      memoryInfo['usedMemory'] = 4 * 1024 * 1024 * 1024; // 4GB已用内存
      memoryInfo['freeMemory'] = 4 * 1024 * 1024 * 1024; // 4GB可用内存
      memoryInfo['usagePercentage'] = 50.0;
    }

    return memoryInfo;
  }

  /// 获取系统基本信息
  static Future<Map<String, String>> getSystemInfo() async {
    final systemInfo = <String, String>{};

    try {
      // Web平台特殊处理
      if (kIsWeb) {
        // 注意：Web平台仅在浏览器环境中运行，不支持文件系统操作
        systemInfo['os'] = 'Web浏览器';
        systemInfo['version'] = '浏览器环境';

        // 获取浏览器信息
        try {
          final userAgent = platform_utils.PlatformUtils.getUserAgent();
          if (userAgent.isNotEmpty) {
            systemInfo['browser'] = _detectBrowser(userAgent);
          } else {
            systemInfo['browser'] = '未知浏览器';
          }
        } catch (e) {
          systemInfo['browser'] = '未知浏览器';
        }

        // 获取屏幕信息
        try {
          final screenInfo = platform_utils.PlatformUtils.getScreenInfo();
          final width = screenInfo['width'];
          final height = screenInfo['height'];
          if (width != null && height != null) {
            systemInfo['screen'] = '${width}x$height';
          } else {
            systemInfo['screen'] = '未知';
          }
        } catch (e) {
          systemInfo['screen'] = '未知';
        }

        // 性能信息
        try {
          systemInfo['processor'] = '浏览器环境 (Web)';
          systemInfo['memory'] = '浏览器内存管理';
        } catch (e) {
          systemInfo['processor'] = '浏览器环境';
          systemInfo['memory'] = '未知';
        }
      }
      // Windows平台
      else if (!kIsWeb && io.Platform.isWindows) {
        // Windows系统信息
        systemInfo['os'] = 'Windows';

        // 获取Windows版本信息
        try {
          systemInfo['version'] = io.Platform.operatingSystemVersion;
          // 尝试获取更详细的Windows版本信息
          try {
            final result = await io.Process.run('powershell', [
              '-Command',
              '(Get-CimInstance Win32_OperatingSystem).Caption + " " + (Get-CimInstance Win32_OperatingSystem).Version'
            ]);
            if (result.exitCode == 0 && result.stdout != null) {
              final versionInfo = result.stdout.toString().trim();
              if (versionInfo.isNotEmpty) {
                systemInfo['version'] = versionInfo;
              }
            }
          } catch (psError) {
            // 忽略错误，使用之前获取的版本信息
          }
        } catch (e) {
          systemInfo['version'] = '未知版本';
          log.LogManager.logError('获取Windows版本信息失败: $e', 'SystemMonitorUtil');
        }

        // 获取处理器信息
        try {
          final result = await io.Process.run(
              'wmic', ['cpu', 'get', 'Name', '/format:list']);
          if (result.exitCode == 0 && result.stdout != null) {
            final output = result.stdout.toString().trim();
            final match = RegExp(r'Name=(.+)').firstMatch(output);
            if (match != null && match.group(1) != null) {
              systemInfo['processor'] = match.group(1)!.trim();
            } else {
              systemInfo['processor'] = '处理器信息';
            }
          } else {
            // 备用方法：使用PowerShell
            try {
              final psResult = await io.Process.run('powershell',
                  ['-Command', '(Get-CimInstance Win32_Processor).Name']);
              if (psResult.exitCode == 0 && psResult.stdout != null) {
                final processorInfo = psResult.stdout.toString().trim();
                if (processorInfo.isNotEmpty) {
                  systemInfo['processor'] = processorInfo;
                } else {
                  systemInfo['processor'] = '处理器信息';
                }
              }
            } catch (psError) {
              systemInfo['processor'] = '处理器信息';
              log.LogManager.logError(
                  'PowerShell获取处理器信息失败: $psError', 'SystemMonitorUtil');
            }
          }
        } catch (e) {
          systemInfo['processor'] = '未知处理器';
          log.LogManager.logError('获取处理器信息失败: $e', 'SystemMonitorUtil');
        }

        // 获取内存信息
        try {
          // 从getMemoryInfo方法获取总内存并格式化
          final memInfo = await getMemoryInfo();
          if (memInfo.containsKey('totalMemory')) {
            final totalMemoryBytes = memInfo['totalMemory'] as int;
            final totalMemoryGB =
                (totalMemoryBytes / (1024 * 1024 * 1024)).toStringAsFixed(2);
            systemInfo['memory'] = '$totalMemoryGB GB';
          } else {
            systemInfo['memory'] = '未知内存';
          }
        } catch (e) {
          systemInfo['memory'] = '未知内存';
          log.LogManager.logError('获取内存信息失败: $e', 'SystemMonitorUtil');
        }
      } else if (!kIsWeb && io.Platform.isLinux) {
        // Linux系统信息
        systemInfo['os'] = 'Linux';
        systemInfo['version'] = io.Platform.operatingSystemVersion;

        // 获取处理器信息
        try {
          // 获取处理器信息
          final result = await io.Process.run('cat', ['/proc/cpuinfo']);
          if (result.exitCode == 0 && result.stdout != null) {
            final output = result.stdout.toString();
            final modelMatch =
                RegExp(r'model name\s*:\s*(.+)').firstMatch(output);
            if (modelMatch != null && modelMatch.group(1) != null) {
              systemInfo['processor'] = modelMatch.group(1)!.trim();
            } else {
              systemInfo['processor'] = 'Linux处理器';
            }
          }
        } catch (e) {
          systemInfo['processor'] = 'Linux处理器';
          log.LogManager.logError('Linux获取处理器信息失败: $e', 'SystemMonitorUtil');
        }

        // 获取内存信息
        try {
          final memInfo = await getMemoryInfo();
          if (memInfo.containsKey('totalMemory')) {
            final totalMemoryBytes = memInfo['totalMemory'] as int;
            final totalMemoryGB =
                (totalMemoryBytes / (1024 * 1024 * 1024)).toStringAsFixed(2);
            systemInfo['memory'] = '$totalMemoryGB GB';
          } else {
            systemInfo['memory'] = 'Linux内存';
          }
        } catch (e) {
          systemInfo['memory'] = 'Linux内存';
          log.LogManager.logError('Linux获取内存信息失败: $e', 'SystemMonitorUtil');
        }
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // macOS系统信息
        systemInfo['os'] = 'macOS';
        systemInfo['version'] = io.Platform.operatingSystemVersion;

        // 获取处理器信息
        try {
          final result = await io.Process.run(
              'sysctl', ['-n', 'machdep.cpu.brand_string']);
          if (result.exitCode == 0 && result.stdout != null) {
            systemInfo['processor'] = result.stdout.toString().trim();
          } else {
            systemInfo['processor'] = 'macOS处理器';
          }
        } catch (e) {
          systemInfo['processor'] = 'macOS处理器';
          log.LogManager.logError('macOS获取处理器信息失败: $e', 'SystemMonitorUtil');
        }

        // 获取内存信息
        try {
          final memInfo = await getMemoryInfo();
          if (memInfo.containsKey('totalMemory')) {
            final totalMemoryBytes = memInfo['totalMemory'] as int;
            final totalMemoryGB =
                (totalMemoryBytes / (1024 * 1024 * 1024)).toStringAsFixed(2);
            systemInfo['memory'] = '$totalMemoryGB GB';
          } else {
            systemInfo['memory'] = 'macOS内存';
          }
        } catch (e) {
          systemInfo['memory'] = 'macOS内存';
          log.LogManager.logError('macOS获取内存信息失败: $e', 'SystemMonitorUtil');
        }
      } else {
        // 其他系统
        systemInfo['os'] = io.Platform.operatingSystem;
        systemInfo['version'] = io.Platform.operatingSystemVersion;
        systemInfo['processor'] = '未知处理器';
        systemInfo['memory'] = '未知内存';
      }
    } catch (e) {
      log.LogManager.logError('获取系统信息失败: $e', 'SystemMonitorUtil');
      // 设置默认值
      systemInfo['os'] = kIsWeb ? 'Web浏览器' : io.Platform.operatingSystem;
      systemInfo['version'] = '未知';
      systemInfo['processor'] = '未知';
      systemInfo['memory'] = '未知';
    }

    return systemInfo;
  }

  /// 获取磁盘I/O信息
  static Future<Map<String, dynamic>> getDiskIOInfo() async {
    final diskIOInfo = <String, dynamic>{};

    try {
      // Web平台特殊处理 - Web平台无法直接获取磁盘I/O信息
      if (kIsWeb) {
        // 在Web平台上提供模拟数据或空值
        diskIOInfo['readBytesPerSecond'] = 0;
        diskIOInfo['writeBytesPerSecond'] = 0;
        diskIOInfo['platform'] = 'Web';
        log.LogManager.logInfo('Web平台不支持磁盘I/O监控', 'SystemMonitorUtil');
        return diskIOInfo;
      }

      if (!kIsWeb && io.Platform.isWindows) {
        try {
          // 在Windows上获取磁盘I/O信息
          final result = await io.Process.run('powershell', [
            '-Command',
            'Get-Counter "\\PhysicalDisk(_Total)\\Disk Read Bytes/sec", "\\PhysicalDisk(_Total)\\Disk Write Bytes/sec" | Select-Object -ExpandProperty CounterSamples | Format-List Path, CookedValue'
          ]);

          if (result.exitCode == 0 && result.stdout != null) {
            final output = result.stdout.toString();

            // 解析输出获取读取和写入速度
            final readMatch = RegExp(
                    r'\\PhysicalDisk\(_Total\\Disk Read Bytes/sec.*?CookedValue\s+:\s+(\d+)')
                .firstMatch(output);
            final writeMatch = RegExp(
                    r'\\PhysicalDisk\(_Total\\Disk Write Bytes/sec.*?CookedValue\s+:\s+(\d+)')
                .firstMatch(output);

            if (readMatch != null &&
                writeMatch != null &&
                readMatch.group(1) != null &&
                writeMatch.group(1) != null) {
              diskIOInfo['readBytesPerSecond'] =
                  int.tryParse(readMatch.group(1)!) ?? 0;
              diskIOInfo['writeBytesPerSecond'] =
                  int.tryParse(writeMatch.group(1)!) ?? 0;
            }
          }
        } catch (e) {
          log.LogManager.logError(
              'Windows获取磁盘I/O信息失败: $e', 'SystemMonitorUtil');
        }
      } else if (!kIsWeb && io.Platform.isLinux) {
        try {
          // 在Linux上获取磁盘I/O信息
          final result = await io.Process.run('cat', ['/proc/diskstats']);

          if (result.exitCode == 0 && result.stdout != null) {
            final lines = result.stdout.toString().split('\n');
            int totalRead = 0, totalWrite = 0;

            for (final line in lines) {
              final parts = line.trim().split(RegExp('\\s+'));
              if (parts.length >= 14 && !parts[2].startsWith('loop')) {
                try {
                  totalRead += int.tryParse(parts[5]) ?? 0;
                  totalWrite += int.tryParse(parts[9]) ?? 0;
                } catch (parseError) {
                  // 忽略解析错误
                }
              }
            }

            diskIOInfo['readSectors'] = totalRead;
            diskIOInfo['writeSectors'] = totalWrite;
            // 假设每个扇区512字节
            diskIOInfo['readBytesPerSecond'] = totalRead * 512;
            diskIOInfo['writeBytesPerSecond'] = totalWrite * 512;
          }
        } catch (e) {
          log.LogManager.logError('Linux获取磁盘I/O信息失败: $e', 'SystemMonitorUtil');
        }
      } else if (!kIsWeb && io.Platform.isMacOS) {
        try {
          // 在macOS上获取磁盘I/O信息
          final result = await io.Process.run('iostat', ['-d']);

          if (result.exitCode == 0 && result.stdout != null) {
            final lines = result.stdout.toString().split('\n');
            for (int i = 0; i < lines.length - 2; i++) {
              if (lines[i].contains('disk0')) {
                try {
                  final parts = lines[i + 2].trim().split(RegExp('\\s+'));
                  if (parts.length >= 4) {
                    final readValue = double.tryParse(parts[2]) ?? 0;
                    final writeValue = double.tryParse(parts[3]) ?? 0;
                    // 转换为字节/秒
                    diskIOInfo['readBytesPerSecond'] = readValue * 1024;
                    diskIOInfo['writeBytesPerSecond'] = writeValue * 1024;
                  }
                } catch (parseError) {
                  log.LogManager.logError(
                      '解析macOS磁盘I/O数据失败: $parseError', 'SystemMonitorUtil');
                }
                break;
              }
            }
          }
        } catch (e) {
          log.LogManager.logError('MacOS获取磁盘I/O信息失败: $e', 'SystemMonitorUtil');
        }
      }

      // 如果没有获取到任何数据，提供默认值
      if (!diskIOInfo.containsKey('readBytesPerSecond')) {
        diskIOInfo['readBytesPerSecond'] = 0;
      }
      if (!diskIOInfo.containsKey('writeBytesPerSecond')) {
        diskIOInfo['writeBytesPerSecond'] = 0;
      }

      log.LogManager.logInfo('获取磁盘I/O信息成功', 'SystemMonitorUtil');
    } catch (e) {
      log.LogManager.logError('获取磁盘I/O信息异常: $e', 'SystemMonitorUtil');
      // 发生异常时提供默认值，确保应用不会崩溃
      diskIOInfo['readBytesPerSecond'] = 0;
      diskIOInfo['writeBytesPerSecond'] = 0;
    }

    return diskIOInfo;
  }

  /// 检测浏览器类型
  static String _detectBrowser(String userAgent) {
    try {
      if (userAgent.contains('Chrome')) {
        return 'Chrome';
      } else if (userAgent.contains('Firefox')) {
        return 'Firefox';
      } else if (userAgent.contains('Safari') &&
          !userAgent.contains('Chrome')) {
        return 'Safari';
      } else if (userAgent.contains('Edge')) {
        return 'Edge';
      } else if (userAgent.contains('MSIE') || userAgent.contains('Trident/')) {
        return 'Internet Explorer';
      } else {
        return '未知浏览器';
      }
    } catch (e) {
      return '未知浏览器';
    }
  }

  /// 获取进程列表信息
  static Future<List<Map<String, dynamic>>> getProcessList() async {
    final processList = <Map<String, dynamic>>[];

    try {
      // Web平台特殊处理 - Web平台无法直接获取进程信息
      if (kIsWeb) {
        log.LogManager.logInfo('Web平台不支持进程监控', 'SystemMonitorUtil');
        return processList;
      }

      if (!kIsWeb && io.Platform.isWindows) {
        try {
          // 在Windows上获取进程信息
          final result = await io.Process.run('powershell', [
            '-Command',
            'Get-Process | Select-Object Id, ProcessName, WorkingSet, CPU | ConvertTo-Json'
          ]);

          if (result.exitCode == 0 && result.stdout != null) {
            final output = result.stdout.toString();
            final List<dynamic> processesData = jsonDecode(output);

            for (final processData in processesData) {
              if (processData is Map<String, dynamic>) {
                final process = <String, dynamic>{
                  'pid': processData['Id'] ?? 0,
                  'name': processData['ProcessName'] ?? '未知进程',
                  'memoryUsage': processData['WorkingSet'] ?? 0,
                  'cpuUsage': processData['CPU'] ?? 0.0,
                };
                processList.add(process);
              }
            }
          }
        } catch (e) {
          log.LogManager.logError('Windows获取进程信息失败: $e', 'SystemMonitorUtil');
        }
      } else if (!kIsWeb && io.Platform.isLinux) {
        try {
          // 在Linux上获取进程信息
          final result = await io.Process.run('ps', [
            'aux',
          ]);

          if (result.exitCode == 0 && result.stdout != null) {
            final lines = result.stdout.toString().split('\n');
            // 跳过标题行
            for (int i = 1; i < lines.length; i++) {
              final line = lines[i].trim();
              if (line.isNotEmpty) {
                final parts = line.split(RegExp('\\s+'));
                if (parts.length >= 11) {
                  try {
                    final pid = int.tryParse(parts[1]) ?? 0;
                    final cpuUsage = double.tryParse(parts[2]) ?? 0.0;
                    final memoryUsage = double.tryParse(parts[3]) ?? 0.0;
                    final name = parts[10];

                    final process = <String, dynamic>{
                      'pid': pid,
                      'name': name,
                      'cpuUsage': cpuUsage,
                      'memoryUsage': memoryUsage * 1024 * 1024, // 转换为字节
                    };
                    processList.add(process);
                  } catch (parseError) {
                    // 忽略解析错误的行
                  }
                }
              }
            }
          }
        } catch (e) {
          log.LogManager.logError('Linux获取进程信息失败: $e', 'SystemMonitorUtil');
        }
      } else if (!kIsWeb && io.Platform.isMacOS) {
        try {
          // 在macOS上获取进程信息
          final result = await io.Process.run('ps', [
            '-Ao',
            'pid,pcpu,pmem,comm',
          ]);

          if (result.exitCode == 0 && result.stdout != null) {
            final lines = result.stdout.toString().split('\n');
            // 跳过标题行
            for (int i = 1; i < lines.length; i++) {
              final line = lines[i].trim();
              if (line.isNotEmpty) {
                final parts = line.split(RegExp('\\s+'));
                if (parts.length >= 4) {
                  try {
                    final pid = int.tryParse(parts[0]) ?? 0;
                    final cpuUsage = double.tryParse(parts[1]) ?? 0.0;
                    final memoryUsagePercent = double.tryParse(parts[2]) ?? 0.0;
                    final name = parts[3];

                    // 获取总内存以计算实际内存使用量
                    final memInfo = await getMemoryInfo();
                    final totalMemory = memInfo['totalMemory'] as int? ?? 0;
                    final memoryUsage =
                        (memoryUsagePercent / 100.0) * totalMemory;

                    final process = <String, dynamic>{
                      'pid': pid,
                      'name': name,
                      'cpuUsage': cpuUsage,
                      'memoryUsage': memoryUsage,
                    };
                    processList.add(process);
                  } catch (parseError) {
                    // 忽略解析错误的行
                  }
                }
              }
            }
          }
        } catch (e) {
          log.LogManager.logError('macOS获取进程信息失败: $e', 'SystemMonitorUtil');
        }
      }

      // 按内存使用率降序排序
      processList.sort((a, b) {
        final memA = a['memoryUsage'] as num? ?? 0;
        final memB = b['memoryUsage'] as num? ?? 0;
        return memB.compareTo(memA);
      });

      log.LogManager.logInfo(
          '获取进程列表成功，共${processList.length}个进程', 'SystemMonitorUtil');
    } catch (e) {
      log.LogManager.logError('获取进程列表异常: $e', 'SystemMonitorUtil');
    }

    return processList;
  }

  /// 终止指定的进程
  static Future<bool> terminateProcess(int pid) async {
    try {
      if (kIsWeb) {
        log.LogManager.logWarning('Web平台不支持终止进程操作', 'SystemMonitorUtil');
        return false;
      }

      bool result = false;

      if (io.Platform.isWindows) {
        final processResult =
            await io.Process.run('taskkill', ['/F', '/PID', '$pid']);
        result = processResult.exitCode == 0;
      } else if (io.Platform.isLinux || io.Platform.isMacOS) {
        final processResult = await io.Process.run('kill', ['$pid']);
        result = processResult.exitCode == 0;
      }

      if (result) {
        log.LogManager.logInfo('成功终止进程 $pid', 'SystemMonitorUtil');
      } else {
        log.LogManager.logError('终止进程 $pid 失败', 'SystemMonitorUtil');
      }

      return result;
    } catch (e) {
      log.LogManager.logError('终止进程异常: $e', 'SystemMonitorUtil');
      return false;
    }
  }
}
