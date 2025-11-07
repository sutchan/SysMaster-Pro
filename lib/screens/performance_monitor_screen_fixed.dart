import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/performance_monitor_provider.dart';
// 移除不存在的导入
import '../models/app_config.dart';
// 已移除未使用的导入
import 'dart:math';

/// 性能警报级别枚举
enum PerformanceAlertLevel {
  emergency,  // 紧急
  critical,   // 严重
  warning,    // 警告
}

/// 性能警报类
class PerformanceAlert {
  final String message;
  final PerformanceAlertLevel level;
  final DateTime timestamp;
  
  PerformanceAlert({
    required this.message,
    required this.level,
    required this.timestamp,
  });
}

/// 系统性能数据类
class SystemPerformanceData {
  final double cpuUsage;
  final double memoryUsage;
  final double diskUsage;
  final double networkIn;
  final double networkOut;
  final int activeProcesses;
  final int totalThreads;
  final double gpuUsage;
  final int totalMemory; // 总内存
  final int usedMemory; // 已使用内存
  final double diskReadSpeed; // 磁盘读取速度
  final double diskWriteSpeed; // 磁盘写入速度
  final int networkSent; // 网络发送数据量（改为int类型）
  final int networkReceived; // 网络接收数据量（改为int类型）
  
  SystemPerformanceData({
    required this.cpuUsage,
    required this.memoryUsage,
    required this.diskUsage,
    required this.networkIn,
    required this.networkOut,
    required this.activeProcesses,
    required this.totalThreads,
    required this.gpuUsage,
    required this.totalMemory,
    required this.usedMemory,
    required this.diskReadSpeed,
    required this.diskWriteSpeed,
    required this.networkSent,
    required this.networkReceived,
  });
}

/// 图表点数据类
class ChartPoint {
  final DateTime time;
  final double value;

  ChartPoint(this.time, this.value);
}

/// 性能监控界面
class PerformanceMonitorScreen extends ConsumerStatefulWidget {
  final AppConfig? config;

  const PerformanceMonitorScreen({super.key, this.config});

  @override
  ConsumerState<PerformanceMonitorScreen> createState() =>
      _PerformanceMonitorScreenState();
}

