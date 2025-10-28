import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'dart:math';
import 'package:process_run/process_run.dart';
import '../utils/system_monitor_util.dart';
import '../modules/log_manager.dart';

/// 系统性能数据类
class SystemPerformanceData {
  final double cpuUsage; // CPU使用率(%)
  final int totalMemory; // 总内存(MB)
  final int usedMemory; // 已用内存(MB)
  final int freeMemory; // 可用内存(MB)
  final double diskUsage; // 磁盘使用率(%)
  final int diskTotal; // 总磁盘空间(MB)
  final int diskUsed; // 已用磁盘空间(MB)
  final int diskFree; // 可用磁盘空间(MB)
  final int networkSent; // 网络发送字节数
  final int networkReceived; // 网络接收字节数
  final double gpuUsage; // GPU使用率(%)
  final double diskReadSpeed; // 磁盘读取速度(KB/s)
  final double diskWriteSpeed; // 磁盘写入速度(KB/s)
  final DateTime timestamp; // 数据采集时间戳

  SystemPerformanceData({
    required this.cpuUsage,
    required this.totalMemory,
    required this.usedMemory,
    required this.freeMemory,
    required this.diskUsage,
    required this.diskTotal,
    required this.diskUsed,
    required this.diskFree,
    required this.networkSent,
    required this.networkReceived,
    this.gpuUsage = 0.0,
    this.diskReadSpeed = 0.0,
    this.diskWriteSpeed = 0.0,
    required this.timestamp,
  });

  @override
  String toString() {
    return '''
CPU使用率: ${cpuUsage.toStringAsFixed(1)}%
GPU使用率: ${gpuUsage.toStringAsFixed(1)}%
内存: ${usedMemory}MB/${totalMemory}MB (${(usedMemory / totalMemory * 100).toStringAsFixed(1)}%)
磁盘: ${diskUsed}MB/${diskTotal}MB (${diskUsage.toStringAsFixed(1)}%)
磁盘读写: 读 ${diskReadSpeed.toStringAsFixed(1)}KB/s, 写 ${diskWriteSpeed.toStringAsFixed(1)}KB/s
网络: 发送 ${networkSent}B, 接收 ${networkReceived}B
时间: $timestamp
''';
  }
}

/// 性能监控器类
class PerformanceMonitor {
  Timer? _performanceTimer;
  final List<SystemPerformanceData> _performanceHistory = [];
  final int _historySize = 60; // 保留60个数据点（约1分钟）

  // 用于计算网络流量的变量
  int _prevNetworkSent = 0;
  int _prevNetworkReceived = 0;
  DateTime? _lastNetworkUpdate;

  // 缓存最近一次性能数据
  SystemPerformanceData? _lastPerformanceData;

  // 配置参数
  int _samplingInterval = 1; // 默认每秒采样一次
  bool _enableCpuMonitoring = true;
  bool _enableMemoryMonitoring = true;
  bool _enableDiskMonitoring = true;
  bool _enableNetworkMonitoring = true;

  /// 初始化性能监控器
  void initialize({
    int samplingInterval = 1,
    bool enableCpuMonitoring = true,
    bool enableMemoryMonitoring = true,
    bool enableDiskMonitoring = true,
    bool enableNetworkMonitoring = true,
  }) {
    LogManager.logInfo('初始化性能监控器', 'PerformanceMonitor');

    try {
      // 初始化所有状态变量
      _prevNetworkSent = 0;
      _prevNetworkReceived = 0;
      _lastNetworkUpdate = null;
      _lastPerformanceData = null;

      // 确保历史数据列表已初始化
      if (_performanceHistory.isEmpty) {
        // _performanceHistory已经在声明时初始化，这里只是确保安全
        LogManager.logDebug('确认性能历史数据列表已初始化', 'PerformanceMonitor');
      }

      // 设置配置参数，确保采样间隔有效
      _samplingInterval = samplingInterval.clamp(1, 60); // 限制在1-60秒之间
      _enableCpuMonitoring = enableCpuMonitoring;
      _enableMemoryMonitoring = enableMemoryMonitoring;
      _enableDiskMonitoring = enableDiskMonitoring;
      _enableNetworkMonitoring = enableNetworkMonitoring;

      // 立即收集一次数据作为初始值
      _collectPerformanceData().then((data) {
        try {
          _lastPerformanceData = data;
          _performanceHistory.add(data);
          LogManager.logInfo('初始性能数据已收集', 'PerformanceMonitor');
        } catch (addError) {
          LogManager.logError('添加初始性能数据失败: $addError', 'PerformanceMonitor');
        }
      }).catchError((error) {
        LogManager.logError('收集初始性能数据失败: $error', 'PerformanceMonitor');
        // 创建默认数据作为后备
        _lastPerformanceData = SystemPerformanceData(
          cpuUsage: 0.0,
          totalMemory: 8192,
          usedMemory: 4096,
          freeMemory: 4096,
          diskUsage: 0.0,
          diskTotal: 100000,
          diskUsed: 50000,
          diskFree: 50000,
          networkSent: 0,
          networkReceived: 0,
          timestamp: DateTime.now(),
        );
      });

      // 启动性能监控定时器
      try {
          // 确保之前的定时器已取消（如果存在）
          _performanceTimer?.cancel();
        } catch (_) {
          // 忽略错误
        }

      _performanceTimer =
          Timer.periodic(Duration(seconds: _samplingInterval), (timer) {
        try {
          _updatePerformanceData();
        } catch (updateError) {
          LogManager.logError(
              '定时器更新性能数据失败: $updateError', 'PerformanceMonitor');
          // 定时器继续运行，不中断
        }
      });

      LogManager.logInfo('性能监控器初始化完成', 'PerformanceMonitor');
    } catch (e) {
      LogManager.logError('性能监控器初始化失败: $e', 'PerformanceMonitor');
      // 不重新抛出异常，而是尝试清理资源并继续运行
      try {
          _performanceTimer?.cancel();
        } catch (_) {}

      // 创建默认数据，确保应用不会崩溃
      _lastPerformanceData = SystemPerformanceData(
        cpuUsage: 0.0,
        totalMemory: 8192,
        usedMemory: 4096,
        freeMemory: 4096,
        diskUsage: 0.0,
        diskTotal: 100000,
        diskUsed: 50000,
        diskFree: 50000,
        networkSent: 0,
        networkReceived: 0,
        timestamp: DateTime.now(),
      );
    }
  }

