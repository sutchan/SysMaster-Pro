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
    final timeText =
        '${stamp.year}-${stamp.month.toString().padLeft(2, '0')}-${stamp.day.toString().padLeft(2, '0')} '
        '${stamp.hour.toString().padLeft(2, '0')}:${stamp.minute.toString().padLeft(2, '0')}';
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

  /// 统一时间戳格式：`YYYY-MM-DD HH:mm`。
  static String _formatIdleStamp(DateTime t) =>
      '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')} '
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  void _initData() {
    _cleanCategories = [
      CleanCategory(id: 'c1', title: '系统临时文件 (Temp)', description: 'Windows 核心与用户临时生成的临时缓存文件', icon: Icons.folder_zip, sizeMB: 4250.0, fileCount: 1280),
      CleanCategory(id: 'c2', title: '浏览器缓存与历史数据', description: 'Chrome / Edge / Firefox 渲染图片缓存与离线数据', icon: Icons.public, sizeMB: 3120.0, fileCount: 8430),
      CleanCategory(id: 'c3', title: 'Windows 更新历史备份包', description: '过期的 Windows Update 安装备份与补丁补全包', icon: Icons.system_update_alt, sizeMB: 3800.0, fileCount: 45),
      CleanCategory(id: 'c4', title: '回收站残留文件', description: '各本地磁盘分区回收站中尚未清空的文件', icon: Icons.delete_outline, sizeMB: 2450.0, fileCount: 38),
      CleanCategory(id: 'c5', title: '第三方应用程序日志与 Dump', description: '应用崩溃转储文件与调试运行时日志', icon: Icons.insert_drive_file, sizeMB: 1180.0, fileCount: 420),
    ];

    _largeFiles = [
      LargeFileItem(name: 'Ubuntu_22.04_x86_64.iso', path: 'C:\\Users\\User\\Downloads\\Ubuntu_22.04_x86_64.iso', sizeGB: 4.65, category: '虚拟机/镜像', lastModified: DateTime.now().subtract(const Duration(days: 42))),
      LargeFileItem(name: 'Docker_Desktop_data.vhdx', path: 'C:\\Users\\User\\AppData\\Local\\Docker\\wsl\\data\\ext4.vhdx', sizeGB: 18.20, category: '虚拟机/镜像', lastModified: DateTime.now().subtract(const Duration(days: 2))),
      LargeFileItem(name: 'Visual_Studio_2026_Enterprise_offline.cab', path: 'C:\\ProgramData\\Package Cache\\VS2026.cab', sizeGB: 6.80, category: '安装包', lastModified: DateTime.now().subtract(const Duration(days: 80))),
      LargeFileItem(name: 'Gameplay_Recording_4K_60FPS.mp4', path: 'C:\\Users\\User\\Videos\\Captures\\Gameplay_2026.mp4', sizeGB: 12.40, category: '视频媒体', lastModified: DateTime.now().subtract(const Duration(days: 15))),
      LargeFileItem(name: 'Node_modules_cache_archive.tar', path: 'C:\\Users\\User\\.npm\\_cacache\\archive.tar', sizeGB: 3.10, category: '数据库缓存', lastModified: DateTime.now().subtract(const Duration(days: 60))),
    ];

    _processes = [
      ProcessItem(pid: 10420, name: 'Google Chrome', user: 'User', cpu: 14.2, memoryMB: 1840.0, diskMBs: 4.8, status: 'Running', risk: RiskLevel.safe, description: '多标签页网络浏览器'),
      ProcessItem(pid: 8422, name: 'Visual Studio Code', user: 'User', cpu: 6.5, memoryMB: 920.0, diskMBs: 1.2, status: 'Running', risk: RiskLevel.safe, description: '代码编辑器主进程'),
      ProcessItem(pid: 3110, name: 'Docker Desktop Engine', user: 'SYSTEM', cpu: 4.8, memoryMB: 2450.0, diskMBs: 8.4, status: 'Running', risk: RiskLevel.safe, description: '容器化虚拟机服务'),
      ProcessItem(pid: 1024, name: 'SysMaster-Pro Core', user: 'SYSTEM/Admin', cpu: 1.1, memoryMB: 112.0, diskMBs: 0.2, status: 'Running', risk: RiskLevel.systemCore, description: '系统监控与优化核心引擎', isSystemCore: true),
      ProcessItem(pid: 5890, name: 'Windows Explorer (explorer.exe)', user: 'User', cpu: 0.8, memoryMB: 280.0, diskMBs: 0.4, status: 'Running', risk: RiskLevel.systemCore, description: '文件资源管理器与桌面外壳', isSystemCore: true),
      ProcessItem(pid: 7412, name: 'Desktop Window Manager (dwm.exe)', user: 'DWM-1', cpu: 2.4, memoryMB: 195.0, diskMBs: 0.0, status: 'Running', risk: RiskLevel.systemCore, description: 'DirectX 窗口图层合成器', isSystemCore: true),
      ProcessItem(pid: 4120, name: 'Microsoft Teams', user: 'User', cpu: 3.2, memoryMB: 680.0, diskMBs: 0.6, status: 'Running', risk: RiskLevel.safe, description: '团队通讯协作客户端'),
      ProcessItem(pid: 9110, name: 'Background Updater Helper', user: 'User', cpu: 0.2, memoryMB: 65.0, diskMBs: 0.0, status: 'Idle', risk: RiskLevel.warning, description: '第三方自动更新辅助进程'),
      ProcessItem(pid: 2380, name: 'Unverified Remote Service', user: 'User', cpu: 7.9, memoryMB: 480.0, diskMBs: 11.2, status: 'Running', risk: RiskLevel.high, description: '未签名的后台连接服务'),
    ];

    _startupItems = [
      StartupItem(id: 's1', name: 'Microsoft OneDrive', publisher: 'Microsoft Corporation', path: 'C:\\Program Files\\Microsoft OneDrive\\OneDrive.exe', type: '注册表启动项', impact: '中', bootDelaySeconds: 1.4, isEnabled: true),
      StartupItem(id: 's2', name: 'Steam 客户端', publisher: 'Valve Corp', path: 'C:\\Program Files (x86)\\Steam\\steam.exe', type: '注册表启动项', impact: '高', bootDelaySeconds: 2.8, isEnabled: true),
      StartupItem(id: 's3', name: 'Spotify 音乐', publisher: 'Spotify AB', path: 'C:\\Users\\User\\AppData\\Roaming\\Spotify\\Spotify.exe', type: '注册表启动项', impact: '高', bootDelaySeconds: 2.2, isEnabled: true),
      StartupItem(id: 's4', name: 'Docker Desktop Engine Service', publisher: 'Docker Inc.', path: 'C:\\Program Files\\Docker\\Docker\\com.docker.service', type: 'Windows 服务', impact: '高', bootDelaySeconds: 4.1, isEnabled: false),
      StartupItem(id: 's5', name: 'NVIDIA Display Container', publisher: 'NVIDIA Corporation', path: 'C:\\Program Files\\NVIDIA Corporation\\Display\\nvtray.exe', type: 'Windows 服务', impact: '低', bootDelaySeconds: 0.4, isEnabled: true),
      StartupItem(id: 's6', name: 'Windows Defender 定时快速巡检', publisher: 'Microsoft Corporation', path: 'Microsoft\\Windows\\Windows Defender\\Scan', type: '计划任务', impact: '低', bootDelaySeconds: 0.5, isEnabled: true),
    ];

    _networkApps = [
      NetworkAppUsage(appName: 'Google Chrome (浏览器)', icon: 'chrome', downloadMB: 4850.2, uploadMB: 342.0, currentSpeedMBs: 2.45),
      NetworkAppUsage(appName: 'Visual Studio Code', icon: 'vscode', downloadMB: 840.5, uploadMB: 120.4, currentSpeedMBs: 0.28),
      NetworkAppUsage(appName: 'Steam 游戏更新服务', icon: 'steam', downloadMB: 12400.0, uploadMB: 65.0, currentSpeedMBs: 0.0),
      NetworkAppUsage(appName: 'Windows Update 服务', icon: 'windows', downloadMB: 2150.0, uploadMB: 45.0, currentSpeedMBs: 0.85),
      NetworkAppUsage(appName: 'SysMaster-Pro 云端特征库', icon: 'shield', downloadMB: 14.5, uploadMB: 2.1, currentSpeedMBs: 0.02),
    ];

    _connections = [
      NetworkConnection(protocol: 'TCP', localAddress: '192.168.1.108:54210', remoteAddress: '142.250.207.46:443 (Google)', state: 'ESTABLISHED', processName: 'chrome.exe', pid: 10420),
      NetworkConnection(protocol: 'TCP', localAddress: '192.168.1.108:56312', remoteAddress: '20.198.118.224:443 (Microsoft)', state: 'ESTABLISHED', processName: 'Teams.exe', pid: 4120),
      NetworkConnection(protocol: 'TCP', localAddress: '0.0.0.0:3000', remoteAddress: '0.0.0.0:*', state: 'LISTENING', processName: 'SysMaster.exe', pid: 1024),
      NetworkConnection(protocol: 'TCP', localAddress: '192.168.1.108:58922', remoteAddress: '162.159.130.233:443 (Cloudflare)', state: 'ESTABLISHED', processName: 'Code.exe', pid: 8422),
      NetworkConnection(protocol: 'UDP', localAddress: '0.0.0.0:5353', remoteAddress: '*:*', state: 'LISTENING', processName: 'svchost.exe', pid: 1420),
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
      MaintenanceTask(id: 't1', name: '每周 C 盘静默垃圾深度清理', schedule: '每周日 03:00 (空闲时)', lastRun: '2026-09-28 03:00', target: '系统临时文件、回收站、更新备份', isEnabled: true, action: MaintenanceAction.junkCleanup),
      MaintenanceTask(id: 't2', name: '每日内存碎片整理与待机释放', schedule: '每日 12:30 与 18:30', lastRun: '今日 12:30', target: '未激活应用物理内存工作集', isEnabled: true, action: MaintenanceAction.memoryTrim),
      MaintenanceTask(id: 't3', name: '开机自启项异常注入巡检', schedule: '每次 Windows 启动时', lastRun: '今日 08:15', target: '注册表 Run 键值与启动文件夹校验', isEnabled: true, action: MaintenanceAction.startupInspection),
      MaintenanceTask(id: 't4', name: '系统操作日志自动归档清理', schedule: '每月 1 日', lastRun: '2026-10-01 00:00', target: '超过 30 天的历史日志流水', isEnabled: false, action: MaintenanceAction.logArchive),
    ];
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
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        contentPadding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                autofocus: true,
                decoration: InputDecoration(
                  hintText: '输入指令快速执行 (如: 清理, 体检, 加速, 测速)...',
                  prefixIcon: const Icon(Icons.search, size: 18),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                onSubmitted: (val) {
                  Navigator.pop(ctx);
                  if (val.contains('体检') || val.contains('优化')) {
                    _quickOptimize();
                  } else if (val.contains('清理') || val.contains('瘦身')) {
                    setState(() => _selectedIndex = 1);
                  } else if (val.contains('进程') || val.contains('杀')) {
                    setState(() => _selectedIndex = 2);
                  } else if (val.contains('开机') || val.contains('自启')) {
                    setState(() => _selectedIndex = 3);
                  } else if (val.contains('网络') || val.contains('测速')) {
                    setState(() => _selectedIndex = 4);
                  }
                },
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ActionChip(
                    avatar: const Icon(Icons.bolt, size: 14, color: AppTheme.warningAmber),
                    label: const Text('一键系统体检'),
                    onPressed: () {
                      Navigator.pop(ctx);
                      _quickOptimize();
                    },
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.cleaning_services, size: 14, color: AppTheme.accentCyan),
                    label: const Text('前往 C 盘清理'),
                    onPressed: () {
                      Navigator.pop(ctx);
                      setState(() => _selectedIndex = 1);
                    },
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.memory, size: 14, color: AppTheme.accentIndigo),
                    label: const Text('立即整理内存'),
                    onPressed: () {
                      Navigator.pop(ctx);
                      _handleTrimMemory();
                    },
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.network_check, size: 14, color: AppTheme.successGreen),
                    label: const Text('网络延迟测速'),
                    onPressed: () {
                      Navigator.pop(ctx);
                      setState(() => _selectedIndex = 4);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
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
            const Text('1. 正在深度整理待机列表物理内存...', style: TextStyle(fontSize: 12, color: Colors.grey)),
            const Text('2. 正在清除临时文件与浏览器缓存...', style: TextStyle(fontSize: 12, color: Colors.grey)),
            const Text('3. 正在微调 CPU 线程与服务调度优先级...', style: TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      ),
    );

    Future.delayed(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      Navigator.pop(context);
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
    setState(() {
      double cleanedMB = 0.0;
      for (var cat in _cleanCategories) {
        if (selectedIds.contains(cat.id)) {
          cat.isCleaned = true;
          cleanedMB += cat.sizeMB;
        }
      }
      _cumulativeDiskCleanedGB += (cleanedMB / 1024.0);
      _addLog(LogLevel.success, '磁盘清理', '完成选中垃圾清理，共计释放 ${(cleanedMB / 1024.0).toStringAsFixed(2)} GB 空间');
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('垃圾清理成功！已安全释放 C 盘空间。')),
    );
  }

  void _handleDeleteLargeFiles(List<String> paths) {
    setState(() {
      double deletedGB = 0.0;
      _largeFiles.removeWhere((file) {
        if (paths.contains(file.path)) {
          deletedGB += file.sizeGB;
          return true;
        }
        return false;
      });
      _cumulativeDiskCleanedGB += deletedGB;
      _addLog(LogLevel.warning, '大文件清理', '已清理 ${paths.length} 个超大文件，释放 ${deletedGB.toStringAsFixed(2)} GB 磁盘空间');
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('已成功删除 ${paths.length} 个超大文件！')),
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

  /// 手动触发内存整理（T-16：真实调用 kernel32!EmptyWorkingSet 回收工作集）。
  ///
  /// 失败时**不修改**任何内存指标与累计值，仅按 warning 记录原因并提示用户，
  /// 避免把失败伪装成"释放了 2.4 GB"。
  Future<void> _handleTrimMemory() async {
    final MemoryTrimResult result = await MemoryTrimService.trim();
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
              : '上次空闲触发: ${_formatIdleStamp(_lastIdleTriggerAt!)}',
          onIdleTriggerChanged: _handleIdleTriggerChanged,
          onToggle: (id, val) {
            setState(() {
              _tasks.firstWhere((t) => t.id == id).isEnabled = val;
              _addLog(LogLevel.info, '计划任务', '${val ? "激活" : "暂停"} 定时维护任务');
            });
          },
          onAddTask: (newTask) {
            setState(() {
              _tasks.add(newTask);
              _addLog(LogLevel.success, '计划任务', '添加新自动化维护计划: ${newTask.name}');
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
            Container(
              height: 44.0,
              padding: const EdgeInsets.symmetric(horizontal: 14.0),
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
                    padding: const EdgeInsets.all(5.0),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue,
                      borderRadius: BorderRadius.circular(6.0),
                    ),
                    child: const Icon(Icons.shield, size: 14.0, color: Colors.white),
                  ),
                  const SizedBox(width: 10.0),
                  const Text(
                    'SysMaster',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.0, letterSpacing: -0.2),
                  ),
                  const Text(
                    ' Pro',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.0, color: AppTheme.primaryLight),
                  ),
                  const SizedBox(width: 8.0),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(4.0),
                    ),
                    child: const Text('v1.8.153', style: TextStyle(fontSize: 10.0, fontFamily: 'monospace')),
                  ),
                  const SizedBox(width: 14.0),

                  // 全局命令搜索栏 (Command Palette)
                  InkWell(
                    onTap: _openCommandPalette,
                    borderRadius: BorderRadius.circular(6.0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.04),
                        borderRadius: BorderRadius.circular(6.0),
                        border: Border.all(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.search, size: 13.0, color: Colors.grey),
                          const SizedBox(width: 6.0),
                          Text(
                            '快捷搜索 (Ctrl+K)...',
                            style: TextStyle(fontSize: 11.0, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const Spacer(),

                  // 界面模式切换按钮 (简单版 / 专家版)
                  InkWell(
                    onTap: () {
                      final next = widget.uiMode == UiMode.simple ? UiMode.expert : UiMode.simple;
                      widget.onUiModeChanged(next);
                    },
                    borderRadius: BorderRadius.circular(6.0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                      decoration: BoxDecoration(
                        color: isExpert ? AppTheme.primaryBlue.withValues(alpha: 0.15) : (isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.04)),
                        borderRadius: BorderRadius.circular(6.0),
                        border: Border.all(color: isExpert ? AppTheme.primaryLight.withValues(alpha: 0.4) : Colors.transparent),
                      ),
                      child: Row(
                        children: [
                          Icon(isExpert ? Icons.precision_manufacturing : Icons.speed, size: 14.0, color: isExpert ? AppTheme.primaryLight : null),
                          const SizedBox(width: 6.0),
                          Text(
                            isExpert ? '专家模式 (全功能)' : '极简模式 (核心)',
                            style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.w600, color: isExpert ? AppTheme.primaryLight : null),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8.0),

                  // 主题切换按钮
                  IconButton(
                    icon: Icon(
                      widget.themeMode == AppThemeMode.dark ? Icons.dark_mode : (widget.themeMode == AppThemeMode.light ? Icons.light_mode : Icons.contrast),
                      size: 16.0,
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
                    icon: const Icon(Icons.bolt, size: 16.0, color: AppTheme.warningAmber),
                    tooltip: '一键系统体检 (Ctrl+Shift+O)',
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
                    width: 210.0,
                    decoration: BoxDecoration(
                      color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
                      border: Border(
                        right: BorderSide(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
                      ),
                    ),
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 8.0),
                      itemCount: navItems.length,
                      itemBuilder: (context, index) {
                        final item = navItems[index];
                        if (!isExpert && item.mode == UiMode.expert) {
                          return const SizedBox.shrink();
                        }

                        final isSelected = _selectedIndex == index;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 4.0),
                          child: Material(
                            color: isSelected ? AppTheme.primaryBlue.withValues(alpha: 0.15) : Colors.transparent,
                            borderRadius: BorderRadius.circular(8.0),
                            child: InkWell(
                              onTap: () => setState(() => _selectedIndex = index),
                              borderRadius: BorderRadius.circular(8.0),
                              focusColor: AppTheme.primaryBlue.withValues(alpha: 0.2),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8.0),
                                  border: isSelected ? Border.all(color: AppTheme.primaryLight.withValues(alpha: 0.4), width: 1.0) : null,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      item.icon,
                                      size: 18.0,
                                      color: isSelected ? AppTheme.primaryLight : (isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
                                    ),
                                    const SizedBox(width: 10.0),
                                    Expanded(
                                      child: Text(
                                        item.label,
                                        style: TextStyle(
                                          fontSize: 13.0,
                                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                          color: isSelected ? (isDark ? Colors.white : AppTheme.primaryBlue) : null,
                                        ),
                                      ),
                                    ),
                                    if (item.mode == UiMode.expert)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 1.0),
                                        decoration: BoxDecoration(
                                          color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.04),
                                          borderRadius: BorderRadius.circular(4.0),
                                        ),
                                        child: const Text('PRO', style: TextStyle(fontSize: 9.0, fontWeight: FontWeight.bold, color: AppTheme.accentIndigo)),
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
      ),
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
