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
    // 初始化模块
    _performanceMonitor = PerformanceMonitor();
    _systemOptimizer = SystemOptimizer();

    // 启动性能监控
    _performanceMonitor.startMonitoring();
    
    // 初始更新
    _updatePerformanceData();
    
    // 模拟进程数量
    _runningProcessCount = 50 + Random().nextInt(100);

    // 设置定时器定期更新数据
    _dataUpdateTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updatePerformanceData();
    });

  @override
  void dispose() {
    _stopDataMonitoring();
    super.dispose();
  }

  /// 初始化各个模块
  void _initializeModules() {
    try {
      _performanceMonitor = PerformanceMonitor();
      _performanceMonitor.initialize(samplingInterval: 1);
      
      _systemOptimizer = SystemOptimizer();
      
      // 模拟进程数量
      _runningProcessCount = 50 + Random().nextInt(100);
      
      LogManager.logInfo('HomeScreen模块初始化完成', 'HomeScreen');
    } catch (e) {
      LogManager.logError('HomeScreen模块初始化失败: $e', 'HomeScreen');
    }
  }

  /// 开始数据监控
  void _startDataMonitoring() {
    _dataUpdateTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      _updatePerformanceData();
    });
  }

  /// 停止数据监控
  void _stopDataMonitoring() {
    _dataUpdateTimer?.cancel();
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
  void _updateChartData(SystemPerformanceData data) {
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

  void _initializeModules() {
    try {
      // 初始化性能监控模块
      _performanceMonitor = PerformanceMonitor();
      
      // 初始化系统优化模块
      _systemOptimizer = SystemOptimizer();
      
      // 模拟进程数量
      _runningProcessCount = 50 + Random().nextInt(100);
      
      LogManager.logInfo('HomeScreen模块初始化完成', 'HomeScreen');
    } catch (e) {
      LogManager.logError('初始化模块失败: $e', 'HomeScreen');
    }
  }

  void _startDataMonitoring() {
    try {
      // 启动性能监控
      _performanceMonitor.startMonitoring();
      
      // 初始更新
      _updatePerformanceData();
      
      // 设置定时器定期更新数据
      _dataUpdateTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        _updatePerformanceData();
      });
    } catch (e) {
      LogManager.logError('启动数据监控失败: $e', 'HomeScreen');
    }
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

  /// 清理内存
  Future<void> _cleanSystemMemory() async {
    setState(() {
      _isCleaningMemory = true;
      _statusMessage = '正在清理内存...';
      _statusColor = Colors.blue;
    });

    try {
      // 模拟内存清理结果
      final result = MemoryCleanResult(true, 1024);
      setState(() {
        _statusMessage = result.success
            ? '内存清理完成，释放了 ${result.freedMemoryMB}MB' 
            : '内存清理失败';
        _statusColor = result.success ? Colors.green : Colors.red;
      });
    } catch (e) {
      LogManager.logError('清理内存失败: $e', 'HomeScreen');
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
                _buildTab('性能', '性能'),
                _buildTab('进程', '进程'),
                _buildTab('服务', '服务'),
                _buildTab('系统信息', '系统信息'),
              ],
            ),
          ),
          
          Expanded(
            child: _selectedTab == '性能' ? _buildPerformanceTab() : 
                   _selectedTab == '系统信息' ? _buildSystemInfoTab() :
                   _buildEmptyTab(),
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
                      _buildResourceCardWindowsStyle('CPU', '${_currentCpuUsage.toStringAsFixed(1)}%', Colors.blue),
                      _buildResourceCardWindowsStyle('内存', '${_usedMemory}MB / ${_totalMemory}MB', Colors.green),
                      _buildResourceCardWindowsStyle('GPU', '${_currentGpuUsage.toStringAsFixed(1)}%', Colors.orange),
                      _buildResourceCardWindowsStyle('磁盘I/O', '读: ${_currentDiskReadSpeed.toStringAsFixed(0)}KB/s\n写: ${_currentDiskWriteSpeed.toStringAsFixed(0)}KB/s', Colors.purple),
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
                  _buildPerformanceChart('CPU 使用率', _cpuUsageData, Colors.blue, 0, 100),
                  SizedBox(height: 16),
                  
                  // 内存图表
                  _buildPerformanceChart('内存使用', _memoryUsageData, Colors.green, 0, 100),
                  SizedBox(height: 16),
                  
                  // GPU图表
                  _buildPerformanceChart('GPU 使用率', _gpuUsageData, Colors.orange, 0, 100),
                  SizedBox(height: 16),
                  
                  // 磁盘I/O图表
                  _buildDiskIChart(),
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
              _buildInfoRow('操作系统', 'Windows 10/11'),
              _buildInfoRow('SysMaster Pro 版本', '1.0.0'),
              _buildInfoRow('处理器', 'Intel(R) Xeon(R) W-2135 CPU @ 3.70GHz'),
              _buildInfoRow('安装内存', '${_totalMemory} MB'),
              _buildInfoRow('运行进程数', '$_runningProcessCount'),
              _buildInfoRow('最后优化时间', '今天'),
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
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.grey[700]),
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
            border: Border.all(color: Colors.grey[700]),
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
                  strokeWidth: 2,
                  dotData: FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: lineColor.withOpacity(0.2),
                  ),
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
            color: Colors.grey[900],
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.grey[700]),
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
                  strokeWidth: 2,
                  dotData: FlDotData(show: false),
                  belowBarData: BarAreaData(show: false),
                ),
                LineChartBarData(
                  spots: _diskWriteSpeedData,
                  isCurved: false,
                  color: Colors.red,
                  strokeWidth: 2,
                  dotData: FlDotData(show: false),
                  belowBarData: BarAreaData(show: false),
                ),
              ],
              lineTouchData: LineTouchData(enabled: true),
            ),
          ),
        ),
        SizedBox(height: 4),
        Row(
          children: [
            _buildLegendItem('读取', Colors.green),
            SizedBox(width: 16),
            _buildLegendItem('写入', Colors.red),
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
            
            const SizedBox(height: 24),
            
            // 系统信息
            Text(
                '系统信息',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text('操作系统'),
                        Text('Windows 10/11'),
                      ],
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text('SysMaster Pro 版本'),
                        Text('1.0.0'),
                      ],
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text('最后优化时间'),
                        Text('今天'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  }
}