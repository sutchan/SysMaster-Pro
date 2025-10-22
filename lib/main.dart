// 导入必要的包
import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart' as wm; // 使用别名避免冲突

import 'modules/log_manager.dart';
import 'utils/config_manager.dart';
import 'app_core.dart' as app_core;
import 'modules/performance_monitor.dart';
import 'modules/memory_cleaner.dart';
import 'modules/system_optimizer.dart';
import 'modules/process_manager.dart';
import 'modules/system_info_monitor.dart';
import 'screens/settings_screen.dart';
import 'screens/log_viewer_screen.dart';
import 'utils/error_handler.dart';
import 'models/app_config.dart';

// 自定义窗口监听器，用于处理窗口关闭事件
class CustomWindowListener extends wm.WindowListener {
  @override
  void onWindowClose() async {
    try {
      // 保存应用配置
      final configManager = ConfigManager();
      await configManager.saveConfig();
    } catch (e) {
      print('保存配置失败: $e');
    } finally {
      await wm.windowManager.destroy();
    }
  }
}

void main() async {
  try {
    // 确保Flutter绑定已初始化
    WidgetsFlutterBinding.ensureInitialized();
    
    // 初始化日志管理器（这是首要的，确保日志系统可用）
    LogManager.init();
    LogManager.logInfo('应用启动', 'main');
    
    // 初始化窗口管理器
    await wm.windowManager.ensureInitialized();
    
    // 设置窗口参数
    await wm.windowManager.setMinimumSize(const Size(800, 600));
    await wm.windowManager.setSize(const Size(1024, 768));
    await wm.windowManager.center();
    await wm.windowManager.setSkipTaskbar(false);
    
    // 添加窗口标题
    await wm.windowManager.setTitle('SysMaster Pro');
    
    // 设置背景颜色和标题栏样式
    // 注意：某些设置可能需要特定的平台支持
    wm.windowManager.addListener(CustomWindowListener());
    
    // 启用窗口显示
    await wm.windowManager.show();
  
  // 添加全局错误捕获
  FlutterError.onError = (details) {
    // 处理Flutter框架错误
    ErrorHandler().handleError(
      message: 'Flutter框架错误',
      error: details.exception,
      stackTrace: details.stack,
      module: 'main',
    );
  };

  // 添加Dart全局异常捕获
  runZonedGuarded(() {
    // 获取应用核心实例
    final appCore = app_core.AppCore.instance;
    
    // 先启动基本UI
    runApp(SysMasterApp(appCore: appCore));
    
    // 延迟初始化系统交互模块（给Flutter引擎足够的时间完成初始化）
    Future.delayed(const Duration(seconds: 1), () {
      try {
        appCore.initialize();
      } catch (e, stackTrace) {
        ErrorHandler().handleError(
          message: '应用核心初始化失败',
          error: e,
          stackTrace: stackTrace,
          module: 'main',
        );
      }
    });
  }, (error, stackTrace) {
    // 处理Dart未捕获异常
    ErrorHandler().handleError(
      message: '未捕获的Dart异常',
      error: error,
      stackTrace: stackTrace,
      module: 'main',
    );
  });
}

class SysMasterApp extends StatelessWidget {
  final app_core.AppCore appCore;
  
  const SysMasterApp({super.key, required this.appCore});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SysMaster Pro',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      darkTheme: ThemeData(
        primarySwatch: Colors.blue,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: const Scaffold(
        body: Center(
          child: Text('SysMaster Pro 正在启动...'),
        ),
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}

// 简单的MainScreen占位符
class MainScreen extends StatefulWidget {
  final app_core.AppCore appCore;
  
  const MainScreen({super.key, required this.appCore});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  late PerformanceMonitor _performanceMonitor;
  late MemoryCleaner _memoryCleaner;
  late SystemOptimizer _systemOptimizer;
  late ProcessManager _processManager;
  late SystemInfoMonitor _systemInfoMonitor;
  late AppConfig _appConfig;
  // 移除未使用的字段
  
  @override
  void initState() {
    super.initState();
    
    // 尝试获取AppCore实例的模块，添加错误处理
    try {
      _initializeCoreModules();
    } catch (e, stackTrace) {
      ErrorHandler().handleError(
        message: '初始化核心模块失败',
        error: e,
        stackTrace: stackTrace,
        module: 'MainScreen',
      );
    }
  }
  
  void _initializeCoreModules() {
    try {
      // 优先尝试从AppCore获取模块
      final appCore = app_core.AppCore.instance;
      _performanceMonitor = appCore.performanceMonitor;
      _memoryCleaner = appCore.memoryCleaner;
      _processManager = appCore.processManager;
      _systemOptimizer = appCore.systemOptimizer;
      _systemInfoMonitor = appCore.systemInfoMonitor;
    } catch (e) {
      // 如果模块初始化失败，创建模拟实例以避免UI崩溃
      _performanceMonitor = PerformanceMonitor();
      _memoryCleaner = MemoryCleaner();
      _systemOptimizer = SystemOptimizer();
      _processManager = ProcessManager();
      _systemInfoMonitor = SystemInfoMonitor();
      ErrorHandler().handleError(
        message: '获取AppCore模块失败，使用备用实例',
        error: e,
        module: 'MainScreen',
      );
    }
    
    // 初始化配置
    _appConfig = AppConfig(
      general: GeneralConfig(),
      performance: PerformanceConfig(),
      proxy: ProxyConfig(),
      memory: MemoryConfig(),
      systemOptimizer: SystemOptimizerConfig(),
      proxyManager: ProxyManagerConfig(),
    );
    
    // 初始化性能监控
    try {
      _performanceMonitor.initialize();
    } catch (e) {
      ErrorHandler().handleError(
        message: '初始化性能监控失败',
        error: e,
        module: 'MainScreen',
      );
    }
  }
  
  @override
  void dispose() {
    // 性能监控器不需要特别停止，会自动管理定时器
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('SysMaster Pro'),
      actions: [
        IconButton(
          icon: const Icon(Icons.description),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const LogViewerScreen(),
              ),
            );
          },
          tooltip: '查看日志',
        ),
        IconButton(
          icon: const Icon(Icons.settings),
          onPressed: () {
            // 获取当前页面的NavigatorState，用于处理异步操作
            final navigator = Navigator.of(context);
            // 获取当前页面的ScaffoldMessengerState，用于显示SnackBar
            final scaffoldMessenger = ScaffoldMessenger.of(context);
            
            navigator.push(
              MaterialPageRoute(
                builder: (context) => SettingsScreen(
                  config: _appConfig,
                  onConfigChanged: (newConfig) async {
                    setState(() {
                      _appConfig = newConfig;
                    });
                    // 保存配置并更新各个模块的设置，包括日志级别
                    if (mounted) {
                      try {
                          app_core.AppCore.instance.saveConfig(newConfig);
                          if (mounted) {
                            // 配置已通过saveConfig保存，此处无需额外操作
                          }
                        } catch (e) {
                        // 显示保存失败的提示
                        if (mounted) {
                          scaffoldMessenger.showSnackBar(
                            SnackBar(content: Text('配置保存失败: $e')),
                          );
                        }
                      }
                    }
                  },
                ),
              ),
            );
          },
          tooltip: '设置',
        ),
      ],
    );
  }

  Widget _buildBody() {
    try {
      return IndexedStack(
        index: _selectedIndex,
        children: [
          PerformanceMonitorScreen(performanceMonitor: _performanceMonitor),
          MemoryCleanerScreen(memoryCleaner: _memoryCleaner),
          SystemOptimizerScreen(systemOptimizer: _systemOptimizer),
          ProcessManagerScreen(processManager: _processManager),
          SystemInfoScreen(systemInfoMonitor: _systemInfoMonitor),
        ],
      );
    } catch (e, stackTrace) {
      // 如果构建页面失败，显示错误信息
      ErrorHandler().handleError(
        message: '构建页面失败',
        error: e,
        stackTrace: stackTrace,
        module: 'MainScreen',
      );
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            const Text('页面加载失败', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            Text(
              '请尝试重启应用',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildBottomNavigationBar() {
    return BottomNavigationBar(
      items: const <BottomNavigationBarItem>[
        BottomNavigationBarItem(
          icon: Icon(Icons.monitor),
          label: '性能监控',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.cleaning_services),
          label: '内存清理',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.tune),
          label: '系统优化',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.list_alt),
          label: '进程管理',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.info),
          label: '系统信息',
        ),
      ],
      currentIndex: _selectedIndex,
      selectedItemColor: Theme.of(context).primaryColor,
      onTap: _onItemTapped,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _buildBody(),
      bottomNavigationBar: _buildBottomNavigationBar(),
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
      
      if (mounted) {
        setState(() {
          _cpuUsage = performanceData.cpuUsage / 100; // 转换为0-1范围
          _memoryUsage = performanceData.usedMemory / performanceData.totalMemory;
          _diskUsage = performanceData.diskUsage / 100; // 转换为0-1范围
        });
      }
    } catch (e) {
      ErrorHandler().handleError(
        message: '更新性能数据失败',
        error: e,
        module: 'PerformanceMonitor',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '系统性能监控',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          
          // CPU使用率
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children:
                [
                  const Text('CPU使用率', style: TextStyle(fontSize: 18)),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: _cpuUsage,
                    minHeight: 20,
                    backgroundColor: Colors.grey[200],
                    color: _cpuUsage > 0.8 ? Colors.red : _cpuUsage > 0.5 ? Colors.orange : Colors.green,
                  ),
                  const SizedBox(height: 10),
                  Text('${(_cpuUsage * 100).toStringAsFixed(1)}%'),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // 内存使用率
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children:
                [
                  const Text('内存使用率', style: TextStyle(fontSize: 18)),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: _memoryUsage,
                    minHeight: 20,
                    backgroundColor: Colors.grey[200],
                    color: _memoryUsage > 0.8 ? Colors.red : _memoryUsage > 0.5 ? Colors.orange : Colors.green,
                  ),
                  const SizedBox(height: 10),
                  Text('${(_memoryUsage * 100).toStringAsFixed(1)}%'),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // 磁盘使用率
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children:
                [
                  const Text('磁盘使用率', style: TextStyle(fontSize: 18)),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: _diskUsage,
                    minHeight: 20,
                    backgroundColor: Colors.grey[200],
                    color: _diskUsage > 0.8 ? Colors.red : _diskUsage > 0.5 ? Colors.orange : Colors.green,
                  ),
                  const SizedBox(height: 10),
                  Text('${(_diskUsage * 100).toStringAsFixed(1)}%'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 内存清理屏幕
class MemoryCleanerScreen extends StatefulWidget {
  final MemoryCleaner memoryCleaner;

  const MemoryCleanerScreen({super.key, required this.memoryCleaner});

  @override
  State<MemoryCleanerScreen> createState() => _MemoryCleanerScreenState();
}

class _MemoryCleanerScreenState extends State<MemoryCleanerScreen> {
  @override
  Widget build(BuildContext context) {
    // 在构建方法中获取ScaffoldMessenger，而不是在异步回调中
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            '内存清理',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () async {
              try {
                await widget.memoryCleaner.cleanMemoryAsync(
                  MemoryCleanLevel.normal, 
                  [
                    CleanupType.fileSystemCache,
                    CleanupType.systemServicesCache,
                    CleanupType.tempFiles
                  ]
                );
                if (mounted) {
                  scaffoldMessenger.showSnackBar(
                    const SnackBar(content: Text('内存清理完成')),
                  );
                }
              } catch (e) {
                ErrorHandler().handleError(
                  message: '内存清理失败',
                  error: e,
                  module: 'MemoryCleaner',
                );
                if (mounted) {
                  scaffoldMessenger.showSnackBar(
                    const SnackBar(content: Text('内存清理失败，请重试')),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              textStyle: const TextStyle(fontSize: 18),
            ),
            child: const Text('清理内存'),
          ),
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
  @override
  Widget build(BuildContext context) {
    // 在构建方法中获取ScaffoldMessenger，而不是在异步回调中
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            '系统优化',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () async {
              try {
                final success = await widget.systemOptimizer.performOptimizationAsync();
                if (mounted) {
                  scaffoldMessenger.showSnackBar(
                    SnackBar(content: Text(success ? '系统优化完成' : '系统优化部分完成')),
                  );
                }
              } catch (e) {
                ErrorHandler().handleError(
                  message: '系统优化失败',
                  error: e,
                  module: 'SystemOptimizer',
                );
                if (mounted) {
                  scaffoldMessenger.showSnackBar(
                    const SnackBar(content: Text('系统优化失败，请重试')),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              textStyle: const TextStyle(fontSize: 18),
            ),
            child: const Text('优化系统'),
          ),
        ],
      ),
    );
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
  bool _isLoading = false;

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
      final processes = await widget.processManager.getRunningProcesses();
      if (mounted) {
        setState(() {
          _processes = processes;
        });
      }
    } catch (e) {
      ErrorHandler().handleError(
        message: '获取进程列表失败',
        error: e,
        module: 'ProcessManager',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('获取进程列表失败，请重试')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _killProcess(int processId) async {
    try {
      await widget.processManager.terminateProcess(processId);
      // 重新加载进程列表
      await _loadProcesses();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('进程已终止')),
        );
      }
    } catch (e) {
      ErrorHandler().handleError(
        message: '终止进程失败',
        error: e,
        module: 'ProcessManager',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('终止进程失败，请重试')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child:
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children:
          [
            const Text(
              '进程管理',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            
            ElevatedButton(
              onPressed: _loadProcesses,
              child: const Text('刷新进程列表'),
            ),
            
            const SizedBox(height: 16),
            
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_processes.isEmpty)
              const Center(child: Text('没有正在运行的进程')),
            
            Expanded(
              child: ListView.builder(
                itemCount: _processes.length,
                itemBuilder: (context, index) {
                  final process = _processes[index];
                  return Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children:
                        [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children:
                              [
                                Text(
                                  process.processName,
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text('PID: ${process.processId}'),
                                Text('CPU: ${process.cpuUsagePercent.toStringAsFixed(1)}%'),
                                Text('内存: ${process.memoryUsageMB}MB'),
                              ],
                            ),
                          ),
                          
                          Column(
                            children:
                            [
                              TextButton(
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (dialogContext) => AlertDialog(
                                      title: Text(process.processName),
                                      content: SingleChildScrollView(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children:
                                          [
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
                                      actions:
                                      [
                                        TextButton(
                                          onPressed: () => Navigator.pop(dialogContext),
                                          child: const Text('关闭'),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                                child: const Text('详情'),
                              ),
                              
                              ElevatedButton(
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (dialogContext) => AlertDialog(
                                      title: const Text('确认终止进程'),
                                      content: Text('确定要终止进程 ${process.processName} (PID: ${process.processId}) 吗？'),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(dialogContext),
                                          child: const Text('取消'),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            Navigator.pop(dialogContext);
                                            _killProcess(process.processId);
                                          },
                                          style: TextButton.styleFrom(
                                            foregroundColor: Colors.red,
                                          ),
                                          child: const Text('确定'),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                ),
                                child: const Text('终止'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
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
  late HardwareInfo _hardwareInfo;
  late SoftwareInfo _softwareInfo;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSystemInfo();
  }

  Future<void> _loadSystemInfo() async {
    try {
      _hardwareInfo = await widget.systemInfoMonitor.getHardwareInfo();
      _softwareInfo = await widget.systemInfoMonitor.getSoftwareInfo();
    } catch (e) {
      ErrorHandler().handleError(
        message: '加载系统信息失败',
        error: e,
        module: 'SystemInfoMonitor',
      );
      // 使用默认值
      _hardwareInfo = HardwareInfo();
      _softwareInfo = SoftwareInfo();
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children:
        [
          const Text(
            '系统信息',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          
          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else
            // 系统信息卡片
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children:
                  [
                    const Text('基本信息', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Text('操作系统: ${_softwareInfo.osName}'),
                    Text('版本: ${_softwareInfo.osVersion}'),
                    Text('架构: ${_hardwareInfo.systemType}'),
                    Text('设备名称: ${Platform.localHostname}'),
                    
                    const SizedBox(height: 20),
                    
                    const Text('硬件信息', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Text('CPU: ${_hardwareInfo.cpu}'),
                    Text('内存: ${_hardwareInfo.totalMemoryGB.toStringAsFixed(1)}GB'),
                    Text('磁盘: ${_hardwareInfo.totalDiskSpaceGB.toStringAsFixed(1)}GB'),
                    Text('显卡: ${_hardwareInfo.gpu}'),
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
class TabControllerProvider extends StatefulWidget {
  final Widget child;
  final int tabCount;
  final int initialIndex;
  final Function(int) onTabChange;

  const TabControllerProvider({
    super.key,
    required this.tabCount,
    this.initialIndex = 0,
    required this.onTabChange,
    required this.child,
  });

  @override
  State<TabControllerProvider> createState() => _TabControllerProviderState();
}

class _TabControllerProviderState extends State<TabControllerProvider> with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: widget.tabCount,
      vsync: this,
      initialIndex: widget.initialIndex,
    );
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        widget.onTabChange(_tabController.index);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TabControllerProviderInherited(
      controller: _tabController,
      child: widget.child,
    );
  }
}

class TabControllerProviderInherited extends InheritedWidget {
  final TabController controller;

  const TabControllerProviderInherited({
    super.key,
    required this.controller,
    required super.child,
  });

  static TabController? of(BuildContext context) {
    final provider = context.dependOnInheritedWidgetOfExactType<TabControllerProviderInherited>();
    return provider?.controller;
  }

  @override
  bool updateShouldNotify(TabControllerProviderInherited oldWidget) {
    return controller != oldWidget.controller;
  }
}