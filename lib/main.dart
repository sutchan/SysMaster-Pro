import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';
import 'app_core.dart';
import 'modules/log_manager.dart';
import 'modules/system_info_monitor.dart';
import 'modules/performance_monitor.dart';
import 'modules/process_manager.dart';
import 'modules/memory_cleaner.dart';
import 'modules/system_optimizer.dart';
import 'modules/performance_chart.dart';
import 'screens/settings_screen.dart';
import 'screens/log_viewer_screen.dart';
import 'services/window_manager.dart' as custom_window_manager;

// 自定义窗口监听器类，用于处理窗口关闭事件
class CustomWindowListener extends WindowListener {
  final custom_window_manager.WindowManager windowManagerService;
  final WindowManager flutterWindowManager;
  
  CustomWindowListener(this.windowManagerService, this.flutterWindowManager);
  
  @override
  void onWindowClose() async {
    try {
      final size = await flutterWindowManager.getSize();
      final position = await flutterWindowManager.getPosition();
      final isMaximized = await flutterWindowManager.isMaximized();
      
      // 只有当窗口不是最大化时，才保存位置和大小
      if (!isMaximized) {
        await windowManagerService.saveWindowConfig(
          position.dx.round(),
          position.dy.round(),
          size.width.round(),
          size.height.round(),
          isMaximized
        );
      }
    } catch (e) {
      LogManager.logError('保存窗口配置失败: $e', 'Main');
    }
  }
}

void main() async {
  // 确保Flutter绑定已初始化
  WidgetsFlutterBinding.ensureInitialized();
  
  // 初始化日志管理器
  LogManager.init();
  LogManager.logInfo('SysMaster Pro 启动', 'Main');
  
  try {
    // 检查管理员权限（在Dart中需要平台特定的实现）
    _checkAdminRights();
    
    // 初始化应用核心
    final appCore = AppCore.instance;
    appCore.initialize();
    
    // 初始化窗口管理器
    if (Platform.isWindows) {
      await windowManager.ensureInitialized();
      
      // 设置窗口最小尺寸
      windowManager.setMinimumSize(const Size(800, 600));
      
      // 加载保存的窗口配置
      final windowManagerService = custom_window_manager.WindowManager();
      final windowConfig = await windowManagerService.loadWindowConfig();
      
      if (windowConfig != null) {
        try {
          final int x = windowConfig['x'] ?? 10;
          final int y = windowConfig['y'] ?? 10;
          final int width = windowConfig['width'] ?? 1280;
          final int height = windowConfig['height'] ?? 720;
          final bool maximized = windowConfig['maximized'] ?? false;
          
          // 设置窗口位置和大小
          windowManager.setPosition(Offset(x.toDouble(), y.toDouble()));
          windowManager.setSize(Size(width.toDouble(), height.toDouble()));
          
          // 如果之前是最大化状态，恢复最大化
          if (maximized) {
            windowManager.maximize();
          }
        } catch (e) {
          LogManager.logError('加载窗口配置失败: $e', 'Main');
        }
      }
      
      // 监听窗口关闭事件，保存窗口配置
      // 创建自定义窗口监听器
      final windowListener = CustomWindowListener(windowManagerService, windowManager);
      windowManager.addListener(windowListener);
    }
    
    // 启动Flutter应用
    runApp(const MyApp());
  } catch (e) {
    LogManager.logError('应用程序启动失败: $e', 'Main');
    // 在实际应用中，应该显示错误对话框
  }
}

