// 系统监控工具类
import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../modules/log_manager.dart' as log;

// 对于非web平台使用dart:io
// 对于web平台，我们将提供替代实现
import 'dart:io' as io;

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
              'Get-Counter "\\Processor(_Total)\\% Processor Time" | Select-Object -ExpandProperty CounterSamples | Select-Object -ExpandProperty CookedValue'
            ]);
            if (result.exitCode == 0) {
              final output = result.stdout.toString().trim();
              final value = double.tryParse(output);
              if (value != null && value >= 0 && value <= 100) {
                return value;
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
          final result = await io.Process.run('cat', ['/proc/stat']);
          if (result.exitCode == 0) {
            final value = _calculateLinuxCpuUsage(result.stdout.toString());
            if (value >= 0 && value <= 100) {
              return value;
            }
          }
        } catch (e) {
          log.LogManager.logError('Linux获取CPU使用率失败: $e', 'SystemMonitorUtil');
        }
      } else if (!kIsWeb && io.Platform.isMacOS) {
        try {
          // 在MacOS上获取CPU使用率
          final result = await platform.Process.run('top', ['-l', '1', '-n', '0']);
          if (result.exitCode == 0) {
            final output = result.stdout.toString();
            final match = RegExp(
                    r'CPU usage:\s+(\d+\.\d+)%\s+user,\s+(\d+\.\d+)%\s+sys,\s+(\d+\.\d+)%\s+idle')
                .firstMatch(output);
            if (match != null &&
                match.group(1) != null &&
                match.group(2) != null) {
              final user = double.tryParse(match.group(1)!);
              final sys = double.tryParse(match.group(2)!);
              if (user != null && sys != null) {
                final total = user + sys;
                if (total >= 0 && total <= 100) {
                  return total;
                }
              }
            }
          }
        } catch (e) {
          log.LogManager.logError('MacOS获取CPU使用率失败: $e', 'SystemMonitorUtil');
        }
      }

      log.LogManager.logWarning('无法获取CPU使用率，返回默认值', 'SystemMonitorUtil');
      return 0.0;
    } catch (e) {
      log.LogManager.logError('获取CPU使用率异常: $e', 'SystemMonitorUtil');
      return 0.0;
    }
  }

  /// 计算Linux系统的CPU使用率
  static double _calculateLinuxCpuUsage(String statOutput) {
    try {
      final lines = statOutput.trim().split('\n');
      if (lines.isEmpty) return 0.0;

      // 解析第一行（总体CPU统计）
      final cpuLine = lines[0];
      final parts =
          cpuLine.split(' ').where((part) => part.isNotEmpty).toList();
      if (parts.length < 5) return 0.0;

      // user, nice, system, idle, iowait, irq, softirq, steal, guest, guest_nice
      final user = int.parse(parts[1]);
      final nice = int.parse(parts[2]);
      final system = int.parse(parts[3]);
      final idle = int.parse(parts[4]);
      final iowait = parts.length > 5 ? int.parse(parts[5]) : 0;
      final irq = parts.length > 6 ? int.parse(parts[6]) : 0;
      final softirq = parts.length > 7 ? int.parse(parts[7]) : 0;

      final totalCpuTime = user + nice + system + idle + iowait + irq + softirq;
      final idleTime = idle + iowait;

      final currentTime = DateTime.now();

      // 如果是第一次计算，或者时间间隔太短，返回0
      if (_previousCpuTimes.isEmpty || _lastCpuTimeUpdate == null) {
        _previousCpuTimes['total'] = totalCpuTime.toDouble();
        _previousCpuTimes['idle'] = idleTime.toDouble();
        _lastCpuTimeUpdate = currentTime;
        return 0.0;
      }

      // 计算时间差
      final timeDiff =
          currentTime.difference(_lastCpuTimeUpdate!).inMicroseconds;
      if (timeDiff < 1000000) {
        // 至少等待1秒
        return 0.0;
      }

      // 计算CPU使用率
      final totalDiff = totalCpuTime - _previousCpuTimes['total']!;
      final idleDiff = idleTime - _previousCpuTimes['idle']!;
      final usage = 100.0 * (1.0 - idleDiff / totalDiff);

      // 更新数据
      _previousCpuTimes['total'] = totalCpuTime.toDouble();
      _previousCpuTimes['idle'] = idleTime.toDouble();
      _lastCpuTimeUpdate = currentTime;

      return usage;
    } catch (e) {
      log.LogManager.logError('计算Linux CPU使用率失败: $e', 'SystemMonitorUtil');
      return 0.0;
    }
  }

  /// 获取内存使用信息
  static Future<Map<String, dynamic>> getMemoryInfo() async {
    final memoryInfo = <String, dynamic>{};

    try {
      if (!kIsWeb && platform.Platform.isWindows) {
        try {
          // 在Windows上获取内存信息
          final result = await io.Process.run('wmic', [
            'OS',
            'get',
            'TotalVisibleMemorySize,FreePhysicalMemory',
            '/format:list'
          ]);
          if (result.exitCode == 0 && result.stdout != null) {
            final output = result.stdout.toString().trim();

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

              if (totalMemory > 0) {
                final totalMemoryBytes = totalMemory * 1024; // 转换为字节
                final freeMemoryBytes = freeMemory * 1024;
                final usedMemoryBytes = totalMemoryBytes - freeMemoryBytes;

                memoryInfo['totalMemory'] = totalMemoryBytes;
                memoryInfo['usedMemory'] = usedMemoryBytes;
                memoryInfo['freeMemory'] = freeMemoryBytes;
                memoryInfo['usagePercentage'] =
                    (usedMemoryBytes / totalMemoryBytes * 100)
                        .clamp(0.0, 100.0);
              }
            }
          }
        } catch (e) {
          log.LogManager.logError('Windows获取内存信息失败: $e', 'SystemMonitorUtil');
          // 备用方法：使用PowerShell
          try {
            final result = await io.Process.run('powershell', [
              '-Command',
              '(Get-Ciminstance Win32_OperatingSystem | Select-Object TotalVisibleMemorySize, FreePhysicalMemory | ConvertTo-Json)'
            ]);
            if (result.exitCode == 0 && result.stdout != null) {
              final output = result.stdout.toString().trim();
              // 简单的JSON解析，避免依赖dart:convert可能的问题
              final totalMatch = RegExp(r'TotalVisibleMemorySize\s*:\s*(\d+)')
                  .firstMatch(output);
              final freeMatch =
                  RegExp(r'FreePhysicalMemory\s*:\s*(\d+)').firstMatch(output);

              if (totalMatch != null &&
                  freeMatch != null &&
                  totalMatch.group(1) != null &&
                  freeMatch.group(1) != null) {
                final totalMemory = int.tryParse(totalMatch.group(1)!) ?? 0;
                final freeMemory = int.tryParse(freeMatch.group(1)!) ?? 0;

                if (totalMemory > 0) {
                  final totalMemoryBytes = totalMemory * 1024;
                  final freeMemoryBytes = freeMemory * 1024;
                  final usedMemoryBytes = totalMemoryBytes - freeMemoryBytes;

                  memoryInfo['totalMemory'] = totalMemoryBytes;
                  memoryInfo['usedMemory'] = usedMemoryBytes;
                  memoryInfo['freeMemory'] = freeMemoryBytes;
                  memoryInfo['usagePercentage'] =
                      (usedMemoryBytes / totalMemoryBytes * 100)
                          .clamp(0.0, 100.0);
                }
              }
            }
          } catch (psError) {
            log.LogManager.logError(
                'PowerShell获取内存信息失败: $psError', 'SystemMonitorUtil');
          }
        }
      } else if (!kIsWeb && platform.Platform.isLinux) {
        try {
          // 在Linux上获取内存信息
          final result = await io.Process.run('cat', ['/proc/meminfo']);
          if (result.exitCode == 0 && result.stdout != null) {
            final output = result.stdout.toString();

            final totalMatch = RegExp(r'MemTotal:\s+(\d+)').firstMatch(output);
            final freeMatch = RegExp(r'MemFree:\s+(\d+)').firstMatch(output);
            final buffersMatch = RegExp(r'Buffers:\s+(\d+)').firstMatch(output);
            final cachedMatch = RegExp(r'Cached:\s+(\d+)').firstMatch(output);

            if (totalMatch != null &&
                freeMatch != null &&
                totalMatch.group(1) != null &&
                freeMatch.group(1) != null) {
              final totalMemory = int.tryParse(totalMatch.group(1)!) ?? 0;
              final freeMemory = int.tryParse(freeMatch.group(1)!) ?? 0;
              final buffers =
                  buffersMatch != null && buffersMatch.group(1) != null
                      ? int.tryParse(buffersMatch.group(1)!) ?? 0
                      : 0;
              final cached = cachedMatch != null && cachedMatch.group(1) != null
                  ? int.tryParse(cachedMatch.group(1)!) ?? 0
                  : 0;

              if (totalMemory > 0) {
                final totalMemoryBytes = totalMemory * 1024; // 转换为字节
                final freeMemoryBytes = freeMemory * 1024;
                final buffersBytes = buffers * 1024;
                final cachedBytes = cached * 1024;

                // Linux的可用内存包括free、buffers和cached
                final availableMemoryBytes =
                    freeMemoryBytes + buffersBytes + cachedBytes;
                final usedMemoryBytes = totalMemoryBytes - availableMemoryBytes;

                memoryInfo['totalMemory'] = totalMemoryBytes;
                memoryInfo['usedMemory'] = usedMemoryBytes;
                memoryInfo['freeMemory'] = freeMemoryBytes;
                memoryInfo['buffers'] = buffersBytes;
                memoryInfo['cached'] = cachedBytes;
                memoryInfo['availableMemory'] = availableMemoryBytes;
                memoryInfo['usagePercentage'] =
                    (usedMemoryBytes / totalMemoryBytes * 100)
                        .clamp(0.0, 100.0);
              }
            }
          }
        } catch (e) {
          log.LogManager.logError('Linux获取内存信息失败: $e', 'SystemMonitorUtil');
        }
      } else if (!kIsWeb && platform.Platform.isMacOS) {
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
        systemInfo['os'] = 'Web浏览器';
        systemInfo['version'] = '浏览器环境';
        
        // 获取浏览器信息
        try {
          final userAgent = html.window.navigator.userAgent;
          systemInfo['browser'] = _detectBrowser(userAgent);
        } catch (e) {
          systemInfo['browser'] = '未知浏览器';
        }
        
        // 获取屏幕信息
        try {
          final screen = html.window.screen;
          systemInfo['screen'] = '${screen?.width}x${screen?.height}';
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
      else if (!kIsWeb && platform.Platform.isWindows) {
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
          final result = 
              await io.Process.run('wmic', ['cpu', 'get', 'Name', '/format:list']);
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
              final psResult = await platform.Process.run('powershell',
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
      } else if (!kIsWeb && platform.Platform.isLinux) {
        // Linux系统信息
        systemInfo['os'] = 'Linux';
        systemInfo['version'] = io.Platform.operatingSystemVersion;

        // 获取处理器信息
        try {// 获取处理器信息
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
      } else if (!kIsWeb && platform.Platform.isMacOS) {
        // macOS系统信息
        systemInfo['os'] = 'macOS';
        systemInfo['version'] = platform.Platform.operatingSystemVersion;

        // 获取处理器信息
        try {
          final result = 
              await io.Process.run('sysctl', ['-n', 'machdep.cpu.brand_string']);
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
        systemInfo['version'] = platform.Platform.operatingSystemVersion;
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
      
      if (!kIsWeb && platform.Platform.isWindows) {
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
          log.LogManager.logError('Windows获取磁盘I/O信息失败: $e', 'SystemMonitorUtil');
        }
      } else if (!kIsWeb && platform.Platform.isLinux) {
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
      } else if (!kIsWeb && platform.Platform.isMacOS) {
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
      } else if (userAgent.contains('Safari') && !userAgent.contains('Chrome')) {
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
}
