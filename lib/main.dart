import 'dart:async';
import 'dart:io';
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
import 'services/system_metrics.dart';
import 'services/process_service.dart';
import 'services/network_connection_service.dart';
import 'services/ping_service.dart';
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

  /// 进程列表刷新定时器（与 [_metricsTimer] 独立，见 [_startMetricsSampling]）。
  Timer? _processTimer;
  final FocusNode _keyboardFocusNode = FocusNode();

  // 累计优化成果统计
  //
  // T-20：初值原为 3.6 / 8.4 / 4.2，即**开机即凭空宣称已回收 3.6 GB 内存、
  // 清理 8.4 GB 磁盘、节省 4.2 秒开机时间**。现已归零——累计量只允许由
  // 真实执行成功的动作累加（目前仅内存整理，见 [_handleTrimMemory]）。
  double _cumulativeRamReclaimedGB = 0;
  double _cumulativeDiskCleanedGB = 0;
  final double _bootTimeSavedSec = 0;

  // 实时指标
  //
  // T-21：初值原为一整套编造数据（CPU 32% / 内存 18.4GB / 显存 4.2GB /
  // 磁盘 342GB / 延迟 12ms / 健康分 88），应用一启动就向用户断言了
  // 一组从未测量过的系统状态。现初始化为 [SystemMetric.unavailable]，
  // 首次真实采样成功后才逐步填充。
  SystemMetric _metric = SystemMetric.unavailable;

  // 历史趋势缓存。
  //
  // T-21：原预置 10 个随机点（[22.0, 28.0, 35.0, ...]），使折线图一打开
  // 就显示一段**从未发生过的历史**。现全部置空，由真实采样逐步累积。
  final List<double> _cpuHistory = <double>[];
  final List<double> _ramHistory = <double>[];
  final List<double> _gpuHistory = <double>[];
  final List<double> _netHistory = <double>[];

  // 垃圾清理分类
  late List<CleanCategory> _cleanCategories;

  // 大文件列表
  late List<LargeFileItem> _largeFiles;

  // 进程列表
  //
  // T-21：原为 `seed.processes`（9 条种子数据）。**这不是「数据不准」的问题，
  // 而是安全问题**：[_handleKillProcess] 会对列表中的 PID 真实调用
  // `Process.killPid`，而种子 PID（10420/8422/9110…）与本机任何进程无关。
  // 用户点「结束 Google Chrome」，实际被杀的是**恰好占用该 PID 的无关进程**。
  // 故初值改为空列表 + [_processListOk] 标记，由 [ProcessListService] 真实枚举。
  List<ProcessItem> _processes = <ProcessItem>[];

  /// 进程列表是否已成功采集。为 false 时界面**不得**把空列表
  /// 渲染成「本机没有进程」或任何进程数量结论。
  bool _processListOk = false;

  /// 进程列表最近一次采集结论（中文），供界面与审计日志如实展示。
  String _processListMessage = '尚未枚举本机进程（列表为空不代表本机没有进程）';

  // 启动项列表
  late List<StartupItem> _startupItems;

  // 网络应用与连接列表
  late List<NetworkAppUsage> _networkApps;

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

  /// 指标采样是否正在进行（重入守卫，见 [_sampleOnce]）。
  ///
  /// PowerShell 单次采样最长 8s，而刷新周期可设为 1s（设置页「1 秒 实时精细」）。
  /// 无守卫时每周期都会拉起一个新 powershell，8s 内可堆积 8 个并发进程，
  /// 彼此抢占 CPU 并使各自的采集结果在返回时已过期——即「测得的值不是当下的值」。
  bool _sampleInFlight = false;

  /// 进程列表采集是否正在进行（重入守卫，见 [_refreshProcesses]）。
  bool _processRefreshInFlight = false;

  /// 进程列表刷新周期（秒）。与指标刷新**刻意错开**：
  /// 进程枚举需两次 CIM 查询（perf + Get-Process），开销高于指标采样，
  /// 与指标同频会显著抬高 PowerShell 并发数。
  static const int _processRefreshSec = 10;

  /// 网络连接表刷新周期（秒）。
  ///
  /// 取 10s 与进程列表同节奏：连接状态变化以「分钟级」为主，
  /// 更短周期只会持续拉起 PowerShell 而几乎不产生新信息。
  static const int _connectionRefreshSec = 10;

  /// 网络连接表刷新定时器（与 [_metricsTimer] / [_processTimer] 独立）。
  Timer? _connectionTimer;

  /// 连接列表采集是否正在进行（重入守卫，见 [_refreshConnections]）。
  bool _connectionRefreshInFlight = false;

  /// T-21：真实连接列表。初值**刻意不用** `seed.connections`。
  ///
  /// 与进程列表同构的理由，但危害性质不同：连接表是用户排查
  /// 「本机是否存在可疑外联」时的**唯一依据**。编造的指标只是数字不好看，
  /// 编造的取证表会直接导致误判（漏掉真实外联）或误报（看到不存在的外联）。
  List<NetworkConnection> _connections = <NetworkConnection>[];

  /// 连接列表是否已成功采集。为 false 时界面**不得**把空列表渲染成
  /// 「本机无网络连接」（真实 Windows 上通常有 100+ 条）。
  bool _connectionListOk = false;

  /// 连接列表最近一次采集结论（中文）。
  String _connectionListMessage = '尚未枚举本机网络连接（列表为空不代表本机无连接）';

  @override
  void initState() {
    super.initState();
    _initData();
    _startMetricsSampling();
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
      _startMetricsSampling();
    }
    // 专家项在「简单版」下不可见；若当前正停留在专家项上，切换模式后必须回落
    // 到第一个可见项。此处直接赋值而不用 setState——didUpdateWidget 本身已在
    // 重建流程中，父级必然会再次 build，无需（也不宜）再 markNeedsBuild。
    if (oldWidget.uiMode != widget.uiMode) {
      final items = buildNavItems();
      final idx = _selectedIndex.clamp(0, items.length - 1);
      if (widget.uiMode != UiMode.expert && items[idx].mode == UiMode.expert) {
        _selectedIndex = 0;
      }
    }
  }

  @override
  void dispose() {
    _metricsTimer?.cancel();
    _processTimer?.cancel();
    _connectionTimer?.cancel();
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
    // 进程列表**刻意不使用** seed.processes —— 见字段注释的安全说明。
    _startupItems = seed.startupItems;
    _networkApps = seed.networkApps;
    // 连接列表**刻意不使用** seed.connections —— 见字段注释（取证表不可造假）。
    _optimizations = seed.optimizations;
    _logs = seed.logs;
    _tasks = seed.tasks;
  }

  /// T-21：**真实指标采样**（替换原 `_startMetricsSimulation` 的随机数模拟）。
  ///
  /// 旧实现是本项目最典型的编造数据源：
  /// - `cpuCoreUsages` = `20.0 + ((i * 3.5) % 45)`，即一个**循环数列**，
  ///   与本机任何真实负载无关，且不论机器是 4 核还是 64 核都画 16 格；
  /// - `cpuTemp` = `45 + cpu/100*25`，**由 CPU 占用率反推温度**——温度
  ///   与负载无此因果关系，纯属编造；
  /// - `ramTotalGB: 32.0` / `vramTotalGB: 12.0` / `diskTotalGB: 512.0`
  ///   是写死常量，与本机硬件无关（实测本机为 11.98GB / 63.96GB）；
  /// - `healthScore` 由随机 CPU/内存经 `max(75, ...)` 推出，
  ///   即**分数有下限 75，永远不会显示「需要维护」**。
  ///
  /// 现改为经 [SystemMetricsService] 真实采样（PowerShell CIM）。
  /// 采集失败或字段无来源时保持 `null`，由 UI 渲染为「-- / 未接入」。
  void _startMetricsSampling() {
    _metricsTimer?.cancel();
    _processTimer?.cancel();
    _connectionTimer?.cancel();
    _metricsTimer = Timer.periodic(Duration(seconds: widget.refreshIntervalSec), (timer) {
      if (!mounted) return;
      unawaited(_sampleOnce());
    });
    // 进程列表用**独立定时器**，与指标周期解耦。
    // 早期实现试图用 `timer.tick % _processRefreshSec` 挂在同一个定时器上，
    // 但刷新周期可取 1/2/5 秒而 _processRefreshSec 为 10：取模条件在某些
    // 组合下永远不成立（进程列表静默永不刷新），或短周期下过于频繁。
    // 两个定时器各自独立，意图直白且不会因周期取值而失效。
    _processTimer = Timer.periodic(
      const Duration(seconds: _processRefreshSec),
      (Timer _) {
        if (!mounted) return;
        unawaited(_refreshProcesses());
      },
    );
    // 连接表同样用独立定时器：它与进程列表是两次不同的 PowerShell 调用，
    // 挂在同一 timer 上会让两个采集在同 tick 内并发拉起进程。
    _connectionTimer = Timer.periodic(
      const Duration(seconds: _connectionRefreshSec),
      (Timer _) {
        if (!mounted) return;
        unawaited(_refreshConnections());
      },
    );
    // 立即各采一次，避免首屏长时间显示「--」/ 空进程列表 / 空连接表。
    unawaited(_sampleOnce());
    unawaited(_refreshProcesses());
    unawaited(_refreshConnections());
  }

  /// 真实枚举本机进程并写入状态（T-21）。
  ///
  /// 失败时**保留上一次的真实列表**（不清空），并把 [_processListOk] 置 false
  /// + 写入中文原因：清空会让用户误以为本机进程已全部消失，
  /// 而静默保留旧数据又会把「陈旧」伪装成「当前」。
  Future<void> _refreshProcesses() async {
    if (_processRefreshInFlight) return;
    _processRefreshInFlight = true;
    final ProcessListResult result;
    try {
      result = await ProcessListService.list();
    } finally {
      _processRefreshInFlight = false;
    }
    if (!mounted) return;
    setState(() {
      _processListOk = result.ok;
      _processListMessage = result.message;
      if (result.ok) {
        _processes = result.processes;
      }
    });
    if (!result.ok) {
      _addLog(LogLevel.warning, '进程管理', result.message);
    }
  }

  /// 真实枚举本机 TCP/UDP 连接并写入状态（T-21）。
  ///
  /// 失败时**保留上一次的真实列表**（不清空），并把 [_connectionListOk]
  /// 置 false + 写入中文原因——理由与 [_refreshProcesses] 完全一致：
  /// 清空会让用户误以为本机连接已全部消失，静默保留旧数据又会把「陈旧」
  /// 伪装成「当前」。
  ///
  /// 额外约束：**不对连接数做静默截断**。真实机器连接数可达数百，
  /// 超出上限时由采集层在message 中显式说明（见 kMaxConnections）。
  Future<void> _refreshConnections() async {
    if (_connectionRefreshInFlight) return;
    _connectionRefreshInFlight = true;
    final ConnectionListResult result;
    try {
      result = await NetworkConnectionService.list();
    } finally {
      _connectionRefreshInFlight = false;
    }
    if (!mounted) return;
    // 必须在 setState **之前**取旧状态：setState 会把 _connectionListOk
    // 覆盖为本次结果，之后再判断「是否由成功转为失败」永远为 false。
    final bool wasOk = _connectionListOk;
    setState(() {
      _connectionListOk = result.ok;
      _connectionListMessage = result.message;
      if (result.ok) {
        _connections = result.connections;
      }
    });
    // 失败日志只在「由成功转为失败」时记一次，避免每 10s 刷屏。
    if (!result.ok && wasOk) {
      _addLog(LogLevel.warning, '网络监控', result.message);
    }
  }

  /// 执行一次真实采样并写入状态。
  Future<void> _sampleOnce() async {
    // 重入守卫：上一次采样未返回时直接跳过本轮，避免并发拉起 PowerShell。
    if (_sampleInFlight) return;
    _sampleInFlight = true;
    final SystemMetric sampled;
    try {
      sampled = await SystemMetricsService.sample();
    } finally {
      _sampleInFlight = false;
    }
    // PowerShell 最长 8s，跨帧期间组件可能已卸载。
    if (!mounted) return;

    final double? cpu = sampled.cpuPercent;
    final double? ramUsed = sampled.ramUsedGB;

    setState(() {
      // 无数据的字段沿用上一次实测值；**首次采样即无数据时保持 null**，
      // 绝不用 0 或随机值填补。
      _metric = SystemMetric(
        cpuPercent: cpu ?? _metric.cpuPercent,
        cpuTemp: sampled.cpuTemp,
        cpuFreqGHz: sampled.cpuFreqGHz,
        cpuCoreUsages: sampled.cpuCoreUsages.isEmpty
            ? _metric.cpuCoreUsages
            : sampled.cpuCoreUsages,
        ramUsedGB: ramUsed ?? _metric.ramUsedGB,
        ramTotalGB: sampled.ramTotalGB ?? _metric.ramTotalGB,
        // GPU / 显存 / CPU 温度尚无可靠来源，保持 null（未接入），
        // 不再用「由 CPU 负载反推」的方式伪造。
        gpuPercent: null,
        gpuTemp: null,
        vramUsedGB: null,
        vramTotalGB: null,
        diskUsedGB: sampled.diskUsedGB ?? _metric.diskUsedGB,
        diskTotalGB: sampled.diskTotalGB ?? _metric.diskTotalGB,
        netDownloadMBs: sampled.netDownloadMBs,
        netUploadMBs: sampled.netUploadMBs,
        pingMs: null, // 由 PingService 提供
        healthScore: sampled.healthScore ?? _metric.healthScore,
      );

      // 历史序列仅在测得真实值时追加，避免把「无数据」画成折线。
      if (cpu != null) {
        _cpuHistory.add(cpu);
        if (_cpuHistory.length > 10) _cpuHistory.removeAt(0);
      }
      final double? ramPct = sampled.ramPercent;
      if (ramPct != null) {
        _ramHistory.add(ramPct);
        if (_ramHistory.length > 10) _ramHistory.removeAt(0);
      }
      // GPU 序列已无真实来源，清空而非继续展示历史随机点。
      _gpuHistory.clear();
      final double? down = sampled.netDownloadMBs;
      if (down != null) {
        _netHistory.add((down / 10.0 * 100.0).clamp(0.0, 100.0).toDouble());
        if (_netHistory.length > 10) _netHistory.removeAt(0);
      }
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
      // T-20：旧实现在此凭空累加「释放 2.8 GB 内存 / 6.5 GB 磁盘」并把健康分
      // 直接写成 96，且日志宣称「一键全面优化成功」——但整条链路没有任何真实
      // 系统调用，累计看板与健康分纯属虚构。现如实说明这是流程演示。
      //
      // ⚠️ v1.8.160 审查修复：本回调**曾经只是文案**。弹窗把
      // 「2. 触发一次真实的内存工作集回收」列为执行项、本日志与 SnackBar
      // 也都断言「当前仅执行了真实的内存整理」，
      // 而 [_quickOptimize] 全程**从未调用 [_handleTrimMemory]**
      // ⇒ 「如实说明」本身也成了一句假话。这是历次治理「虚假成功提示」
      // 时把**旧文案的措辞**改成了新的断言、却没核对链路是否真的做过，
      // 属于典型的「修复只改了措辞、没改行为」。
      //
      // 现真正触发内存整理（唯一已接入的真实动作），
      // 由 [_handleTrimMemory] 自行按成功/失败如实上报。
      unawaited(_handleTrimMemory());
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
      // T-20：**不再**累加 _cumulativeDiskCleanedGB。真实删除未接入，
      // 累加种子数据会让「累计已清理」看板凭空增长（与已修的
      // junkCleanup 伪造 0.85 GB 属同一类缺陷）。
    });
    // _addLog 内部自带 setState，不能嵌在外层 setState 回调里
    // （嵌套 setState 会在 build 期间标记脏元素）。
    _addLog(LogLevel.warning, '磁盘清理', '已在列表中标记 ${selectedIds.length} 个分类为已清理'
        '（涉及 ${(cleanedMB / 1024.0).toStringAsFixed(2)} GB；真实删除能力尚未接入，磁盘空间未被释放）');
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('已在列表中标记清理完成。真实文件删除尚未接入，磁盘空间未被释放。')),
    );
  }

  void _handleDeleteLargeFiles(List<String> paths) {
    double listedGB = 0.0;
    setState(() {
      _largeFiles.removeWhere((file) {
        if (paths.contains(file.path)) {
          listedGB += file.sizeGB;
          return true;
        }
        return false;
      });
      // 同[_handleClean]：未真实删除，不累加累计释放量。
    });
    _addLog(LogLevel.warning, '大文件清理', '已从列表中移除 ${paths.length} 个超大文件条目'
        '（涉及 ${listedGB.toStringAsFixed(2)} GB；真实删除能力尚未接入，磁盘上的文件未被删除）');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('已从列表移除 ${paths.length} 个条目。真实文件删除尚未接入。')),
    );
  }

  /// T-20：真实结束进程。
  ///
  /// 旧实现只从内存列表移除条目、**从不调用任何终止 API**，而 UI 却无条件
  /// 弹出「已终止进程」——把「界面上消失」谎报成「系统里已结束」。现改为
  /// 真实调用 `Process.killPid`（Windows 上即 TerminateProcess），并按返回的
  /// 中文结论如实上报；失败时**保留列表条目**并提示原因。
  Future<String> _handleKillProcess(int pid) async {
    final List<ProcessItem> matches =
        _processes.where((p) => p.pid == pid).toList();
    if (matches.isEmpty) {
      final String msg = _processListOk
          ? '未能结束进程：当前列表中不存在 PID $pid（列表每 10 秒刷新，'
              '该进程可能已自行退出）'
          : '未能结束进程：进程列表尚未成功采集，无法确认 PID $pid '
              '对应的进程身份，为避免误杀无关进程已拒绝执行';
      _addLog(LogLevel.warning, '进程管理', msg);
      return msg;
    }
    final ProcessItem target = matches.first;

    // 双保险：即便调用方绕过 UI 直接调用，核心进程也不允许被结束。
    //
    // `isSystemCore` 由 [ProcessListService] 按**进程名白名单**在采集时判定，
    // 不依赖任何外部输入，因此攻击者无法通过伪造数据绕过本保护。
    if (target.isSystemCore) {
      const String msg = '未能结束进程：该进程属系统核心白名单，已受保护';
      _addLog(LogLevel.warning, '进程管理', msg);
      return msg;
    }

    // 本轮审查修复：**PID 复用竞态**（严重·安全）。
    //
    // 上一版已修「列表为空时拒绝执行」，但那只防住了「完全没采到」，
    // 没防住「采到了但已经过期」：列表每 10 秒刷新一次，而用户点击
    // 「强制结束」发生在任意时刻。若目标进程在刷新后退出，其 PID 会被
    // Windows 回收并**很快分配给另一个进程**（本机 PID 从4 起循环复用）。
    // 此时 `_processes` 中的条目仍写着旧进程的名字，而
    // `Process.killPid(pid)`杀的是**当前占用该 PID 的进程**——
    // 用户点「结束 Chrome」，实际被杀的是刚复用到该 PID 的无关进程。
    //
    // 这与 v1.8.160 修的「种子 PID + 真实 killPid」是**同一类缺陷的
    // 时间维度版本**：那次是「数据来源错误」，这次是「数据过期」。
    // ⇒ 终止前必须复核 PID 当前归属的进程名与列表记录一致。
    final String? liveName = await ProcessListService.queryProcessName(pid);
    if (!mounted) return '未能结束进程：界面已关闭';
    if (liveName == null) {
      final String msg = '未能结束进程 PID $pid：复核时该进程已不存在'
          '（可能已自行退出），为避免误杀已取消操作';
      _addLog(LogLevel.warning, '进程管理', msg);
      return msg;
    }
    if (liveName.toLowerCase() != target.name.toLowerCase()) {
      final String msg = '未能结束进程：PID $pid 在列表刷新后已被复用'
          '（列表记录为 ${target.name}，当前实际为 $liveName），'
          '为避免误杀无关进程已取消操作';
      _addLog(LogLevel.warning, '进程管理', msg);
      return msg;
    }
    // 复核通过后按**当前**进程名重新判定白名单：即便攻击者用同名/改名
    // 手段让列表条目显示为普通程序，实际跑的是核心进程，也必须拦下。
    if (isSystemCoreProcessName(liveName)) {
      final String msg = '未能结束进程：复核发现 PID $pid 的当前进程名'
          '（$liveName）属系统核心白名单，已受保护';
      _addLog(LogLevel.warning, '进程管理', msg);
      return msg;
    }

    // dart:io 的进程终止 API 是 **`Process.killPid(int pid)`**（返回 bool），
    // 不存在 `Process.kill(pid, mode: ProcessKillMode.immediate)`：
    // `ProcessKillMode` 这个类型在**任何 Dart SDK 版本中都不存在**
    // （已核对 2.19 / 3.0 / 3.4 / 3.8 / main的 sdk/lib/io/process.dart，
    // 相关符号只有 `killPid(int, [ProcessSignal])` 与实例方法
    // `bool kill([ProcessSignal])`），故上一版本属**编译期错误**，
    // `flutter analyze` 与 CI 的 build 步骤必然失败。
    //
    // killPid 在进程已消失 / 无权限时返回 false（部分版本会抛
    // [ProcessException]），因此必须 try/catch，不能假定不抛。
    final bool killed;
    try {
      killed = Process.killPid(pid);
    } on Object catch (e) {
      final String msg = '未能结束进程 ${target.name} (PID: $pid)：$e';
      _addLog(LogLevel.warning, '进程管理', msg);
      return msg;
    }
    if (!killed) {
      final String msg = '未能结束进程 ${target.name} (PID: $pid)，'
          '通常因权限不足或该进程为受保护进程';
      _addLog(LogLevel.warning, '进程管理', msg);
      return msg;
    }

    if (!mounted) {
      return '已结束进程 ${target.name} (PID: $pid)';
    }
    setState(() => _processes.removeWhere((p) => p.pid == pid));
    final String msg = '已结束进程 ${target.name} (PID: $pid)';
    _addLog(LogLevel.warning, '进程管理', '$msg，已回收其占用的 ${target.memoryMB.toStringAsFixed(0)} MB 内存');
    return msg;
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
      final double? prevRamUsed = _metric.ramUsedGB;
      setState(() {
        _cumulativeRamReclaimedGB += reclaimed;
        _metric = SystemMetric(
          cpuPercent: _metric.cpuPercent,
          cpuTemp: _metric.cpuTemp,
          cpuFreqGHz: _metric.cpuFreqGHz,
          cpuCoreUsages: _metric.cpuCoreUsages,
          // 仅在已有实测内存值时才做扣减；未测得则保持 null。
          ramUsedGB: prevRamUsed == null
              ? null
              : (prevRamUsed - reclaimed).clamp(0.0, double.infinity).toDouble(),
          // T-21：原写死32.0 / 12.0 / 512.0，与本机实际容量无关
          // （实测本机内存 11.98GB、主盘 63.96GB），整理内存时还会把
          // 正确采样到的容量**覆盖回假常量**。现一律沿用实测值。
          ramTotalGB: _metric.ramTotalGB,
          gpuPercent: _metric.gpuPercent,
          gpuTemp: _metric.gpuTemp,
          vramUsedGB: _metric.vramUsedGB,
          vramTotalGB: _metric.vramTotalGB,
          diskUsedGB: _metric.diskUsedGB,
          diskTotalGB: _metric.diskTotalGB,
          netDownloadMBs: _metric.netDownloadMBs,
          netUploadMBs: _metric.netUploadMBs,
          pingMs: _metric.pingMs,
          // T-21：原为 `min(100, healthScore + 4)`——每次整理内存凭空
          // 加 4 分，**没有任何评分依据**。现交由下一次真实采样按
          // 「CPU 占用 50% + 内存占用 50%」口径重算。
          healthScore: _metric.healthScore,
        );
      });
    }
    _addLog(
      result.ok ? LogLevel.success : LogLevel.warning,
      '内存整理',
      // ⚠️ v1.8.160：本方法现也被「一键体检」（[_quickOptimize]）复用。
      // 该入口的语义是「全面优化」，但除内存整理外**没有任何其他优化项
      // 接入真实实现**。若只报「内存整理完成」，经此入口进来时用户会
      // 误以为「一键优化」已完成全部项目。故明确标注未接入的范围。
      result.ok
          ? '${result.message}（注：除内存工作集回收外，本工具尚未接入'
              '其他优化项的真实实现，「一键体检」不代表已完成全面优化）'
          : result.message,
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
          listOk: _processListOk,
          listMessage: _processListMessage,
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
          listOk: _connectionListOk,
          listMessage: _connectionListMessage,
          // 注入而非在屏内直接调用静态方法：使 NetworkScreen 可在无
          // 平台通道的测试环境下渲染（T-17 的前置条件）。
          loadPingReport: PingService.probe,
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
              appVersion: 'v1.8.161',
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


