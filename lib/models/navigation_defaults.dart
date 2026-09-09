// 导航默认项与分组配置（从 app_settings.dart 抽离）。
import 'package:sysmaster_pro/models/navigation_item.dart';

/// 简单版界面模式下仅展示的核心导航路由（专家版显示全部）。
const Set<String> kCoreRoutesInSimpleMode = {
  '/dashboard',
  '/memory-optimizer',
  '/disk-management',
  '/system-optimization',
  '/performance-optimizer',
  '/process-manager',
  '/startup-manager',
  '/settings',
};

/// 分组展示名（与原型侧栏分组文案一致），用于侧栏分组标题。
const Map<String, String> kNavigationGroupLabels = {
  'monitoring': '监控中心',
  'tools': '系统工具',
  'settings': '日志与设置',
  'other': '其他',
};

/// 构建默认导航项列表。
///
/// 分组与原型 prototype.html 侧栏一致：监控中心 / 系统工具 / 日志与设置。
/// 标题命名同步原型中文文案（磁盘分析、内存清理、系统清理、启动项、日志管理、应用设置）。
List<NavigationItem> buildDefaultNavigationItems() {
  return [
    // —— 监控中心 ——
    NavigationItem(
      id: 'dashboard',
      title: '仪表盘',
      icon: 'dashboard',
      route: '/dashboard',
      visible: true,
      order: 0,
      group: 'monitoring',
    ),
    NavigationItem(
      id: 'system_info',
      title: '系统信息',
      icon: 'info',
      route: '/system-info',
      visible: true,
      order: 1,
      group: 'monitoring',
    ),
    NavigationItem(
      id: 'performance_monitor',
      title: '性能监控',
      icon: 'monitoring',
      route: '/performance-monitor',
      visible: true,
      order: 2,
      group: 'monitoring',
    ),
    NavigationItem(
      id: 'memory_optimizer',
      title: '内存清理',
      icon: 'memory',
      route: '/memory-optimizer',
      visible: true,
      order: 3,
      group: 'monitoring',
    ),
    NavigationItem(
      id: 'disk_management',
      title: '磁盘分析',
      icon: 'disk',
      route: '/disk-management',
      visible: true,
      order: 4,
      group: 'monitoring',
    ),
    NavigationItem(
      id: 'c_drive_cleaner',
      title: '系统清理',
      icon: 'cleaning_services',
      route: '/c-drive-cleaner',
      visible: true,
      order: 5,
      group: 'monitoring',
    ),
    NavigationItem(
      id: 'system_optimization',
      title: '系统优化',
      icon: 'system',
      route: '/system-optimization',
      visible: true,
      order: 6,
      group: 'monitoring',
    ),
    NavigationItem(
      id: 'performance_optimizer',
      title: '性能优化',
      icon: 'performance',
      route: '/performance-optimizer',
      visible: true,
      order: 7,
      group: 'monitoring',
    ),
    // —— 系统工具 ——
    NavigationItem(
      id: 'process_manager',
      title: '进程管理',
      icon: 'process',
      route: '/process-manager',
      visible: true,
      order: 0,
      group: 'tools',
    ),
    NavigationItem(
      id: 'startup_manager',
      title: '启动项',
      icon: 'startup',
      route: '/startup-manager',
      visible: true,
      order: 1,
      group: 'tools',
    ),
    NavigationItem(
      id: 'network_monitor',
      title: '网络监控',
      icon: 'network',
      route: '/network-monitor',
      visible: true,
      order: 2,
      group: 'tools',
    ),
    NavigationItem(
      id: 'cleanup_history',
      title: '清理历史',
      icon: 'history',
      route: '/cleanup-history',
      visible: true,
      order: 3,
      group: 'tools',
    ),
    NavigationItem(
      id: 'scheduled_task',
      title: '计划任务',
      icon: 'calendar',
      route: '/scheduled-task',
      visible: true,
      order: 4,
      group: 'tools',
    ),
    NavigationItem(
      id: 'maintenance_task',
      title: '维护任务',
      icon: 'wrench',
      route: '/maintenance-task',
      visible: true,
      order: 5,
      group: 'tools',
    ),
    // —— 日志与设置 ——
    NavigationItem(
      id: 'log_viewer',
      title: '日志管理',
      icon: 'log',
      route: '/log-viewer',
      visible: true,
      order: 0,
      group: 'settings',
    ),
    NavigationItem(
      id: 'settings',
      title: '应用设置',
      icon: 'settings',
      route: '/settings',
      visible: true,
      order: 1,
      group: 'settings',
    ),
    NavigationItem(
      id: 'about',
      title: '关于',
      icon: 'about',
      route: '/about',
      visible: false,
      order: 2,
      group: 'settings',
    ),
    // —— 其他 ——
    NavigationItem(
      id: 'component_showcase',
      title: '组件库',
      icon: 'widgets',
      route: '/component-showcase',
      visible: true,
      order: 0,
      group: 'other',
    ),
  ];
}