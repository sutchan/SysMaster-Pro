import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'models/system_models.dart';
import 'theme/app_theme.dart';
import 'widgets/fluent_widgets.dart';
import 'screens/dashboard_screen.dart';
import 'screens/cleaner_screen.dart';
import 'screens/process_screen.dart';
import 'screens/startup_screen.dart';
import 'screens/network_screen.dart';
import 'screens/optimizer_screen.dart';
import 'screens/logs_screen.dart';
import 'screens/tasks_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/about_screen.dart';

void main() {
  runApp(const SysMasterApp());
}

class SysMasterApp extends StatefulWidget {
  const SysMasterApp({super.key});

  @override
  State<SysMasterApp> createState() => _SysMasterAppState();
}

class _SysMasterAppState extends State<SysMasterApp> {
  AppThemeMode _themeMode = AppThemeMode.dark;
  UiMode _uiMode = UiMode.expert;
  int _refreshIntervalSec = 2;
  bool _autoStartWithWindows = true;
  bool _minimizeToTray = true;
  bool _confirmBeforeClean = true;

  @override
  Widget build(BuildContext context) {
    ThemeData theme;
    if (_themeMode == AppThemeMode.light) {
      theme = AppTheme.getLightTheme();
    } else if (_themeMode == AppThemeMode.highContrast) {
      theme = AppTheme.getHighContrastTheme();
    } else {
      theme = AppTheme.getDarkTheme();
    }

    return MaterialApp(
      title: 'SysMaster-Pro · Windows 系统优化工具',
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: MainShell(
        themeMode: _themeMode,
        uiMode: _uiMode,
        refreshIntervalSec: _refreshIntervalSec,
        autoStartWithWindows: _autoStartWithWindows,
        minimizeToTray: _minimizeToTray,
        confirmBeforeClean: _confirmBeforeClean,
        onThemeChanged: (m) => setState(() => _themeMode = m),
        onUiModeChanged: (m) => setState(() => _uiMode = m),
        onRefreshIntervalChanged: (i) => setState(() => _refreshIntervalSec = i),
        onAutoStartChanged: (v) => setState(() => _autoStartWithWindows = v),
        onMinimizeToTrayChanged: (v) => setState(() => _minimizeToTray = v),
        onConfirmBeforeCleanChanged: (v) => setState(() => _confirmBeforeClean = v),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  final AppThemeMode themeMode;
  final UiMode uiMode;
  final int refreshIntervalSec;
  final bool autoStartWithWindows;
  final bool minimizeToTray;
  final bool confirmBeforeClean;
  final Function(AppThemeMode) onThemeChanged;
  final Function(UiMode) onUiModeChanged;
  final Function(int) onRefreshIntervalChanged;
  final Function(bool) onAutoStartChanged;
  final Function(bool) onMinimizeToTrayChanged;
  final Function(bool) onConfirmBeforeCleanChanged;

  const MainShell({
    super.key,
    required this.themeMode,
    required this.uiMode,
    required this.refreshIntervalSec,
    required this.autoStartWithWindows,
    required this.minimizeToTray,
    required this.confirmBeforeClean,
    required this.onThemeChanged,
    required this.onUiModeChanged,
    required this.onRefreshIntervalChanged,
    required this.onAutoStartChanged,
    required this.onMinimizeToTrayChanged,
    required this.onConfirmBeforeCleanChanged,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;
  Timer? _metricsTimer;
  final _random = Random();

  // 实时指标
  SystemMetric _metric = const SystemMetric(
    cpuPercent: 32.0,
    cpuTemp: 52.0,
    cpuFreqGHz: 4.2,
    ramUsedGB: 18.4,
    ramTotalGB: 32.0,
    diskUsedGB: 342.0,
    diskTotalGB: 512.0,
    netDownloadMBs: 3.4,
    netUploadMBs: 0.8,
    pingMs: 12,
    healthScore: 88,
  );

  // 历史趋势缓存
  final List<double> _cpuHistory = [22, 28, 35, 30, 42, 38, 32, 45, 36, 32];
  final List<double> _ramHistory = [55, 56, 57, 57, 58, 58, 57, 58, 57, 57];
  final List<double> _netHistory = [12, 18, 25, 40, 22, 15, 30, 45, 20, 24];

  // 垃圾清理分类
  late List<CleanCategory> _cleanCategories;

  // 进程列表
  late List<ProcessItem> _processes;

  // 启动项列表
  late List<StartupItem> _startupItems;

  // 网络应用列表
  late List<NetworkAppUsage> _networkApps;

  // 系统优化项目
  late List<OptimizationItem> _optimizations;

  // 日志记录
  late List<LogRecord> _logs;

  // 定时维护任务
  late List<MaintenanceTask> _tasks;

  @override
  void initState() {
    super.initState();
    _initData();
    _startMetricsSimulation();
  }

  @override
  void didUpdateWidget(covariant MainShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshIntervalSec != widget.refreshIntervalSec) {
      _startMetricsSimulation();
    }
  }

  @override
  void dispose() {
    _metricsTimer?.cancel();
    super.dispose();
  }

  void _initData() {
    _cleanCategories = [
      CleanCategory(id: 'c1', title: '系统临时文件 (Temp)', description: 'Windows 核心与用户临时生成的临时缓存文件', icon: Icons.folder_zip, sizeMB: 4250, fileCount: 1280),
      CleanCategory(id: 'c2', title: '浏览器缓存与历史数据', description: 'Chrome / Edge / Firefox 渲染图片缓存与离线数据', icon: Icons.public, sizeMB: 3120, fileCount: 8430),
      CleanCategory(id: 'c3', title: 'Windows 更新历史备份包', description: '过期的 Windows Update 安装备份与补丁补全包', icon: Icons.system_update_alt, sizeMB: 3800, fileCount: 45),
      CleanCategory(id: 'c4', title: '回收站残留文件', description: '各本地磁盘分区回收站中尚未清空的文件', icon: Icons.delete_outline, sizeMB: 2450, fileCount: 38),
      CleanCategory(id: 'c5', title: '第三方应用程序日志与 Dump', description: '应用崩溃转储文件与调试运行时日志', icon: Icons.insert_drive_file, sizeMB: 1180, fileCount: 420),
    ];

    _processes = [
      ProcessItem(pid: 10420, name: 'Google Chrome', user: 'User', cpu: 14.2, memoryMB: 1840, diskMBs: 4.8, status: 'Running', risk: RiskLevel.safe, description: '多标签页网络浏览器'),
      ProcessItem(pid: 8422, name: 'Visual Studio Code', user: 'User', cpu: 6.5, memoryMB: 920, diskMBs: 1.2, status: 'Running', risk: RiskLevel.safe, description: '代码编辑器主进程'),
      ProcessItem(pid: 3110, name: 'Docker Desktop Engine', user: 'SYSTEM', cpu: 4.8, memoryMB: 2450, diskMBs: 8.4, status: 'Running', risk: RiskLevel.safe, description: '容器化虚拟机服务'),
      ProcessItem(pid: 1024, name: 'SysMaster-Pro Core', user: 'SYSTEM/Admin', cpu: 1.1, memoryMB: 112, diskMBs: 0.2, status: 'Running', risk: RiskLevel.safe, description: '系统监控与优化核心引擎'),
      ProcessItem(pid: 5890, name: 'Windows Explorer', user: 'User', cpu: 0.8, memoryMB: 280, diskMBs: 0.4, status: 'Running', risk: RiskLevel.safe, description: '文件资源管理器与桌面外壳'),
      ProcessItem(pid: 7412, name: 'Desktop Window Manager (dwm.exe)', user: 'DWM-1', cpu: 2.4, memoryMB: 195, diskMBs: 0.0, status: 'Running', risk: RiskLevel.safe, description: 'DirectX 窗口图层合成器'),
      ProcessItem(pid: 4120, name: 'Microsoft Teams', user: 'User', cpu: 3.2, memoryMB: 680, diskMBs: 0.6, status: 'Running', risk: RiskLevel.safe, description: '团队通讯协作客户端'),
      ProcessItem(pid: 9110, name: 'Background Updater Helper', user: 'User', cpu: 0.2, memoryMB: 65, diskMBs: 0.0, status: 'Idle', risk: RiskLevel.warning, description: '第三方自动更新辅助进程'),
      ProcessItem(pid: 2380, name: 'Unverified Remote Service', user: 'User', cpu: 7.9, memoryMB: 480, diskMBs: 11.2, status: 'Running', risk: RiskLevel.high, description: '未签名的后台连接服务'),
    ];

    _startupItems = [
      StartupItem(id: 's1', name: 'Microsoft OneDrive', publisher: 'Microsoft Corporation', path: 'C:\\Program Files\\Microsoft OneDrive\\OneDrive.exe', impact: '中', bootDelaySeconds: 1.4, isEnabled: true),
      StartupItem(id: 's2', name: 'Steam 客户端', publisher: 'Valve Corp', path: 'C:\\Program Files (x86)\\Steam\\steam.exe', impact: '高', bootDelaySeconds: 2.8, isEnabled: true),
      StartupItem(id: 's3', name: 'Spotify 音乐', publisher: 'Spotify AB', path: 'C:\\Users\\User\\AppData\\Roaming\\Spotify\\Spotify.exe', impact: '高', bootDelaySeconds: 2.2, isEnabled: true),
      StartupItem(id: 's4', name: 'Docker Desktop', publisher: 'Docker Inc.', path: 'C:\\Program Files\\Docker\\Docker\\Docker Desktop.exe', impact: '高', bootDelaySeconds: 4.1, isEnabled: false),
      StartupItem(id: 's5', name: 'NVIDIA 显卡控制面板', publisher: 'NVIDIA Corporation', path: 'C:\\Program Files\\NVIDIA Corporation\\Display\\nvtray.exe', impact: '低', bootDelaySeconds: 0.4, isEnabled: true),
      StartupItem(id: 's6', name: 'Realtek 音效控制器', publisher: 'Realtek Semiconductor', path: 'C:\\Program Files\\Realtek\\Audio\\RtkAudio.exe', impact: '低', bootDelaySeconds: 0.3, isEnabled: true),
    ];

    _networkApps = [
      NetworkAppUsage(appName: 'Google Chrome (浏览器)', icon: 'chrome', downloadMB: 4850.2, uploadMB: 342.0, currentSpeedMBs: 2.45),
      NetworkAppUsage(appName: 'Visual Studio Code', icon: 'vscode', downloadMB: 840.5, uploadMB: 120.4, currentSpeedMBs: 0.28),
      NetworkAppUsage(appName: 'Steam 游戏更新服务', icon: 'steam', downloadMB: 12400.0, uploadMB: 65.0, currentSpeedMBs: 0.0),
      NetworkAppUsage(appName: 'Windows Update 服务', icon: 'windows', downloadMB: 2150.0, uploadMB: 45.0, currentSpeedMBs: 0.85),
      NetworkAppUsage(appName: 'SysMaster-Pro 云端特征库', icon: 'shield', downloadMB: 14.5, uploadMB: 2.1, currentSpeedMBs: 0.02),
    ];

    _optimizations = [
      OptimizationItem(id: 'o1', category: '内存与响应', title: '智能清理工作集与备用内存列表', description: '定期释放 Windows 缓存的待机列表 (Standby List)，为大型程序留出充足物理内存', gain: '立即可回收 1.5 - 3.5 GB 物理内存', isApplied: true, recommended: true),
      OptimizationItem(id: 'o2', category: '网络吞吐', title: '启用 TCP BBR / CUBIC 拥塞控制算法', description: '优化网络协议栈收发包调度策略，大幅降低网络高峰期抖动与延迟', gain: '网络带宽利用率提升 15% - 25%', isApplied: true, recommended: true),
      OptimizationItem(id: 'o3', category: '视觉与动效', title: '精简非核心窗口动画过渡', description: '保留核心毛玻璃亚克力效果的同时关闭菜单展开延迟与过渡阴影渲染', gain: '窗口开启响应速度提升约 30ms', isApplied: false, recommended: true),
      OptimizationItem(id: 'o4', category: '系统服务', title: '禁用 Windows 诊断遥测与多余排错收集', description: '关闭 Connected User Experiences and Telemetry 诊断追踪服务', gain: '减少后台磁盘 I/O 与 CPU 偶发占满', isApplied: true, recommended: true),
      OptimizationItem(id: 'o5', category: '系统服务', title: '优化 Superfetch / SysMain 预读机制', description: '针对 NVMe 固态硬盘调整应用预载逻辑，减轻写入磨损', gain: '降低 SSD 无效读写负载', isApplied: true, recommended: true),
      OptimizationItem(id: 'o6', category: '内存与响应', title: '开启 Windows 卓越性能电源计划 (Ultimate Performance)', description: '解除 CPU 核心停滞与省电降频策略，确保全核睿频持续响应', gain: '高负载计算场景性能稳定性提升 8%', isApplied: false, recommended: false),
    ];

    _logs = [
      LogRecord(id: 'l1', timestamp: DateTime.now().subtract(const Duration(minutes: 32)), level: LogLevel.info, module: '内核引擎', message: 'SysMaster-Pro 内核引擎 v1.8 成功加载，Win32 驱动端口就绪'),
      LogRecord(id: 'l2', timestamp: DateTime.now().subtract(const Duration(minutes: 28)), level: LogLevel.success, module: '内存优化', message: '完成物理内存深度整理，成功回收 2.18 GB 备用工作集内存'),
      LogRecord(id: 'l3', timestamp: DateTime.now().subtract(const Duration(minutes: 15)), level: LogLevel.warning, module: '进程监控', message: '检测到 PID: 2380 存在突发网络上传峰值 (11.2 MB/s)，已标记安全关注'),
      LogRecord(id: 'l4', timestamp: DateTime.now().subtract(const Duration(minutes: 2)), level: LogLevel.success, module: '系统体检', message: '一键系统健康评分巡检完成，当前健康分: 88分 (状态优异)'),
    ];

    _tasks = [
      MaintenanceTask(id: 't1', name: '每周 C 盘静默垃圾深度清理', schedule: '每周日 03:00 (空闲时)', lastRun: '2026-09-28 03:00', target: '系统临时文件、回收站、更新备份', isEnabled: true),
      MaintenanceTask(id: 't2', name: '每日内存碎片整理与待机释放', schedule: '每日 12:30 与 18:30', lastRun: '今日 12:30', target: '未激活应用物理内存工作集', isEnabled: true),
      MaintenanceTask(id: 't3', name: '开机自启项异常注入巡检', schedule: '每次 Windows 启动时', lastRun: '今日 08:15', target: '注册表 Run 键值与启动文件夹校验', isEnabled: true),
      MaintenanceTask(id: 't4', name: '系统操作日志自动归档清理', schedule: '每月 1 日', lastRun: '2026-10-01 00:00', target: '超过 30 天的历史日志流水', isEnabled: false),
    ];
  }

  void _startMetricsSimulation() {
    _metricsTimer?.cancel();
    _metricsTimer = Timer.periodic(Duration(seconds: widget.refreshIntervalSec), (timer) {
      if (!mounted) return;
      setState(() {
        final cpuDelta = (_random.nextDouble() - 0.5) * 8;
        final newCpu = (_metric.cpuPercent + cpuDelta).clamp(15.0, 85.0);

        final ramDelta = (_random.nextDouble() - 0.5) * 0.4;
        final newRam = (_metric.ramUsedGB + ramDelta).clamp(12.0, 26.0);

        final newDown = (0.5 + _random.nextDouble() * 5.5);
        final newUp = (0.2 + _random.nextDouble() * 1.5);
        final newPing = 8 + _random.nextInt(8);

        _metric = SystemMetric(
          cpuPercent: newCpu,
          cpuTemp: 45.0 + (newCpu / 100.0) * 25.0,
          cpuFreqGHz: double.parse((3.6 + (newCpu / 100.0) * 1.4).toStringAsFixed(2)),
          ramUsedGB: newRam,
          ramTotalGB: 32.0,
          diskUsedGB: 342.0,
          diskTotalGB: 512.0,
          netDownloadMBs: newDown,
          netUploadMBs: newUp,
          pingMs: newPing,
          healthScore: max(75, 100 - (newCpu * 0.15 + (newRam / 32.0 * 100 - 40) * 0.25).toInt()),
        );

        _cpuHistory.add(newCpu);
        if (_cpuHistory.length > 10) _cpuHistory.removeAt(0);

        _ramHistory.add((newRam / 32.0) * 100.0);
        if (_ramHistory.length > 10) _ramHistory.removeAt(0);

        _netHistory.add((newDown / 10.0 * 100.0).clamp(0.0, 100.0));
        if (_netHistory.length > 10) _netHistory.removeAt(0);
      });
    });
  }

  void _addLog(LogLevel level, String module, String message) {
    setState(() {
      _logs.insert(
        0,
        LogRecord(
          id: 'l_${DateTime.now().millisecondsSinceEpoch}',
          timestamp: DateTime.now(),
          level: level,
          module: module,
          message: message,
        ),
      );
    });
  }

  void _quickOptimize() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.bolt, color: AppTheme.warningAmber),
            SizedBox(width: 8),
            Text('一键系统全面优化进行中'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('正在自动执行核心加速与空间释放流程...'),
            const SizedBox(height: 16),
            const LinearProgressIndicator(),
            const SizedBox(height: 12),
            const Text('1. 正在整理物理内存碎片...', style: TextStyle(fontSize: 12, color: Colors.grey)),
            const Text('2. 正在清除临时文件与缓存...', style: TextStyle(fontSize: 12, color: Colors.grey)),
            const Text('3. 正在微调网络调度与服务优先级...', style: TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      ),
    );

    Future.delayed(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      Navigator.pop(context);
      setState(() {
        _metric = SystemMetric(
          cpuPercent: 22.0,
          cpuTemp: 46.0,
          cpuFreqGHz: 3.8,
          ramUsedGB: max(12.0, _metric.ramUsedGB - 2.8),
          ramTotalGB: 32.0,
          diskUsedGB: max(300.0, _metric.diskUsedGB - 6.5),
          diskTotalGB: 512.0,
          netDownloadMBs: 1.2,
          netUploadMBs: 0.4,
          pingMs: 9,
          healthScore: 96,
        );
      });
      _addLog(LogLevel.success, '一键优化', '一键全面优化成功：释放 2.8 GB 内存，清除 6.5 GB 临时文件，系统健康分升至 96 分！');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('一键全面体检与优化完成！已释放 2.8 GB 内存与 6.5 GB 磁盘空间。')),
      );
    });
  }

  void _handleClean(List<String> selectedIds) {
    setState(() {
      double cleanedMB = 0;
      for (var cat in _cleanCategories) {
        if (selectedIds.contains(cat.id)) {
          cat.isCleaned = true;
          cleanedMB += cat.sizeMB;
        }
      }
      _addLog(LogLevel.success, '磁盘清理', '完成选中垃圾清理，共计释放 ${(cleanedMB / 1024).toStringAsFixed(2)} GB 空间');
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('垃圾清理成功！已释放 C 盘空间。')),
    );
  }

  void _handleKillProcess(int pid) {
    setState(() {
      final idx = _processes.indexWhere((p) => p.pid == pid);
      if (idx != -1) {
        final killed = _processes.removeAt(idx);
        _addLog(LogLevel.warning, '进程管理', '强制结束进程: ${killed.name} (PID: $pid)，已回收其占用的 ${killed.memoryMB.toStringAsFixed(0)} MB 内存');
      }
    });
  }

  void _handleToggleStartup(String id, bool enabled) {
    setState(() {
      final item = _startupItems.firstWhere((s) => s.id == id);
      item.isEnabled = enabled;
      _addLog(LogLevel.info, '启动项管理', '${enabled ? "启用" : "禁用"} 自启动项: ${item.name}');
    });
  }

  void _handleToggleOptimization(String id, bool applied) {
    setState(() {
      final item = _optimizations.firstWhere((o) => o.id == id);
      item.isApplied = applied;
      _addLog(LogLevel.success, '系统调优', '${applied ? "激活" : "还原"} 优化策略: ${item.title}');
    });
  }

  void _handleTrimMemory() {
    setState(() {
      final reclaimed = 2.4;
      _metric = SystemMetric(
        cpuPercent: _metric.cpuPercent,
        cpuTemp: _metric.cpuTemp,
        cpuFreqGHz: _metric.cpuFreqGHz,
        ramUsedGB: max(10.0, _metric.ramUsedGB - reclaimed),
        ramTotalGB: 32.0,
        diskUsedGB: _metric.diskUsedGB,
        diskTotalGB: 512.0,
        netDownloadMBs: _metric.netDownloadMBs,
        netUploadMBs: _metric.netUploadMBs,
        pingMs: _metric.pingMs,
        healthScore: min(100, _metric.healthScore + 4),
      );
      _addLog(LogLevel.success, '内存整理', '深度整理工作集与备用内存完成，成功释放 $reclaimed GB 物理内存');
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('内存深度整理完成！已成功释放 2.4 GB 物理内存。')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // 简单版导航列表 (仅 4 项) vs 专家版导航列表 (全部 10 项)
    final isExpert = widget.uiMode == UiMode.expert;

    final navItems = [
      _NavItem(icon: Icons.dashboard, label: '系统概览', mode: UiMode.simple),
      _NavItem(icon: Icons.cleaning_services, label: 'C 盘瘦身与清理', mode: UiMode.simple),
      _NavItem(icon: Icons.apps, label: '进程管理', mode: UiMode.expert),
      _NavItem(icon: Icons.rocket_launch, label: '启动项管理', mode: UiMode.simple),
      _NavItem(icon: Icons.wifi, label: '网络监控', mode: UiMode.expert),
      _NavItem(icon: Icons.tune, label: '系统深度优化', mode: UiMode.simple),
      _NavItem(icon: Icons.history_edu, label: '审计日志', mode: UiMode.expert),
      _NavItem(icon: Icons.schedule, label: '定时维护任务', mode: UiMode.expert),
      _NavItem(icon: Icons.settings, label: '系统设置', mode: UiMode.simple),
      _NavItem(icon: Icons.info_outline, label: '关于与架构', mode: UiMode.simple),
    ];

    // 如果当前选中的页面在简单版下被隐藏，则自动跳回仪表盘
    final currentItem = navItems[_selectedIndex.clamp(0, navItems.length - 1)];
    if (!isExpert && currentItem.mode == UiMode.expert) {
      _selectedIndex = 0;
    }

    Widget contentScreen;
    switch (_selectedIndex) {
      case 0:
        contentScreen = DashboardScreen(
          metric: _metric,
          cpuHistory: _cpuHistory,
          ramHistory: _ramHistory,
          netHistory: _netHistory,
          onQuickOptimize: _quickOptimize,
          onNavigateCleaner: () => setState(() => _selectedIndex = 1),
          onNavigateProcess: () => setState(() => _selectedIndex = 2),
          onNavigateOptimizer: () => setState(() => _selectedIndex = 5),
          isExpert: isExpert,
        );
        break;
      case 1:
        contentScreen = CleanerScreen(
          categories: _cleanCategories,
          onClean: _handleClean,
        );
        break;
      case 2:
        contentScreen = ProcessScreen(
          processes: _processes,
          onKillProcess: _handleKillProcess,
        );
        break;
      case 3:
        contentScreen = StartupScreen(
          items: _startupItems,
          onToggle: _handleToggleStartup,
        );
        break;
      case 4:
        contentScreen = NetworkScreen(
          metric: _metric,
          netHistory: _netHistory,
          appUsages: _networkApps,
        );
        break;
      case 5:
        contentScreen = OptimizerScreen(
          items: _optimizations,
          onToggle: _handleToggleOptimization,
          onTrimMemory: _handleTrimMemory,
        );
        break;
      case 6:
        contentScreen = LogsScreen(
          logs: _logs,
          onClearLogs: () {
            setState(() => _logs.clear());
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('已清空审计日志')));
          },
        );
        break;
      case 7:
        contentScreen = TasksScreen(
          tasks: _tasks,
          onToggle: (id, val) {
            setState(() {
              _tasks.firstWhere((t) => t.id == id).isEnabled = val;
              _addLog(LogLevel.info, '计划任务', '${val ? "激活" : "暂停"} 定时维护任务');
            });
          },
        );
        break;
      case 8:
        contentScreen = SettingsScreen(
          themeMode: widget.themeMode,
          uiMode: widget.uiMode,
          refreshIntervalSec: widget.refreshIntervalSec,
          autoStartWithWindows: widget.autoStartWithWindows,
          minimizeToTray: widget.minimizeToTray,
          confirmBeforeClean: widget.confirmBeforeClean,
          onThemeChanged: widget.onThemeChanged,
          onUiModeChanged: widget.onUiModeChanged,
          onRefreshIntervalChanged: widget.onRefreshIntervalChanged,
          onAutoStartChanged: widget.onAutoStartChanged,
          onMinimizeToTrayChanged: widget.onMinimizeToTrayChanged,
          onConfirmBeforeCleanChanged: widget.onConfirmBeforeCleanChanged,
        );
        break;
      case 9:
      default:
        contentScreen = const AboutScreen();
        break;
    }

    return Scaffold(
      body: Column(
        children: [
          // Windows 11 Fluent 顶栏
          Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
              border: Border(
                bottom: BorderSide(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
              ),
            ),
            child: Row(
              children: [
                // 品牌 Logo & 名称
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.shield, size: 14, color: Colors.white),
                ),
                const SizedBox(width: 10),
                const Text(
                  'SysMaster',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: -0.2),
                ),
                const Text(
                  ' Pro',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.primaryLight),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text('v1.8.138', style: TextStyle(fontSize: 10, fontFamily: 'monospace')),
                ),
                const Spacer(),

                // 界面模式切换按钮 (简单版 / 专家版)
                InkWell(
                  onTap: () {
                    final next = widget.uiMode == UiMode.simple ? UiMode.expert : UiMode.simple;
                    widget.onUiModeChanged(next);
                  },
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isExpert ? AppTheme.primaryBlue.withOpacity(0.15) : (isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04)),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: isExpert ? AppTheme.primaryLight.withOpacity(0.4) : Colors.transparent),
                    ),
                    child: Row(
                      children: [
                        Icon(isExpert ? Icons.precision_manufacturing : Icons.speed, size: 14, color: isExpert ? AppTheme.primaryLight : null),
                        const SizedBox(width: 6),
                        Text(
                          isExpert ? '专家模式 (全功能)' : '极简模式 (核心)',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: isExpert ? AppTheme.primaryLight : null),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // 主题切换按钮
                IconButton(
                  icon: Icon(
                    widget.themeMode == AppThemeMode.dark ? Icons.dark_mode : (widget.themeMode == AppThemeMode.light ? Icons.light_mode : Icons.contrast),
                    size: 16,
                  ),
                  tooltip: '切换主题外观 (深色/浅色/高对比)',
                  onPressed: () {
                    if (widget.themeMode == AppThemeMode.dark) {
                      widget.onThemeChanged(AppThemeMode.light);
                    } else if (widget.themeMode == AppThemeMode.light) {
                      widget.onThemeChanged(AppThemeMode.highContrast);
                    } else {
                      widget.onThemeChanged(AppThemeMode.dark);
                    }
                  },
                ),

                // 刷新与一键体检
                IconButton(
                  icon: const Icon(Icons.bolt, size: 16, color: AppTheme.warningAmber),
                  tooltip: '一键系统体检',
                  onPressed: _quickOptimize,
                ),
              ],
            ),
          ),

          // 主体区域：左侧导航栏 + 右侧功能页面
          Expanded(
            child: Row(
              children: [
                // 侧边栏
                Container(
                  width: 210,
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
                    border: Border(
                      right: BorderSide(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
                    ),
                  ),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                    itemCount: navItems.length,
                    itemBuilder: (context, index) {
                      final item = navItems[index];
                      // 简单模式下隐藏专家专属项
                      if (!isExpert && item.mode == UiMode.expert) {
                        return const SizedBox.shrink();
                      }

                      final isSelected = _selectedIndex == index;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 4),
                        child: Material(
                          color: isSelected ? AppTheme.primaryBlue.withOpacity(0.15) : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          child: InkWell(
                            onTap: () => setState(() => _selectedIndex = index),
                            borderRadius: BorderRadius.circular(8),
                            focusColor: AppTheme.primaryBlue.withOpacity(0.2),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: isSelected ? Border.all(color: AppTheme.primaryLight.withOpacity(0.4), width: 1) : null,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    item.icon,
                                    size: 18,
                                    color: isSelected ? AppTheme.primaryLight : (isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      item.label,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                        color: isSelected ? (isDark ? Colors.white : AppTheme.primaryBlue) : null,
                                      ),
                                    ),
                                  ),
                                  if (item.mode == UiMode.expert)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                      decoration: BoxDecoration(
                                        color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Text('PRO', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.accentIndigo)),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // 右侧功能屏幕内容
                Expanded(
                  child: Container(
                    color: isDark ? AppTheme.darkBg : AppTheme.lightBg,
                    child: contentScreen,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  final UiMode mode;

  _NavItem({required this.icon, required this.label, required this.mode});
}
