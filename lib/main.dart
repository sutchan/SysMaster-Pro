import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:sysmaster_pro/l10n/app_localizations.dart';
import 'package:sysmaster_pro/models/navigation_item.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/providers/performance_monitor_provider.dart';
import 'package:sysmaster_pro/providers/performance_optimizer_provider.dart';
import 'package:sysmaster_pro/providers/c_drive_cleaner_provider.dart';
import 'package:sysmaster_pro/providers/process_manager_provider.dart';
import 'package:sysmaster_pro/providers/settings_provider.dart';
import 'package:sysmaster_pro/providers/startup_manager_provider.dart';
import 'package:sysmaster_pro/screens/about_screen.dart';
import 'package:sysmaster_pro/screens/cleanup_history_screen.dart';
import 'package:sysmaster_pro/screens/c_drive_cleaner_screen.dart';
import 'package:sysmaster_pro/screens/component_showcase_screen.dart';
import 'package:sysmaster_pro/screens/dashboard/dashboard_screen.dart';
import 'package:sysmaster_pro/screens/disk_management_screen.dart';
import 'package:sysmaster_pro/screens/log_viewer_screen.dart';
import 'package:sysmaster_pro/screens/maintenance_task_screen.dart';
import 'package:sysmaster_pro/screens/memory_optimizer_screen.dart';
import 'package:sysmaster_pro/screens/network_monitor_screen.dart';
import 'package:sysmaster_pro/screens/performance_monitor_screen.dart';
import 'package:sysmaster_pro/screens/performance_optimizer_screen.dart';
import 'package:sysmaster_pro/screens/process_manager_screen.dart';
import 'package:sysmaster_pro/screens/scheduled_task_screen.dart';
import 'package:sysmaster_pro/screens/settings_screen.dart';
import 'package:sysmaster_pro/screens/startup_manager_screen.dart';
import 'package:sysmaster_pro/screens/system_info_screen.dart';
import 'package:sysmaster_pro/screens/system_optimization_screen.dart';
import 'package:sysmaster_pro/services/system/performance_optimization_service.dart';
import 'package:sysmaster_pro/services/system/window_state_service.dart';
import 'package:sysmaster_pro/utils/error_message_sanitizer.dart';
import 'package:sysmaster_pro/utils/theme_utils.dart';
import 'package:sysmaster_pro/widgets/main_layout.dart';
import 'package:window_manager/window_manager.dart';

// 全局错误捕获（代码审查 §12）：框架错误与孤立 async 错误统一脱敏后写入日志，
// 并提供 release 模式下的友好错误界面，避免红屏暴露内部信息。
void _installErrorHandlers() {
  FlutterError.onError = (details) {
    // 框架层（build/layout/paint）错误
    LogManager().logError(
      ErrorMessageSanitizer.sanitize(details.exceptionAsString()),
      'FlutterError',
    );
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    // 未被 Flutter 捕获的孤立 async 错误
    LogManager().logError(
      ErrorMessageSanitizer.sanitize(error.toString()),
      'PlatformDispatcher',
      stack,
    );
    return true;
  };
}

// 窗口管理器初始化：恢复上次保存的窗口位置/尺寸/最大化状态。
// 任何失败都不能阻塞应用启动（回退到原生默认窗口参数，原生模板
// 首帧后自行 Show 窗口，因此插件初始化失败时窗口仍正常显示）。
Future<void> _initWindow() async {
  try {
    await windowManager.ensureInitialized();
    final state = await WindowStateService().loadWindowState();
    const nativeDefaults = Size(1280, 720);
    final options = WindowOptions(
      title: 'SysMaster-Pro',
      size: state == null ? nativeDefaults : null,
      minimumSize: const Size(
        WindowStateData.minWidth,
        WindowStateData.minHeight,
      ),
    );
    // 官方用法：不 await，回调在窗口就绪时触发后再显示，
    // 避免默认尺寸窗口在启动瞬间闪现后跳位
    windowManager.waitUntilReadyToShow(options, () async {
      try {
        if (state != null) {
          await windowManager.setBounds(
            Rect.fromLTWH(state.x, state.y, state.width, state.height),
          );
          if (state.isMaximized) await windowManager.maximize();
        }
        await windowManager.show();
        await windowManager.focus();
      } on Object catch (e) {
        await LogManager().logError('恢复窗口状态失败: $e', 'MainApp');
        await windowManager.show();
      }
    });
    // 拦截系统关闭事件，先持久化窗口状态再销毁窗口
    await windowManager.setPreventClose(true);
    windowManager.addListener(_AppWindowListener());
  } on Object catch (e) {
    await LogManager().logError('窗口管理初始化失败: $e', 'MainApp');
  }
}

/// 窗口事件监听器：移动/缩放/最大化切换时防抖保存，关闭时立即保存后销毁。
class _AppWindowListener with WindowListener {
  // 防抖定时器：拖动/缩放事件密集，延迟合并为一次磁盘写入
  Timer? _debounce;
  bool _closing = false;

