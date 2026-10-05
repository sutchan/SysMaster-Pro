import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'models/system_models.dart';
import 'theme/app_theme.dart';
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
import 'services/idle_trigger_service.dart';
import 'services/system_load.dart';
import 'services/maintenance_executor.dart';
import 'services/memory_trim.dart';
import 'utils/format.dart';
import 'mock/seed_data.dart';
import 'ui/nav_items.dart';
import 'ui/app_top_bar.dart';
import 'ui/app_sidebar.dart';
import 'ui/command_palette.dart';
import 'ui/quick_optimize_dialog.dart';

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
  final FocusNode _keyboardFocusNode = FocusNode();

  // 累计优化成果统计
  double _cumulativeRamReclaimedGB = 3.6;
  double _cumulativeDiskCleanedGB = 8.4;
  double _bootTimeSavedSec = 4.2;

  // 实时指标
  SystemMetric _metric = SystemMetric(
    cpuPercent: 32.0,
    cpuTemp: 52.0,
    cpuFreqGHz: 4.2,
    cpuCoreUsages: List.generate(16, (i) => (20.0 + ((i * 3.5) % 45)).toDouble()),
    ramUsedGB: 18.4,
    ramTotalGB: 32.0,
    gpuPercent: 28.0,
    gpuTemp: 48.0,
    vramUsedGB: 4.2,
    vramTotalGB: 12.0,
    diskUsedGB: 342.0,
    diskTotalGB: 512.0,
    netDownloadMBs: 3.4,
    netUploadMBs: 0.8,
    pingMs: 12,
    healthScore: 88,
  );

  // 历史趋势缓存
  final List<double> _cpuHistory = [22.0, 28.0, 35.0, 30.0, 42.0, 38.0, 32.0, 45.0, 36.0, 32.0];
  final List<double> _ramHistory = [55.0, 56.0, 57.0, 57.0, 58.0, 58.0, 57.0, 58.0, 57.0, 57.0];
  final List<double> _gpuHistory = [18.0, 22.0, 28.0, 35.0, 24.0, 20.0, 32.0, 28.0, 25.0, 28.0];
  final List<double> _netHistory = [12.0, 18.0, 25.0, 40.0, 22.0, 15.0, 30.0, 45.0, 20.0, 24.0];

  // 垃圾清理分类
  late List<CleanCategory> _cleanCategories;

  // 大文件列表
  late List<LargeFileItem> _largeFiles;

  // 进程列表
  late List<ProcessItem> _processes;

  // 启动项列表
  late List<StartupItem> _startupItems;

  // 网络应用与连接列表
  late List<NetworkAppUsage> _networkApps;
  late List<NetworkConnection> _connections;

  // 系统优化项目
  late List<OptimizationItem> _optimizations;

  // 日志记录
  late List<LogRecord> _logs;

  // 定时维护任务
  late List<MaintenanceTask> _tasks;

  // 智能空闲感知触发器（T-13）：真实调度服务，开关状态与触发时间由本 Shell 持有。
  static const int _idleMinutes = 15;
  static const double _idleCpuLimitPercent = 10;
  late final IdleTriggerService _idleTrigger;
  bool _idleTriggerEnabled = true;
  DateTime? _lastIdleTriggerAt;

  /// 内存整理是否正在执行（重入守卫，见 [_handleTrimMemory]）。
  bool _trimInFlight = false;

  @override
  void initState() {
    super.initState();
    _initData();
    _startMetricsSimulation();
    _idleTrigger = IdleTriggerService(
      idleThreshold: Duration(minutes: _idleMinutes),
      cpuLimitPercent: _idleCpuLimitPercent,
      cpuProbe: SystemLoadService.cpuUsagePercent,
      onTrigger: _runIdleTriggeredTasks,
    );
    _idleTrigger.start();
  }

  @override
  void didUpdateWidget(covariant MainShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshIntervalSec != widget.refreshIntervalSec) {
      _startMetricsSimulation();
    }
    // 专家项在「简单版」下不可见；若当前正停留在专家项上，切换模式后必须回落
    // 到第一个可见项。此处修正而非在 build() 里改字段——build 期间变更 State
    // 会让本次构建用旧索引渲染、且在 StrictMode 下触发 setState 断言。
    if (oldWidget.uiMode != widget.uiMode) {
      final items = buildNavItems();
      final idx = _selectedIndex.clamp(0, items.length - 1);
      if (widget.uiMode != UiMode.expert && items[idx].mode == UiMode.expert) {
        setState(() => _selectedIndex = 0);
      }
    }
  }

  @override
  void dispose() {
    _metricsTimer?.cancel();
    _keyboardFocusNode.dispose();
    _idleTrigger.dispose();
    super.dispose();
  }

  /// 空闲感知触发：真实调用维护执行器执行各已启用计划，并写入审计日志。
  Future<void> _runIdleTriggeredTasks(String reason) async {
    if (!mounted) return;
    final stamp = DateTime.now();
    final timeText = formatTimestamp(stamp);
    final triggered = _tasks.where((t) => t.isEnabled).toList();
    if (triggered.isEmpty) {
      setState(() => _lastIdleTriggerAt = stamp);
      _addLog(LogLevel.info, '空闲感知', '空闲条件满足（$reason），但无已启用的维护计划，未执行任何任务');
      return;
    }
    // 真实执行各维护动作（无头执行器；内存整理为真实实现，其余仍为模拟）。
    final executor = MaintenanceExecutor();
    final results = <MaintenanceTask, MaintenanceResult>{};
    for (final t in triggered) {
      results[t] = await executor.run(t.action);
      // 逐个 await 之间组件可能已被卸载（PowerShell 最长 25s）。
      if (!mounted) return;
    }
    setState(() {
      _lastIdleTriggerAt = stamp;
      for (final t in triggered) {
        final res = results[t]!;
        // 按动作类型累加累计释放量（内存整理入 RAM 计数，其余入磁盘计数）。
        if (res.freedGB > 0) {
          if (t.action == MaintenanceAction.memoryTrim) {
            _cumulativeRamReclaimedGB += res.freedGB;
          } else {
            _cumulativeDiskCleanedGB += res.freedGB;
          }
        }
        t.lastRun = '$timeText (空闲触发)';
      }
    });
    for (final t in triggered) {
      final res = results[t]!;
      _addLog(
        res.ok ? LogLevel.success : LogLevel.warning,
        '空闲维护',
        '${t.name}：${res.detail}',
      );
    }
    _addLog(
      LogLevel.success,
      '空闲感知',
      '智能空闲感知触发（$reason），已静默执行 ${triggered.length} 项维护计划',
    );
  }

  /// 供 tasks_screen 开关调用：真实启停调度服务。
  void _handleIdleTriggerChanged(bool enabled) {
    setState(() => _idleTriggerEnabled = enabled);
    if (enabled) {
      _idleTrigger.start();
    } else {
      _idleTrigger.stop();
    }
    _addLog(LogLevel.info, '空闲感知', '${enabled ? '启用' : '停用'}智能空闲感知触发器（空闲 $_idleMinutes 分钟且 CPU < ${_idleCpuLimitPercent.toStringAsFixed(0)}%）');
  }

  void _initData() {
    final seed = buildSeedData();
    _cleanCategories = seed.cleanCategories;
    _largeFiles = seed.largeFiles;
    _processes = seed.processes;
    _startupItems = seed.startupItems;
    _networkApps = seed.networkApps;
    _connections = seed.connections;
    _optimizations = seed.optimizations;
    _logs = seed.logs;
    _tasks = seed.tasks;
  }

  void _startMetricsSimulation() {
    _metricsTimer?.cancel();
    _metricsTimer = Timer.periodic(Duration(seconds: widget.refreshIntervalSec), (timer) {
      if (!mounted) return;
      setState(() {
        final cpuDelta = (_random.nextDouble() - 0.5) * 8.0;
        final newCpu = (_metric.cpuPercent + cpuDelta).clamp(15.0, 85.0).toDouble();

        final ramDelta = (_random.nextDouble() - 0.5) * 0.4;
        final newRam = (_metric.ramUsedGB + ramDelta).clamp(12.0, 26.0).toDouble();

        final gpuDelta = (_random.nextDouble() - 0.5) * 6.0;
        final newGpu = (_metric.gpuPercent + gpuDelta).clamp(10.0, 90.0).toDouble();

        final newDown = (0.5 + _random.nextDouble() * 5.5).toDouble();
        final newUp = (0.2 + _random.nextDouble() * 1.5).toDouble();
        final newPing = 8 + _random.nextInt(8);

        final newCores = List.generate(16, (i) {
          final base = newCpu * (0.6 + (_random.nextDouble() * 0.8));
          return base.clamp(5.0, 98.0).toDouble();
        });

        final calculatedFreq = double.parse((3.6 + (newCpu / 100.0) * 1.4).toStringAsFixed(2));

        _metric = SystemMetric(
          cpuPercent: newCpu,
          cpuTemp: (45.0 + (newCpu / 100.0) * 25.0).toDouble(),
          cpuFreqGHz: calculatedFreq,
          cpuCoreUsages: newCores,
          ramUsedGB: newRam,
          ramTotalGB: 32.0,
          gpuPercent: newGpu,
          gpuTemp: (42.0 + (newGpu / 100.0) * 32.0).toDouble(),
          vramUsedGB: (3.8 + (newGpu / 100.0) * 4.5).toDouble(),
          vramTotalGB: 12.0,
          diskUsedGB: 342.0,
          diskTotalGB: 512.0,
          netDownloadMBs: newDown,
          netUploadMBs: newUp,
          pingMs: newPing,
          healthScore: max(75, 100 - (newCpu * 0.15 + (newRam / 32.0 * 100 - 40) * 0.25).toInt()),
        );

        _cpuHistory.add(newCpu);
        if (_cpuHistory.length > 10) _cpuHistory.removeAt(0);

        _ramHistory.add(((newRam / 32.0) * 100.0).toDouble());
        if (_ramHistory.length > 10) _ramHistory.removeAt(0);

        _gpuHistory.add(newGpu);
        if (_gpuHistory.length > 10) _gpuHistory.removeAt(0);

        _netHistory.add((newDown / 10.0 * 100.0).clamp(0.0, 100.0).toDouble());
        if (_netHistory.length > 10) _netHistory.removeAt(0);
      });
    });
  }

  void _addLog(LogLevel level, String module, String message) {
    // 异步链路（PowerShell 执行 / 空闲触发）返回时组件可能已卸载，
    // 此时 setState 会抛 "setState() called after dispose()"。
    if (!mounted) return;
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

  void _openCommandPalette() {
    openCommandPalette(
      context,
      onQuickOptimize: _quickOptimize,
      onNavigateCleaner: () => setState(() => _selectedIndex = 1),
      onNavigateProcess: () => setState(() => _selectedIndex = 2),
      onNavigateStartup: () => setState(() => _selectedIndex = 3),
      onNavigateNetwork: () => setState(() => _selectedIndex = 4),
      onTrimMemory: _handleTrimMemory,
    );
  }

  void _quickOptimize() {
    showQuickOptimizeDialog(context, onComplete: () {
      setState(() {
        _cumulativeRamReclaimedGB += 2.8;
        _cumulativeDiskCleanedGB += 6.5;
        _bootTimeSavedSec += 1.2;

        _metric = SystemMetric(
          cpuPercent: 22.0,
          cpuTemp: 46.0,
          cpuFreqGHz: 3.8,
          cpuCoreUsages: List.generate(16, (i) => (15.0 + (i * 2.0)).toDouble()),
          ramUsedGB: max(12.0, _metric.ramUsedGB - 2.8).toDouble(),
          ramTotalGB: 32.0,
          gpuPercent: 18.0,
          gpuTemp: 44.0,
          vramUsedGB: 3.2,
          vramTotalGB: 12.0,
          diskUsedGB: max(300.0, _metric.diskUsedGB - 6.5).toDouble(),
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
    double cleanedMB = 0.0;
    setState(() {
      for (var cat in _cleanCategories) {
        if (selectedIds.contains(cat.id)) {
          cat.isCleaned = true;
          cleanedMB += cat.sizeMB;
        }
      }
      _cumulativeDiskCleanedGB += (cleanedMB / 1024.0);
    });
    // _addLog 内部自带 setState，不能嵌在外层 setState 回调里
    // （嵌套 setState 会在 build 期间标记脏元素）。
    _addLog(LogLevel.success, '磁盘清理', '完成选中垃圾清理，共计释放 ${(cleanedMB / 1024.0).toStringAsFixed(2)} GB 空间');
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('垃圾清理成功！已安全释放 C 盘空间。')),
    );
  }

  void _handleDeleteLargeFiles(List<String> paths) {
    double deletedGB = 0.0;
    setState(() {
      _largeFiles.removeWhere((file) {
        if (paths.contains(file.path)) {
          deletedGB += file.sizeGB;
          return true;
        }
        return false;
      });
      _cumulativeDiskCleanedGB += deletedGB;
    });
    _addLog(LogLevel.warning, '大文件清理', '已清理 ${paths.length} 个超大文件，释放 ${deletedGB.toStringAsFixed(2)} GB 磁盘空间');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('已成功删除 ${paths.length} 个超大文件！')),
    );
  }

  void _handleKillProcess(int pid) {
    ProcessItem? killed;
    setState(() {
      final idx = _processes.indexWhere((p) => p.pid == pid);
      if (idx != -1) {
        killed = _processes.removeAt(idx);
      }
    });
    final k = killed;
    if (k == null) return;
    _addLog(LogLevel.warning, '进程管理', '强制结束进程: ${k.name} (PID: $pid)，已回收其占用的 ${k.memoryMB.toStringAsFixed(0)} MB 内存');
  }

  void _handleToggleStartup(String id, bool enabled) {
    // firstWhere 无 orElse 时找不到会抛 StateError（id 来源不可控时直接崩 UI）。
    final matches = _startupItems.where((s) => s.id == id);
    if (matches.isEmpty) {
      _addLog(LogLevel.warning, '启动项管理', '未找到自启动项: $id');
      return;
    }
    setState(() {
      for (final item in matches) {
        item.isEnabled = enabled;
      }
    });
    _addLog(LogLevel.info, '启动项管理', '${enabled ? "启用" : "禁用"} 自启动项: ${matches.first.name}');
  }

  void _handleToggleOptimization(String id, bool applied) {
    final matches = _optimizations.where((o) => o.id == id);
    if (matches.isEmpty) {
      _addLog(LogLevel.warning, '系统调优', '未找到优化策略: $id');
      return;
    }
    setState(() {
      for (final item in matches) {
        item.isApplied = applied;
      }
    });
    _addLog(LogLevel.success, '系统调优', '${applied ? "激活" : "还原"} 优化策略: ${matches.first.title}');
  }

  /// 手动触发内存整理（T-16：真实调用 kernel32!EmptyWorkingSet 回收工作集）。
  ///
  /// 失败时**不修改**任何内存指标与累计值，仅按 warning 记录原因并提示用户，
  /// 避免把失败伪装成"释放了 2.4 GB"。
  Future<void> _handleTrimMemory() async {
    // 重入守卫：PowerShell 整理最长阻塞 25s，期间重复按快捷键/点按钮会并发
    // 拉起多个 powershell 进程，白白抢占 CPU 并让统计口径互相干扰。
    if (_trimInFlight) return;
    setState(() => _trimInFlight = true);
    final MemoryTrimResult result;
    try {
      result = await MemoryTrimService.trim();
    } finally {
      if (mounted) setState(() => _trimInFlight = false);
    }
    if (!mounted) return;
    if (result.ok) {
      final double reclaimed = result.freedGB;
      setState(() {
        _cumulativeRamReclaimedGB += reclaimed;
        _metric = SystemMetric(
          cpuPercent: _metric.cpuPercent,
          cpuTemp: _metric.cpuTemp,
          cpuFreqGHz: _metric.cpuFreqGHz,
          cpuCoreUsages: _metric.cpuCoreUsages,
          ramUsedGB: max(0.0, _metric.ramUsedGB - reclaimed).toDouble(),
          ramTotalGB: 32.0,
          gpuPercent: _metric.gpuPercent,
          gpuTemp: _metric.gpuTemp,
          vramUsedGB: _metric.vramUsedGB,
          vramTotalGB: 12.0,
          diskUsedGB: _metric.diskUsedGB,
          diskTotalGB: 512.0,
          netDownloadMBs: _metric.netDownloadMBs,
          netUploadMBs: _metric.netUploadMBs,
          pingMs: _metric.pingMs,
          healthScore: min(100, _metric.healthScore + 4),
        );
      });
    }
    _addLog(
      result.ok ? LogLevel.success : LogLevel.warning,
      '内存整理',
      result.message,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.ok
              ? '内存深度整理完成，释放 ${result.freedGB.toStringAsFixed(2)} GB 物理内存。'
              : '内存整理失败：${result.message}',
        ),
      ),
    );
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent) {
      // 键盘活动刷新空闲基准（T-13 空闲感知）。
      _idleTrigger.notifyUserActivity();
      final isControl = HardwareKeyboard.instance.isControlPressed;
      final isShift = HardwareKeyboard.instance.isShiftPressed;

      if (isControl && event.logicalKey == LogicalKeyboardKey.keyK) {
        _openCommandPalette();
        return KeyEventResult.handled;
      }
      if (isControl && isShift && event.logicalKey == LogicalKeyboardKey.keyO) {
        _quickOptimize();
        return KeyEventResult.handled;
      }
      if (isControl && isShift && event.logicalKey == LogicalKeyboardKey.keyC) {
        setState(() => _selectedIndex = 1);
        return KeyEventResult.handled;
      }
      if (isControl && isShift && event.logicalKey == LogicalKeyboardKey.keyM) {
        _handleTrimMemory();
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final isExpert = widget.uiMode == UiMode.expert;

    final navItems = buildNavItems();

    // 索引兜底：_selectedIndex 越界时按 0 处理（不再在 build 期间写 State）。
    final safeIndex = _selectedIndex.clamp(0, navItems.length - 1);
    if (safeIndex != _selectedIndex) {
      // 延迟到本帧之后再修正状态，避免 build 期间副作用。
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _selectedIndex != safeIndex) {
          setState(() => _selectedIndex = safeIndex);
        }
      });
    }

    Widget contentScreen;
    switch (safeIndex) {
      case 0:
        contentScreen = DashboardScreen(
          metric: _metric,
          cpuHistory: _cpuHistory,
          ramHistory: _ramHistory,
          gpuHistory: _gpuHistory,
          netHistory: _netHistory,
          cumulativeRamReclaimedGB: _cumulativeRamReclaimedGB,
          cumulativeDiskCleanedGB: _cumulativeDiskCleanedGB,
          bootTimeSavedSec: _bootTimeSavedSec,
          onQuickOptimize: _quickOptimize,
          onNavigateCleaner: () => setState(() => _selectedIndex = 1),
          onNavigateProcess: () => setState(() => _selectedIndex = 2),
          onNavigateStartup: () => setState(() => _selectedIndex = 3),
          onNavigateOptimizer: () => setState(() => _selectedIndex = 5),
          isExpert: isExpert,
        );
        break;
      case 1:
        contentScreen = CleanerScreen(
          categories: _cleanCategories,
          largeFiles: _largeFiles,
          onClean: _handleClean,
          onDeleteLargeFiles: _handleDeleteLargeFiles,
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
          connections: _connections,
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
          idleTriggerEnabled: _idleTriggerEnabled,
          idleMinutes: _idleMinutes,
          cpuLimitPercent: _idleCpuLimitPercent,
          lastIdleTriggerText: _lastIdleTriggerAt == null
              ? '尚未触发过空闲维护'
              : '上次空闲触发: ${formatTimestamp(_lastIdleTriggerAt!)}',
          onIdleTriggerChanged: _handleIdleTriggerChanged,
          onToggle: (id, val) {
            final matches = _tasks.where((t) => t.id == id);
            if (matches.isEmpty) return;
            setState(() {
              for (final t in matches) {
                t.isEnabled = val;
              }
            });
            _addLog(LogLevel.info, '计划任务', '${val ? "激活" : "暂停"} 定时维护任务');
          },
          onAddTask: (newTask) {
            setState(() {
              _tasks.add(newTask);
            });
            _addLog(LogLevel.success, '计划任务', '添加新自动化维护计划: ${newTask.name}');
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

    return Listener(
      // 鼠标/触摸活动同样刷新空闲基准（T-13）。
      onPointerDown: (_) => _idleTrigger.notifyUserActivity(),
      onPointerMove: (_) => _idleTrigger.notifyUserActivity(),
      onPointerSignal: (_) => _idleTrigger.notifyUserActivity(),
      child: Focus(
      focusNode: _keyboardFocusNode,
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
        body: Column(
          children: [
            // Windows 11 Fluent 顶栏
            AppTopBar(
              isDark: isDark,
              uiMode: widget.uiMode,
              themeMode: widget.themeMode,
              appVersion: 'v1.8.154',
              onOpenCommandPalette: _openCommandPalette,
              onQuickOptimize: _quickOptimize,
              onUiModeChanged: widget.onUiModeChanged,
              onThemeChanged: widget.onThemeChanged,
            ),

            // 主体区域：左侧导航栏 + 右侧功能页面
            Expanded(
              child: Row(
                children: [
                  // 侧边栏
                  AppSidebar(
                    isDark: isDark,
                    navItems: navItems,
                    selectedIndex: safeIndex,
                    isExpert: isExpert,
                    onSelect: (index) => setState(() => _selectedIndex = index),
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
      ),
      ),
    );
  }
}


