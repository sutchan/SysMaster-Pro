// MainScreen：应用主壳（导航 + IndexedStack 保活页面容器）。
// 从 main.dart 按职责拆出（part 同库，见仓库拆分惯例），无独立导入。
import 'package:sysmaster_pro/models/app_settings.dart';

part of 'main.dart';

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