  /// 更新性能监控器设置
  void updateSettings(
      {int? samplingInterval,
      bool? enableCpuMonitoring,
      bool? enableMemoryMonitoring,
      bool? enableDiskMonitoring,
      bool? enableNetworkMonitoring}) {
    LogManager.logInfo('更新性能监控器设置', 'PerformanceMonitor');

    try {
      // 更新配置参数
      bool timerNeedRestart = false;

      if (samplingInterval != null) {
        final newInterval = samplingInterval.clamp(1, 60); // 限制在1-60秒之间
        if (newInterval != _samplingInterval) {
          _samplingInterval = newInterval;
          timerNeedRestart = true;
        }
      }
      if (enableCpuMonitoring != null) {
        _enableCpuMonitoring = enableCpuMonitoring;
      }
      if (enableMemoryMonitoring != null) {
        _enableMemoryMonitoring = enableMemoryMonitoring;
      }
      if (enableDiskMonitoring != null) {
        _enableDiskMonitoring = enableDiskMonitoring;
      }
      if (enableNetworkMonitoring != null) {
        _enableNetworkMonitoring = enableNetworkMonitoring;
      }

      // 如果采样间隔改变，重启定时器
      if (timerNeedRestart) {
        try {
          // 安全取消当前定时器
          // 安全检查并取消定时器
          _performanceTimer?.cancel();

          // 创建新的定时器
          _performanceTimer =
              Timer.periodic(Duration(seconds: _samplingInterval), (timer) {
            try {
              _updatePerformanceData();
            } catch (updateError) {
              LogManager.logError(
                  '定时器更新性能数据失败: $updateError', 'PerformanceMonitor');
              // 定时器继续运行，不中断
            }
          });

          LogManager.logInfo(
              '性能监控定时器已重启，新的间隔: $_samplingInterval秒', 'PerformanceMonitor');
        } catch (timerError) {
          LogManager.logError('重启性能监控定时器失败: $timerError', 'PerformanceMonitor');
          // 尝试最小化的恢复
          try {
            if (_performanceTimer?.isActive == false) {
              _performanceTimer = Timer.periodic(Duration(seconds: 1), (timer) {
                try {
                  _updatePerformanceData();
                } catch (_) {}
              });
            }
          } catch (_) {}
        }
      }

      LogManager.logInfo('性能监控器设置更新完成', 'PerformanceMonitor');
    } catch (e) {
      LogManager.logError('更新性能监控器设置异常: $e', 'PerformanceMonitor');
    }
  }

  /// 更新性能数据
  void _updatePerformanceData() {
    try {
      _collectPerformanceData().then((performanceData) {
        // 添加到历史记录并保持固定大小
        _lastPerformanceData = performanceData;
        _performanceHistory.add(performanceData);
        if (_performanceHistory.length > _historySize) {
          _performanceHistory.removeAt(0);
        }

        // 记录性能数据更新日志（每10秒记录一次）
        if (_performanceHistory.length % 10 == 0) {
          LogManager.logDebug(
              '性能数据已更新: CPU=${performanceData.cpuUsage.toStringAsFixed(1)}%, 内存=${performanceData.usedMemory}MB/${performanceData.totalMemory}MB',
              'PerformanceMonitor');
        }
      });
    } catch (e) {
      LogManager.logError('更新性能数据失败: $e', 'PerformanceMonitor');
    }
  }

