import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sysmaster_pro/providers/performance_monitor_provider.dart';
import 'package:sysmaster_pro/screens/dashboard/chart_grid.dart';
import 'package:sysmaster_pro/screens/dashboard/dashboard_score_card.dart';
import 'package:sysmaster_pro/screens/dashboard/dashboard_suggestions.dart';
import 'package:sysmaster_pro/screens/dashboard/health_card.dart';
import 'package:sysmaster_pro/screens/dashboard/metric_grid.dart';
import 'package:sysmaster_pro/screens/dashboard/quick_actions.dart';
import 'package:sysmaster_pro/screens/dashboard/section_title.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

class DashboardScreen extends StatefulWidget {
  // 导航回调：由 MainScreen 注入，用于快捷操作直接跳转到对应功能页。
  // 为保持 const 构造与多处 const DashboardScreen() 调用兼容，设为可选。
  final void Function(String route)? onNavigate;

  const DashboardScreen({super.key, this.onNavigate});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    // 进入仪表盘即启动性能监控以获取真实数据（守卫：非 Windows 环境忽略异常）
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ensureMonitoring();
    });
  }

  Future<void> _ensureMonitoring() async {
    final pm = Provider.of<PerformanceMonitorProvider>(context, listen: false);
    if (!pm.isMonitoring) {
      await pm.startMonitoring(interval: 2000).catchError((_) {
        /* 忽略非 Windows 环境错误 */
      });
    }
  }

  Future<void> _onRefresh() async {
    final pm = Provider.of<PerformanceMonitorProvider>(context, listen: false);
    await pm.stopMonitoring();
    await pm.startMonitoring(interval: 2000).catchError((_) {});
    if (mounted) {
      SysToast.show(context, '已重新启动实时数据刷新', type: SysToastType.success);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pm = Provider.of<PerformanceMonitorProvider>(context);

    return Scaffold(
      key: const Key('screen-dashboard'),
      appBar: AppBar(
        title: const Text('仪表盘'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: '刷新',
            onPressed: _onRefresh,
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: '设置',
            onPressed: () {
              if (widget.onNavigate != null) {
                widget.onNavigate!('/settings');
              } else {
                SysToast.show(context, '设置可在左侧导航栏打开', type: SysToastType.info);
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 综合健康评分（首屏核心概览）
            DashboardScoreCard(
              pm: pm,
              onOptimize: () => widget.onNavigate?.call('/system-optimization'),
            ),
            const SizedBox(height: 24),
            const DashboardSectionTitle('系统概览'),
            const SizedBox(height: 16),
            DashboardMetricGrid(pm: pm),
            const SizedBox(height: 24),
            const DashboardSectionTitle('快捷操作'),
            const SizedBox(height: 16),
            DashboardQuickActions(onNavigate: widget.onNavigate),
            const SizedBox(height: 24),
            // 系统建议（待优化提醒）
            DashboardSuggestions(pm: pm, onNavigate: widget.onNavigate),
            const SizedBox(height: 24),
            const DashboardSectionTitle('性能趋势'),
            const SizedBox(height: 16),
            DashboardChartGrid(pm: pm),
            const SizedBox(height: 24),
            const DashboardSectionTitle('系统健康'),
            const SizedBox(height: 16),
            DashboardHealthCard(pm: pm),
          ],
        ),
      ),
    );
  }
}
