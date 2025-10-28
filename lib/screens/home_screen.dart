import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../modules/performance_monitor.dart';
import '../modules/system_optimizer.dart';
import '../modules/log_manager.dart';

/// 系统主页面
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // 模块实例
  late PerformanceMonitor _performanceMonitor;
  late SystemOptimizer _systemOptimizer;
  
  // 性能数据
  final List<FlSpot> _cpuUsageData = [];
  final List<FlSpot> _memoryUsageData = [];
  final List<FlSpot> _gpuUsageData = [];
  final List<FlSpot> _diskReadSpeedData = [];
  final List<FlSpot> _diskWriteSpeedData = [];
  int _runningProcessCount = 0;
  
  // 当前性能数据
  double _currentCpuUsage = 0.0;
  double _currentMemoryUsage = 0.0;
  double _currentGpuUsage = 0.0;
  double _currentDiskReadSpeed = 0.0;
  double _currentDiskWriteSpeed = 0.0;
  int _totalMemory = 0;
  int _usedMemory = 0;
  
  // 系统信息
  String _computerName = '未知';
  String _osVersion = '未知';
  String _cpuName = '未知';

  // UI 状态
  bool _isOptimizing = false;
  bool _isCleaningMemory = false;
  String _statusMessage = '系统正常运行中';
  Color _statusColor = Colors.green;
  String _selectedTab = '性能'; // 性能、进程、服务等标签

  // 定时器
  Timer? _dataUpdateTimer;

  @override
  void initState() {
    super.initState();
    try {
      // 初始化模块
      _performanceMonitor = PerformanceMonitor();
      _systemOptimizer = SystemOptimizer();

      // 模拟进程数量
      _runningProcessCount = 50 + Random().nextInt(100);

      // 初始化性能监控
      _performanceMonitor.initialize(samplingInterval: 1);
      
      // 初始更新
      _updatePerformanceData();

      // 设置定时器定期更新数据
      _dataUpdateTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        _updatePerformanceData();
      });
      
      LogManager.logInfo('HomeScreen初始化完成', 'HomeScreen');
    } catch (e) {
      LogManager.logError('HomeScreen初始化异常: $e', 'HomeScreen');
    }

  @override
  void dispose() {
    // 清理资源
    _dataUpdateTimer?.cancel();
    _performanceMonitor.dispose();
    super.dispose();
  }

  /// 更新性能数据
  void _updatePerformanceData() {
    try {
      // 从PerformanceMonitor获取最新数据
      final performanceData = _performanceMonitor.getCurrentPerformanceData();
      
      // 更新当前性能数据
      setState(() {
        _currentCpuUsage = performanceData.cpuUsage;
        _currentMemoryUsage = (performanceData.usedMemory / performanceData.totalMemory) * 100;
        _currentGpuUsage = performanceData.gpuUsage;
        _currentDiskReadSpeed = performanceData.diskReadSpeed;
        _currentDiskWriteSpeed = performanceData.diskWriteSpeed;
        _totalMemory = performanceData.totalMemory;
        _usedMemory = performanceData.usedMemory;
      });
      
      // 添加到图表数据
      _updateChartData(performanceData);
      
      // 更新状态消息
      _updateStatusMessage();
    } catch (e) {
      LogManager.logError('更新性能数据失败: $e', 'HomeScreen');
    }
  }

  /// 更新图表数据
  void _updateChartData(dynamic data) {
    setState(() {
      // 限制图表数据点数量
      if (_cpuUsageData.length > 60) { // 保留1分钟的数据点
        _cpuUsageData.removeAt(0);
        _memoryUsageData.removeAt(0);
        _gpuUsageData.removeAt(0);
        _diskReadSpeedData.removeAt(0);
        _diskWriteSpeedData.removeAt(0);
      }

      // 添加新的数据点
      final x = _cpuUsageData.length.toDouble();
      _cpuUsageData.add(FlSpot(x, data.cpuUsage));
      _memoryUsageData.add(FlSpot(x, (data.usedMemory / data.totalMemory) * 100));
      _gpuUsageData.add(FlSpot(x, data.gpuUsage));
      _diskReadSpeedData.add(FlSpot(x, data.diskReadSpeed));
      _diskWriteSpeedData.add(FlSpot(x, data.diskWriteSpeed));
    });
  }

  /// 更新状态消息
  void _updateStatusMessage() {
    String message;
    Color color;

    // 根据系统状态设置不同的消息和颜色
    if (_isOptimizing || _isCleaningMemory) {
      message = '正在执行系统优化...';
      color = Colors.blue;
    } else {
      message = '系统正常运行中';
      color = Colors.green;
    }

    setState(() {
      _statusMessage = message;
      _statusColor = color;
    });
  }




  /// 更新状态消息
  void _updateStatusMessage() {
    String message;
    Color color;

    // 根据系统状态设置不同的消息和颜色
    if (_isOptimizing || _isCleaningMemory) {
      message = '正在执行系统优化...';
      color = Colors.blue;
    } else {
      message = '系统正常运行中';
      color = Colors.green;
    }

    setState(() {
      _statusMessage = message;
      _statusColor = color;
    });
  }

  /// 执行系统优化
  Future<void> _performSystemOptimization() async {
    setState(() {
      _isOptimizing = true;
      _statusMessage = '正在执行系统优化...';
      _statusColor = Colors.blue;
    });

    try {
      final success = await _systemOptimizer.performOptimizationAsync();
      setState(() {
        _statusMessage = success ? '系统优化完成' : '系统优化失败';
        _statusColor = success ? Colors.green : Colors.red;
      });
    } catch (e) {
      LogManager.logError('执行系统优化失败: $e', 'HomeScreen');
      setState(() {
        _statusMessage = '系统优化失败: $e';
        _statusColor = Colors.red;
      });
    } finally {
      setState(() {
        _isOptimizing = false;
      });
    }
  }

  /// 执行内存清理
  Future<void> _cleanSystemMemory() async {
    setState(() {
      _isCleaningMemory = true;
      _statusMessage = '正在清理内存...';
      _statusColor = Colors.blue;
    });

    try {
      // 模拟内存清理
      final freedMemory = Random().nextInt(500) + 100; // 模拟释放100-600MB内存
      await Future.delayed(const Duration(seconds: 2)); // 模拟清理过程
      
      setState(() {
        // 更新状态消息
        _statusMessage = '内存清理完成，释放了 $freedMemory MB';
        _statusColor = Colors.green;
      });
    } catch (e) {
      LogManager.logError('内存清理失败: $e', 'HomeScreen');
      setState(() {
        _statusMessage = '内存清理失败: $e';
        _statusColor = Colors.red;
      });
    } finally {
      setState(() {
        _isCleaningMemory = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      body: Column(
        children: [
          // 顶部导航栏
          Container(
            padding: const EdgeInsets.all(10),
            color: Colors.grey[800],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '任务管理器',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
                Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: _statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      _statusMessage,
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // 标签栏
          Container(
            height: 40,
            color: Colors.grey[800],
            child: Row(
              children: [
                // 性能标签
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedTab = '性能';
                    });
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderBottom: BorderSide(
                        color: _selectedTab == '性能' ? Colors.blue : Colors.transparent,
                        width: 2,
                      ),
                      color: _selectedTab == '性能' ? Colors.grey[700] : Colors.transparent,
                    ),
                    child: Text(
                      '性能',
                      style: TextStyle(
                        color: _selectedTab == '性能' ? Colors.white : Colors.grey[300],
                        fontWeight: _selectedTab == '性能' ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
                // 进程标签
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedTab = '进程';
                    });
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderBottom: BorderSide(
                        color: _selectedTab == '进程' ? Colors.blue : Colors.transparent,
                        width: 2,
                      ),
                      color: _selectedTab == '进程' ? Colors.grey[700] : Colors.transparent,
                    ),
                    child: Text(
                      '进程',
                      style: TextStyle(
                        color: _selectedTab == '进程' ? Colors.white : Colors.grey[300],
                        fontWeight: _selectedTab == '进程' ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
                // 服务标签
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedTab = '服务';
                    });
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderBottom: BorderSide(
                        color: _selectedTab == '服务' ? Colors.blue : Colors.transparent,
                        width: 2,
                      ),
                      color: _selectedTab == '服务' ? Colors.grey[700] : Colors.transparent,
                    ),
                    child: Text(
                      '服务',
                      style: TextStyle(
                        color: _selectedTab == '服务' ? Colors.white : Colors.grey[300],
                        fontWeight: _selectedTab == '服务' ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
                // 系统信息标签
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedTab = '系统信息';
                    });
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderBottom: BorderSide(
                        color: _selectedTab == '系统信息' ? Colors.blue : Colors.transparent,
                        width: 2,
                      ),
                      color: _selectedTab == '系统信息' ? Colors.grey[700] : Colors.transparent,
                    ),
                    child: Text(
                      '系统信息',
                      style: TextStyle(
                        color: _selectedTab == '系统信息' ? Colors.white : Colors.grey[300],
                        fontWeight: _selectedTab == '系统信息' ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: _selectedTab == '性能' 
              ? SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '系统资源',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        SizedBox(height: 16),
                        
                        // 系统资源使用情况 - 这里应该和之前的资源卡片内容相同
                        GridView.count(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          children: [
                            // CPU 资源卡片
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.grey[900] ?? Colors.black,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: Colors.grey[700] ?? Colors.grey),
                              ),
                              padding: EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('CPU', style: TextStyle(color: Colors.grey[400] ?? Colors.grey, fontSize: 12)),
                                  Text('${_currentCpuUsage.toStringAsFixed(1)}%', style: TextStyle(color: Colors.blue, fontSize: 18, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                            // 内存 资源卡片
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.grey[900] ?? Colors.black,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: Colors.grey[700] ?? Colors.grey),
                              ),
                              padding: EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('内存', style: TextStyle(color: Colors.grey[400] ?? Colors.grey, fontSize: 12)),
                                  Text('${_usedMemory}MB / ${_totalMemory}MB', style: TextStyle(color: Colors.green, fontSize: 18, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                            // GPU 资源卡片
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.grey[900] ?? Colors.black,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: Colors.grey[700] ?? Colors.grey),
                              ),
                              padding: EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('GPU', style: TextStyle(color: Colors.grey[400] ?? Colors.grey, fontSize: 12)),
                                  Text('${_currentGpuUsage.toStringAsFixed(1)}%', style: TextStyle(color: Colors.orange, fontSize: 18, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                            // 磁盘I/O 资源卡片
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.grey[900] ?? Colors.black,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: Colors.grey[700] ?? Colors.grey),
                              ),
                              padding: EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('磁盘I/O', style: TextStyle(color: Colors.grey[400] ?? Colors.grey, fontSize: 12)),
                                  Text('读: ${_currentDiskReadSpeed.toStringAsFixed(0)}KB/s\n写: ${_currentDiskWriteSpeed.toStringAsFixed(0)}KB/s', style: TextStyle(color: Colors.purple, fontSize: 18, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                          ],
                        ),
                        
                        SizedBox(height: 24),
                        
                        Text(
                          '性能图表',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        SizedBox(height: 16),
                        
                        // CPU图表
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('CPU 使用率', style: TextStyle(color: Colors.white, fontSize: 14)),
                            SizedBox(height: 8),
                            Container(
                              height: 80,
                              decoration: BoxDecoration(
                                color: Colors.grey[900] ?? Colors.black,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: Colors.grey[700] ?? Colors.grey),
                              ),
                              padding: EdgeInsets.all(8),
                              child: LineChart(
                                LineChartData(
                                  gridData: FlGridData(show: false),
                                  titlesData: FlTitlesData(show: false),
                                  borderData: FlBorderData(show: false),
                                  minX: _cpuUsageData.isNotEmpty ? _cpuUsageData.first.x : 0,
                                  maxX: _cpuUsageData.isNotEmpty ? _cpuUsageData.last.x : 60,
                                  minY: 0,
                                  maxY: 100,
                                  lineBarsData: [
                                    LineChartBarData(
                                      spots: _cpuUsageData,
                                      isCurved: false,
                                      color: Colors.blue,
                                      dotData: FlDotData(show: false),
                                      belowBarData: BarAreaData(
                                        show: true,
                                        color: Colors.blue.withOpacity(0.2),
                                      ),
                                      barWidth: 2,
                                    ),
                                  ],
                                  lineTouchData: LineTouchData(enabled: true),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        
                        // 内存图表
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('内存使用', style: TextStyle(color: Colors.white, fontSize: 14)),
                            SizedBox(height: 8),
                            Container(
                              height: 80,
                              decoration: BoxDecoration(
                                color: Colors.grey[900] ?? Colors.black,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: Colors.grey[700] ?? Colors.grey),
                              ),
                              padding: EdgeInsets.all(8),
                              child: LineChart(
                                LineChartData(
                                  gridData: FlGridData(show: false),
                                  titlesData: FlTitlesData(show: false),
                                  borderData: FlBorderData(show: false),
                                  minX: _memoryUsageData.isNotEmpty ? _memoryUsageData.first.x : 0,
                                  maxX: _memoryUsageData.isNotEmpty ? _memoryUsageData.last.x : 60,
                                  minY: 0,
                                  maxY: 100,
                                  lineBarsData: [
                                    LineChartBarData(
                                      spots: _memoryUsageData,
                                      isCurved: false,
                                      color: Colors.green,
                                      dotData: FlDotData(show: false),
                                      belowBarData: BarAreaData(
                                        show: true,
                                        color: Colors.green.withOpacity(0.2),
                                      ),
                                      barWidth: 2,
                                    ),
                                  ],
                                  lineTouchData: LineTouchData(enabled: true),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        
                        // GPU图表
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('GPU 使用率', style: TextStyle(color: Colors.white, fontSize: 14)),
                            SizedBox(height: 8),
                            Container(
                              height: 80,
                              decoration: BoxDecoration(
                                color: Colors.grey[900] ?? Colors.black,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: Colors.grey[700] ?? Colors.grey),
                              ),
                              padding: EdgeInsets.all(8),
                              child: LineChart(
                                LineChartData(
                                  gridData: FlGridData(show: false),
                                  titlesData: FlTitlesData(show: false),
                                  borderData: FlBorderData(show: false),
                                  minX: _gpuUsageData.isNotEmpty ? _gpuUsageData.first.x : 0,
                                  maxX: _gpuUsageData.isNotEmpty ? _gpuUsageData.last.x : 60,
                                  minY: 0,
                                  maxY: 100,
                                  lineBarsData: [
                                    LineChartBarData(
                                      spots: _gpuUsageData,
                                      isCurved: false,
                                      color: Colors.orange,
                                      dotData: FlDotData(show: false),
                                      belowBarData: BarAreaData(
                                        show: true,
                                        color: Colors.orange.withOpacity(0.2),
                                      ),
                                      barWidth: 2,
                                    ),
                                  ],
                                  lineTouchData: LineTouchData(enabled: true),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        
                        // 磁盘I/O图表
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('磁盘 I/O', style: TextStyle(color: Colors.white, fontSize: 14)),
                            SizedBox(height: 8),
                            Container(
                              height: 80,
                              decoration: BoxDecoration(
                                color: Colors.grey[900] ?? Colors.black,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: Colors.grey[700] ?? Colors.grey),
                              ),
                              padding: EdgeInsets.all(8),
                              child: LineChart(
                                LineChartData(
                                  gridData: FlGridData(show: false),
                                  titlesData: FlTitlesData(show: false),
                                  borderData: FlBorderData(show: false),
                                  minX: _diskReadSpeedData.isNotEmpty ? _diskReadSpeedData.first.x : 0,
                                  maxX: _diskReadSpeedData.isNotEmpty ? _diskReadSpeedData.last.x : 60,
                                  minY: 0,
                                  maxY: max(
                                    100,
                                    max(
                                      _diskReadSpeedData.isNotEmpty ? _diskReadSpeedData.map((spot) => spot.y).reduce((a, b) => a > b ? a : b) : 0,
                                      _diskWriteSpeedData.isNotEmpty ? _diskWriteSpeedData.map((spot) => spot.y).reduce((a, b) => a > b ? a : b) : 0
                                    ) * 1.2
                                  ),
                                  lineBarsData: [
                                    LineChartBarData(
                                      spots: _diskReadSpeedData,
                                      isCurved: false,
                                      color: Colors.green,
                                      dotData: FlDotData(show: false),
                                      belowBarData: BarAreaData(show: false),
                                      barWidth: 2,
                                    ),
                                    LineChartBarData(
                                      spots: _diskWriteSpeedData,
                                      isCurved: false,
                                      color: Colors.red,
                                      dotData: FlDotData(show: false),
                                      belowBarData: BarAreaData(show: false),
                                      barWidth: 2,
                                    ),
                                  ],
                                  lineTouchData: LineTouchData(enabled: true),
                                ),
                              ),
                            ),
                            SizedBox(height: 8),
                            Row(
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 12,
                                      height: 12,
                                      color: Colors.green,
                                    ),
                                    SizedBox(width: 4),
                                    Text('读取', style: TextStyle(color: Colors.grey[400] ?? Colors.grey, fontSize: 12)),
                                  ],
                                ),
                                SizedBox(width: 16),
                                Row(
                                  children: [
                                    Container(
                                      width: 12,
                                      height: 12,
                                      color: Colors.red,
                                    ),
                                    SizedBox(width: 4),
                                    Text('写入', style: TextStyle(color: Colors.grey[400] ?? Colors.grey, fontSize: 12)),
                                  ],
                                )
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )
              : _selectedTab == '系统信息'
                ? SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '系统信息',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          SizedBox(height: 16),
                          
                          // 系统信息卡片
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.grey[900] ?? Colors.black,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: Colors.grey[700] ?? Colors.grey),
                            ),
                            padding: EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('设备名称: ${_computerName}', style: TextStyle(color: Colors.white)),
                                SizedBox(height: 8),
                                Text('操作系统: ${_osVersion}', style: TextStyle(color: Colors.white)),
                                SizedBox(height: 8),
                                Text('处理器: ${_cpuName}', style: TextStyle(color: Colors.white)),
                                SizedBox(height: 8),
                                Text('物理内存: ${_totalMemory}MB', style: TextStyle(color: Colors.white)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : Center(
                    child: Text(
                      '此功能尚未实现',
                      style: TextStyle(color: Colors.grey[400]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // 构建标签按钮
  Widget _buildTab(String label, String tabName) {
    return Padding(
      padding: const EdgeInsets.only(left: 10),
      child: TextButton(
        onPressed: () {
          setState(() {
            _selectedTab = tabName;
          });
        },
        style: ButtonStyle(
          backgroundColor: MaterialStateProperty.resolveWith<Color>((states) {
            return _selectedTab == tabName ? Colors.grey[700]! : Colors.transparent;
          }),
          foregroundColor: MaterialStateProperty.resolveWith<Color>((states) {
            return _selectedTab == tabName ? Colors.white : Colors.grey[400]!;
          }),
        ),
        child: Text(label),
      ),
    );
  }

  // 构建性能标签页
  Widget _buildPerformanceTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 性能概览卡片
          Card(
            color: Colors.grey[800],
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '概览',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  SizedBox(height: 16),
                  
                  // 系统资源使用情况
                  GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    children: [
                      // CPU 资源卡片
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.grey[900] ?? Colors.black,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.grey[700] ?? Colors.grey),
                        ),
                        padding: EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('CPU', style: TextStyle(color: Colors.grey[400] ?? Colors.grey, fontSize: 12)),
                            Text('${_currentCpuUsage.toStringAsFixed(1)}%', style: TextStyle(color: Colors.blue, fontSize: 18, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      // 内存 资源卡片
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.grey[900] ?? Colors.black,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.grey[700] ?? Colors.grey),
                        ),
                        padding: EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('内存', style: TextStyle(color: Colors.grey[400] ?? Colors.grey, fontSize: 12)),
                            Text('${_usedMemory}MB / ${_totalMemory}MB', style: TextStyle(color: Colors.green, fontSize: 18, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      // GPU 资源卡片
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.grey[900] ?? Colors.black,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.grey[700] ?? Colors.grey),
                        ),
                        padding: EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('GPU', style: TextStyle(color: Colors.grey[400] ?? Colors.grey, fontSize: 12)),
                            Text('${_currentGpuUsage.toStringAsFixed(1)}%', style: TextStyle(color: Colors.orange, fontSize: 18, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      // 磁盘I/O 资源卡片
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.grey[900] ?? Colors.black,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.grey[700] ?? Colors.grey),
                        ),
                        padding: EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('磁盘I/O', style: TextStyle(color: Colors.grey[400] ?? Colors.grey, fontSize: 12)),
                            Text('读: ${_currentDiskReadSpeed.toStringAsFixed(0)}KB/s\n写: ${_currentDiskWriteSpeed.toStringAsFixed(0)}KB/s', style: TextStyle(color: Colors.purple, fontSize: 18, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          SizedBox(height: 16),
          
          // 性能图表区域
          Card(
            color: Colors.grey[800],
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '性能图表',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  SizedBox(height: 16),
                  
                  // CPU图表
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('CPU 使用率', style: TextStyle(color: Colors.white, fontSize: 14)),
                      SizedBox(height: 8),
                      Container(
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.grey[900] ?? Colors.black,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.grey[700] ?? Colors.grey),
                        ),
                        padding: EdgeInsets.all(8),
                        child: LineChart(
                          LineChartData(
                            gridData: FlGridData(show: false),
                            titlesData: FlTitlesData(show: false),
                            borderData: FlBorderData(show: false),
                            minX: _cpuUsageData.isNotEmpty ? _cpuUsageData.first.x : 0,
                            maxX: _cpuUsageData.isNotEmpty ? _cpuUsageData.last.x : 60,
                            minY: 0,
                            maxY: 100,
                            lineBarsData: [
                              LineChartBarData(
                                spots: _cpuUsageData,
                                isCurved: false,
                                color: Colors.blue,
                                dotData: FlDotData(show: false),
                                belowBarData: BarAreaData(
                                  show: true,
                                  color: Colors.blue.withOpacity(0.2),
                                ),
                                barWidth: 2,
                              ),
                            ],
                            lineTouchData: LineTouchData(enabled: true),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  
                  // 内存图表
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('内存使用', style: TextStyle(color: Colors.white, fontSize: 14)),
                      SizedBox(height: 8),
                      Container(
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.grey[900] ?? Colors.black,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.grey[700] ?? Colors.grey),
                        ),
                        padding: EdgeInsets.all(8),
                        child: LineChart(
                          LineChartData(
                            gridData: FlGridData(show: false),
                            titlesData: FlTitlesData(show: false),
                            borderData: FlBorderData(show: false),
                            minX: _memoryUsageData.isNotEmpty ? _memoryUsageData.first.x : 0,
                            maxX: _memoryUsageData.isNotEmpty ? _memoryUsageData.last.x : 60,
                            minY: 0,
                            maxY: 100,
                            lineBarsData: [
                              LineChartBarData(
                                spots: _memoryUsageData,
                                isCurved: false,
                                color: Colors.green,
                                dotData: FlDotData(show: false),
                                belowBarData: BarAreaData(
                                  show: true,
                                  color: Colors.green.withOpacity(0.2),
                                ),
                                barWidth: 2,
                              ),
                            ],
                            lineTouchData: LineTouchData(enabled: true),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  
                  // GPU图表
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('GPU 使用率', style: TextStyle(color: Colors.white, fontSize: 14)),
                      SizedBox(height: 8),
                      Container(
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.grey[900] ?? Colors.black,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.grey[700] ?? Colors.grey),
                        ),
                        padding: EdgeInsets.all(8),
                        child: LineChart(
                          LineChartData(
                            gridData: FlGridData(show: false),
                            titlesData: FlTitlesData(show: false),
                            borderData: FlBorderData(show: false),
                            minX: _gpuUsageData.isNotEmpty ? _gpuUsageData.first.x : 0,
                            maxX: _gpuUsageData.isNotEmpty ? _gpuUsageData.last.x : 60,
                            minY: 0,
                            maxY: 100,
                            lineBarsData: [
                              LineChartBarData(
                                spots: _gpuUsageData,
                                isCurved: false,
                                color: Colors.orange,
                                dotData: FlDotData(show: false),
                                belowBarData: BarAreaData(
                                  show: true,
                                  color: Colors.orange.withOpacity(0.2),
                                ),
                                barWidth: 2,
                              ),
                            ],
                            lineTouchData: LineTouchData(enabled: true),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  
                  // 磁盘I/O图表
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('磁盘 I/O', style: TextStyle(color: Colors.white, fontSize: 14)),
                      SizedBox(height: 8),
                      Container(
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.grey[900] ?? Colors.black,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.grey[700] ?? Colors.grey),
                        ),
                        padding: EdgeInsets.all(8),
                        child: LineChart(
                          LineChartData(
                            gridData: FlGridData(show: false),
                            titlesData: FlTitlesData(show: false),
                            borderData: FlBorderData(show: false),
                            minX: _diskReadSpeedData.isNotEmpty ? _diskReadSpeedData.first.x : 0,
                            maxX: _diskReadSpeedData.isNotEmpty ? _diskReadSpeedData.last.x : 60,
                            minY: 0,
                            maxY: max(
                              100,
                              max(
                                _diskReadSpeedData.isNotEmpty ? _diskReadSpeedData.map((spot) => spot.y).reduce((a, b) => a > b ? a : b) : 0,
                                _diskWriteSpeedData.isNotEmpty ? _diskWriteSpeedData.map((spot) => spot.y).reduce((a, b) => a > b ? a : b) : 0
                              ) * 1.2
                            ),
                            lineBarsData: [
                              LineChartBarData(
                                spots: _diskReadSpeedData,
                                isCurved: false,
                                color: Colors.green,
                                dotData: FlDotData(show: false),
                                belowBarData: BarAreaData(show: false),
                                barWidth: 2,
                              ),
                              LineChartBarData(
                                spots: _diskWriteSpeedData,
                                isCurved: false,
                                color: Colors.red,
                                dotData: FlDotData(show: false),
                                belowBarData: BarAreaData(show: false),
                                barWidth: 2,
                              ),
                            ],
                            lineTouchData: LineTouchData(enabled: true),
                          ),
                        ),
                      ),
                      SizedBox(height: 8),
                      Row(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                color: Colors.green,
                              ),
                              SizedBox(width: 4),
                              Text('读取', style: TextStyle(color: Colors.grey[400] ?? Colors.grey, fontSize: 12)),
                            ],
                          ),
                          SizedBox(width: 16),
                          Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                color: Colors.red,
                              ),
                              SizedBox(width: 4),
                              Text('写入', style: TextStyle(color: Colors.grey[400] ?? Colors.grey, fontSize: 12)),
                            ],
                          )
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          SizedBox(height: 16),
          
          // 快速操作按钮
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isOptimizing ? null : _performSystemOptimization,
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('一键优化'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[700],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isCleaningMemory ? null : _cleanSystemMemory,
                  icon: const Icon(Icons.memory),
                  label: const Text('清理内存'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[700],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 构建系统信息标签页
  Widget _buildSystemInfoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Card(
        color: Colors.grey[800],
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '系统信息',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
              ),
              SizedBox(height: 16),
              Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('操作系统', style: TextStyle(color: Colors.grey[400])),
                      Text('Windows 10/11', style: TextStyle(color: Colors.white)),
                    ],
                  ),
                  Divider(color: Colors.grey[700], height: 20),
                ],
              ),
              Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('SysMaster Pro 版本', style: TextStyle(color: Colors.grey[400])),
                      Text('1.0.0', style: TextStyle(color: Colors.white)),
                    ],
                  ),
                  Divider(color: Colors.grey[700], height: 20),
                ],
              ),
              Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('处理器', style: TextStyle(color: Colors.grey[400])),
                      Text('Intel(R) Xeon(R) W-2135 CPU @ 3.70GHz', style: TextStyle(color: Colors.white)),
                    ],
                  ),
                  Divider(color: Colors.grey[700], height: 20),
                ],
              ),
              Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('安装内存', style: TextStyle(color: Colors.grey[400])),
                      Text('${_totalMemory} MB', style: TextStyle(color: Colors.white)),
                    ],
                  ),
                  Divider(color: Colors.grey[700], height: 20),
                ],
              ),
              Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('运行进程数', style: TextStyle(color: Colors.grey[400])),
                      Text('$_runningProcessCount', style: TextStyle(color: Colors.white)),
                    ],
                  ),
                  Divider(color: Colors.grey[700], height: 20),
                ],
              ),
              Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('最后优化时间', style: TextStyle(color: Colors.grey[400])),
                      Text('今天', style: TextStyle(color: Colors.white)),
                    ],
                  ),
                  Divider(color: Colors.grey[700], height: 20),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 构建信息行
  Widget _buildInfoRow(String label, String value) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(color: Colors.grey[400])),
            Text(value, style: TextStyle(color: Colors.white)),
          ],
        ),
        Divider(color: Colors.grey[700], height: 20),
      ],
    );
  }

  // 构建空标签页
  Widget _buildEmptyTab() {
    return Center(
      child: Text(
        '$_selectedTab 功能正在开发中...',
        style: TextStyle(color: Colors.white),
      ),
    );
  }

  // 构建Windows风格的资源卡片
  Widget _buildResourceCardWindowsStyle(String title, String value, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[900] ?? Colors.black,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.grey[700] ?? Colors.grey),
      ),
      padding: EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(color: Colors.grey[400], fontSize: 12),
          ),
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  // 构建性能图表
  Widget _buildPerformanceChart(String title, List<FlSpot> data, Color lineColor, double minY, double maxY) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(color: Colors.grey[400], fontSize: 12),
        ),
        SizedBox(height: 8),
        Container(
          height: 80,
          decoration: BoxDecoration(
            color: Colors.grey[900],
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.grey[700] ?? Colors.grey),
          ),
          padding: EdgeInsets.all(8),
          child: LineChart(
            LineChartData(
              gridData: FlGridData(show: false),
              titlesData: FlTitlesData(show: false),
              borderData: FlBorderData(show: false),
              minX: data.isNotEmpty ? data.first.x : 0,
              maxX: data.isNotEmpty ? data.last.x : 60,
              minY: minY,
              maxY: maxY,
              lineBarsData: [
                LineChartBarData(
                  spots: data,
                  isCurved: false,
                  color: lineColor ?? Colors.blue,
                  dotData: FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: (lineColor ?? Colors.blue).withOpacity(0.2),
                  ),
                  barWidth: 2,
                ),
              ],
              lineTouchData: LineTouchData(enabled: true),
            ),
          ),
        ),
      ],
    );
  }



  // 构建Windows风格的资源卡片
  Widget _buildResourceCardWindowsStyle(String title, String value, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[900] ?? Colors.black,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.grey[700] ?? Colors.grey),
      ),
      padding: EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: Colors.grey[400] ?? Colors.grey, fontSize: 12)),
          Text(value, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  // 构建性能图表
  Widget _buildPerformanceChart(String title, List<FlSpot> data, Color lineColor, double minY, double maxY) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(color: Colors.white, fontSize: 14)),
        SizedBox(height: 8),
        Container(
          height: 80,
          decoration: BoxDecoration(
            color: Colors.grey[900] ?? Colors.black,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.grey[700] ?? Colors.grey),
          ),
          padding: EdgeInsets.all(8),
          child: LineChart(
            LineChartData(
              gridData: FlGridData(show: false),
              titlesData: FlTitlesData(show: false),
              borderData: FlBorderData(show: false),
              minX: data.isNotEmpty ? data.first.x : 0,
              maxX: data.isNotEmpty ? data.last.x : 60,
              minY: minY,
              maxY: maxY,
              lineBarsData: [
                LineChartBarData(
                  spots: data,
                  isCurved: false,
                  color: lineColor,
                  dotData: FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: lineColor.withOpacity(0.2),
                  ),
                  barWidth: 2,
                ),
              ],
              lineTouchData: LineTouchData(enabled: true),
            ),
          ),
        ),
      ],
    );
  }

  // 构建磁盘I/O图表
  Widget _buildDiskIChart() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '磁盘 I/O',
          style: TextStyle(color: Colors.grey[400], fontSize: 12),
        ),
        SizedBox(height: 8),
        Container(
          height: 80,
          decoration: BoxDecoration(
            color: Colors.grey[900] ?? Colors.black,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.grey[700] ?? Colors.grey),
          ),
          padding: EdgeInsets.all(8),
          child: LineChart(
            LineChartData(
              gridData: FlGridData(show: false),
              titlesData: FlTitlesData(show: false),
              borderData: FlBorderData(show: false),
              minX: _diskReadSpeedData.isNotEmpty ? _diskReadSpeedData.first.x : 0,
              maxX: _diskReadSpeedData.isNotEmpty ? _diskReadSpeedData.last.x : 60,
              minY: 0,
              maxY: max(
                100,
                max(
                  _diskReadSpeedData.isNotEmpty ? _diskReadSpeedData.map((spot) => spot.y).reduce((a, b) => a > b ? a : b) : 0,
                  _diskWriteSpeedData.isNotEmpty ? _diskWriteSpeedData.map((spot) => spot.y).reduce((a, b) => a > b ? a : b) : 0
                ) * 1.2
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: _diskReadSpeedData,
                  isCurved: false,
                  color: Colors.green,
                  dotData: FlDotData(show: false),
                  belowBarData: BarAreaData(show: false),
                  barWidth: 2,
                ),
                LineChartBarData(
                  spots: _diskWriteSpeedData,
                  isCurved: false,
                  color: Colors.red,
                  dotData: FlDotData(show: false),
                  belowBarData: BarAreaData(show: false),
                  barWidth: 2,
                ),
              ],
              lineTouchData: LineTouchData(enabled: true),
            ),
          ),
        ),
        SizedBox(height: 4),
        Row(
          children: [
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  color: Colors.green,
                ),
                SizedBox(width: 4),
                Text('读取', style: TextStyle(color: Colors.grey[400], fontSize: 12)),
              ],
            ),
            SizedBox(width: 16),
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  color: Colors.red,
                ),
                SizedBox(width: 4),
                Text('写入', style: TextStyle(color: Colors.grey[400], fontSize: 12)),
              ],
            )
          ],
        ),
      ],
    );
  }



  // 构建图例项
  Widget _buildLegendItem(String text, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          color: color,
        ),
        SizedBox(width: 4),
        Text(text, style: TextStyle(color: Colors.grey[400], fontSize: 12)),
      ],
    );
  }
}