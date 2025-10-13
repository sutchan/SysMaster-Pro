import 'dart:async';
import 'dart:io';
import '../modules/log_manager.dart';

/// 系统监控工具类，提供系统各项指标的监控功能
class SystemMonitorUtil {
  // 性能监控相关
  static final Map<String, double> _previousCpuTimes = {};
  static DateTime? _lastCpuTimeUpdate;

  /// 获取当前CPU使用率
  static Future<double> getCpuUsage() async {
    try {
      if (Platform.isWindows) {
        // 在Windows上获取CPU使用率
        final result = await Process.run('wmic', ['cpu', 'get', 'LoadPercentage', '/format:list']);
        if (result.exitCode == 0) {
          final output = result.stdout.toString().trim();
          final match = RegExp(r'LoadPercentage=(\d+)').firstMatch(output);
          if (match != null) {
            return double.parse(match.group(1)!);
          }
        }
      } else if (Platform.isLinux) {
        // 在Linux上获取CPU使用率
        final result = await Process.run('cat', ['/proc/stat']);
        if (result.exitCode == 0) {
          return _calculateLinuxCpuUsage(result.stdout.toString());
        }
      } else if (Platform.isMacOS) {
        // 在MacOS上获取CPU使用率
        final result = await Process.run('top', ['-l', '1', '-n', '0']);
        if (result.exitCode == 0) {
          final output = result.stdout.toString();
          final match = RegExp(r'CPU usage:\s+(\d+\.\d+)%\s+user,\s+(\d+\.\d+)%\s+sys,\s+(\d+\.\d+)%\s+idle').firstMatch(output);
          if (match != null) {
            final user = double.parse(match.group(1)!);
            final sys = double.parse(match.group(2)!);
            return user + sys; // 返回总的CPU使用率
          }
        }
      }

      LogManager.logWarning('无法获取CPU使用率', 'SystemMonitorUtil');
      return 0.0;
    } catch (e) {
      LogManager.logError('获取CPU使用率失败: $e', 'SystemMonitorUtil');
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
      final parts = cpuLine.split(' ').where((part) => part.isNotEmpty).toList();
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
      final timeDiff = currentTime.difference(_lastCpuTimeUpdate!).inMicroseconds;
      if (timeDiff < 1000000) { // 至少等待1秒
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
      LogManager.logError('计算Linux CPU使用率失败: $e', 'SystemMonitorUtil');
      return 0.0;
    }
  }

  /// 获取内存使用信息
  static Future<Map<String, dynamic>> getMemoryInfo() async {
    final memoryInfo = <String, dynamic>{};

    try {
      if (Platform.isWindows) {
        // 在Windows上获取内存信息
        final result = await Process.run('wmic', ['OS', 'get', 'TotalVisibleMemorySize,FreePhysicalMemory', '/format:list']);
        if (result.exitCode == 0) {
          final output = result.stdout.toString().trim();

          final totalMatch = RegExp(r'TotalVisibleMemorySize=(\d+)').firstMatch(output);
          final freeMatch = RegExp(r'FreePhysicalMemory=(\d+)').firstMatch(output);

          if (totalMatch != null && freeMatch != null) {
            final totalMemory = int.parse(totalMatch.group(1)!) * 1024; // 转换为字节
            final freeMemory = int.parse(freeMatch.group(1)!) * 1024;
            final usedMemory = totalMemory - freeMemory;

            memoryInfo['totalMemory'] = totalMemory;
            memoryInfo['usedMemory'] = usedMemory;
            memoryInfo['freeMemory'] = freeMemory;
            memoryInfo['usagePercentage'] = totalMemory > 0 ? (usedMemory / totalMemory * 100) : 0;
          }
        }
      } else if (Platform.isLinux) {
        // 在Linux上获取内存信息
        final result = await Process.run('cat', ['/proc/meminfo']);
        if (result.exitCode == 0) {
          final output = result.stdout.toString();

          final totalMatch = RegExp(r'MemTotal:\s+(\d+)').firstMatch(output);
          final freeMatch = RegExp(r'MemFree:\s+(\d+)').firstMatch(output);
          final buffersMatch = RegExp(r'Buffers:\s+(\d+)').firstMatch(output);
          final cachedMatch = RegExp(r'Cached:\s+(\d+)').firstMatch(output);

          if (totalMatch != null && freeMatch != null) {
            final totalMemory = int.parse(totalMatch.group(1)!) * 1024; // 转换为字节
            final freeMemory = int.parse(freeMatch.group(1)!) * 1024;
            final buffers = buffersMatch != null ? int.parse(buffersMatch.group(1)!) * 1024 : 0;
            final cached = cachedMatch != null ? int.parse(cachedMatch.group(1)!) * 1024 : 0;

            // Linux的可用内存包括free、buffers和cached
            final availableMemory = freeMemory + buffers + cached;
            final usedMemory = totalMemory - availableMemory;

            memoryInfo['totalMemory'] = totalMemory;
            memoryInfo['usedMemory'] = usedMemory;
            memoryInfo['freeMemory'] = freeMemory;
            memoryInfo['buffers'] = buffers;
            memoryInfo['cached'] = cached;
            memoryInfo['availableMemory'] = availableMemory;
            memoryInfo['usagePercentage'] = totalMemory > 0 ? (usedMemory / totalMemory * 100) : 0;
          }
        }
      } else if (Platform.isMacOS) {
        // 在MacOS上获取内存信息
        final result = await Process.run('vm_stat', []);
        if (result.exitCode == 0) {
          final output = result.stdout.toString();

          // vm_stat输出的是页面数，每个页面4KB
          final pageSize = 4096;

          final freePagesMatch = RegExp(r'Pages free:\s+(\d+)').firstMatch(output);
          final activePagesMatch = RegExp(r'Pages active:\s+(\d+)').firstMatch(output);
          final inactivePagesMatch = RegExp(r'Pages inactive:\s+(\d+)').firstMatch(output);
          final speculativePagesMatch = RegExp(r'Pages speculative:\s+(\d+)').firstMatch(output);
          final throttledPagesMatch = RegExp(r'Pages throttled:\s+(\d+)').firstMatch(output);
          final wiredPagesMatch = RegExp(r'Pages wired down:\s+(\d+)').firstMatch(output);

          // 获取总内存
          final sysctlResult = await Process.run('sysctl', ['hw.memsize']);
          final totalMemory = sysctlResult.exitCode == 0
              ? int.parse(RegExp(r'\\d+').firstMatch(sysctlResult.stdout.toString())?.group(0) ?? '0')
              : 0;

          if (totalMemory > 0) {
            final freePages = freePagesMatch != null ? int.parse(freePagesMatch.group(1)!) : 0;
            final activePages = activePagesMatch != null ? int.parse(activePagesMatch.group(1)!) : 0;
            final inactivePages = inactivePagesMatch != null ? int.parse(inactivePagesMatch.group(1)!) : 0;
            final speculativePages = speculativePagesMatch != null ? int.parse(speculativePagesMatch.group(1)!) : 0;
            final throttledPages = throttledPagesMatch != null ? int.parse(throttledPagesMatch.group(1)!) : 0;
            final wiredPages = wiredPagesMatch != null ? int.parse(wiredPagesMatch.group(1)!) : 0;

            final freeMemory = freePages * pageSize;
            final usedMemory = totalMemory - freeMemory;

            memoryInfo['totalMemory'] = totalMemory;
            memoryInfo['usedMemory'] = usedMemory;
            memoryInfo['freeMemory'] = freeMemory;
            memoryInfo['activeMemory'] = activePages * pageSize;
            memoryInfo['inactiveMemory'] = inactivePages * pageSize;
            memoryInfo['speculativeMemory'] = speculativePages * pageSize;
            memoryInfo['throttledMemory'] = throttledPages * pageSize;
            memoryInfo['wiredMemory'] = wiredPages * pageSize;
            memoryInfo['usagePercentage'] = totalMemory > 0 ? (usedMemory / totalMemory * 100) : 0;
          }
        }
      }

      LogManager.logInfo('获取内存信息成功', 'SystemMonitorUtil');
    } catch (e) {
      LogManager.logError('获取内存信息失败: $e', 'SystemMonitorUtil');
    }

    return memoryInfo;
  }

  /// 获取磁盘I/O信息
  static Future<Map<String, dynamic>> getDiskIOInfo() async {
    final diskIOInfo = <String, dynamic>{};

    try {
      if (Platform.isWindows) {
        // 在Windows上获取磁盘I/O信息
        final result = await Process.run('powershell', [
          '-Command',
          'Get-Counter "\\PhysicalDisk(_Total)\\Disk Read Bytes/sec", "\\PhysicalDisk(_Total)\\Disk Write Bytes/sec" | Select-Object -ExpandProperty CounterSamples | Format-List Path, CookedValue'
        ]);
        
        if (result.exitCode == 0) {
          final output = result.stdout.toString();
          
          // 解析输出获取读取和写入速度
          final readMatch = RegExp(r'\\PhysicalDisk\(_Total\\Disk Read Bytes/sec.*?CookedValue\s+:\s+(\d+)').firstMatch(output);
          final writeMatch = RegExp(r'\\PhysicalDisk\(_Total\\Disk Write Bytes/sec.*?CookedValue\s+:\s+(\d+)').firstMatch(output);
          
          if (readMatch != null && writeMatch != null) {
            diskIOInfo['readBytesPerSecond'] = int.parse(readMatch.group(1)!);
            diskIOInfo['writeBytesPerSecond'] = int.parse(writeMatch.group(1)!);
          }
        }
      } else if (Platform.isLinux) {
        // 在Linux上获取磁盘I/O信息
        final result = await Process.run('cat', ['/proc/diskstats']);
        
        if (result.exitCode == 0) {
          final lines = result.stdout.toString().split('\n');
          int totalRead = 0, totalWrite = 0;
          
          for (final line in lines) {
            final parts = line.trim().split(RegExp('\\s+'));
            if (parts.length >= 14 && !parts[2].startsWith('loop')) {
              totalRead += int.parse(parts[5]);
              totalWrite += int.parse(parts[9]);
            }
          }
          
          diskIOInfo['readSectors'] = totalRead;
          diskIOInfo['writeSectors'] = totalWrite;
          // 假设每个扇区512字节
          diskIOInfo['readBytesPerSecond'] = totalRead * 512;
          diskIOInfo['writeBytesPerSecond'] = totalWrite * 512;
        }
      } else if (Platform.isMacOS) {
        // 在macOS上获取磁盘I/O信息
        final result = await Process.run('iostat', ['-d']);
        
        if (result.exitCode == 0) {
          final lines = result.stdout.toString().split('\n');
          for (int i = 0; i < lines.length; i++) {
            if (lines[i].contains('disk0')) {
              final parts = lines[i + 2].trim().split(RegExp('\\s+'));
              if (parts.length >= 4) {
                // 转换为字节/秒
                diskIOInfo['readBytesPerSecond'] = double.parse(parts[2]) * 1024;
                diskIOInfo['writeBytesPerSecond'] = double.parse(parts[3]) * 1024;
              }
              break;
            }
          }
        }
      }
      
      LogManager.logInfo('获取磁盘I/O信息成功', 'SystemMonitorUtil');
    } catch (e) {
      LogManager.logError('获取磁盘I/O信息失败: $e', 'SystemMonitorUtil');
    }

    return diskIOInfo;
  }
}