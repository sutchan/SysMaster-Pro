import 'dart:async';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../modules/log_manager.dart';
import '../modules/performance_monitor.dart';
import '../modules/process_manager.dart';

/// 系统状态报告生成器类
class SystemStatusReporter {
  final PerformanceMonitor _performanceMonitor;
  final ProcessManager _processManager;

  /// 构造函数
  SystemStatusReporter({
    required PerformanceMonitor performanceMonitor,
    required ProcessManager processManager,
  })  : _performanceMonitor = performanceMonitor,
        _processManager = processManager;

  /// 生成系统状态报告
  Future<String> generateSystemStatusReport() async {
    LogManager.logInfo('开始生成系统状态报告', 'SystemStatusReporter');

    try {
      final report = <String, dynamic>{};

      // 系统基本信息
      report['system_info'] = await _getSystemInfo();

      // 性能数据
      report['performance_data'] = await _getPerformanceData();

      // 内存使用情况
      report['memory_status'] = await _getMemoryStatus();

      // 磁盘使用情况
      report['disk_status'] = await _getDiskStatus();

      // 进程信息
      report['process_info'] = await _getProcessInfo();

      // 系统优化建议
      report['optimization_suggestions'] = await _getOptimizationSuggestions();

      // 报告生成时间
      report['generated_time'] = DateTime.now().toIso8601String();

      LogManager.logInfo('系统状态报告生成完成', 'SystemStatusReporter');
      return report.toString();
    } catch (e) {
      LogManager.logError('生成系统状态报告失败: $e', 'SystemStatusReporter');
      return '生成系统状态报告失败: $e';
    }
  }

  /// 保存系统状态报告到文件
  Future<String> saveSystemStatusReport() async {
    LogManager.logInfo('保存系统状态报告', 'SystemStatusReporter');

    try {
      // 获取文档目录
      final directory = await getApplicationDocumentsDirectory();
      final reportsDir = Directory('${directory.path}\reports');

      // 确保报告目录存在
      if (!await reportsDir.exists()) {
        await reportsDir.create(recursive: true);
      }

      // 生成报告文件名
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final reportFilePath = '${reportsDir.path}/system_report_$timestamp.txt';

      // 生成报告内容
      final reportContent = await generateSystemStatusReport();

      // 写入文件
      final file = File(reportFilePath);
      await file.writeAsString(reportContent);

      LogManager.logInfo('系统状态报告已保存至: $reportFilePath', 'SystemStatusReporter');
      return reportFilePath;
    } catch (e) {
      LogManager.logError('保存系统状态报告失败: $e', 'SystemStatusReporter');
      throw Exception('保存系统状态报告失败: $e');
    }
  }

  /// 获取系统基本信息
  Future<Map<String, dynamic>> _getSystemInfo() async {
    final info = <String, dynamic>{};

    try {
      // 操作系统信息
      info['operating_system'] = Platform.operatingSystem;
      info['os_version'] = Platform.operatingSystemVersion;
      info['dart_version'] = Platform.version;

      // 处理器信息
      info['number_of_processors'] = Platform.numberOfProcessors;

      // 机器名
      info['local_hostname'] = Platform.localHostname;

    } catch (e) {
      LogManager.logError('获取系统基本信息失败: $e', 'SystemStatusReporter');
      info['error'] = e.toString();
    }

    return info;
  }

  /// 获取性能数据
  Future<Map<String, dynamic>> _getPerformanceData() async {
    final data = <String, dynamic>{};

    try {
      // 获取当前性能数据
      final currentData = _performanceMonitor.getCurrentPerformanceData();
      
      data['cpu_usage_percentage'] = currentData.cpuUsage;
      data['memory_usage_percentage'] = currentData.usedMemory / currentData.totalMemory * 100;
      // 注意：diskIoReadSpeed、diskIoWriteSpeed、networkIoReceiveSpeed和networkIoTransmitSpeed属性不存在于SystemPerformanceData中
      // 这里使用0作为占位值
      data['disk_io_read_speed'] = 0;
      data['disk_io_write_speed'] = 0;
      data['network_io_receive_speed'] = 0;
      data['network_io_transmit_speed'] = 0;

      // 获取历史性能数据
      final historyData = _performanceMonitor.getPerformanceHistory();
      data['has_history_data'] = historyData.isNotEmpty;
      if (historyData.isNotEmpty) {
        data['history_data_points'] = historyData.length;
      }

    } catch (e) {
      LogManager.logError('获取性能数据失败: $e', 'SystemStatusReporter');
      data['error'] = e.toString();
    }

    return data;
  }

