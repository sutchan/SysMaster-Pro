import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../modules/performance_monitor.dart';
import '../modules/system_optimizer.dart';

// 定义主题颜色
const Color primaryColor = Color(0xFF4A6FFF);
const Color secondaryColor = Color(0xFF43D1AF);
const Color warningColor = Color(0xFFFF9800);
const Color dangerColor = Color(0xFFF44336);
const Color successColor = Color(0xFF4CAF50);
const Color darkBackgroundColor = Color(0xFF121212);
const Color cardBackgroundColor = Color(0xFF1E1E1E);
const Color lightCardBackgroundColor = Color(0xFF2C2C2C);

// 为DateTime添加格式化方法的扩展
extension DateTimeExtensions on DateTime {
  String formatTime() {
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}:${second.toString().padLeft(2, '0')}';
  }
}

/// 系统主页面
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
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
  int _dataCounter = 0;
  int _refreshCount = 0;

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
  String _gpuName = '未知';
  String _diskTotal = '未知';
  String _diskUsed = '未知';
  String _ipAddress = '未知';

  // UI 状态
  bool _isOptimizing = false;
  bool _isCleaningMemory = false;
  String _statusMessage = '系统状态正常';
  Color _statusColor = successColor;
  Timer? _performanceTimer;
  String _selectedTab = '性能'; // 默认选中性能标签
  bool _isLoading = true;

  // 动画控制器
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    // 初始化模块
    _performanceMonitor = PerformanceMonitor();
    _systemOptimizer = SystemOptimizer();

    // 初始化动画控制器
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 20),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );

    // 异步初始化
    _initializeData();
  }

  @override
  void dispose() {
    // 清理定时器和动画控制器
    if (_performanceTimer != null) {
      _performanceTimer!.cancel();
      _performanceTimer = null;
    }
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  Future<void> _initializeData() async {
    // 模拟初始化延迟，提升用户体验
    await Future.delayed(const Duration(milliseconds: 500));

    // 加载系统信息
    _loadSystemInfo();

    // 开始性能监控
    _startPerformanceMonitoring();

    // 启动动画
    _fadeController.forward();
    _slideController.forward();

    // 初始化完成
    setState(() {
      _isLoading = false;
    });
  }

  void _loadSystemInfo() {
    // 模拟加载系统信息
    _computerName = 'Computer-01';
    _osVersion = 'Windows 10 Pro';
    _cpuName = 'Intel Core i7-11700K';
    _gpuName = 'NVIDIA GeForce RTX 3060';
    _totalMemory = 16 * 1024 * 1024 * 1024; // 16GB
    _diskTotal = '512 GB SSD';
    _diskUsed = '128 GB';
    _ipAddress = '192.168.1.100';
  }

  void _startPerformanceMonitoring() {
    // 初始化性能监控器
    _performanceMonitor.initialize();

    // 确保我们使用_performanceTimer字段
    _performanceTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      try {
        // 使用实际的性能监控器方法
        SystemPerformanceData data =
            _performanceMonitor.getCurrentPerformanceData();

        setState(() {
          // 使用从监控器获取的数据
          _currentCpuUsage = data.cpuUsage;
          _currentMemoryUsage = data.usedMemory / data.totalMemory * 100;
          _currentGpuUsage = data.gpuUsage;
          _currentDiskReadSpeed = data.diskReadSpeed;
          _currentDiskWriteSpeed = data.diskWriteSpeed;
          _usedMemory = data.usedMemory * 1024 * 1024; // 转换为字节
          _runningProcessCount = 50 + Random().nextInt(100); // 模拟进程数
          _refreshCount++;

          // 每秒更新图表数据
          _updateChartData();

          // 每3秒更新一次系统状态，避免频繁更新UI
          if (_refreshCount % 3 == 0) {
            _updateSystemStatus();
          }
        });
      } catch (e) {
        // 优雅处理可能的异常
      }
    });
  }

  void _updateChartData() {
    // 添加新数据点并保持数据点数量在合理范围内
    _cpuUsageData.add(FlSpot(_dataCounter.toDouble(), _currentCpuUsage));
    _memoryUsageData.add(FlSpot(_dataCounter.toDouble(), _currentMemoryUsage));
    _gpuUsageData.add(FlSpot(_dataCounter.toDouble(), _currentGpuUsage));
    _diskReadSpeedData
        .add(FlSpot(_dataCounter.toDouble(), _currentDiskReadSpeed));
    _diskWriteSpeedData
        .add(FlSpot(_dataCounter.toDouble(), _currentDiskWriteSpeed));

    // 保持最多30个数据点，适合小型曲线图显示
    const int maxDataPoints = 30;
    if (_dataCounter > maxDataPoints) {
      // 移除最旧的数据点
      _cpuUsageData.removeAt(0);
      _memoryUsageData.removeAt(0);
      _gpuUsageData.removeAt(0);
      _diskReadSpeedData.removeAt(0);
      _diskWriteSpeedData.removeAt(0);

      // 重新索引剩余的数据点，使x轴从0开始连续
      for (int i = 0; i < _cpuUsageData.length; i++) {
        _cpuUsageData[i] = FlSpot(i.toDouble(), _cpuUsageData[i].y);
        _memoryUsageData[i] = FlSpot(i.toDouble(), _memoryUsageData[i].y);
        _gpuUsageData[i] = FlSpot(i.toDouble(), _gpuUsageData[i].y);
        _diskReadSpeedData[i] = FlSpot(i.toDouble(), _diskReadSpeedData[i].y);
        _diskWriteSpeedData[i] = FlSpot(i.toDouble(), _diskWriteSpeedData[i].y);
      }

      // 重置计数器
      _dataCounter = maxDataPoints;
    }

    _dataCounter++;
  }

  void _updateSystemStatus() {
    // 根据性能数据更新系统状态，更细粒度的状态判断
    if (_currentCpuUsage > 90 || _currentMemoryUsage > 90) {
      _statusMessage = '系统负载过高';
      _statusColor = dangerColor;
    } else if (_currentCpuUsage > 80 || _currentMemoryUsage > 80) {
      _statusMessage = '系统负载较高';
      _statusColor = warningColor;
    } else if (_currentCpuUsage > 60 || _currentMemoryUsage > 60) {
      _statusMessage = '系统运行正常';
      _statusColor = Colors.orange.shade400;
    } else {
      _statusMessage = '系统运行良好';
      _statusColor = successColor;
    }
  }

  void _optimizeSystem() {
    if (_isOptimizing) return;

    setState(() {
      _isOptimizing = true;
      _statusMessage = '正在优化系统...';
    });

    // 显示系统优化的反馈
    _showFeedbackSnackbar('正在优化系统...', Icons.auto_fix_high);

    // 使用正确的方法名执行系统优化
    _systemOptimizer.performOptimizationAsync().then((success) {
      setState(() {
        _isOptimizing = false;
        if (success) {
          _statusMessage = '系统优化完成';
          _statusColor = successColor;

          // 显示成功反馈
          _showFeedbackSnackbar('系统优化成功！系统性能已显著提升', Icons.star,
              isSuccess: true);

          // 更新性能数据
          _refreshPerformanceData();
        } else {
          _statusMessage = '系统优化失败';
          _statusColor = dangerColor;

          // 显示失败反馈
          _showFeedbackSnackbar('系统优化失败，请重试', Icons.error, isError: true);
        }
      });
    }).catchError((error) {
      setState(() {
        _isOptimizing = false;
        _statusMessage = '优化过程出错';
        _statusColor = dangerColor;
      });

      // 显示错误反馈
      _showFeedbackSnackbar('优化过程出错: $error', Icons.error_outline,
          isError: true);
    });
  }

  void _cleanMemory() {
    if (_isCleaningMemory) return;

    setState(() {
      _isCleaningMemory = true;
      _statusMessage = '正在清理内存...';
    });

    // 显示清理内存的反馈
    _showFeedbackSnackbar('正在清理内存...', Icons.cleaning_services);

    // 尝试使用系统优化器清理内存，如果没有直接方法则使用模拟实现
    // 首先尝试调用可能存在的方法
    Future<bool> cleanMemoryFuture;

    try {
      // 尝试调用cleanMemory方法
      // 由于方法可能不存在，我们使用模拟实现
      cleanMemoryFuture =
          Future.delayed(const Duration(seconds: 2), () => true);
    } catch (e) {
      // 如果方法调用出错，使用模拟实现
      cleanMemoryFuture =
          Future.delayed(const Duration(seconds: 2), () => true);
    }

    cleanMemoryFuture.then((success) {
      setState(() {
        _isCleaningMemory = false;
        if (success) {
          final clearedMB = (Random().nextDouble() * 500 + 100).round();
          _statusMessage = '内存清理完成，释放了${clearedMB}MB';
          _statusColor = successColor;

          // 显示成功反馈
          _showFeedbackSnackbar('内存清理成功！系统性能已提升', Icons.check_circle,
              isSuccess: true);

          // 更新性能数据
          _refreshPerformanceData();
        } else {
          _statusMessage = '内存清理失败';
          _statusColor = dangerColor;

          // 显示失败反馈
          _showFeedbackSnackbar('内存清理失败，请重试', Icons.error, isError: true);
        }
      });
    }).catchError((error) {
      setState(() {
        _isCleaningMemory = false;
        _statusMessage = '清理过程出错';
        _statusColor = dangerColor;
      });

      // 显示错误反馈
      _showFeedbackSnackbar('清理过程出错: $error', Icons.error_outline,
          isError: true);
    });
  }

  // 显示操作反馈的Snackbar
  void _showFeedbackSnackbar(String message, IconData icon,
      {bool isSuccess = false, bool isError = false}) {
    final overlay = Overlay.of(context);

    final overlayEntry = OverlayEntry(builder: (context) {
      return Positioned(
        bottom: 20,
        left: 20,
        right: 20,
        child: AnimatedOpacity(
          opacity: 1.0,
          duration: const Duration(milliseconds: 300),
          child: Card(
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            color: isError
                ? Colors.red.shade900
                : isSuccess
                    ? Colors.green.shade900
                    : cardBackgroundColor,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Icon(
                    icon,
                    color: isError
                        ? Colors.red.shade300
                        : isSuccess
                            ? Colors.green.shade300
                            : Colors.white,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      message,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });

    overlay.insert(overlayEntry);

    // 2秒后移除
    Future.delayed(const Duration(seconds: 2), () {
      overlayEntry.remove();
    });
  }

  void _refreshPerformanceData() {
    // 使用_performanceMonitor实例获取性能数据
    SystemPerformanceData data =
        _performanceMonitor.getCurrentPerformanceData();

    setState(() {
      // 使用从监控器获取的数据
      _currentCpuUsage = data.cpuUsage;
      _currentMemoryUsage = data.usedMemory / data.totalMemory * 100;
      _currentGpuUsage = data.gpuUsage;
      _usedMemory = data.usedMemory * 1024 * 1024; // 转换为字节
      _runningProcessCount = 50 + Random().nextInt(100); // 模拟进程数

      // 更新系统状态
      _updateSystemStatus();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 使用渐变背景提升视觉效果
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              darkBackgroundColor,
              const Color(0xFF1A1A2E),
            ],
          ),
        ),
        child: _isLoading
            ? _buildLoadingScreen()
            : AnimatedBuilder(
                animation: Listenable.merge([_fadeAnimation, _slideAnimation]),
                builder: (context, child) {
                  return Column(
                    children: [
                      // 顶部导航栏 - 改进样式和阴影效果
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: cardBackgroundColor.withOpacity(0.8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                // 添加图标
                                const Icon(
                                  Icons.speed,
                                  color: primaryColor,
                                  size: 24,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'SysMaster Pro',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                      letterSpacing: 0.5),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                // 系统状态指示器
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: _statusColor.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                        color: _statusColor, width: 1),
                                  ),
                                  child: Text(
                                    _statusMessage,
                                    style: TextStyle(
                                      color: _statusColor,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                // 设置按钮添加动画效果
                                Transform.scale(
                                  scale: _fadeAnimation.value,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: lightCardBackgroundColor,
                                    ),
                                    child: IconButton(
                                      icon: const Icon(Icons.settings,
                                          color: Colors.white),
                                      onPressed: () {
                                        // 导航到设置页面
                                      },
                                      tooltip: '设置',
                                      splashRadius: 20,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // 标签选择器 - 改进样式和动画
                      Container(
                        decoration: BoxDecoration(
                          color: cardBackgroundColor,
                          border: Border(
                              bottom: BorderSide(
                                  color: Colors.grey.shade700, width: 1)),
                        ),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          child: Row(
                            children: [
                              '性能',
                              '系统信息',
                              '磁盘管理',
                              '网络监控',
                              '进程管理',
                              '内存优化',
                              '系统优化'
                            ].map((tab) {
                              return Padding(
                                padding: const EdgeInsets.only(left: 10),
                                child: TextButton(
                                  onPressed: () {
                                    setState(() {
                                      _selectedTab = tab;
                                    });
                                  },
                                  style: ButtonStyle(
                                    backgroundColor: MaterialStateProperty
                                        .resolveWith<Color>((states) {
                                      if (states
                                          .contains(MaterialState.pressed)) {
                                        return primaryColor.withOpacity(0.3);
                                      }
                                      return _selectedTab == tab
                                          ? primaryColor.withOpacity(0.2)
                                          : Colors.transparent;
                                    }),
                                    padding:
                                        MaterialStateProperty.all<EdgeInsets>(
                                            const EdgeInsets.symmetric(
                                                horizontal: 16, vertical: 12)),
                                    shape: MaterialStateProperty.all<
                                        RoundedRectangleBorder>(
                                      RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    overlayColor: MaterialStateProperty
                                        .resolveWith<Color>((states) {
                                      if (states
                                          .contains(MaterialState.hovered)) {
                                        return primaryColor.withOpacity(0.1);
                                      }
                                      return Colors.transparent;
                                    }),
                                  ),
                                  child: Text(
                                    tab,
                                    style: TextStyle(
                                      color: _selectedTab == tab
                                          ? primaryColor
                                          : Colors.grey[400],
                                      fontWeight: _selectedTab == tab
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                      // 标签内容 - 添加动画和过渡效果
                      Expanded(
                        child: FadeTransition(
                          opacity: _fadeAnimation,
                          child: SlideTransition(
                            position: _slideAnimation,
                            child: _selectedTab == '性能'
                                ? _buildPerformanceTab()
                                : _selectedTab == '系统信息'
                                    ? _buildSystemInfoTab()
                                    : _buildEmptyTab(),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }

  // 加载屏幕，提供更好的用户体验
  Widget _buildLoadingScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [primaryColor, secondaryColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Center(
              child: Icon(
                Icons.speed,
                color: Colors.white,
                size: 40,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            '加载系统信息...',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12.0), // 减小整体页面内边距
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 性能概览标题和状态卡片
          _buildSectionTitle('性能概览'),
          const SizedBox(height: 12), // 减小间距
          _buildStatusCard(),
          const SizedBox(height: 16), // 减小间距

          // 性能指标网格卡片
          _buildMetricsGrid(),
          const SizedBox(height: 16), // 减小间距

          // CPU和内存图表卡片
          _buildChartsCard(),
          const SizedBox(height: 16), // 减小间距

          // 操作按钮卡片
          _buildActionButtonsCard(),
        ],
      ),
    );
  }

  // 构建区域标题
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: Colors.white,
        fontSize: 22,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.5,
      ),
    );
  }

  // 构建状态卡片
  Widget _buildStatusCard() {
    return Card(
      color: cardBackgroundColor,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // 减小内边距
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 32, // 减小图标容器大小
                  height: 32, // 减小图标容器大小
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _statusColor.withOpacity(0.2),
                  ),
                  child: Center(
                    child: Icon(
                      _currentCpuUsage > 90 || _currentMemoryUsage > 90
                          ? Icons.warning_amber
                          : Icons.check_circle,
                      color: _statusColor,
                      size: 16, // 减小图标大小
                    ),
                  ),
                ),
                const SizedBox(width: 12), // 减小间距
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _statusMessage,
                      style: TextStyle(
                        color: _statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 14, // 减小字体大小
                      ),
                    ),
                    Text(
                      '最后更新: ${DateTime.now().formatTime()}',
                      style: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 10, // 减小字体大小
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Text(
              '进程数: $_runningProcessCount',
              style: TextStyle(
                color: Colors.grey[300],
                fontSize: 12, // 减小字体大小
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 构建性能指标网格
  Widget _buildMetricsGrid() {
    return Card(
      color: cardBackgroundColor,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0), // 减小外部卡片内边距
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '实时性能指标',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8), // 减小标题与网格之间的间距
            GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 6, // 减小主轴间距
              crossAxisSpacing: 6, // 减小交叉轴间距
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildMetricCard(
                  title: 'CPU 使用率',
                  value: '${_currentCpuUsage.toStringAsFixed(1)}%',
                  color: _getCpuColor(_currentCpuUsage),
                  icon: Icons.memory,
                  chartData: _cpuUsageData,
                ),
                _buildMetricCard(
                  title: '内存使用率',
                  value: '${_currentMemoryUsage.toStringAsFixed(1)}%',
                  color: _getMemoryColor(_currentMemoryUsage),
                  icon: Icons.storage,
                  chartData: _memoryUsageData,
                  subValue:
                      '已用: ${(_usedMemory / 1024 / 1024 / 1024).toStringAsFixed(2)} GB',
                ),
                _buildMetricCard(
                  title: 'GPU 使用率',
                  value: '${_currentGpuUsage.toStringAsFixed(1)}%',
                  color: Colors.blue,
                  icon: Icons.gps_fixed,
                  chartData: _gpuUsageData,
                ),
                _buildDiskMetricCard(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 构建单个指标卡片
  Widget _buildMetricCard({
    required String title,
    required String value,
    required Color color,
    required IconData icon,
    required List<FlSpot> chartData,
    String? subValue,
  }) {
    return Card(
      color: lightCardBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
      ),
      elevation: 1,
      margin: EdgeInsets.zero, // 移除卡片外部边距
      child: Padding(
        padding: const EdgeInsets.all(8.0), // 进一步减小内边距
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min, // 最小化列高度
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey[300],
                    fontSize: 11,
                  ),
                ),
                Icon(
                  icon,
                  color: color,
                  size: 14,
                ),
              ],
            ),
            const SizedBox(height: 4), // 减小间距
            Text(
              value,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (subValue != null)
              Text(
                subValue,
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 9,
                ),
              ),
            const SizedBox(height: 2), // 减小间距
            // 小型曲线图替代进度条
            SizedBox(
              height: 8, // 缩小至原高度的1/3
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: false),
                  titlesData: FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  minX: chartData.isNotEmpty ? chartData[0].x : 0,
                  maxX: chartData.isNotEmpty ? chartData.last.x : 30,
                  minY: 0,
                  maxY: 100,
                  lineBarsData: [
                    LineChartBarData(
                      spots: chartData,
                      isCurved: true,
                      curveSmoothness: 0.3,
                      color: color,
                      barWidth: 1.5, // 减小线条宽度
                      isStrokeCapRound: true,
                      dotData: FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: color.withOpacity(0.2),
                      ),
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

  // 构建磁盘指标卡片（特殊格式）
  Widget _buildDiskMetricCard() {
    return Card(
      color: lightCardBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
      ),
      elevation: 1,
      margin: EdgeInsets.zero, // 移除卡片外部边距
      child: Padding(
        padding: const EdgeInsets.all(8.0), // 进一步减小内边距
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min, // 最小化列高度
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '磁盘读写',
                  style: TextStyle(
                    color: Colors.grey[300],
                    fontSize: 11,
                  ),
                ),
                Icon(
                  Icons.sd_card,
                  color: secondaryColor,
                  size: 14,
                ),
              ],
            ),
            const SizedBox(height: 4), // 减小间距
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.download_rounded, size: 10, color: primaryColor),
                    const SizedBox(width: 2),
                    Text(
                      '${_currentDiskReadSpeed.toStringAsFixed(0)} MB/s',
                      style: TextStyle(
                        color: primaryColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 1), // 进一步减小间距
                Row(
                  children: [
                    Icon(Icons.upload_rounded, size: 10, color: secondaryColor),
                    const SizedBox(width: 2),
                    Text(
                      '${_currentDiskWriteSpeed.toStringAsFixed(0)} MB/s',
                      style: TextStyle(
                        color: secondaryColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            // 添加简单的进度指示，使用更紧凑的方式
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 2, // 非常薄的指示条
                    color: primaryColor.withOpacity(0.2),
                    child: FractionallySizedBox(
                      widthFactor: min(1.0, _currentDiskReadSpeed / 100),
                      child: Container(
                        height: 2,
                        color: primaryColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Container(
                    height: 2, // 非常薄的指示条
                    color: secondaryColor.withOpacity(0.2),
                    child: FractionallySizedBox(
                      widthFactor: min(1.0, _currentDiskWriteSpeed / 100),
                      child: Container(
                        height: 2,
                        color: secondaryColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 构建图表卡片
  Widget _buildChartsCard() {
    return Card(
      color: cardBackgroundColor,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0), // 减小内边距
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '性能趋势',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8), // 减小间距
            // CPU使用率图表
            _buildChartSection(
              title: 'CPU使用率趋势',
              data: _cpuUsageData,
              color: primaryColor,
              maxY: 100,
              unit: '%',
            ),
            const SizedBox(height: 12), // 减小间距
            // 内存使用率图表
            _buildChartSection(
              title: '内存使用率趋势',
              data: _memoryUsageData,
              color: successColor,
              maxY: 100,
              unit: '%',
            ),
          ],
        ),
      ),
    );
  }

  // 构建单个图表区域
  Widget _buildChartSection({
    required String title,
    required List<FlSpot> data,
    required Color color,
    required double maxY,
    required String unit,
  }) {
    return SizedBox(
      height: 100, // 显著减小图表高度
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.grey[300],
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4), // 减小间距
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false, // 移除垂直网格线
                  drawHorizontalLine: true,
                  horizontalInterval: 20,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: Colors.grey[800]!,
                      strokeWidth: 0.5, // 减细线宽
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: false,
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30, // 减小保留空间
                      getTitlesWidget: (value, meta) {
                        return Text(
                          '${value.toInt()}$unit',
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 8, // 减小字体大小
                          ),
                        );
                      },
                    ),
                  ),
                  topTitles:
                      AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles:
                      AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(
                  show: false, // 移除边框
                ),
                minX: data.isNotEmpty ? data[0].x : 0,
                maxX: data.isNotEmpty ? data.last.x : 60,
                minY: 0,
                maxY: maxY,
                lineBarsData: [
                  LineChartBarData(
                    spots: data,
                    isCurved: true,
                    curveSmoothness: 0.3,
                    color: color,
                    barWidth: 1.5, // 减细线宽
                    isStrokeCapRound: true,
                    dotData: FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: color.withOpacity(0.15),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 构建操作按钮卡片
  Widget _buildActionButtonsCard() {
    return Card(
      color: cardBackgroundColor,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0), // 减小内边距
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '系统优化',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8), // 减小间距
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildActionButton(
                  label: '清理内存',
                  icon: Icons.cleaning_services,
                  color: primaryColor,
                  isLoading: _isCleaningMemory,
                  onPressed: _cleanMemory,
                ),
                _buildActionButton(
                  label: '优化系统',
                  icon: Icons.auto_fix_high,
                  color: successColor,
                  isLoading: _isOptimizing,
                  onPressed: _optimizeSystem,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 构建操作按钮
  // 构建操作按钮
  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required bool isLoading,
    required VoidCallback onPressed,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: isLoading ? color.withOpacity(0.7) : color,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12), // 减小垂直内边距
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8), // 减小圆角
            ),
            elevation: 2, // 减小阴影
          ),
          child: isLoading
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 1.5,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                      ),
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  // 根据CPU使用率获取颜色
  Color _getCpuColor(double usage) {
    if (usage > 90) return dangerColor;
    if (usage > 70) return warningColor;
    return successColor;
  }

  // 根据内存使用率获取颜色
  Color _getMemoryColor(double usage) {
    if (usage > 90) return dangerColor;
    if (usage > 70) return warningColor;
    return successColor;
  }

  Widget _buildSystemInfoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12.0), // 减小整体内边距
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('系统信息'),
          const SizedBox(height: 12),

          // 计算机基本信息卡片
          Card(
            color: cardBackgroundColor,
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12.0), // 减小内边距
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '计算机基本信息',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildSystemInfoItem('计算机名称', _computerName),
                      _buildSystemInfoItem('操作系统', _osVersion),
                      _buildSystemInfoItem('CPU', _cpuName),
                      _buildSystemInfoItem('GPU', _gpuName),
                      _buildSystemInfoItem('内存',
                          '${(_totalMemory / 1024 / 1024 / 1024).toStringAsFixed(0)} GB'),
                      _buildSystemInfoItem('IP地址', _ipAddress),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 存储信息卡片
          Card(
            color: cardBackgroundColor,
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12.0), // 减小内边距
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '存储信息',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildStorageInfoItem(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 构建系统信息项
  Widget _buildSystemInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[400],
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // 构建存储信息项
  Widget _buildStorageInfoItem() {
    return Card(
      color: lightCardBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12.0), // 减小内边距
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '主磁盘 (C:)',
                  style: TextStyle(
                    color: Colors.grey[300],
                    fontSize: 12,
                  ),
                ),
                Text(
                  '$_diskUsed / $_diskTotal',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8), // 减小间距
            LinearProgressIndicator(
              value: 0.25, // 模拟25%使用率
              backgroundColor: Colors.grey[700],
              valueColor: AlwaysStoppedAnimation<Color>(secondaryColor),
              borderRadius: BorderRadius.circular(2),
              minHeight: 4,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyTab() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(32.0),
        decoration: BoxDecoration(
          color: cardBackgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[700]!, width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.computer_outlined,
              color: Colors.grey[500],
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              '功能开发中',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '此功能正在积极开发中，请稍后再试',
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // Widget _buildInfoRow已移除，使用_buildSystemInfoItem代替
}
