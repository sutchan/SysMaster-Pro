// lib/ui/nav_items.dart v1.8.154
// 主导航项定义（单一来源），供 AppSidebar 与 Shell 的路由切换共用。

import 'package:flutter/material.dart';
import '../models/app_prefs.dart';

class NavItem {
  final IconData icon;
  final String label;
  final UiMode mode;

  const NavItem({required this.icon, required this.label, required this.mode});
}

List<NavItem> buildNavItems() => [
  NavItem(icon: Icons.dashboard, label: '系统概览', mode: UiMode.simple),
  NavItem(icon: Icons.cleaning_services, label: 'C 盘瘦身与清理', mode: UiMode.simple),
  NavItem(icon: Icons.apps, label: '进程管理', mode: UiMode.expert),
  NavItem(icon: Icons.rocket_launch, label: '启动项管理', mode: UiMode.simple),
  NavItem(icon: Icons.wifi, label: '网络监控', mode: UiMode.expert),
  NavItem(icon: Icons.tune, label: '系统深度优化', mode: UiMode.simple),
  NavItem(icon: Icons.history_edu, label: '审计日志', mode: UiMode.expert),
  NavItem(icon: Icons.schedule, label: '定时维护任务', mode: UiMode.expert),
  NavItem(icon: Icons.settings, label: '系统设置', mode: UiMode.simple),
  NavItem(icon: Icons.info_outline, label: '关于与架构', mode: UiMode.simple),
];