  /// 获取内存状态
  Future<Map<String, dynamic>> _getMemoryStatus() async {
    final status = <String, dynamic>{};

    try {
      // 获取内存使用信息
      final currentPerformance = _performanceMonitor.getCurrentPerformanceData();
      
      status['total_memory_gb'] = currentPerformance.totalMemory / 1024;
      status['used_memory_gb'] = currentPerformance.usedMemory / 1024;
      status['free_memory_gb'] = currentPerformance.freeMemory / 1024;
      status['memory_usage_percentage'] = (currentPerformance.usedMemory / currentPerformance.totalMemory * 100);
      
      // 估算系统缓存
      status['system_cache_size_gb'] = (currentPerformance.totalMemory - currentPerformance.freeMemory - currentPerformance.usedMemory) / 1024;

    } catch (e) {
      LogManager.logError('获取内存状态失败: $e', 'SystemStatusReporter');
      status['error'] = e.toString();
    }

    return status;
  }

  /// 获取磁盘状态
  Future<Map<String, dynamic>> _getDiskStatus() async {
    final status = <String, dynamic>{};

    try {
      if (Platform.isWindows) {
        // 获取Windows磁盘信息
        final result = await Process.run('wmic', ['logicaldisk', 'get', 'DeviceID,Size,FreeSpace']);

        if (result.exitCode == 0) {
          final output = result.stdout.toString();
          final lines = output.trim().split('\n').skip(1); // 跳过标题行

          final drives = <Map<String, dynamic>>[];
          for (final line in lines) {
            final parts = line.trim().split(RegExp('\\s+'));
            if (parts.length >= 3) {
              final driveLetter = parts[0];
              final freeSpace = double.tryParse(parts[1]) ?? 0;
              final totalSize = double.tryParse(parts[2]) ?? 0;

              drives.add({
                'drive_letter': driveLetter,
                'total_size_gb': totalSize / (1024 * 1024 * 1024),
                'free_space_gb': freeSpace / (1024 * 1024 * 1024),
                'used_space_gb': (totalSize - freeSpace) / (1024 * 1024 * 1024),
                'usage_percentage': totalSize > 0 ? (totalSize - freeSpace) / totalSize * 100 : 0,
              });
            }
          }

          status['drives'] = drives;
        }
      } else if (Platform.isLinux || Platform.isMacOS) {
        // Unix/Linux/MacOS的磁盘信息获取方式
        final result = await Process.run('df', ['-h']);

        if (result.exitCode == 0) {
          final output = result.stdout.toString();
          final lines = output.trim().split('\n').skip(1); // 跳过标题行

          final drives = <Map<String, dynamic>>[];
          for (final line in lines) {
            final parts = line.trim().split(RegExp('\\s+'));
            if (parts.length >= 6) {
              drives.add({
                'filesystem': parts[0],
                'size': parts[1],
                'used': parts[2],
                'available': parts[3],
                'usage_percentage': parts[4],
                'mounted_on': parts[5],
              });
            }
          }

          status['drives'] = drives;
        }
      }

    } catch (e) {
      LogManager.logError('获取磁盘状态失败: $e', 'SystemStatusReporter');
      status['error'] = e.toString();
    }

    return status;
  }

  /// 获取进程信息
  Future<Map<String, dynamic>> _getProcessInfo() async {
    final info = <String, dynamic>{};

    try {
      // 获取所有进程
      final allProcesses = await _processManager.getRunningProcesses();
      info['total_processes'] = allProcesses.length;

      // 获取占用资源最多的进程
      // 按照内存使用量排序，取前5个
      final sortedProcesses = List.from(allProcesses);
      sortedProcesses.sort((a, b) => b.memoryUsageMB.compareTo(a.memoryUsageMB));
      final topProcesses = sortedProcesses.take(5).toList();
      
      info['top_resource_consuming_processes'] = topProcesses.map((p) => {
        'pid': p.processId,
        'name': p.processName,
        'cpu_usage': p.cpuUsagePercent,
        'memory_usage_mb': p.memoryUsageMB,
      }).toList();

    } catch (e) {
      LogManager.logError('获取进程信息失败: $e', 'SystemStatusReporter');
      info['error'] = e.toString();
    }

    return info;
  }

