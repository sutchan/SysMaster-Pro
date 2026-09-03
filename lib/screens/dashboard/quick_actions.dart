// lib/screens/dashboard/quick_actions.dart
// 仪表盘快捷操作：一键优化 / 内存优化 / 磁盘清理 / 系统信息。
// 每个操作直接导航到对应功能页（符合 dashboard spec「导航入口」定义），
// 不再以占位 toast 代替。为兼容无导航上下文（如独立 widget 测试），
// onNavigate 为空时降级为提示 toast。
import 'package:flutter/material.dart';

import 'package:sysmaster_pro/l10n/app_localizations.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

class DashboardQuickActions extends StatelessWidget {
  final void Function(String route)? onNavigate;

  const DashboardQuickActions({super.key, this.onNavigate});

  static final _actions = [
    _QuickAction(
      icon: Icons.flash_on,
      route: '/system-optimization',
      label: (loc) => loc.oneClickOptimize,
    ),
    _QuickAction(
      icon: Icons.memory,
      route: '/memory-optimizer',
      label: (loc) => loc.memoryOptimizer,
    ),
    _QuickAction(
      icon: Icons.cleaning_services,
      route: '/c-drive-cleaner',
      label: (loc) => loc.cDriveCleaner,
    ),
    _QuickAction(
      icon: Icons.health_and_safety,
      route: '/system-info',
      label: (loc) => loc.systemInfo,
    ),
  ];

  void _handle(BuildContext context, _QuickAction action) {
    final navigate = onNavigate;
    if (navigate != null) {
      navigate(action.route);
    } else {
      // 降级路径（独立 widget 测试、无导航上下文时使用）
      final loc = AppLocalizations.of(context);
      final label = loc != null ? action.label(loc) : action.route;
      SysToast.show(context, label, type: SysToastType.info);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 3.2,
      ),
      itemCount: _actions.length,
      itemBuilder: (context, index) {
        final action = _actions[index];
        return SysCard(
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _handle(context, action),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(action.icon, color: theme.colorScheme.primary),
                  const SizedBox(width: 12),
                  Text(action.label(loc), style: theme.textTheme.titleMedium),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _QuickAction {
  final IconData icon;
  final String route;
  final String Function(AppLocalizations) label;
  const _QuickAction({
    required this.icon,
    required this.route,
    required this.label,
  });
}