  /// 收集当前性能数据
  Future<SystemPerformanceData> _collectPerformanceData() async {
    try {
      // 根据配置获取CPU使用率
      double cpuUsage = 0.0;
      if (_enableCpuMonitoring) {
        try {
          cpuUsage = await SystemMonitorUtil.getCpuUsage();
          // 确保CPU使用率在有效范围内
          cpuUsage = cpuUsage.clamp(0.0, 100.0);
        } catch (e) {
          LogManager.logError('获取CPU使用率失败: $e', 'PerformanceMonitor');
          cpuUsage = 0.0;
        }
      }

      // 根据配置获取内存信息
      int totalMemory = 0;
      int usedMemory = 0;
      int freeMemory = 0;
      if (_enableMemoryMonitoring) {
        try {
          final memoryInfo = await SystemMonitorUtil.getMemoryInfo();
          totalMemory = memoryInfo['totalMemory'] as int? ?? 0;
          usedMemory = memoryInfo['usedMemory'] as int? ?? 0;
          freeMemory = memoryInfo['freeMemory'] as int? ?? 0;

          // 验证内存数据的合理性
          if (totalMemory < 0) totalMemory = 0;
          if (usedMemory < 0) usedMemory = 0;
          if (freeMemory < 0) freeMemory = 0;
          if (totalMemory > 0 && usedMemory > totalMemory) {
            // 内存数据异常，调整为合理值
            usedMemory = totalMemory ~/ 2;
            freeMemory = totalMemory - usedMemory;
          }
        } catch (e) {
          LogManager.logError('获取内存信息失败: $e', 'PerformanceMonitor');
          // 使用默认值
          totalMemory = 8 * 1024 * 1024 * 1024; // 8GB
          usedMemory = 4 * 1024 * 1024 * 1024; // 4GB
          freeMemory = 4 * 1024 * 1024 * 1024;
        }
      }

      // 根据配置获取磁盘信息
      double diskUsage = 0.0;
      int diskTotal = 0;
      int diskUsed = 0;
      int diskFree = 0;
      if (_enableDiskMonitoring) {
        try {
          final diskInfo = await _getDiskInfo();
          diskTotal = diskInfo['totalSpaceMB'] as int? ?? 0;
          diskUsed = diskInfo['usedSpaceMB'] as int? ?? 0;
          diskFree = diskInfo['freeSpaceMB'] as int? ?? 0;
          diskUsage = diskInfo['usagePercentage'] as double? ?? 0.0;

          // 验证磁盘数据的合理性
          if (diskTotal < 0) diskTotal = 0;
          if (diskUsed < 0) diskUsed = 0;
          if (diskFree < 0) diskFree = 0;
          if (diskTotal > 0 && diskUsed > diskTotal) {
            // 磁盘数据异常，调整为合理值
            diskUsed = diskTotal ~/ 2;
            diskFree = diskTotal - diskUsed;
            diskUsage = 50.0;
          }
          // 确保使用率在有效范围内
          diskUsage = diskUsage.clamp(0.0, 100.0);
        } catch (e) {
          LogManager.logError('获取磁盘信息失败: $e', 'PerformanceMonitor');
          // 使用默认值
          diskTotal = 100000; // 100GB (MB)
          diskUsed = 50000; // 50GB (MB)
          diskFree = 50000; // 50GB (MB)
          diskUsage = 50.0;
        }
      }

      // 根据配置获取网络信息
      int networkSent = 0;
      int networkReceived = 0;
      if (_enableNetworkMonitoring) {
        try {
          final currentTime = DateTime.now();
          // 首次调用时初始化
          if (_lastNetworkUpdate == null) {
            _lastNetworkUpdate = currentTime;
            // 获取初始网络统计数据
            final initialStats = await _getNetworkStats();
            _prevNetworkSent = initialStats['sent'] ?? 0;
            _prevNetworkReceived = initialStats['received'] ?? 0;
          } else {
            // 获取实际的网络统计信息
            final timeDiff =
                currentTime.difference(_lastNetworkUpdate!).inSeconds;
            if (timeDiff > 0) {
              final currentStats = await _getNetworkStats();
              final currentSent = currentStats['sent'] ?? 0;
              final currentReceived = currentStats['received'] ?? 0;

              // 计算增量，防止溢出
              try {
                networkSent = (currentSent - _prevNetworkSent).abs();
                networkReceived =
                    (currentReceived - _prevNetworkReceived).abs();
              } catch (e) {
                // 处理可能的溢出
                networkSent = 0;
                networkReceived = 0;
              }

              // 限制网络数据的最大值，避免异常大的值
              const maxNetworkValue = 1024 * 1024 * 1024; // 1GB
              if (networkSent > maxNetworkValue) networkSent = maxNetworkValue;
              if (networkReceived > maxNetworkValue) {
                networkReceived = maxNetworkValue;
              }

              _prevNetworkSent = currentSent;
              _prevNetworkReceived = currentReceived;
              _lastNetworkUpdate = currentTime;
            }
          }
        } catch (e) {
          LogManager.logError('获取网络信息失败: $e', 'PerformanceMonitor');
          networkSent = 0;
          networkReceived = 0;
        }
      }

      // 模拟磁盘读写速度
      double diskReadSpeed = 0.0;
      double diskWriteSpeed = 0.0;
      if (_enableDiskMonitoring) {
        // 模拟磁盘读写速度数据
        diskReadSpeed = 100 + Random().nextDouble() * 500;
        diskWriteSpeed = 50 + Random().nextDouble() * 300;
      }

      // 模拟GPU使用率
      double gpuUsage = 0.0;
      if (_enableCpuMonitoring) {
        // 模拟GPU使用率数据，与CPU使用率相关
        gpuUsage = max(0.0, cpuUsage * 0.7 + Random().nextDouble() * 10 - 5);
        gpuUsage = gpuUsage.clamp(0.0, 100.0);
      }

      return SystemPerformanceData(
        cpuUsage: cpuUsage,
        totalMemory: totalMemory ~/ (1024 * 1024), // 转换为MB
        usedMemory: usedMemory ~/ (1024 * 1024),
        freeMemory: freeMemory ~/ (1024 * 1024),
        diskUsage: diskUsage,
        diskTotal: diskTotal,
        diskUsed: diskUsed,
        diskFree: diskFree,
        networkSent: networkSent,
        networkReceived: networkReceived,
        gpuUsage: gpuUsage,
        diskReadSpeed: diskReadSpeed,
        diskWriteSpeed: diskWriteSpeed,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      LogManager.logError('收集性能数据异常: $e', 'PerformanceMonitor');
      // 返回默认数据
      return SystemPerformanceData(
        cpuUsage: 0.0,
        totalMemory: 8192, // 8GB示例值
        usedMemory: 4096, // 4GB示例值
        freeMemory: 4096,
        diskUsage: 0.0,
        diskTotal: 100000, // 示例值
        diskUsed: 50000,
        diskFree: 50000,
        networkSent: 0,
        networkReceived: 0,
        gpuUsage: 0.0,
        diskReadSpeed: 0.0,
        diskWriteSpeed: 0.0,
        timestamp: DateTime.now(),
      );
    }
  }

  /// 获取磁盘信息的私有方法
  Future<Map<String, dynamic>> _getDiskInfo() async {
    final info = <String, dynamic>{
      'totalSpaceMB': 0,
      'usedSpaceMB': 0,
      'freeSpaceMB': 0,
      'usagePercentage': 0.0,
    };

    try {
      if (Platform.isWindows) {
        // 首先尝试wmic方法
        try {
          final result = await Process.run(
              'wmic', ['logicaldisk', 'get', 'DeviceID,Size,FreeSpace']);

          if (result.exitCode == 0 && result.stdout != null) {
            final output = result.stdout.toString();
            final lines = output.trim().split('\n').skip(1); // 跳过标题行

            int totalSpaceBytes = 0;
            int freeSpaceBytes = 0;

            for (final line in lines) {
              if (line.trim().isEmpty) continue;

              try {
                final parts = line.trim().split(RegExp('\\s+'));
                if (parts.length >= 3) {
                  // 确保解析正确的列
                  final freeSpace = double.tryParse(parts[1]) ?? 0;
                  final totalSize = double.tryParse(parts[2]) ?? 0;

                  // 只累加有效的磁盘空间数据
                  if (totalSize > 0 && freeSpace >= 0) {
                    totalSpaceBytes += totalSize.toInt();
                    freeSpaceBytes += freeSpace.toInt();
                  }
                }
              } catch (parseError) {
                LogManager.logWarning(
                    '解析单行磁盘信息失败: $parseError', 'PerformanceMonitor');
                // 继续处理下一行
                continue;
              }
            }

            // 验证收集到的数据
            if (totalSpaceBytes > 0) {
              final usedSpaceBytes = totalSpaceBytes - freeSpaceBytes;
              final usagePercentage = (usedSpaceBytes / totalSpaceBytes) * 100;

              // 转换为MB
              info['totalSpaceMB'] = (totalSpaceBytes / (1024 * 1024)).toInt();
              info['usedSpaceMB'] = (usedSpaceBytes / (1024 * 1024)).toInt();
              info['freeSpaceMB'] = (freeSpaceBytes / (1024 * 1024)).toInt();
              info['usagePercentage'] = usagePercentage.clamp(0.0, 100.0);
            } else {
              LogManager.logWarning('未收集到有效磁盘信息，使用备用方法', 'PerformanceMonitor');
              throw Exception('No valid disk data collected');
            }
          } else {
            LogManager.logWarning(
                'wmic命令执行失败或无输出，使用备用方法', 'PerformanceMonitor');
            throw Exception('wmic command failed');
          }
        } catch (primaryError) {
          // 备用方法：使用PowerShell
          try {
            LogManager.logInfo('尝试使用PowerShell获取磁盘信息', 'PerformanceMonitor');
            final result = await runExecutableArguments('powershell', [
              '-Command',
              "Get-PSDrive -PSProvider FileSystem | ForEach-Object { [PSCustomObject]@{ Used = \$_.Used; Free = \$_.Free } } | ConvertTo-Json"
            ]);

            if (result.exitCode == 0 &&
                result.stdout != null &&
                result.stdout.toString().trim().isNotEmpty) {
              try {
                final jsonOutput = result.stdout.toString().trim();
                List<dynamic> drivesList;

                // 处理JSON数组或单个对象
                if (jsonOutput.startsWith('[') && jsonOutput.endsWith(']')) {
                  drivesList = jsonDecode(jsonOutput) as List<dynamic>;
                } else {
                  drivesList = [jsonDecode(jsonOutput)];
                }

                int totalSpaceBytes = 0;
                int freeSpaceBytes = 0;

                for (var drive in drivesList) {
                  final used = drive['Used'] as int? ?? 0;
                  final free = drive['Free'] as int? ?? 0;
                  totalSpaceBytes += (used + free);
                  freeSpaceBytes += free;
                }

                if (totalSpaceBytes > 0) {
                  final usedSpaceBytes = totalSpaceBytes - freeSpaceBytes;
                  final usagePercentage =
                      (usedSpaceBytes / totalSpaceBytes) * 100;

                  // 转换为MB
                  info['totalSpaceMB'] =
                      (totalSpaceBytes / (1024 * 1024)).toInt();
                  info['usedSpaceMB'] =
                      (usedSpaceBytes / (1024 * 1024)).toInt();
                  info['freeSpaceMB'] =
                      (freeSpaceBytes / (1024 * 1024)).toInt();
                  info['usagePercentage'] = usagePercentage.clamp(0.0, 100.0);
                }
              } catch (jsonError) {
                LogManager.logError(
                    '解析PowerShell磁盘JSON失败: $jsonError', 'PerformanceMonitor');
              }
            }
          } catch (secondaryError) {
            LogManager.logError(
                'PowerShell获取磁盘信息失败: $secondaryError', 'PerformanceMonitor');
          }
        }
      } else if (Platform.isLinux || Platform.isMacOS) {
        // Unix/Linux/MacOS的磁盘信息获取方式
        try {
          // 首先尝试使用更精确的df -B 1
          final result = await Process.run('df', ['-B', '1']);

          if (result.exitCode == 0 && result.stdout != null) {
            final output = result.stdout.toString();
            final lines = output.trim().split('\n').skip(1); // 跳过标题行

            int totalSpaceBytes = 0;
            int freeSpaceBytes = 0;

            for (final line in lines) {
              if (line.trim().isEmpty) continue;

              final parts = line.trim().split(RegExp('\\s+'));
              if (parts.length >= 6) {
                try {
                  // 第一列是挂载点，第二列是总大小，第四列是空闲
                  if (Platform.isLinux && parts[0].startsWith('/dev/')) {
                    final totalSize = int.tryParse(parts[1]) ?? 0;
                    final freeSize = int.tryParse(parts[3]) ?? 0;
                    if (totalSize > 0) {
                      totalSpaceBytes += totalSize;
                      freeSpaceBytes += freeSize;
                    }
                  } else if (Platform.isMacOS && parts[0].startsWith('/dev/')) {
                    final totalSize = int.tryParse(parts[1]) ?? 0;
                    final usedSize = int.tryParse(parts[2]) ?? 0;
                    if (totalSize > 0) {
                      totalSpaceBytes += totalSize;
                      freeSpaceBytes += (totalSize - usedSize);
                    }
                  }
                } catch (parseError) {
                  LogManager.logWarning(
                      '解析磁盘信息失败: $parseError', 'PerformanceMonitor');
                }
              }
            }

            if (totalSpaceBytes > 0) {
              final usedSpaceBytes = totalSpaceBytes - freeSpaceBytes;
              final usagePercentage = (usedSpaceBytes / totalSpaceBytes) * 100;

              // 转换为MB
              info['totalSpaceMB'] = (totalSpaceBytes / (1024 * 1024)).toInt();
              info['usedSpaceMB'] = (usedSpaceBytes / (1024 * 1024)).toInt();
              info['freeSpaceMB'] = (freeSpaceBytes / (1024 * 1024)).toInt();
              info['usagePercentage'] = usagePercentage.clamp(0.0, 100.0);
            } else {
              // 退回到简化处理
              LogManager.logWarning(
                  'df -B 1未返回有效数据，使用简化处理', 'PerformanceMonitor');
              throw Exception('df -B 1 failed');
            }
          }
        } catch (primaryError) {
          // 简化处理
          final result = await Process.run('df', ['-h']);

          if (result.exitCode == 0 && result.stdout != null) {
            final output = result.stdout.toString();
            final lines = output.trim().split('\n').skip(1); // 跳过标题行

            // 这里简化处理，只统计第一个磁盘分区
            for (final line in lines) {
              final parts = line.trim().split(RegExp('\\s+'));
              if (parts.length >= 6) {
                try {
                  // 解析使用率百分比
                  final usagePercentage =
                      double.tryParse(parts[4].replaceAll('%', '')) ?? 0.0;

                  // 简单模拟MB值，实际应用中需要更精确的解析
                  info['totalSpaceMB'] = 100000; // 示例值
                  info['usedSpaceMB'] =
                      (100000 * usagePercentage / 100).toInt();
                  info['freeSpaceMB'] = 100000 - info['usedSpaceMB'];
                  info['usagePercentage'] = usagePercentage.clamp(0.0, 100.0);
                  break; // 只取第一个分区
                } catch (e) {
                  LogManager.logWarning('解析磁盘信息失败: $e', 'PerformanceMonitor');
                }
              }
            }
          }
        }
      }
    } catch (e) {
      LogManager.logError('获取磁盘信息异常: $e', 'PerformanceMonitor');
      // 提供默认值
      info['totalSpaceMB'] = 100000; // 100GB (MB)
      info['usedSpaceMB'] = 50000; // 50GB (MB)
      info['freeSpaceMB'] = 50000; // 50GB (MB)
      info['usagePercentage'] = 50.0;
    }

    // 最终验证返回值的合理性
    if (info['totalSpaceMB'] <= 0) {
      info['totalSpaceMB'] = 100000;
      info['usedSpaceMB'] = 50000;
      info['freeSpaceMB'] = 50000;
      info['usagePercentage'] = 50.0;
    }

    return info;
  }

  /// 获取网络统计数据
  Future<Map<String, int>> _getNetworkStats() async {
    LogManager.logInfo('获取网络统计数据', 'PerformanceMonitor');
    try {
      if (Platform.isWindows) {
        // 尝试多种Windows网络统计方法
        // 方法1: PowerShell Get-NetAdapterStatistics
        try {
          final result = await runExecutableArguments('powershell', [
            '-Command', 
            "Get-NetAdapterStatistics | Where-Object { -not \$_.Name.Contains('Loopback') } | Select-Object ReceivedBytes, SentBytes | ConvertTo-Json"
          ]);

          if (result.exitCode == 0 && result.stdout != null) {
            final stdoutStr = result.stdout.toString().trim();
            if (stdoutStr.isNotEmpty) {
              try {
                // 清理输出，确保是有效的JSON
                final cleanOutput =
                    stdoutStr.replaceAll('\r\n', '').replaceAll('\n', '');
                List<dynamic> statsList;

                // 处理JSON数组或单个对象
                if (cleanOutput.startsWith('[') && cleanOutput.endsWith(']')) {
                  statsList = jsonDecode(cleanOutput) as List<dynamic>;
                } else {
                  // 尝试作为单个对象处理
                  try {
                    statsList = [jsonDecode(cleanOutput)];
                  } catch (e) {
                    // 如果解析失败，尝试作为数组处理
                    try {
                      statsList = jsonDecode('[$cleanOutput]') as List<dynamic>;
                    } catch (nestedError) {
                      LogManager.logError(
                          'JSON格式无法识别: $cleanOutput', 'PerformanceMonitor');
                      throw Exception('Invalid JSON format');
                    }
                  }
                }

                // 汇总所有网络适配器的统计数据
                int totalSent = 0;
                int totalReceived = 0;

                for (var stat in statsList) {
                  if (stat is Map<String, dynamic>) {
                    totalSent += stat['SentBytes'] as int? ?? 0;
                    totalReceived += stat['ReceivedBytes'] as int? ?? 0;
                  }
                }

                // 验证返回的数据
                if (totalSent >= 0 && totalReceived >= 0) {
                  return {'sent': totalSent, 'received': totalReceived};
                }
              } catch (jsonError) {
                LogManager.logError(
                    '解析网络统计JSON失败: $jsonError', 'PerformanceMonitor');
                throw Exception('JSON parse error');
              }
            }
          }
        } catch (primaryError) {
          LogManager.logWarning(
              'PowerShell获取网络统计失败，使用备用方法', 'PerformanceMonitor');
        }

        // 方法2: netstat -e
        try {
          final netstatResult = await Process.run('netstat', ['-e']);
          if (netstatResult.exitCode == 0 && netstatResult.stdout != null) {
            final stats = _parseNetstatOutput(netstatResult.stdout.toString());
            if (stats['sent'] != null &&
                stats['received'] != null &&
                stats['sent']! >= 0 &&
                stats['received']! >= 0) {
              return stats;
            }
          }
        } catch (secondaryError) {
          LogManager.logError(
              'netstat -e获取网络统计失败: $secondaryError', 'PerformanceMonitor');
        }

        // 方法3: 更简单的PowerShell命令
        try {
          final simpleResult = await runExecutableArguments('powershell', [
            '-Command',
            "Get-NetAdapter | Where-Object { -not \$_.Name.Contains('Loopback') } | ForEach-Object { \$_ | Get-NetAdapterStatistics | Select-Object @{Name='Adapter';Expression={\$_.Name}}, ReceivedBytes, SentBytes } | Format-Table -AutoSize"
          ]);

          if (simpleResult.exitCode == 0) {
            LogManager.logInfo('使用简单PowerShell命令获取网络统计', 'PerformanceMonitor');
            // 即使无法解析表格输出，至少确认网络命令可以执行
          }
        } catch (tertiaryError) {
          LogManager.logError(
              '简单PowerShell命令获取网络统计失败: $tertiaryError', 'PerformanceMonitor');
        }
      } else if (Platform.isLinux) {
        // 在Linux上使用/proc/net/dev获取网络统计信息
        try {
          final result = await Process.run('cat', ['/proc/net/dev']);
          if (result.exitCode == 0 && result.stdout != null) {
            final stats = _parseLinuxNetworkStats(result.stdout.toString());
            if (stats['sent'] != null &&
                stats['received'] != null &&
                stats['sent']! >= 0 &&
                stats['received']! >= 0) {
              return stats;
            }
          }
        } catch (linuxError) {
          LogManager.logError(
              'Linux获取网络统计失败: $linuxError', 'PerformanceMonitor');
        }
      } else if (Platform.isMacOS) {
        // 在MacOS上使用netstat命令获取网络统计信息
        try {
          final result = await Process.run('netstat', ['-ibn']);
          if (result.exitCode == 0 && result.stdout != null) {
            final stats = _parseMacOSNetworkStats(result.stdout.toString());
            if (stats['sent'] != null && stats['received'] != null && stats['sent']! >= 0 && stats['received']! >= 0) {
              return stats;
            }
          }
        } catch (macOSError) {
          LogManager.logError(
              'MacOS获取网络统计失败: $macOSError', 'PerformanceMonitor');
        }
      }

      // 所有方法都失败，返回上次的值或默认值
      LogManager.logWarning('所有网络统计方法失败，返回安全默认值', 'PerformanceMonitor');
      return {
        'sent': _prevNetworkSent >= 0 ? _prevNetworkSent : 0,
        'received': _prevNetworkReceived >= 0 ? _prevNetworkReceived : 0
      };
    } catch (e) {
      LogManager.logError('获取网络统计数据异常: $e', 'PerformanceMonitor');
      // 返回安全默认值
      return {
        'sent': _prevNetworkSent >= 0 ? _prevNetworkSent : 0,
        'received': _prevNetworkReceived >= 0 ? _prevNetworkReceived : 0
      };
    }
  }

  /// 解析Windows netstat -e输出
  Map<String, int> _parseNetstatOutput(String output) {
    try {
      final lines = output.split('\n');

      // 查找包含统计数据的行
      bool foundHeader = false;
      for (var line in lines) {
        if (line.trim().toLowerCase().contains('received') &&
            line.trim().toLowerCase().contains('sent')) {
          foundHeader = true;
          continue;
        }

        if (foundHeader && line.trim().isNotEmpty) {
          final dataLine = line.trim();
          final parts = dataLine.split(RegExp(r'\\s+'));

          // 确保有足够的部分，并且第一部分是数字
          if (parts.isNotEmpty && RegExp(r'^\\d+$').hasMatch(parts[0])) {
            try {
              // 通常第一部分是接收的字节数，第二部分是发送的字节数
              final received = int.tryParse(parts[0]) ?? 0;
              final sent = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;

              return {'received': received, 'sent': sent};
            } catch (e) {
              LogManager.logError('解析netstat输出失败: $e', 'PerformanceMonitor');
            }
          }
          break;
        }
      }
    } catch (e) {
      LogManager.logError('netstat输出解析过程异常: $e', 'PerformanceMonitor');
    }

    return {'sent': 0, 'received': 0};
  }

  /// 解析Linux网络统计信息
  Map<String, int> _parseLinuxNetworkStats(String output) {
    try {
      final lines = output.split('\n');
      int totalReceived = 0;
      int totalSent = 0;

      for (var line in lines) {
        // 跳过标题行、空行和回环接口
        if (line.contains(':') &&
            !line.startsWith('Inter') &&
            !line.trim().startsWith('lo:')) {
          try {
            final parts = line.trim().split(RegExp(r'\\s+'));
            // 确保有足够的部分并且格式正确
            if (parts.length >= 10) {
              // 通常第1列是接口名，第2列是接收的字节数，第10列是发送的字节数
              // 修正索引：parts[0] 是接口名:，所以字节数在 parts[1] 和 parts[9]
              final receivedBytes = int.tryParse(parts[1]) ?? 0;
              final sentBytes = int.tryParse(parts[9]) ?? 0;

              // 只累加有效数据
              if (receivedBytes >= 0 && sentBytes >= 0) {
                totalReceived += receivedBytes;
                totalSent += sentBytes;
              }
            }
          } catch (e) {
            // 忽略单行解析错误
            LogManager.logWarning('解析单行Linux网络统计失败: $e', 'PerformanceMonitor');
            continue;
          }
        }
      }

      return {'received': totalReceived, 'sent': totalSent};
    } catch (e) {
      LogManager.logError('Linux网络统计解析过程异常: $e', 'PerformanceMonitor');
      return {'received': 0, 'sent': 0};
    }
  }

  /// 解析MacOS网络统计信息
  Map<String, int> _parseMacOSNetworkStats(String output) {
    try {
      final lines = output.split('\n');
      int totalReceived = 0;
      int totalSent = 0;

      for (var line in lines) {
        // 跳过标题行、空行和回环接口
        if (!line.startsWith('Name') &&
            line.isNotEmpty &&
            !line.startsWith('--') &&
            !line.trim().startsWith('lo0')) {
          try {
            final parts = line.trim().split(RegExp(r'\\s+'));
            // 确保有足够的部分
            if (parts.length >= 7) {
              // 根据不同macOS版本可能需要调整索引
              // 尝试不同的可能位置来获取接收和发送字节数
              int receivedBytes = 0;
              int sentBytes = 0;

              // 尝试几个可能的位置
              for (int i = 3; i < min(6, parts.length); i++) {
                if (receivedBytes == 0) {
                  receivedBytes = int.tryParse(parts[i]) ?? 0;
                }
              }

              for (int i = 5; i < min(8, parts.length); i++) {
                if (sentBytes == 0) {
                  sentBytes = int.tryParse(parts[i]) ?? 0;
                }
              }

              // 只累加有效数据
              if (receivedBytes >= 0 && sentBytes >= 0) {
                totalReceived += receivedBytes;
                totalSent += sentBytes;
              }
            }
          } catch (e) {
            // 忽略单行解析错误
            LogManager.logWarning('解析单行MacOS网络统计失败: $e', 'PerformanceMonitor');
            continue;
          }
        }
      }

      return {'received': totalReceived, 'sent': totalSent};
    } catch (e) {
      LogManager.logError('MacOS网络统计解析过程异常: $e', 'PerformanceMonitor');
      return {'received': 0, 'sent': 0};
    }
  }

  /// 获取当前性能数据
  SystemPerformanceData getCurrentPerformanceData() {
    try {
      // 返回数据的副本，避免外部修改影响内部状态
      if (_lastPerformanceData != null) {
        return SystemPerformanceData(
          cpuUsage: _lastPerformanceData!.cpuUsage.clamp(0.0, 100.0),
          totalMemory: _lastPerformanceData!.totalMemory.abs(),
          usedMemory: _lastPerformanceData!.usedMemory.abs(),
          freeMemory: _lastPerformanceData!.freeMemory.abs(),
          diskUsage: _lastPerformanceData!.diskUsage.clamp(0.0, 100.0),
          diskTotal: _lastPerformanceData!.diskTotal.abs(),
          diskUsed: _lastPerformanceData!.diskUsed.abs(),
          diskFree: _lastPerformanceData!.diskFree.abs(),
          networkSent: _lastPerformanceData!.networkSent.abs(),
          networkReceived: _lastPerformanceData!.networkReceived.abs(),
          timestamp: _lastPerformanceData!.timestamp,
        );
      }
    } catch (e) {
      LogManager.logError('获取当前性能数据失败: $e', 'PerformanceMonitor');
    }

    // 如果还没有数据或出现错误，返回一个默认的性能数据对象
    return SystemPerformanceData(
      cpuUsage: 0.0,
      totalMemory: 8192, // 8GB示例值
      usedMemory: 4096, // 4GB示例值
      freeMemory: 4096,
      diskUsage: 0.0,
      diskTotal: 100000, // 示例值
      diskUsed: 50000,
      diskFree: 50000,
      networkSent: 0,
      networkReceived: 0,
      timestamp: DateTime.now(),
    );
  }

  /// 获取性能历史数据
  List<SystemPerformanceData> getPerformanceHistory() {
    return List.from(_performanceHistory);
  }

  /// 释放资源
  void dispose() {
    LogManager.logInfo('释放性能监控器资源', 'PerformanceMonitor');
    try {
      // 安全取消定时器
      _performanceTimer?.cancel();
    } catch (timerError) {
      LogManager.logError('取消性能监控定时器失败: $timerError', 'PerformanceMonitor');
    }

    try {
      // 清理历史数据
      _performanceHistory.clear();
    } catch (historyError) {
      LogManager.logError('清理性能历史数据失败: $historyError', 'PerformanceMonitor');
    }

    try {
      // 重置网络统计相关变量
      _prevNetworkSent = 0;
      _prevNetworkReceived = 0;
      _lastNetworkUpdate = null;
      _lastPerformanceData = null;
    } catch (resetError) {
      LogManager.logError('重置性能监控变量失败: $resetError', 'PerformanceMonitor');
    }
  }
}