  // 停顿 800ms 后保存一次最终状态
  void _scheduleSave() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 800), _saveState);
  }

  @override
  void onWindowMove() => _scheduleSave();

  @override
  void onWindowResize() => _scheduleSave();

  @override
  void onWindowMaximize() => _scheduleSave();

  @override
  void onWindowUnmaximize() => _scheduleSave();

  @override
  Future<void> onWindowClose() async {
    if (_closing) return;
    _closing = true;
    _debounce?.cancel();
    await windowManager.hide();
    await _saveState();
    await windowManager.destroy();
  }

  // 读取当前窗口边界并持久化；最大化时保留正常态边界，
  // 以便下次还原（取消最大化）时回到正确布局
  Future<void> _saveState() async {
    try {
      // 最小化时 Windows 返回图标化边界（约 -32000），保存会导致下次启动窗口跑出屏幕
      if (await windowManager.isMinimized()) return;
      final WindowStateData next;
      if (await windowManager.isMaximized()) {
        final previous = await WindowStateService().loadWindowState();
        next =
            (previous ??
                    const WindowStateData(
                      x: 10,
                      y: 10,
                      width: 1280,
                      height: 720,
                    ))
                .withMaximized(true);
      } else {
        final bounds = await windowManager.getBounds();
        next = WindowStateData(
          x: bounds.left,
          y: bounds.top,
          width: bounds.width,
          height: bounds.height,
        );
      }
      await WindowStateService().saveWindowState(next);
    } on Object catch (e) {
      await LogManager().logError('保存窗口状态失败: $e', 'MainApp');
    }
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _installErrorHandlers();
  final logManager = LogManager();
  await logManager.initialize();
  await logManager.logInfo('SysMaster-Pro application started', 'MainApp');

  // 初始化窗口管理器（恢复窗口位置/尺寸），优先于耗时预热以保证窗口尽快显示
  await _initWindow();

  // 预热性能优化服务单例（无需持有引用，单例自身管理生命周期）。
  // 启动期的系统命令执行可能因权限/环境异常失败，必须隔离异常，
  // 否则未捕获的异常会直接终止进程导致应用闪退（无法进入 UI）。
  try {
    await PerformanceOptimizationService().initialize();
  } on Object catch (e) {
    await logManager.logError('性能优化服务预热失败（不影响应用启动）: $e', 'MainApp');
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    // release 模式用友好错误界面替换默认红屏（§12），详细错误已脱敏入日志
    ErrorWidget.builder = (details) {
      if (kDebugMode) return Center(child: Text(details.exceptionAsString()));
      return const Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text('发生未知错误，应用已记录该问题。请重启后重试。', textAlign: TextAlign.center),
          ),
        ),
      );
    };
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => StartupManagerProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => PerformanceMonitorProvider()),
        ChangeNotifierProvider(create: (_) => PerformanceOptimizerProvider()),
        ChangeNotifierProvider(create: (_) => ProcessManagerProvider()),
        ChangeNotifierProvider(create: (_) => CDriveCleanerProvider()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, child) {
          final themeMode = settingsProvider.settings.themeMode;
          ThemeMode appThemeMode;
          switch (themeMode) {
            case 'light':
              appThemeMode = ThemeMode.light;
              break;
            case 'dark':
              appThemeMode = ThemeMode.dark;
              break;
            case 'system':
            default:
              appThemeMode = ThemeMode.system;
              break;
          }
          final language = settingsProvider.settings.language;
          final locale = language.isEmpty
              ? const Locale('zh')
              : Locale(language);
          return MaterialApp(
            title: 'SysMaster-Pro',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.getThemeData(AppThemeMode.light),
            darkTheme: AppTheme.getThemeData(AppThemeMode.dark),
            themeMode: appThemeMode,
            locale: locale,
            // gen-l10n：使用生成的 AppLocalizations.delegate（手写版同样暴露该静态成员，故本改写在运行 flutter gen-l10n 前后均可编译）
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: const MainScreen(),
          );
        },
      ),
    );
  }
}