void _checkAdminRights() {
  // 这里需要平台特定的实现来检查管理员权限
  LogManager.logInfo('检查管理员权限...', 'Main');
  // 假设在这个示例中我们跳过实际检查
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SysMaster Pro',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final AppCore _appCore = AppCore.instance;
  int _selectedTabIndex = 0;
  String _statusMessage = '就绪';
  Timer? _updateTimer;

  @override
  void initState() {
    super.initState();
    
    // 初始化更新定时器
    _updateTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      _updateStatusMessage();
    });
    
    _updateStatusMessage();
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    super.dispose();
  }

  void _updateStatusMessage() {
    setState(() {
      _statusMessage = '最后更新: ${DateTime.now().toString().substring(11, 19)}';
    });
  }

  void _refreshData() {
    _updateStatusMessage();
    // 刷新所有数据
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('数据已刷新'))
    );
  }

  void _performMemoryCleanup() {
    try {
      _appCore.memoryCleaner.cleanMemoryAsync(
        MemoryCleanLevel.normal,
        [CleanupType.fileSystemCache, CleanupType.tempFiles, CleanupType.systemServicesCache]
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('内存清理完成'))
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('内存清理失败: $e'))
      );
    }
  }

  void _showSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SettingsScreen(
          config: _appCore.config,
          onConfigChanged: (newConfig) {
            _appCore.saveConfig(newConfig);
            _appCore.updateConfiguration();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('设置已保存'))
            );
          },
        ),
      ),
    );
  }
  
  void _showLogViewer() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => LogViewerScreen()),
    );
  }

  void _showAbout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('关于 SysMaster Pro'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('SysMaster Pro 1.0.0'),
            SizedBox(height: 8),
            Text('系统优化与监控工具'),
            SizedBox(height: 8),
            Text('© 2023 SutChan')
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('确定')
          )
        ],
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SysMaster Pro'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshData,
            tooltip: '刷新 (Ctrl+R)',
          ),
          IconButton(
            icon: const Icon(Icons.cleaning_services),
            onPressed: _performMemoryCleanup,
            tooltip: '内存清理',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _showSettings,
            tooltip: '设置',
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.blue,
              ),
              child: Text('SysMaster Pro', style: TextStyle(color: Colors.white, fontSize: 24)),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text('概览'),
              onTap: () {
                setState(() => _selectedTabIndex = 0);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.memory),
              title: const Text('进程管理'),
              onTap: () {
                setState(() => _selectedTabIndex = 1);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.monitor),
              title: const Text('性能监控'),
              onTap: () {
                setState(() => _selectedTabIndex = 2);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.info),
              title: const Text('系统信息'),
              onTap: () {
                setState(() => _selectedTabIndex = 3);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.tune),
              title: const Text('系统优化'),
              onTap: () {
                setState(() => _selectedTabIndex = 4);
                Navigator.pop(context);
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.book),
              title: const Text('用户手册'),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('用户手册功能正在开发中...'))
                );
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.file_open),
              title: const Text('日志查看器'),
              onTap: () {
                Navigator.pop(context);
                _showLogViewer();
              },
            ),
            ListTile(
              leading: const Icon(Icons.help),
              title: const Text('关于'),
              onTap: () {
                Navigator.pop(context);
                _showAbout();
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.exit_to_app),
              title: const Text('退出'),
              onTap: () => Navigator.of(context).popUntil((route) => route.isFirst),
            ),
          ],
        ),
      ),
      body: IndexedStack(
        index: _selectedTabIndex,
        children: [
          const OverviewScreen(),
          ProcessManagerScreen(processManager: _appCore.processManager),
          PerformanceMonitorScreen(performanceMonitor: _appCore.performanceMonitor),
          SystemInfoScreen(systemInfoMonitor: _appCore.systemInfoMonitor),
          SystemOptimizerScreen(systemOptimizer: _appCore.systemOptimizer),
        ],
      ),
      bottomNavigationBar: BottomAppBar(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(_statusMessage, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showSettings,
        tooltip: '设置',
        child: const Icon(Icons.settings),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
    );
  }
}

// 概览屏幕
class OverviewScreen extends StatefulWidget {
  const OverviewScreen({super.key});