class _PerformanceMonitorScreenState
    extends ConsumerState<PerformanceMonitorScreen> {
  // 引用PerformanceMonitorProvider
  late PerformanceMonitorProvider _performanceProvider;

  // 历史数据存储（用于图表显示）
  final List<ChartPoint> _cpuHistory = List.generate(
      60,
      (index) => ChartPoint(
          DateTime.now().subtract(Duration(seconds: 59 - index)), 0.0));
  final List<ChartPoint> _memoryHistory = List.generate(
      60,
      (index) => ChartPoint(
          DateTime.now().subtract(Duration(seconds: 59 - index)), 0.0));
  final List<ChartPoint> _diskHistory = List.generate(
      60,
      (index) => ChartPoint(
          DateTime.now().subtract(Duration(seconds: 59 - index)), 0.0));
  final List<ChartPoint> _networkHistory = List.generate(
      60,
      (index) => ChartPoint(
          DateTime.now().subtract(Duration(seconds: 59 - index)), 0.0));
  // 新增磁盘读写速度历史数据
  final List<ChartPoint> _diskReadSpeedHistory = List.generate(
      60,
      (index) => ChartPoint(
          DateTime.now().subtract(Duration(seconds: 59 - index)), 0.0));
  final List<ChartPoint> _diskWriteSpeedHistory = List.generate(
      60,
      (index) => ChartPoint(
          DateTime.now().subtract(Duration(seconds: 59 - index)), 0.0));

  // 监控状态
  bool _isMonitoring = true;

  // 导出格式选择
  String _selectedFormat = 'json';

  // 加载状态和错误信息
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // 延迟初始化，确保可以访问context
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // 使用Riverpod获取PerformanceMonitorProvider实例
      _performanceProvider = ref.read(performanceMonitorProvider.notifier);

      // 设置配置
      if (widget.config != null) {
        _performanceProvider.loadAlertThresholdsFromAppConfig(widget.config!);
      }

      _initializeMonitoring();
    });
  }

  @override
  void dispose() {
    super.dispose();
    // 停止监控并清理资源
    _performanceProvider.stopMonitoring();
  }

  /// 初始化监控功能
  void _initializeMonitoring() {
    try {
      // 记录日志：初始化性能监控...
      // 直接启动监控
      if (_isMonitoring) {
        _performanceProvider.startMonitoring();
        // 记录日志：性能监控已启动
      }

      // 模拟初始化完成
      Future.delayed(Duration(seconds: 1), () {
        if (mounted) {
          _isLoading = false;
          setState(() {});
          // 记录日志：性能监控初始化完成
        }
      });
    } catch (e) {
      _handleError('初始化性能监控失败: $e');
    }
  }

  /// 处理错误情况
  void _handleError(String message) {
    _isLoading = false;
    _errorMessage = message;
    _isMonitoring = false;
    setState(() {});
    // 记录错误日志
  }

  /// 重试加载功能
  void _retryLoading() {
    _isLoading = true;
    _errorMessage = null;
    setState(() {});
    _initializeMonitoring();
  }

  /// 构建状态信息组件
  Widget _buildStatusInfo() {
    if (_isLoading) {
      return Card(
        margin: EdgeInsets.all(16),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('正在初始化性能监控...', style: TextStyle(fontSize: 16)),
              SizedBox(height: 8),
              Text('请稍候，系统正在收集初始数据', style: TextStyle(color: Colors.grey, fontSize: 14))
            ],
          ),
        ),
      );
    } else if (_errorMessage != null) {
      return Card(
        margin: EdgeInsets.all(16),
        color: Colors.red.shade50,
        borderOnForeground: true,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: Colors.red.shade200)
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              Icon(Icons.error_outline, color: Colors.red, size: 48),
              SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.red, fontSize: 16, fontWeight: FontWeight.w500)
              ),
              SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12)
                ),
                onPressed: _retryLoading,
                child: Text('重试', style: TextStyle(fontSize: 16))
              ),
              SizedBox(height: 8),
              TextButton(
                onPressed: _toggleMonitoring,
                child: Text('返回')
              )
            ],
          ),
        ),
      );
    } else {
      return Container();
    }
  }

  /// 初始化监控


  /// 切换监控状态
  void _toggleMonitoring() {
    setState(() {
      _isMonitoring = !_isMonitoring;
      if (_isMonitoring) {
        _performanceProvider.startMonitoring();
        // 记录日志：性能监控已启动
      } else {
        _performanceProvider.stopMonitoring();
        // 记录日志：性能监控已停止
      }
    });
  }

  /// 更新历史数据
  void _updateHistoryData(SystemPerformanceData data) {
    final now = DateTime.now();

    try {
      // 更新CPU历史
      _cpuHistory.add(ChartPoint(now, data.cpuUsage));
      if (_cpuHistory.length > 60) {
        _cpuHistory.removeAt(0);
      }

      // 更新内存历史
      final memoryUsagePercent = (data.usedMemory / data.totalMemory) * 100;
      _memoryHistory.add(ChartPoint(now, memoryUsagePercent));
      if (_memoryHistory.length > 60) {
        _memoryHistory.removeAt(0);
      }

      // 更新磁盘历史
      _diskHistory.add(ChartPoint(now, data.diskUsage));
      if (_diskHistory.length > 60) {
        _diskHistory.removeAt(0);
      }

      // 更新磁盘读写速度历史
      _diskReadSpeedHistory.add(ChartPoint(now, data.diskReadSpeed));
      if (_diskReadSpeedHistory.length > 60) {
        _diskReadSpeedHistory.removeAt(0);
      }

      _diskWriteSpeedHistory.add(ChartPoint(now, data.diskWriteSpeed));
      if (_diskWriteSpeedHistory.length > 60) {
        _diskWriteSpeedHistory.removeAt(0);
      }

      // 更新网络历史（基于总流量）
      final totalNetwork = data.networkSent + data.networkReceived;
      _networkHistory.add(ChartPoint(now, totalNetwork.toDouble()));
      if (_networkHistory.length > 60) {
        _networkHistory.removeAt(0);
      }
    } catch (e) {
      _handleError('更新历史数据失败: $e');
    }
  }

  /// 格式化内存大小
  String _formatMemory(int bytes) {
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    }
  }

  /// 格式化网络流量
  String _formatNetworkTraffic(int bytes) {
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
  }

  /// 显示导出报告对话框
  void _showExportReportDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('导出性能报告'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('请选择导出格式：'),
            SizedBox(height: 16),
            RadioListTile(
              title: Text('CSV格式'),
              value: 'csv',
              groupValue: _selectedFormat,
              onChanged: (value) {
                setState(() {
                  _selectedFormat = value.toString();
                });
              },
            ),
            RadioListTile(
              title: Text('JSON格式'),
              value: 'json',
              groupValue: _selectedFormat,
              onChanged: (value) {
                setState(() {
                  _selectedFormat = value.toString();
                });
              },
            ),
            RadioListTile(
              title: Text('PDF格式'),
              value: 'pdf',
              groupValue: _selectedFormat,
              onChanged: (value) {
                setState(() {
                  _selectedFormat = value.toString();
                });
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _exportReport(_selectedFormat);
            },
            child: Text('导出'),
          ),
        ],
      ),
    );
  }

  /// 导出性能报告
  Future<void> _exportReport(String format) async {
    try {
      // 记录日志：开始导出$format格式的性能报告
      final provider = ref.read(performanceMonitorProvider.notifier);
      final reportPath = await provider.exportPerformanceReport(format);

      // 记录日志：报告导出成功：$reportPath
      // 显示成功消息，确保widget仍然挂载
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('报告导出成功：$reportPath'),
            action: SnackBarAction(
              label: '查看',
              onPressed: () {
                // 记录日志
                // 可以添加打开文件的功能
              },
            ),
          ),
        );
      }
    } catch (e) {
      // 记录错误日志
      // 显示错误消息，确保widget仍然挂载
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('导出报告失败：$e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // 获取状态数据
    final state = ref.watch(performanceMonitorProvider);
    // 获取provider实例用于调用方法 - 暂时未使用
    // final provider = ref.read(performanceMonitorProvider.notifier);

    // 如果有新的性能数据，更新历史
    if (state.currentPerformanceData != null && !_isLoading) {
      _updateHistoryData(state.currentPerformanceData!);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('性能监控'),
        actions: [
          Switch(
            value: _isMonitoring,
            onChanged: _isLoading ? null : (value) => _toggleMonitoring(),
            activeColor: Colors.blue,
          ),
          IconButton(
            icon: Icon(Icons.download),
            onPressed: _isLoading ? null : () => _showExportReportDialog(),
            tooltip: '导出性能报告',
            disabledColor: Colors.grey,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 显示加载和错误状态
            _buildStatusInfo(),

            // 只有在非加载状态且无错误时才显示性能数据
            if (!_isLoading && _errorMessage == null) ...[
              // CPU监控卡片
              _buildPerformanceCard(
                title: 'CPU使用率',
                value: '${state.currentPerformanceData?.cpuUsage.toStringAsFixed(1) ?? '0.0'}%',
                chartData: _cpuHistory,
                color: Colors.blue,
                maxValue: 100,
              ),
              SizedBox(height: 16),

              // 内存监控卡片
              _buildMemoryCard(state.currentPerformanceData),
              SizedBox(height: 16),

              // 磁盘使用率监控卡片
              _buildDiskUsageCard(state.currentPerformanceData),
              SizedBox(height: 16),

              // 磁盘读写速度监控卡片
              _buildDiskSpeedCard(state.currentPerformanceData),
              SizedBox(height: 16),

              // 网络监控卡片
              _buildNetworkCard(state.currentPerformanceData),
              SizedBox(height: 16),

              // GPU监控卡片（如果有数据）
              if (state.currentPerformanceData?.gpuUsage != null &&
                  state.currentPerformanceData!.gpuUsage > 0)
                _buildGpuCard(state.currentPerformanceData!),
              SizedBox(height: 16),

              // 性能警报卡片
              _buildAlertsCard(state.alertHistory),
            ],
          ],
        ),
      ),
    );
  }

  /// 构建通用性能监控卡片
  Widget _buildPerformanceCard({
    required String title,
    required String value,
    required List<ChartPoint> chartData,
    required Color color,
    required double maxValue,
  }) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title,
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text(value,
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: color)),
              ],
            ),
            Container(
              margin: EdgeInsets.only(top: 16),
              height: 120,
              child: _PerformanceChart(
                data: chartData,
                color: color,
                maxValue: maxValue,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 构建内存监控卡片
  Widget _buildMemoryCard(SystemPerformanceData? data) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('内存使用',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text(
                  data != null
                      ? '${((data.usedMemory / data.totalMemory) * 100).toStringAsFixed(1)}%'
                      : '0.0%',
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange),
                ),
              ],
            ),
            SizedBox(height: 8),
            if (data != null)
              Text(
                '已用: ${_formatMemory(data.usedMemory)} / 总计: ${_formatMemory(data.totalMemory)}',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
            Container(
              margin: EdgeInsets.only(top: 16),
              height: 120,
              child: _PerformanceChart(
                data: _memoryHistory,
                color: Colors.orange,
                maxValue: 100,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 构建磁盘使用率监控卡片
  Widget _buildDiskUsageCard(SystemPerformanceData? performanceData) {
    return _buildPerformanceCard(
      title: '磁盘使用率',
      value: '${performanceData?.diskUsage.toStringAsFixed(1) ?? '0.0'}%',
      chartData: _diskHistory,
      color: Colors.green,
      maxValue: 100,
    );
  }

  // 构建磁盘读写速度监控卡片
  Widget _buildDiskSpeedCard(SystemPerformanceData? performanceData) {
    // 计算最大速度用于自动缩放图表
    double maxReadSpeed = 10000; // 默认值
    double maxWriteSpeed = 10000; // 默认值

    if (_diskReadSpeedHistory.isNotEmpty) {
      double maxVal = 0.0;
      for (var point in _diskReadSpeedHistory) {
        if (point.value > maxVal) {
          maxVal = point.value;
        }
      }
      maxReadSpeed = maxVal * 1.2;
    }
    if (_diskWriteSpeedHistory.isNotEmpty) {
      double maxVal = 0.0;
      for (var point in _diskWriteSpeedHistory) {
        if (point.value > maxVal) {
          maxVal = point.value;
        }
      }
      maxWriteSpeed = maxVal * 1.2;
    }

    // 如果有性能数据，更新最大速度
    if (performanceData != null) {
      maxReadSpeed = max(maxReadSpeed, performanceData.diskReadSpeed * 1.2);
      maxWriteSpeed = max(maxWriteSpeed, performanceData.diskWriteSpeed * 1.2);
    }

    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '磁盘读写速度',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '读取速度',
                      style: TextStyle(fontSize: 14, color: Colors.blue),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${(performanceData?.diskReadSpeed ?? 0.0).toStringAsFixed(2)} KB/s',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '写入速度',
                      style: TextStyle(fontSize: 14, color: Colors.red),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${(performanceData?.diskWriteSpeed ?? 0.0).toStringAsFixed(2)} KB/s',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.red),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 16),
            // 读取速度图表
            Text('读取速度趋势',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.blue)),
            Container(
              margin: EdgeInsets.only(top: 8),
              height: 100,
              child: _PerformanceChart(
                data: _diskReadSpeedHistory,
                color: Colors.blue,
                maxValue: maxReadSpeed,
                autoScale: true,
              ),
            ),
            SizedBox(height: 16),
            // 写入速度图表
            Text('写入速度趋势',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.red)),
            Container(
              margin: EdgeInsets.only(top: 8),
              height: 100,
              child: _PerformanceChart(
                data: _diskWriteSpeedHistory,
                color: Colors.red,
                maxValue: maxWriteSpeed,
                autoScale: true,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 构建网络监控卡片
  Widget _buildNetworkCard(SystemPerformanceData? data) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('网络流量',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            if (data != null)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('发送: ${_formatNetworkTraffic(data.networkSent)}',
                      style: TextStyle(fontSize: 14)),
                  Text('接收: ${_formatNetworkTraffic(data.networkReceived)}',
                      style: TextStyle(fontSize: 14)),
                ],
              ),
            Container(
              margin: EdgeInsets.only(top: 16),
              height: 120,
              child: _PerformanceChart(
                data: _networkHistory,
                color: Colors.purple,
                maxValue: _networkHistory.isNotEmpty
                    ? () {
                        double maxVal = 0.0;
                        for (var point in _networkHistory) {
                          if (point.value > maxVal) {
                            maxVal = point.value;
                          }
                        }
                        return maxVal * 1.2;
                      }()
                    : 100,
                autoScale: true,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 构建GPU监控卡片
  Widget _buildGpuCard(SystemPerformanceData data) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('GPU使用率',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text(
                  '${data.gpuUsage.toStringAsFixed(1)}%',
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.red),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 构建性能警报卡片
  Widget _buildAlertsCard(List<PerformanceAlert> alerts) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('性能警报',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                if (alerts.isNotEmpty)
                  ElevatedButton(
                    onPressed: () => _performanceProvider.clearAlertHistory(),
                    style:
                        ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    child: Text('清除所有'),
                  ),
              ],
            ),
            SizedBox(height: 16),
            if (alerts.isEmpty)
              Text('暂无性能警报', style: TextStyle(color: Colors.grey[600])),
            if (alerts.isNotEmpty)
              Column(
                children: alerts
                    .take(5)
                    .map((alert) => _buildAlertItem(alert))
                    .toList(),
              ),
          ],
        ),
      ),
    );
  }

  /// 构建单个警报项
  Widget _buildAlertItem(PerformanceAlert alert) {
    Color getLevelColor(PerformanceAlertLevel level) {
      if (level == PerformanceAlertLevel.emergency) {
        return Colors.red;
      } else if (level == PerformanceAlertLevel.critical) {
        return Colors.orange;
      } else if (level == PerformanceAlertLevel.warning) {
        return Colors.yellow;
      } else {
        return Colors.grey;
      }
    }

    String getLevelText(PerformanceAlertLevel level) {
      if (level == PerformanceAlertLevel.emergency) {
        return '紧急';
      } else if (level == PerformanceAlertLevel.critical) {
        return '严重';
      } else if (level == PerformanceAlertLevel.warning) {
        return '警告';
      } else {
        return '未知';
      }
    }

    return Container(
      padding: const EdgeInsets.all(8.0),
      margin: const EdgeInsets.only(bottom: 8.0),
      decoration: BoxDecoration(
        border: Border.all(color: getLevelColor(alert.level)),
        borderRadius: BorderRadius.circular(8.0),
        color: getLevelColor(alert.level).withOpacity(0.1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(alert.message,
                  style: TextStyle(fontWeight: FontWeight.bold)),
              Text(
                getLevelText(alert.level),
                style: TextStyle(color: getLevelColor(alert.level)),
              ),
            ],
          ),
          Text(
            DateFormat('yyyy-MM-dd HH:mm:ss').format(alert.timestamp),
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}

/// 图表数据点
// _ChartPoint类已移除，使用ChartPoint类

/// 性能图表组件
class _PerformanceChart extends StatelessWidget {
  final List<ChartPoint> data;
  final Color color;
  final double maxValue;
  final bool autoScale;

  const _PerformanceChart({
    required this.data,
    required this.color,
    required this.maxValue,
    this.autoScale = false,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ChartPainter(
        data: data,
        color: color,
        maxValue: maxValue,
        autoScale: autoScale,
      ),
    );
  }
}

/// 图表绘制器
class _ChartPainter extends CustomPainter {
  final List<ChartPoint> data;
  final Color color;
  final double maxValue;
  final bool autoScale;

  _ChartPainter({
    required this.data,
    required this.color,
    required this.maxValue,
    required this.autoScale,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    // 计算实际的最大值
    double effectiveMaxValue = maxValue;
    if (autoScale) {
      final values =
          data.map((point) => point.value).where((value) => value > 0).toList();
      if (values.isNotEmpty) {
        effectiveMaxValue = values.reduce((a, b) => a > b ? a : b) * 1.2;
      }
    }

    // 绘制网格线
    final gridPaint = Paint()
      ..color = Colors.grey.withOpacity(0.3)
      ..strokeWidth = 0.5;

    // 垂直网格线
    for (int i = 0; i <= 5; i++) {
      final x = (i / 5) * size.width;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }

    // 水平网格线
    for (int i = 0; i <= 4; i++) {
      final y = (i / 4) * size.height;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // 绘制数据线
    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    // 绘制填充区域
    final fillPaint = Paint()
      ..color = color.withOpacity(0.2)
      ..style = PaintingStyle.fill;

    // 创建路径
    final path = Path();
    final fillPath = Path();

    for (int i = 0; i < data.length; i++) {
      final x = (i / (data.length - 1)) * size.width;
      final normalizedValue = data[i].value / effectiveMaxValue;
      final y =
          size.height - (normalizedValue * size.height).clamp(0, size.height);

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }

    // 完成填充路径
    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    // 绘制填充区域
    canvas.drawPath(fillPath, fillPaint);

    // 绘制线条
    canvas.drawPath(path, linePaint);

    // 绘制数据点
    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    for (int i = 0; i < data.length; i++) {
      final x = (i / (data.length - 1)) * size.width;
      final normalizedValue = data[i].value / effectiveMaxValue;
      final y =
          size.height - (normalizedValue * size.height).clamp(0, size.height);

      canvas.drawCircle(Offset(x, y), 2.0, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}

