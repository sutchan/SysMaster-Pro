// 文件名称: dashboard_screen.dart
// 版本: 1.1.0
// 更新日期: 2026-01-10 12:00
// 作者: Sut
// 描述: 仪表盘屏幕组件，用于显示系统概览信息，包含实时性能折线图，支持右键菜单设置

import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:fl_chart/fl_chart.dart';
import '../modules/system_info_monitor.dart';
import '../modules/performance_monitor.dart';
import '../modules/disk_space_analyzer.dart';
import '../modules/log_manager.dart';

/// 仪表盘屏幕
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  DashboardScreenState createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  /// 系统信息监控器实例
  final SystemInfoMonitor _systemInfoMonitor = SystemInfoMonitor();

  /// 性能监控器实例
  final PerformanceMonitor _performanceMonitor = PerformanceMonitor();

  /// 磁盘空间分析器实例
  final DiskSpaceAnalyzer _diskSpaceAnalyzer = DiskSpaceAnalyzer();

  /// 日志管理器实例
  final LogManager _logManager = LogManager();

  /// 系统信息
  /// CPU 使用度
  double _cpuUsage = 0.0;

  /// 内存使用度
  double _memoryUsage = 0.0;

  /// 磁盘使用度
  double _diskUsage = 0.0;

  /// 网络使用度
  double _networkUsage = 0.0;

  /// GPU 使用度
  double _gpuUsage = 0.0;

  /// 历史数据列表，用于折线图表
  final List<double> _cpuHistory = [];
  final List<double> _memoryHistory = [];
  final List<double> _diskHistory = [];
  final List<double> _networkHistory = [];
  final List<double> _gpuHistory = [];

  /// 最大数据点数量
  int _maxDataPoints = 120;

  /// 是否显示网格线
  bool _showGridLines = true;

  /// 是否显示数据点
  bool _showDataPoints = false;

  /// 图表折线弯曲度
  bool _isCurved = true;

  /// 图表颜色设置
  final Map<String, Color> _chartColors = {
    'cpu': Colors.lightBlue,
    'memory': Colors.lightGreen,
    'disk': Colors.orange,
    'network': Colors.purple,
    'gpu': Colors.pink,
  };

  /// 更新间隔（毫秒）
  int _updateInterval = 1000;

  /// 时间范围选项（秒）
  final List<int> _timeRangeOptions = [30, 60, 120, 300, 600];

  /// 当前选中的时间范围
  int _selectedTimeRange = 120;

  /// 右键菜单显示位置
  Offset? _contextMenuPosition;

  /// 显示右键菜单
  bool _showContextMenu = false;

  /// 当前选中的性能指标类型
  String _selectedMetric = 'cpu';

  /// 显示右键菜单
  void _openContextMenu(dynamic event, String chartType) {
    Offset position;
    if (event is TapDownDetails) {
      position = event.globalPosition;
    } else if (event is PointerDownEvent) {
      position = Offset(event.position.dx, event.position.dy);
    } else {
      return;
    }
    setState(() {
      _contextMenuPosition = position;
      _showContextMenu = true;
    });
  }

  @override
  void initState() {
    super.initState();
    _loadDashboardInfo();
    _startMonitoring();
  }

  @override
  void dispose() {
    _stopMonitoring();
    // 清空缓存，防止内存泄漏
    _chartDataCache.clear();
    super.dispose();
  }

  /// 加载仪表盘信息
  Future<void> _loadDashboardInfo() async {
    try {
      // 并行加载各种系统信息
      final systemOverviewFuture = _systemInfoMonitor.getSystemOverview();
      final diskInfoFuture = _diskSpaceAnalyzer.getDiskInfo();

      final results = await Future.wait([systemOverviewFuture, diskInfoFuture]);

      setState(() {
        final List<dynamic> disks = results[1] as List;
        if (disks.isNotEmpty) {
          // 使用正确的类型转换，diskInfo返回的是DiskInfo类型
          final disk = disks[0];
          // 检查disk是否有totalSize和usedSize属性
          if (disk is Map &&
              disk.containsKey('totalSize') &&
              disk.containsKey('usedSize')) {
            final totalSize = disk['totalSize'] as double;
            final usedSize = disk['usedSize'] as double;
            if (totalSize > 0) {
              _diskUsage = (usedSize / totalSize) * 100;
            }
          } else {
            // 直接访问属性，适用于DiskInfo类
            final totalSize = double.tryParse(disk.totalSize.toString()) ?? 0.0;
            final usedSize = double.tryParse(disk.usedSize.toString()) ?? 0.0;
            if (totalSize > 0) {
              _diskUsage = (usedSize / totalSize) * 100;
            }
          }
        }
      });
    } catch (e) {
      await _logManager.logError('加载仪表盘信息失败: $e', 'DashboardScreen');
    }
  }

  /// 开始监控系统性能
  void _startMonitoring() {
    // 初始化性能监控器
    _performanceMonitor.initialize().then((_) {
      // 合并多个Stream的更新，减少setState调用次数
      _periodicSubscription =
          Stream<void>.periodic(Duration(milliseconds: 100)).listen((_) {
        setState(() {
          // 这里不需要做任何事情，只是为了定期刷新UI
        });
      });

      // 监听 CPU 使用度变化
      _performanceMonitor.cpuDataStream.listen((data) {
        _cpuUsage = data.usage;
        _addDataPoint(_cpuHistory, _cpuUsage);
      });

      // 监听内存使用度变化
      _performanceMonitor.memoryDataStream.listen((data) {
        _memoryUsage = data.usage;
        _addDataPoint(_memoryHistory, _memoryUsage);
      });

      // 监听磁盘使用度变化
      _performanceMonitor.diskDataStream.listen((data) {
        _diskUsage = data.utilization;
        _addDataPoint(_diskHistory, _diskUsage);
      });

      // 监听网络使用度变化
      _performanceMonitor.networkDataStream.listen((data) {
        // 简化处理，使用下载速度和上传速度的和作为网络使用度
        _networkUsage =
            (data.downloadSpeed + data.uploadSpeed) / 100000; // 转换为百分比
        _networkUsage = _networkUsage.clamp(0.0, 100.0);
        _addDataPoint(_networkHistory, _networkUsage);
      });

      // 监听GPU使用度变化
      _performanceMonitor.gpuDataStream.listen((data) {
        _gpuUsage = data.usage;
        _addDataPoint(_gpuHistory, _gpuUsage);
      });
    });
  }

  /// 存储Stream订阅
  StreamSubscription? _periodicSubscription;

  /// 停止监控系统性能
  void _stopMonitoring() {
    _periodicSubscription?.cancel();
    _performanceMonitor.close();
  }

  /// 添加数据点到历史数据列表，并限制列表大小
  void _addDataPoint(List<double> dataList, double value) {
    dataList.add(value);
    if (dataList.length > _maxDataPoints) {
      dataList.removeAt(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      body: GestureDetector(
        onTap: () {
          // 点击外部区域，关闭右键菜单
          _hideContextMenu();
        },
        child: Stack(
          children: [
            Row(
              children: [
                // 左侧系统概览面板
                Container(
                  width: 280,
                  padding: const EdgeInsets.all(16.0),
                  color: const Color(0xFF1E1E1E),
                  child: _buildLeftPanel(),
                ),
                // 右侧详细图表面板
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16.0),
                    color: const Color(0xFF121212),
                    child: _buildRightPanel(),
                  ),
                ),
              ],
            ),
            // 右键菜单
            if (_showContextMenu && _contextMenuPosition != null)
              Positioned(
                left: _contextMenuPosition!.dx,
                top: _contextMenuPosition!.dy,
                child: _buildContextMenu(),
              ),
          ],
        ),
      ),
    );
  }

  /// 构建右键菜单
  Widget _buildContextMenu() {
    return Container(
      width: 200,
      decoration: BoxDecoration(
        color: const Color(0xFF333333),
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: const Color(0xFF555555)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(0x30),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 颜色设置
          _buildContextMenuItem(
            title: '颜色设置',
            onTap: () {
              // 打开颜色选择对话框
              _showColorSelectionDialog();
            },
            icon: Icons.color_lens,
          ),
          // 速度设置
          _buildContextMenuItem(
            title: '更新速度',
            onTap: () {
              // 打开速度选择对话框
              _showSpeedSelectionDialog();
            },
            icon: Icons.speed,
          ),
          // 时间范围
          _buildContextMenuItem(
            title: '时间范围',
            onTap: () {
              // 打开时间范围选择对话框
              _showTimeRangeSelectionDialog();
            },
            icon: Icons.timer,
          ),
          // 显示网格线
          _buildContextMenuItem(
            title: _showGridLines ? '隐藏网格线' : '显示网格线',
            onTap: () {
              setState(() {
                _showGridLines = !_showGridLines;
              });
              _hideContextMenu();
            },
            icon: _showGridLines ? Icons.grid_on : Icons.grid_off,
          ),
          // 显示数据点
          _buildContextMenuItem(
            title: _showDataPoints ? '隐藏数据点' : '显示数据点',
            onTap: () {
              setState(() {
                _showDataPoints = !_showDataPoints;
              });
              _hideContextMenu();
            },
            icon: _showDataPoints
                ? Icons.remove_red_eye
                : Icons.remove_red_eye_outlined,
          ),
          // 折线弯曲度
          _buildContextMenuItem(
            title: _isCurved ? '直线' : '弯曲折线',
            onTap: () {
              setState(() {
                _isCurved = !_isCurved;
              });
              _hideContextMenu();
            },
            icon: Icons.show_chart,
          ),
        ],
      ),
    );
  }

  /// 构建右键菜单项
  Widget _buildContextMenuItem({
    required String title,
    required VoidCallback onTap,
    required IconData icon,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Row(
          children: [
            Icon(icon, size: 16, color: Colors.white),
            const SizedBox(width: 8.0),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(color: Colors.white, fontSize: 14.0),
              ),
            ),
          ],
        ),
      ),
      onHover: (hovered) {
        setState(() {
          // 可以添加悬停效果
        });
      },
    );
  }

  /// 显示颜色选择对话框
  void _showColorSelectionDialog() {
    _hideContextMenu();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('选择图表颜色', style: TextStyle(color: Colors.white)),
          backgroundColor: const Color(0xFF333333),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 颜色选择选项
              _buildColorOption('CPU', _chartColors['cpu'] ?? Colors.lightBlue),
              _buildColorOption(
                '内存',
                _chartColors['memory'] ?? Colors.lightGreen,
              ),
              _buildColorOption('磁盘', _chartColors['disk'] ?? Colors.orange),
              _buildColorOption('网络', _chartColors['network'] ?? Colors.purple),
              _buildColorOption('GPU', _chartColors['gpu'] ?? Colors.pink),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('关闭', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  /// 构建颜色选择选项
  Widget _buildColorOption(String title, Color currentColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Colors.white)),
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                color: currentColor,
                margin: const EdgeInsets.only(right: 12.0),
              ),
              DropdownButton<Color>(
                value: currentColor,
                onChanged: (Color? newValue) {
                  if (newValue != null) {
                    setState(() {
                      _chartColors[title.toLowerCase()] = newValue;
                    });
                  }
                },
                dropdownColor: const Color(0xFF444444),
                style: const TextStyle(color: Colors.white),
                items: [
                  DropdownMenuItem(
                    value: Colors.lightBlue,
                    child: Text(
                      '浅蓝色',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  DropdownMenuItem(
                    value: Colors.lightGreen,
                    child: Text(
                      '浅绿色',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  DropdownMenuItem(
                    value: Colors.orange,
                    child: Text(
                      '橙色',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  DropdownMenuItem(
                    value: Colors.purple,
                    child: Text(
                      '紫色',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  DropdownMenuItem(
                    value: Colors.pink,
                    child: Text(
                      '粉色',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  DropdownMenuItem(
                    value: Colors.red,
                    child: Text(
                      '红色',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  DropdownMenuItem(
                    value: Colors.yellow,
                    child: Text(
                      '黄色',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  DropdownMenuItem(
                    value: Colors.cyan,
                    child: Text(
                      '青色',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 显示速度选择对话框
  void _showSpeedSelectionDialog() {
    _hideContextMenu();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('选择更新速度', style: TextStyle(color: Colors.white)),
          backgroundColor: const Color(0xFF333333),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 速度选择选项
              _buildSpeedOption('1秒', 1000),
              _buildSpeedOption('500毫秒', 500),
              _buildSpeedOption('200毫秒', 200),
              _buildSpeedOption('100毫秒', 100),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('关闭', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  /// 构建速度选择选项
  Widget _buildSpeedOption(String title, int speed) {
    final bool isSelected = _updateInterval == speed;
    return InkWell(
      onTap: () {
        setState(() {
          _updateInterval = speed;
        });
        // 重启监控以应用新的更新间隔
        _stopMonitoring();
        _startMonitoring();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        decoration: BoxDecoration(color: const Color(0xFF333333)),
        child: Row(
          children: [
            // 自定义单选按钮
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Colors.white : Colors.grey,
                  width: isSelected ? 6 : 2,
                ),
              ),
            ),
            const SizedBox(width: 8.0),
            Text(title, style: const TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );
  }

  /// 显示时间范围选择对话框
  void _showTimeRangeSelectionDialog() {
    _hideContextMenu();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('选择时间范围', style: TextStyle(color: Colors.white)),
          backgroundColor: const Color(0xFF333333),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 时间范围选择选项
              for (final timeRange in _timeRangeOptions)
                _buildTimeRangeOption(timeRange),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('关闭', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  /// 构建时间范围选择选项
  Widget _buildTimeRangeOption(int timeRange) {
    final bool isSelected = _selectedTimeRange == timeRange;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedTimeRange = timeRange;
          // 更新最大数据点数量
          _maxDataPoints = timeRange;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: const Color(0xFF333333),
        ),
        child: Row(
          children: [
            // 自定义单选按钮
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Colors.white : Colors.grey,
                  width: isSelected ? 6 : 2,
                ),
              ),
            ),
            const SizedBox(width: 8.0),
            Text('$timeRange秒', style: const TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );
  }

  /// 隐藏右键菜单
  void _hideContextMenu() {
    setState(() {
      _showContextMenu = false;
      _contextMenuPosition = null;
    });
  }

  /// 构建左侧面板（系统概览）
  Widget _buildLeftPanel() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '性能',
            style: TextStyle(
              fontSize: 18.0,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16.0),

          // CPU 使用度小部件
          _buildPerformanceTile(
            title: 'CPU',
            usage: _cpuUsage,
            value: '${_cpuUsage.toStringAsFixed(1)}%',
            color: Colors.lightBlue,
          ),
          const SizedBox(height: 16.0),

          // 内存使用度小部件
          _buildPerformanceTile(
            title: '内存',
            usage: _memoryUsage,
            value: '${_memoryUsage.toStringAsFixed(1)}%',
            color: Colors.lightGreen,
          ),
          const SizedBox(height: 16.0),

          // 磁盘使用度小部件
          _buildPerformanceTile(
            title: '磁盘',
            usage: _diskUsage,
            value: '${_diskUsage.toStringAsFixed(1)}%',
            color: Colors.orange,
          ),
          const SizedBox(height: 16.0),

          // 网络使用度小部件
          _buildPerformanceTile(
            title: '网络',
            usage: _networkUsage,
            value: '${_networkUsage.toStringAsFixed(1)}%',
            color: Colors.purple,
          ),
          const SizedBox(height: 16.0),

          // GPU 使用度小部件
          _buildPerformanceTile(
            title: 'GPU',
            usage: _gpuUsage,
            value: '${_gpuUsage.toStringAsFixed(1)}%',
            color: Colors.pink,
          ),
        ],
      ),
    );
  }

  /// 构建右侧面板（详细图表）
  Widget _buildRightPanel() {
    // 根据选中的指标获取标题
    String getMetricTitle(String metric) {
      switch (metric) {
        case 'cpu':
          return 'CPU';
        case 'memory':
          return '内存';
        case 'disk':
          return '磁盘';
        case 'network':
          return '网络';
        case 'gpu':
          return 'GPU';
        default:
          return 'CPU';
      }
    }

    // 获取当前使用度
    double getCurrentUsage(String metric) {
      switch (metric) {
        case 'cpu':
          return _cpuUsage;
        case 'memory':
          return _memoryUsage;
        case 'disk':
          return _diskUsage;
        case 'network':
          return _networkUsage;
        case 'gpu':
          return _gpuUsage;
        default:
          return 0.0;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              getMetricTitle(_selectedMetric),
              style: const TextStyle(
                fontSize: 18.0,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const Text(
              '100%',
              style: TextStyle(fontSize: 16.0, color: Colors.white),
            ),
          ],
        ),
        const SizedBox(height: 8.0),
        Expanded(
          child: Card(
            color: const Color(0xFF1A1A1A),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: _buildMetricGraph(_selectedMetric),
            ),
          ),
        ),
        const SizedBox(height: 16.0),

        // 当前指标详细信息
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${getCurrentUsage(_selectedMetric).toStringAsFixed(1)}% 使用度',
              style: const TextStyle(fontSize: 14.0, color: Colors.white),
            ),
            Text(
              '${DateTime.now().hour}:${DateTime.now().minute}:${DateTime.now().second}',
              style: const TextStyle(fontSize: 14.0, color: Colors.grey),
            ),
          ],
        ),
      ],
    );
  }

  /// 构建性能指标卡片
  Widget _buildPerformanceTile({
    required String title,
    required double usage,
    required String value,
    required Color color,
  }) {
    // 根据标题选择对应的历史数据列表
    List<double> dataList;
    switch (title) {
      case 'CPU':
        dataList = _cpuHistory;
        break;
      case '内存':
        dataList = _memoryHistory;
        break;
      case '磁盘':
        dataList = _diskHistory;
        break;
      case '网络':
        dataList = _networkHistory;
        break;
      case 'GPU':
        dataList = _gpuHistory;
        break;
      default:
        dataList = [];
    }

    // 将历史数据转换为FlSpot列表，用于折线图表
    List<FlSpot> chartData;
    if (dataList.isNotEmpty) {
      chartData = _convertToFlSpots(dataList, title.toLowerCase());
    } else {
      // 如果还没有实际数据，使用模拟数据
      chartData = _generateMockChartData(30, maxValue: 100);
    }

    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D2D),
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(
          color: _selectedMetric == title.toLowerCase()
              ? Colors.white
              : const Color(0xFF444444),
          width: _selectedMetric == title.toLowerCase() ? 2.0 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14.0,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14.0,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8.0),
          SizedBox(
            height: 40,
            child: GestureDetector(
              onTap: () {
                // 点击小图表，切换右侧大图表
                setState(() {
                  _selectedMetric = title.toLowerCase();
                });
              },
              onSecondaryTapDown: (details) {
                // 右键点击，显示菜单
                _openContextMenu(details, title.toLowerCase());
              },
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  minX: 0,
                  maxX: chartData.length.toDouble() - 1,
                  minY: 0,
                  maxY: 100,
                  lineBarsData: [
                    LineChartBarData(
                      spots: chartData,
                      isCurved: _isCurved,
                      barWidth: 2,
                      color: color,
                      dotData: FlDotData(show: _showDataPoints),
                      belowBarData: BarAreaData(
                        show: true,
                        color: color.withAlpha(0x33),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 构建指标图表
  Widget _buildMetricGraph(String metric) {
    // 根据指标类型获取对应的历史数据
    List<double> historyData;
    switch (metric) {
      case 'cpu':
        historyData = _cpuHistory;
        break;
      case 'memory':
        historyData = _memoryHistory;
        break;
      case 'disk':
        historyData = _diskHistory;
        break;
      case 'network':
        historyData = _networkHistory;
        break;
      case 'gpu':
        historyData = _gpuHistory;
        break;
      default:
        historyData = _cpuHistory;
    }

    // 使用实际数据，如果没有则使用模拟数据
    List<FlSpot> chartData;
    if (historyData.isNotEmpty) {
      chartData = _convertToFlSpots(historyData, metric);
    } else {
      chartData = _generateMockChartData(120);
    }

    return Listener(
      onPointerDown: (event) {
        if (event.kind == PointerDeviceKind.mouse &&
            event.buttons == kSecondaryMouseButton) {
          // 右键点击，显示菜单
          _openContextMenu(event, metric);
        }
      },
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: _showGridLines,
            drawHorizontalLine: true,
            drawVerticalLine: true,
            horizontalInterval: 20,
            verticalInterval: 20,
            getDrawingHorizontalLine: (value) {
              return FlLine(color: Color(0xFF333333), strokeWidth: 1);
            },
            getDrawingVerticalLine: (value) {
              return FlLine(color: Color(0xFF333333), strokeWidth: 1);
            },
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              axisNameWidget: Text(
                '$_selectedTimeRange秒',
                style: TextStyle(color: Colors.grey),
              ),
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              axisNameWidget: Text(
                '使用度(%)',
                style: TextStyle(color: Colors.grey),
              ),
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                interval: 20,
                getTitlesWidget: (value, meta) {
                  return Text(
                    '${value.toInt()}%',
                    style: TextStyle(color: Colors.grey),
                  );
                },
              ),
            ),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(
            show: true,
            border: Border.all(color: Color(0xFF444444)),
          ),
          minX: 0,
          maxX: chartData.length > 119 ? 119 : chartData.length.toDouble() - 1,
          minY: 0,
          maxY: 100,
          lineBarsData: [
            LineChartBarData(
              spots: chartData,
              isCurved: _isCurved,
              barWidth: 2,
              color: _chartColors[metric] ?? Color(0xFF4A90E2),
              dotData: FlDotData(show: _showDataPoints),
              belowBarData: BarAreaData(
                show: true,
                color:
                    (_chartColors[metric] ?? Color(0xFF4A90E2)).withAlpha(0x33),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 缓存转换后的FlSpot列表，避免重复计算
  final Map<String, List<FlSpot>> _chartDataCache = {};

  /// 将数据列表转换为FlSpot列表，用于折线图表
  List<FlSpot> _convertToFlSpots(List<double> dataList, String key) {
    // 检查缓存中是否已有结果
    if (_chartDataCache.containsKey(key) &&
        _chartDataCache[key]!.length == dataList.length) {
      return _chartDataCache[key]!;
    }

    final List<FlSpot> spots = [];
    for (int i = 0; i < dataList.length; i++) {
      spots.add(FlSpot(i.toDouble(), dataList[i]));
    }

    // 缓存结果
    _chartDataCache[key] = spots;
    return spots;
  }

  /// 生成模拟图表数据（用于初始显示，直到有实际数据）
  List<FlSpot> _generateMockChartData(
    int count, {
    double minValue = 0,
    double maxValue = 100,
  }) {
    final List<FlSpot> spots = [];
    final Random random = Random();
    double currentValue = (minValue + maxValue) / 2;

    for (int i = 0; i < count; i++) {
      currentValue += (random.nextDouble() - 0.5) * 10;
      currentValue = currentValue.clamp(minValue, maxValue);
      spots.add(FlSpot(i.toDouble(), currentValue));
    }

    return spots;
  }
}

class FlTitlesData {
  const FlTitlesData();
}

class FlGridData {
  const FlGridData();
}