  @override
  State<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends State<OverviewScreen> {
  final AppCore _appCore = AppCore.instance;
  late SystemPerformanceData _performanceData;
  bool _isLoading = true;
  Timer? _updateTimer;
  bool _isCompactMode = false; // 紧凑模式开关

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    // 启动定时器，每2秒更新一次数据
    _updateTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      _updatePerformanceData();
    });
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    super.dispose();
  }

  /// 加载初始数据
  Future<void> _loadInitialData() async {
    try {
      _performanceData = _appCore.performanceMonitor.getCurrentPerformanceData();
    } catch (e) {
      LogManager.logError('加载初始性能数据失败: $e', 'OverviewScreen');
      // 使用模拟数据
      _performanceData = SystemPerformanceData(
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
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// 更新性能数据
  void _updatePerformanceData() {
    try {
      final newData = _appCore.performanceMonitor.getCurrentPerformanceData();
      setState(() {
        _performanceData = newData;
      });
    } catch (e) {
      LogManager.logError('更新性能数据失败: $e', 'OverviewScreen');
    }
  }

  @override
  Widget build(BuildContext context) {
    // 根据紧凑模式设置卡片尺寸和间距
    final double cardPadding = _isCompactMode ? 6.0 : 12.0;
    final double chartHeight = _isCompactMode ? 20 : 30; // 减少一半
    final double mainSpacing = _isCompactMode ? 8 : 12;
    final double subtitleFontSize = _isCompactMode ? 11 : 13;
    final int crossAxisCount = _isCompactMode ? 
        (MediaQuery.of(context).size.width > 600 ? 3 : 2) : 
        (MediaQuery.of(context).size.width > 600 ? 2 : 1);

    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.all(mainSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 标题和更新时间
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      '系统概览', 
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: _isCompactMode ? 16 : 18,
                      )
                    ),
                    const SizedBox(width: 8),
                    if (_isCompactMode) Chip(label: Text('紧凑模式', style: TextStyle(color: Colors.white, fontSize: 10)), backgroundColor: Colors.blue),
                  ],
                ),
                Row(
                  children: [
                    Text(
                      _performanceData.timestamp.toString().substring(11, 19),
                      style: TextStyle(fontSize: subtitleFontSize, color: Colors.grey),
                    ),
                    IconButton(
                      icon: Icon(
                        _isCompactMode ? Icons.fullscreen : Icons.fullscreen_exit,
                        size: 18,
                      ),
                      onPressed: () {
                        setState(() {
                          _isCompactMode = !_isCompactMode;
                        });
                      },
                      tooltip: _isCompactMode ? '切换到正常模式' : '切换到紧凑模式',
                      padding: EdgeInsets.all(4),
                      splashRadius: 16,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (!_isCompactMode) Text('实时监控系统关键指标和性能数据', style: TextStyle(fontSize: subtitleFontSize, color: Colors.grey)),
            SizedBox(height: mainSpacing),
            
            // 加载状态显示
            _isLoading
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('正在加载系统数据...'),
                      ],
                    ),
                  )
                : Column(
                    children: [
                      // 性能指标卡片网格
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: mainSpacing,
                        mainAxisSpacing: mainSpacing,
                        children: [
                          // CPU使用率卡片
                          Card(
                            elevation: _isCompactMode ? 2 : 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(_isCompactMode ? 8 : 12),
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(cardPadding),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children:
                                  [
                                    Row(
                                      children: [
                                        Icon(Icons.memory, 
                                            size: _isCompactMode ? 14 : 20, 
                                            color: Colors.blue),
                                        SizedBox(width: _isCompactMode ? 3 : 6),
                                        Text('CPU使用率', 
                                            style: TextStyle(
                                                fontSize: _isCompactMode ? 12 : 14, 
                                                fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                    SizedBox(height: _isCompactMode ? 4 : 8),
                                    Text(
                                      '${_performanceData.cpuUsage.toStringAsFixed(1)}%',
                                      style: TextStyle(
                                        fontSize: _isCompactMode ? 18 : 24,
                                        fontWeight: FontWeight.bold,
                                        color: _getCpuColor(_performanceData.cpuUsage),
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    LinearProgressIndicator(
                                      value: _performanceData.cpuUsage / 100,
                                      backgroundColor: Colors.grey[200],
                                      valueColor: AlwaysStoppedAnimation<Color>(_getCpuColor(_performanceData.cpuUsage)),
                                      minHeight: 4,
                                    ),
                                    if (!_isCompactMode) SizedBox(height: 2),
                                    if (!_isCompactMode) Text(
                                      '最近更新: ${_performanceData.timestamp.second}秒前',
                                      style: const TextStyle(fontSize: 10, color: Colors.grey),
                                    ),
                                    SizedBox(height: 4),
                                    PerformanceChart(
                                      performanceMonitor: _appCore.performanceMonitor,
                                      chartType: ChartType.cpu,
                                      width: double.infinity,
                                      height: chartHeight,
                                      isCompact: _isCompactMode,
                                    ),
                                  ],
                              ),
                            ),
                          ),
                          
                          // 内存使用率卡片
                          Card(
                            elevation: _isCompactMode ? 2 : 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(_isCompactMode ? 8 : 12),
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(cardPadding),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.memory, 
                                          size: _isCompactMode ? 14 : 20, 
                                          color: Colors.green),
                                      SizedBox(width: _isCompactMode ? 3 : 6),
                                      Text('内存使用率', 
                                          style: TextStyle(
                                              fontSize: _isCompactMode ? 12 : 14, 
                                              fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                  SizedBox(height: _isCompactMode ? 4 : 8),
                                  Text(
                                    '${_getMemoryUsagePercentage().toStringAsFixed(1)}%',
                                    style: TextStyle(
                                      fontSize: _isCompactMode ? 18 : 24,
                                      fontWeight: FontWeight.bold,
                                      color: _getMemoryColor(_getMemoryUsagePercentage()),
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  LinearProgressIndicator(
                                    value: _getMemoryUsagePercentage() / 100,
                                    backgroundColor: Colors.grey[200],
                                    valueColor: AlwaysStoppedAnimation<Color>(_getMemoryColor(_getMemoryUsagePercentage())),
                                    minHeight: 4,
                                  ),
                                  if (!_isCompactMode) SizedBox(height: 2),
                                  if (!_isCompactMode) Text(
                                    '${_formatMemory(_performanceData.usedMemory)}/${_formatMemory(_performanceData.totalMemory)}',
                                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                                  ),
                                  SizedBox(height: 4),
                                  PerformanceChart(
                                      performanceMonitor: _appCore.performanceMonitor,
                                      chartType: ChartType.memory,
                                      width: double.infinity,
                                      height: chartHeight,
                                      isCompact: _isCompactMode,
                                    ),
                                ],
                              ),
                            ),
                          ),
                          
                          // 磁盘使用率卡片
                          Card(
                            elevation: _isCompactMode ? 2 : 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(_isCompactMode ? 8 : 12),
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(cardPadding),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.sd_storage, 
                                          size: _isCompactMode ? 14 : 20, 
                                          color: Colors.purple),
                                      SizedBox(width: _isCompactMode ? 3 : 6),
                                      Text('磁盘使用率', 
                                          style: TextStyle(
                                              fontSize: _isCompactMode ? 12 : 14, 
                                              fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                  SizedBox(height: _isCompactMode ? 4 : 8),
                                  Text(
                                    '${_performanceData.diskUsage.toStringAsFixed(1)}%',
                                    style: TextStyle(
                                      fontSize: _isCompactMode ? 18 : 24,
                                      fontWeight: FontWeight.bold,
                                      color: _getDiskColor(_performanceData.diskUsage),
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  LinearProgressIndicator(
                                    value: _performanceData.diskUsage / 100,
                                    backgroundColor: Colors.grey[200],
                                    valueColor: AlwaysStoppedAnimation<Color>(_getDiskColor(_performanceData.diskUsage)),
                                    minHeight: 4,
                                  ),
                                  if (!_isCompactMode) SizedBox(height: 2),
                                  if (!_isCompactMode) Text(
                                    '${_formatDiskSize(_performanceData.diskUsed)}/${_formatDiskSize(_performanceData.diskTotal)}',
                                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                                  ),
                                  SizedBox(height: 4),
                                  PerformanceChart(
                                      performanceMonitor: _appCore.performanceMonitor,
                                      chartType: ChartType.disk,
                                      width: double.infinity,
                                      height: chartHeight,
                                      isCompact: _isCompactMode,
                                    ),
                                ],
                              ),
                            ),
                          ),
                          
                          // 网络活动卡片
                          Card(
                            elevation: _isCompactMode ? 2 : 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(_isCompactMode ? 8 : 12),
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(cardPadding),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.network_wifi, 
                                          size: _isCompactMode ? 14 : 20, 
                                          color: Colors.orange),
                                      SizedBox(width: _isCompactMode ? 3 : 6),
                                      Text('网络活动', 
                                          style: TextStyle(
                                              fontSize: _isCompactMode ? 12 : 14, 
                                              fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                  SizedBox(height: _isCompactMode ? 4 : 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('发送', style: TextStyle(fontSize: _isCompactMode ? 10 : 12, color: Colors.grey)),
                                          Text(
                                            '${_formatNetworkSpeed(_performanceData.networkSent)}/s',
                                            style: TextStyle(
                                              fontSize: _isCompactMode ? 14 : 18,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.blue,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text('接收', style: TextStyle(fontSize: _isCompactMode ? 10 : 12, color: Colors.grey)),
                                          Text(
                                            '${_formatNetworkSpeed(_performanceData.networkReceived)}/s',
                                            style: TextStyle(
                                              fontSize: _isCompactMode ? 14 : 18,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.green,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 4),
                                  PerformanceChart(
                                      performanceMonitor: _appCore.performanceMonitor,
                                      chartType: ChartType.network,
                                      width: double.infinity,
                                      height: chartHeight,
                                      isCompact: _isCompactMode,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      // 系统状态摘要卡片
                      if (!_isCompactMode) const SizedBox(height: 24),
                      if (!_isCompactMode) Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('系统状态摘要', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('系统负载: ${_getSystemLoadStatus()}'),
                                  Chip(
                                    label: Text(_getSystemLoadStatus()),
                                    backgroundColor: _getSystemLoadColor(),
                                    labelStyle: const TextStyle(color: Colors.white),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('运行进程数: ${_appCore.processManager.getRunningProcessesCount()}'),
                                  Text('优化建议: ${_getOptimizationSuggestionCount()}'),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
            
            // 快速操作区域
            if (!_isCompactMode) const SizedBox(height: 24),
            if (!_isCompactMode) const Text('快速操作', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            if (!_isCompactMode) const SizedBox(height: 16),
            if (!_isCompactMode) GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                // 内存清理按钮
                ElevatedButton.icon(
                  onPressed: () {
                    _performMemoryCleanup();
                  },
                  icon: const Icon(Icons.cleaning_services),
                  label: const Text('内存清理'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                
                // 系统优化按钮
                ElevatedButton.icon(
                  onPressed: () {
                    _performSystemOptimization();
                  },
                  icon: const Icon(Icons.tune),
                  label: const Text('系统优化'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                
                // 生成报告按钮
                ElevatedButton.icon(
                  onPressed: () {
                    _generateSystemReport();
                  },
                  icon: const Icon(Icons.file_download),
                  label: const Text('生成报告'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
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

  /// 获取内存使用率百分比
  double _getMemoryUsagePercentage() {
    if (_performanceData.totalMemory <= 0) return 0.0;
    return (_performanceData.usedMemory / _performanceData.totalMemory) * 100;
  }

  /// 根据CPU使用率返回颜色
  Color _getCpuColor(double usage) {
    if (usage > 90) return Colors.red;
    if (usage > 70) return Colors.orange;
    return Colors.blue;
  }

  /// 根据内存使用率返回颜色
  Color _getMemoryColor(double usage) {
    if (usage > 90) return Colors.red;
    if (usage > 70) return Colors.orange;
    return Colors.green;
  }

  /// 根据磁盘使用率返回颜色
  Color _getDiskColor(double usage) {
    if (usage > 90) return Colors.red;
    if (usage > 70) return Colors.orange;
    return Colors.purple;
  }

  /// 格式化内存大小显示
  String _formatMemory(int memoryMB) {
    if (memoryMB >= 1024) {
      return '${(memoryMB / 1024).toStringAsFixed(1)}GB';
    }
    return '${memoryMB}MB';
  }

  /// 格式化磁盘大小显示
  String _formatDiskSize(int diskMB) {
    if (diskMB >= 1024 * 1024) {
      return '${(diskMB / (1024 * 1024)).toStringAsFixed(1)}TB';
    } else if (diskMB >= 1024) {
      return '${(diskMB / 1024).toStringAsFixed(1)}GB';
    }
    return '${diskMB}MB';
  }

  /// 格式化网络速度显示
  String _formatNetworkSpeed(int bytes) {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)}MB';
    } else if (bytes >= 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)}KB';
    }
    return '${bytes}B';
  }
  
  /// 获取系统负载状态
  String _getSystemLoadStatus() {
    double cpuUsage = _performanceData.cpuUsage;
    double memoryUsage = _getMemoryUsagePercentage();
    
    if (cpuUsage > 90 || memoryUsage > 90) {
      return '高负载';
    } else if (cpuUsage > 70 || memoryUsage > 70) {
      return '中负载';
    } else {
      return '低负载';
    }
  }
  
  /// 获取系统负载对应的颜色
  Color _getSystemLoadColor() {
    String status = _getSystemLoadStatus();
    if (status == '高负载') {
      return Colors.red;
    } else if (status == '中负载') {
      return Colors.orange;
    } else {
      return Colors.green;
    }
  }
  
  /// 获取优化建议数量（模拟数据）
  String _getOptimizationSuggestionCount() {
    double cpuUsage = _performanceData.cpuUsage;
    double memoryUsage = _getMemoryUsagePercentage();
    
    if (cpuUsage > 80 || memoryUsage > 80) {
      return '3个';
    } else if (cpuUsage > 50 || memoryUsage > 50) {
      return '2个';
    } else {
      return '1个';
    }
  }

  /// 执行内存清理
  void _performMemoryCleanup() {
    try {
      _appCore.memoryCleaner.cleanMemoryAsync(
        MemoryCleanLevel.normal,
        [
          CleanupType.fileSystemCache,
          CleanupType.tempFiles,
          CleanupType.systemServicesCache
        ]
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('内存清理已开始执行'))
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('内存清理失败: $e'))
      );
    }
  }

  /// 执行系统优化
  void _performSystemOptimization() {
    try {
      _appCore.performSystemOptimizationAsync().then((success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(success ? '系统优化完成' : '系统优化失败'))
        );
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('系统优化失败: $e'))
      );
    }
  }

  /// 生成系统报告
  void _generateSystemReport() {
    try {
      _appCore.getSystemStatusReportAsync().then((report) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('系统报告已生成'))
        );
        // 在实际应用中，这里可以将报告保存到文件或显示在界面上
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('生成系统报告失败: $e'))
      );
    }
  }
}

// 进程管理屏幕
class ProcessManagerScreen extends StatefulWidget {
  final ProcessManager processManager;

  const ProcessManagerScreen({super.key, required this.processManager});

  @override
  State<ProcessManagerScreen> createState() => _ProcessManagerScreenState();
}

class _ProcessManagerScreenState extends State<ProcessManagerScreen> {
  List<ProcessInfo> _processes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProcesses();
  }

  Future<void> _loadProcesses() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      _processes = await widget.processManager.getRunningProcesses();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('获取进程列表失败: $e'))
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('进程管理', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Row(
            children: [
              ElevatedButton(
                onPressed: _loadProcesses,
                child: const Text('刷新进程列表'),
              ),
              const SizedBox(width: 16),
              ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('结束选中进程功能正在开发中...'))
                  );
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('结束选中进程'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _processes.isEmpty
                    ? const Center(child: Text('没有找到进程'))
                    : ListView.builder(
                        itemCount: _processes.length,
                        itemBuilder: (context, index) {
                          final process = _processes[index];
                          return Card(
                            child: ListTile(
                              leading: const Icon(Icons.memory),
                              title: Text(process.processName),
                              subtitle: Text('PID: ${process.processId} | 内存: ${process.memoryUsageMB}MB | CPU: ${process.cpuUsagePercent.toStringAsFixed(1)}%'),
                              trailing: TextButton(
                                onPressed: () {
                                  // 显示进程详情
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: Text('进程详情: ${process.processName}'),
                                      content: SingleChildScrollView(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text('进程ID: ${process.processId}'),
                                            Text('可执行路径: ${process.executablePath}'),
                                            Text('内存使用: ${process.memoryUsageMB}MB'),
                                            Text('CPU使用率: ${process.cpuUsagePercent.toStringAsFixed(1)}%'),
                                            Text('用户名: ${process.userName}'),
                                            Text('启动时间: ${process.startTime}'),
                                            Text('描述: ${process.description}'),
                                          ],
                                        ),
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(context),
                                          child: const Text('关闭'),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                                child: const Text('详情'),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

// 性能监控屏幕
class PerformanceMonitorScreen extends StatefulWidget {
  final PerformanceMonitor performanceMonitor;

  const PerformanceMonitorScreen({super.key, required this.performanceMonitor});

  @override
  State<PerformanceMonitorScreen> createState() => _PerformanceMonitorScreenState();
}

class _PerformanceMonitorScreenState extends State<PerformanceMonitorScreen> {
  Timer? _updateTimer;
  double _cpuUsage = 0.0;
  double _memoryUsage = 0.0;
  double _diskUsage = 0.0;

  @override
  void initState() {
    super.initState();
    _startMonitoring();
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    super.dispose();
  }

  void _startMonitoring() {
    _updateTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updatePerformanceData();
    });
  }

  Future<void> _updatePerformanceData() async {
    try {
      // 获取性能数据
      final performanceData = widget.performanceMonitor.getCurrentPerformanceData();
      
      setState(() {
        _cpuUsage = performanceData.cpuUsage;
        _memoryUsage = (performanceData.usedMemory / performanceData.totalMemory) * 100;
        _diskUsage = performanceData.diskUsage;
      });
    } catch (e) {
      LogManager.logError('更新性能数据失败: $e', 'PerformanceMonitorScreen');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('性能监控', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text('CPU使用率', style: TextStyle(fontSize: 18)),
                      const SizedBox(height: 16),
                      CircularProgressIndicator(
                        value: _cpuUsage / 100,
                        strokeWidth: 12,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _cpuUsage > 80 ? Colors.red : (_cpuUsage > 60 ? Colors.orange : Colors.blue)
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text('${_cpuUsage.toStringAsFixed(1)}%', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text('内存使用率', style: TextStyle(fontSize: 18)),
                      const SizedBox(height: 16),
                      CircularProgressIndicator(
                        value: _memoryUsage / 100,
                        strokeWidth: 12,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _memoryUsage > 80 ? Colors.red : (_memoryUsage > 60 ? Colors.orange : Colors.green)
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text('${_memoryUsage.toStringAsFixed(1)}%', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('磁盘使用率', style: TextStyle(fontSize: 18)),
                  const SizedBox(height: 16),
                  LinearProgressIndicator(
                    value: _diskUsage / 100,
                    minHeight: 20,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _diskUsage > 80 ? Colors.red : (_diskUsage > 60 ? Colors.orange : Colors.purple)
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('${_diskUsage.toStringAsFixed(1)}%', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text('性能历史记录', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Text('性能图表功能正在开发中...', style: TextStyle(fontSize: 18)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 系统信息屏幕
class SystemInfoScreen extends StatefulWidget {
  final SystemInfoMonitor systemInfoMonitor;

  const SystemInfoScreen({super.key, required this.systemInfoMonitor});

  @override
  State<SystemInfoScreen> createState() => _SystemInfoScreenState();
}

class _SystemInfoScreenState extends State<SystemInfoScreen> {
  int _selectedTabIndex = 0;
  HardwareInfo? _hardwareInfo;
  SoftwareInfo? _softwareInfo;
  NetworkInfo? _networkInfo;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSystemInfo();
  }

  Future<void> _loadSystemInfo() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      // 并行加载所有系统信息
      final futures = [
        widget.systemInfoMonitor.getHardwareInfo(),
        widget.systemInfoMonitor.getSoftwareInfo(),
        widget.systemInfoMonitor.getNetworkInfo(),
      ];
      
      final results = await Future.wait(futures);
      
      _hardwareInfo = results[0] as HardwareInfo;
      _softwareInfo = results[1] as SoftwareInfo;
      _networkInfo = results[2] as NetworkInfo;
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('获取系统信息失败: $e'))
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('系统信息', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadSystemInfo,
            child: const Text('刷新系统信息'),
          ),
          const SizedBox(height: 16),
          TabBar(
            tabs: const [
              Tab(text: '硬件信息'),
              Tab(text: '软件信息'),
              Tab(text: '网络信息'),
            ],
            onTap: (index) {
              setState(() {
                _selectedTabIndex = index;
              });
            },
            controller: TabController(length: 3, vsync: ScrollableState(), initialIndex: _selectedTabIndex),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : IndexedStack(
                    index: _selectedTabIndex,
                    children: [
                      // 硬件信息
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children:
                              _hardwareInfo != null
                                ? [
                                    const Text('硬件概览', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 16),
                                    _buildInfoRow('CPU', _hardwareInfo!.cpu),
                                    _buildInfoRow('主板', _hardwareInfo!.motherboard),
                                    _buildInfoRow('内存', '${_hardwareInfo!.totalMemoryGB.toStringAsFixed(1)} GB'),
                                    _buildInfoRow('显卡', _hardwareInfo!.gpu),
                                    _buildInfoRow('硬盘总容量', '${_hardwareInfo!.totalDiskSpaceGB.toStringAsFixed(1)} GB'),
                                    _buildInfoRow('已用硬盘空间', '${_hardwareInfo!.usedDiskSpaceGB.toStringAsFixed(1)} GB'),
                                    _buildInfoRow('系统类型', _hardwareInfo!.systemType),
                                    _buildInfoRow('BIOS版本', _hardwareInfo!.biosVersion),
                                  ]
                                : const [Text('无法获取硬件信息')],
                          ),
                        ),
                      ),
                      // 软件信息
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child:
                            _softwareInfo != null
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('操作系统信息', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 16),
                                    _buildInfoRow('操作系统', _softwareInfo!.osName),
                                    _buildInfoRow('版本', _softwareInfo!.osVersion),
                                    _buildInfoRow('制造商', _softwareInfo!.osManufacturer),
                                    const SizedBox(height: 24),
                                    const Text('已安装软件', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 16),
                                    Expanded(
                                      child: ListView.builder(
                                        itemCount: _softwareInfo!.installedSoftware.length,
                                        itemBuilder: (context, index) {
                                          final software = _softwareInfo!.installedSoftware[index];
                                          return Card(
                                            child: ListTile(
                                              title: Text(software.name),
                                              subtitle: Text('版本: ${software.version} | 发布者: ${software.publisher}'),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                )
                              : const Center(child: Text('无法获取软件信息')),
                        ),
                      ),
                      // 网络信息
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child:
                            _networkInfo != null
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('网络适配器', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 16),
                                    Expanded(
                                      child: ListView.builder(
                                        itemCount: _networkInfo!.networkAdapters.length,
                                        itemBuilder: (context, index) {
                                          final adapter = _networkInfo!.networkAdapters[index];
                                          return Card(
                                            child: Padding(
                                              padding: const EdgeInsets.all(16.0),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children:
                                                  [
                                                    Text(adapter.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                                    _buildInfoRow('IP地址', adapter.ipAddresses.join(', ')),
                                                    _buildInfoRow('子网掩码', adapter.subnetMask ?? '-'),
                                                    _buildInfoRow('默认网关', adapter.defaultGateway ?? '-'),
                                                  ],
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                )
                              : const Center(child: Text('无法获取网络信息')),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          SizedBox(width: 120, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold))),
          const Text(': '),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

// 系统优化屏幕
class SystemOptimizerScreen extends StatefulWidget {
  final SystemOptimizer systemOptimizer;

  const SystemOptimizerScreen({super.key, required this.systemOptimizer});

  @override
  State<SystemOptimizerScreen> createState() => _SystemOptimizerScreenState();
}

class _SystemOptimizerScreenState extends State<SystemOptimizerScreen> {
  bool _isOptimizing = false;

  Future<void> _runSystemOptimization() async {
    setState(() {
      _isOptimizing = true;
    });
    
    try {
      await widget.systemOptimizer.performOptimizationAsync();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('系统优化完成'))
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('系统优化失败: $e'))
      );
    } finally {
      setState(() {
        _isOptimizing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('系统优化', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('一键优化', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('一键优化将执行以下操作：'),
                  const SizedBox(height: 8),
                  const Text('- 清理内存'),
                  const Text('- 清理临时文件'),
                  const Text('- 优化启动项'),
                  const Text('- 优化服务'),
                  const Text('- 清理磁盘空间'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _isOptimizing ? null : _runSystemOptimization,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      textStyle: const TextStyle(fontSize: 18),
                    ),
                    child: _isOptimizing
                        ? const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(color: Colors.white),
                              SizedBox(width: 8),
                              Text('优化中...'),
                            ],
                          )
                        : const Text('开始优化'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('高级优化选项', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  SizedBox(height: 16),
                  Text('高级优化选项正在开发中...'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('优化历史记录', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  SizedBox(height: 16),
                  Text('优化历史记录功能正在开发中...'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 辅助类：用于TabController的vsync
class ScrollableState extends State with TickerProviderStateMixin {
  @override
  void initState() {
    super.initState();
  }
  
  @override
  void dispose() {
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Container();
  }
}