// 在过滤后的导航项中查找「仪表盘」索引，找不到返回 -1
int _findDashboardIndex(List<NavigationItem> items) =>
    items.indexWhere((item) => item.route == '/dashboard');

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  // 已访问过的路由集合：懒加载 + 保活。页面首次被访问时才构建，
  // 之后常驻 IndexedStack 元素树（切页不再销毁 State，滚动位置/表单/
  // 已加载数据得以保留）；未访问的路由用零尺寸占位，避免启动时
  // 18 个页面同时初始化（系统命令、定时器雪崩）。
  final Set<String> _visitedRoutes = {'/dashboard'};

  // 使用类级别的 LogManager 引用（SEC-008）
  late final LogManager _logManager;

  @override
  void initState() {
    super.initState();
    // 在类级别初始化 LogManager（SEC-008）
    _logManager = LogManager();
    _initializeApp();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 界面模式切换时，若当前选中项被隐藏（专家版专属）或越界，回退到仪表盘。
    // Provider.of 建立依赖（listen:true），设置变更时此方法会重新触发。
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final filtered = settingsProvider.settings.filteredNavigationItems();
    int targetIndex = _selectedIndex;
    if (_selectedIndex < 0 || _selectedIndex >= filtered.length) {
      // 越界：说明简单版下隐藏了当前专家版专属页
      targetIndex = _findDashboardIndex(filtered);
      if (targetIndex < 0) targetIndex = 0;
    } else {
      // 索引在范围内，但当前路由可能已因过滤顺序变化而不再是同一项
      final currentRoute = filtered[_selectedIndex].route;
      final sameRouteIndex = filtered.indexWhere(
        (item) => item.route == currentRoute,
      );
      if (sameRouteIndex != _selectedIndex) {
        targetIndex = _findDashboardIndex(filtered);
        if (targetIndex < 0) targetIndex = 0;
      }
    }
    if (targetIndex != _selectedIndex) {
      _selectedIndex = targetIndex;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    }
  }

  Future<void> _initializeApp() async {
    try {
      await _logManager.logInfo('Main screen initialized', 'MainScreen');
    } on Object catch (_, st) {
      await _logManager.logError(
        'Main screen initialization failed',
        'MainScreen',
        st,
      );
    }
  }

  void _onItemSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // 按路由跳转到对应功能页（仪表盘快捷操作复用此回调）
  void _navigateByRoute(String route) {
    final items = Provider.of<SettingsProvider>(
      context,
      listen: false,
    ).settings.filteredNavigationItems();
    final index = items.indexWhere((item) => item.route == route);
    if (index != -1) _onItemSelected(index);
  }

  @override
  void dispose() {
    // 不在组件级别 dispose LogManager，保持单例生命周期
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settingsProvider = Provider.of<SettingsProvider>(context);
    // 按界面模式过滤导航项（简单版仅核心功能，专家版全部）
    final navigationItems = settingsProvider.settings.filteredNavigationItems();

    // 越界保护：简单版过滤或顺序变化时回退到仪表盘（didChangeDependencies
    // 已做同类修正，此处兜底保证 IndexedStack 的 index 始终合法）
    var index = _selectedIndex;
    if (index < 0 || index >= navigationItems.length) {
      index = _findDashboardIndex(navigationItems);
      if (index < 0) index = 0;
    }

    // 标记当前页为已访问（幂等）：本次构建即生成真实页面，随后续访问保活。
    _visitedRoutes.add(navigationItems[index].route);

    // 已访问路由构建真实页面（KeyedSubtree 以路由为键：简单/专家模式切换
    // 导致列表重排时，已建页面的 State 可随元素复用而非重建）；
    // 未访问路由以零尺寸占位，不触发 initState 与数据加载。
    final screens = <Widget>[
      for (final item in navigationItems)
        KeyedSubtree(
          key: ValueKey('stack-${item.route}'),
          child: _visitedRoutes.contains(item.route)
              ? _screenForRoute(item.route)
              : const SizedBox.shrink(),
        ),
    ];

    return MainLayout(
      selectedIndex: index,
      onItemSelected: _onItemSelected,
      child: IndexedStack(index: index, children: screens),
    );
  }

  // 路由 → 页面组件映射。页面仅在路由首次访问时构建一次，
  // 之后由 IndexedStack 保活，切页不再重建 State。
  Widget _screenForRoute(String route) {
    switch (route) {
      case '/dashboard':
        return DashboardScreen(onNavigate: _navigateByRoute);
      case '/system-info':
        return const SystemInfoScreen();
      case '/component-showcase':
        return const ComponentShowcaseScreen();
      case '/performance-monitor':
        return const PerformanceMonitorScreen();
      case '/memory-optimizer':
        return const MemoryOptimizerScreen();
      case '/disk-management':
        return const DiskManagementScreen();
      case '/process-manager':
        return const ProcessManagerScreen();
      case '/network-monitor':
        return const NetworkMonitorScreen();
      case '/startup-manager':
        return const StartupManagerScreen();
      case '/system-optimization':
        return const SystemOptimizationScreen();
      case '/performance-optimizer':
        return const PerformanceOptimizerScreen();
      case '/cleanup-history':
        return const CleanupHistoryScreen();
      case '/scheduled-task':
        return const ScheduledTaskScreen();
      case '/maintenance-task':
        return const MaintenanceTaskScreen();
      case '/c-drive-cleaner':
        return const CDriveCleanerScreen();
      case '/log-viewer':
        return const LogViewerScreen();
      case '/settings':
        return const SettingsScreen();
      case '/about':
        return const AboutScreen();
      default:
        return DashboardScreen(onNavigate: _navigateByRoute);
    }
  }
}