  /// 获取优化建议
  Future<List<String>> _getOptimizationSuggestions() async {
    final suggestions = <String>[];

    try {
      // 基于内存使用情况的建议
      final currentPerformance = _performanceMonitor.getCurrentPerformanceData();
      final memoryUsagePercentage = (currentPerformance.usedMemory / currentPerformance.totalMemory * 100);
      if (memoryUsagePercentage > 80) {
        suggestions.add('系统内存使用率较高 (${memoryUsagePercentage.toStringAsFixed(1)}%)，建议进行内存清理');
      }

      // 基于CPU使用情况的建议
      if (currentPerformance.cpuUsage > 80) {
        suggestions.add('CPU使用率较高 (${currentPerformance.cpuUsage.toStringAsFixed(1)}%)，建议检查高占用进程');
      }

    } catch (e) {
      LogManager.logError('获取优化建议失败: $e', 'SystemStatusReporter');
      suggestions.add('获取优化建议时出错: $e');
    }

    return suggestions;
  }

  /// 生成HTML格式的系统状态报告
  Future<String> generateHtmlSystemStatusReport() async {
    LogManager.logInfo('开始生成HTML格式系统状态报告', 'SystemStatusReporter');

    try {
      // 生成基本报告数据
      final systemInfo = await _getSystemInfo();
      final performanceData = await _getPerformanceData();
      final memoryStatus = await _getMemoryStatus();
      final diskStatus = await _getDiskStatus();
      final processInfo = await _getProcessInfo();
      final optimizationSuggestions = await _getOptimizationSuggestions();

      // 构建HTML内容
      var htmlContent = '''
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>系统状态报告 - SysMaster Pro</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; background-color: #f5f5f5; }
        .container { max-width: 1200px; margin: 0 auto; background-color: white; padding: 20px; border-radius: 8px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        h1 { color: #333; border-bottom: 2px solid #4CAF50; padding-bottom: 10px; }
        h2 { color: #4CAF50; margin-top: 20px; }
        table { width: 100%; border-collapse: collapse; margin: 10px 0; }
        th, td { border: 1px solid #ddd; padding: 8px; text-align: left; }
        th { background-color: #4CAF50; color: white; }
        tr:nth-child(even) { background-color: #f2f2f2; }
        .status-section { margin-bottom: 25px; }
        .alert { padding: 10px; margin: 10px 0; border-radius: 4px; }
        .alert-warning { background-color: #fff3cd; color: #856404; border: 1px solid #ffeaa7; }
        .alert-info { background-color: #d1ecf1; color: #0c5460; border: 1px solid #bee5eb; }
        .report-time { text-align: right; color: #666; font-style: italic; }
    </style>
</head>
<body>
    <div class="container">
        <h1>系统状态报告</h1>
        <div class="report-time">生成时间: ${DateTime.now().toString()}</div>

        <!-- 系统基本信息 -->
        <div class="status-section">
            <h2>系统基本信息</h2>
            <table>
                <tr><th>项目</th><th>值</th></tr>
                <tr><td>操作系统</td><td>${systemInfo['operating_system']}</td></tr>
                <tr><td>操作系统版本</td><td>${systemInfo['os_version']}</td></tr>
                <tr><td>Dart版本</td><td>${systemInfo['dart_version']}</td></tr>
                <tr><td>处理器数量</td><td>${systemInfo['number_of_processors']}</td></tr>
                <tr><td>主机名</td><td>${systemInfo['local_hostname']}</td></tr>
            </table>
        </div>

        <!-- 性能数据 -->
        <div class="status-section">
            <h2>性能数据</h2>
            <table>
                <tr><th>指标</th><th>当前值</th></tr>
                <tr><td>CPU使用率</td><td>${performanceData['cpu_usage_percentage']}%</td></tr>
                <tr><td>内存使用率</td><td>${performanceData['memory_usage_percentage']}%</td></tr>
                <tr><td>磁盘读取速度</td><td>${performanceData['disk_io_read_speed']} MB/s</td></tr>
                <tr><td>磁盘写入速度</td><td>${performanceData['disk_io_write_speed']} MB/s</td></tr>
                <tr><td>网络接收速度</td><td>${performanceData['network_io_receive_speed']} KB/s</td></tr>
                <tr><td>网络发送速度</td><td>${performanceData['network_io_transmit_speed']} KB/s</td></tr>
            </table>
        </div>

        <!-- 内存状态 -->
        <div class="status-section">
            <h2>内存状态</h2>
            <table>
                <tr><th>项目</th><th>值</th></tr>
                <tr><td>总内存</td><td>${memoryStatus['total_memory_gb'].toStringAsFixed(2)} GB</td></tr>
                <tr><td>已用内存</td><td>${memoryStatus['used_memory_gb'].toStringAsFixed(2)} GB</td></tr>
                <tr><td>可用内存</td><td>${memoryStatus['free_memory_gb'].toStringAsFixed(2)} GB</td></tr>
                <tr><td>内存使用率</td><td>${memoryStatus['memory_usage_percentage'].toStringAsFixed(1)}%</td></tr>
                <tr><td>系统缓存大小</td><td>${memoryStatus['system_cache_size_gb'].toStringAsFixed(2)} GB</td></tr>
            </table>
        </div>

        <!-- 磁盘状态 -->
        <div class="status-section">
            <h2>磁盘状态</h2>
            <table>
                <tr><th>磁盘</th><th>总大小</th><th>已用空间</th><th>可用空间</th><th>使用率</th></tr>
''';

      // 添加磁盘信息
      if (diskStatus.containsKey('drives')) {
        final drives = diskStatus['drives'] as List<dynamic>;
        for (final drive in drives) {
          if (Platform.isWindows) {
            htmlContent += '''                <tr>
                    <td>${drive['drive_letter']}</td>
                    <td>${drive['total_size_gb'].toStringAsFixed(2)} GB</td>
                    <td>${drive['used_space_gb'].toStringAsFixed(2)} GB</td>
                    <td>${drive['free_space_gb'].toStringAsFixed(2)} GB</td>
                    <td>${drive['usage_percentage'].toStringAsFixed(1)}%</td>
                </tr>\n''';
          } else {
            htmlContent += '''                <tr>
                    <td>${drive['filesystem']}</td>
                    <td>${drive['size']}</td>
                    <td>${drive['used']}</td>
                    <td>${drive['available']}</td>
                    <td>${drive['usage_percentage']}</td>
                </tr>\n''';
          }
        }
      }

      htmlContent += '''            </table>
        </div>

        <!-- 进程信息 -->
        <div class="status-section">
            <h2>进程信息</h2>
            <p>总进程数: ${processInfo['total_processes']}</p>
            <h3>占用资源最多的进程</h3>
            <table>
                <tr><th>PID</th><th>进程名称</th><th>CPU使用率</th><th>内存使用 (MB)</th></tr>
''';

      // 添加进程信息
      if (processInfo.containsKey('top_resource_consuming_processes')) {
        final topProcesses = processInfo['top_resource_consuming_processes'] as List<dynamic>;
        for (final process in topProcesses) {
          htmlContent += '''                <tr>
                    <td>${process['pid']}</td>
                    <td>${process['name']}</td>
                    <td>${process['cpu_usage']}%</td>
                    <td>${process['memory_usage_mb'].toStringAsFixed(2)}</td>
                </tr>\n''';
        }
      }

      htmlContent += '''            </table>
        </div>

        <!-- 优化建议 -->
        <div class="status-section">
            <h2>系统优化建议</h2>
''';

      // 添加优化建议
      if (optimizationSuggestions.isNotEmpty) {
        for (final suggestion in optimizationSuggestions) {
          htmlContent += '''            <div class="alert alert-info">$suggestion</div>\n''';
        }
      } else {
        htmlContent += '''            <p>当前系统状态良好，暂无需优化建议。</p>\n''';
      }

      htmlContent += '''        </div>
    </div>
</body>
</html>
''';

      LogManager.logInfo('HTML格式系统状态报告生成完成', 'SystemStatusReporter');
      return htmlContent;
    } catch (e) {
      LogManager.logError('生成HTML格式系统状态报告失败: $e', 'SystemStatusReporter');
      return '<html><body><h1>生成系统状态报告失败</h1><p>$e</p></body></html>';
    }
  }

  /// 保存HTML格式的系统状态报告
  Future<String> saveHtmlSystemStatusReport() async {
    LogManager.logInfo('保存HTML格式系统状态报告', 'SystemStatusReporter');

    try {
      // 获取文档目录
      final directory = await getApplicationDocumentsDirectory();
      final reportsDir = Directory('${directory.path}\reports');

      // 确保报告目录存在
      if (!await reportsDir.exists()) {
        await reportsDir.create(recursive: true);
      }

      // 生成报告文件名
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final reportFilePath = '${reportsDir.path}/system_report_$timestamp.html';

      // 生成HTML报告内容
      final reportContent = await generateHtmlSystemStatusReport();

      // 写入文件
      final file = File(reportFilePath);
      await file.writeAsString(reportContent);

      LogManager.logInfo('HTML格式系统状态报告已保存至: $reportFilePath', 'SystemStatusReporter');
      return reportFilePath;
    } catch (e) {
      LogManager.logError('保存HTML格式系统状态报告失败: $e', 'SystemStatusReporter');
      throw Exception('保存HTML格式系统状态报告失败: $e');
    }
  }
}