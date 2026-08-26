// lib/screens/dashboard_screen.dart v1.8.50 (shadcn/ui 参考实现)
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sysmaster_pro/providers/performance_monitor_provider.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';
import 'package:sysmaster_pro/widgets/chart_widget.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    // 进入仪表盘即启动性能监控以获取真实数据（守卫：非 Windows 环境忽略异常）
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final pm = Provider.of<PerformanceMonitorProvider>(
        context,
        listen: false,
      );
      if (!pm.isMonitoring) {
        pm.startMonitoring(interval: 2000).catchError((_) {
          /* 忽略非 Windows 环境错误 */
        });
      }
    });
  }

  SysMetricStatus _metricStatus(double v) => v >= 85
      ? SysMetricStatus.danger
      : v >= 70
      ? SysMetricStatus.warning
      : SysMetricStatus.normal;

  SysBadgeVariant _healthBadge(double v) => v >= 85
      ? SysBadgeVariant.destructive
      : v >= 70
      ? SysBadgeVariant.warning
      : SysBadgeVariant.success;

  String _healthText(double v) => v >= 85
      ? 'Critical'
      : v >= 70
      ? 'Warning'
      : 'Good';

  @override
  Widget build(BuildContext context) {
    final pm = Provider.of<PerformanceMonitorProvider>(context);
    final cs = Theme.of(context).colorScheme;

    final cpu = pm.cpuData?.usage ?? 0;
    final mem = pm.memoryData?.usage ?? 0;
    final disk = pm.diskData?.utilization ?? 0;
    final netDown = pm.networkData?.downloadSpeed ?? 0;

    return Scaffold(
      key: const Key('screen-dashboard'),
      appBar: AppBar(
        title: const Text('SysMaster-Pro'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: '刷新',
            onPressed: () =>
                SysToast.show(context, '正在刷新实时数据…', type: SysToastType.info),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: '设置',
            onPressed: () =>
                SysToast.show(context, '设置可在左侧导航栏打开', type: SysToastType.info),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: LayoutBuilder(
          builder: (ctx, constraints) {
            final w = constraints.maxWidth;
            final metricCols = w >= 900
                ? 4
                : w >= 600
                ? 2
                : 1;
            final chartCols = w >= 700 ? 2 : 1;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle(context, '系统概览'),
                const SizedBox(height: 16),
                GridView.count(
                  crossAxisCount: metricCols,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 2.4,
                  children: [
                    SysMetricCard(
                      label: 'CPU',
                      value: cpu.toStringAsFixed(0),
                      unit: '%',
                      icon: Icons.memory,
                      status: _metricStatus(cpu),
                      sparkline: pm
                          .getCpuHistory()
                          .map((e) => e.usage)
                          .toList(),
                    ),
                    SysMetricCard(
                      label: '内存',
                      value: mem.toStringAsFixed(0),
                      unit: '%',
                      icon: Icons.storage,
                      status: _metricStatus(mem),
                      sparkline: pm
                          .getMemoryHistory()
                          .map((e) => e.usage)
                          .toList(),
                    ),
                    SysMetricCard(
                      label: '磁盘',
                      value: disk.toStringAsFixed(0),
                      unit: '%',
                      icon: Icons.disc_full,
                      status: _metricStatus(disk),
                      sparkline: pm
                          .getDiskHistory()
                          .map((e) => e.utilization)
                          .toList(),
                    ),
                    SysMetricCard(
                      label: '网络',
                      value: netDown.toStringAsFixed(1),
                      unit: 'MB/s',
                      icon: Icons.wifi,
                      status: SysMetricStatus.normal,
                      sparkline: pm
                          .getNetworkHistory()
                          .map((e) => e.downloadSpeed)
                          .toList(),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _sectionTitle(context, '快捷操作'),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    SizedBox(
                      width: 180,
                      child: SysButton(
                        fullWidth: true,
                        label: '一键优化',
                        leadingIcon: const Icon(Icons.flash_on),
                        onPressed: () => SysToast.show(
                          context,
                          '已触发：一键优化',
                          type: SysToastType.success,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 180,
                      child: SysButton(
                        fullWidth: true,
                        label: '内存清理',
                        variant: SysButtonVariant.secondary,
                        leadingIcon: const Icon(Icons.cleaning_services),
                        onPressed: () => SysToast.show(
                          context,
                          '已触发：内存清理',
                          type: SysToastType.info,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 180,
                      child: SysButton(
                        fullWidth: true,
                        label: '磁盘清理',
                        variant: SysButtonVariant.secondary,
                        leadingIcon: const Icon(Icons.delete_sweep),
                        onPressed: () => SysToast.show(
                          context,
                          '已触发：磁盘清理',
                          type: SysToastType.info,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 180,
                      child: SysButton(
                        fullWidth: true,
                        label: '系统扫描',
                        variant: SysButtonVariant.outline,
                        leadingIcon: const Icon(Icons.search),
                        onPressed: () => SysToast.show(
                          context,
                          '已触发：系统扫描',
                          type: SysToastType.info,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _sectionTitle(context, '性能趋势'),
                const SizedBox(height: 16),
                GridView.count(
                  crossAxisCount: chartCols,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.6,
                  children: [
                    SimpleLineChart(
                      title: 'CPU 使用率',
                      dataPoints: pm
                          .getCpuHistory()
                          .map((e) => e.usage)
                          .toList(),
                      maxY: 100,
                      lineColor: cs.primary,
                    ),
                    SimpleLineChart(
                      title: '内存使用率',
                      dataPoints: pm
                          .getMemoryHistory()
                          .map((e) => e.usage)
                          .toList(),
                      maxY: 100,
                      lineColor: cs.primary,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _sectionTitle(context, '系统健康'),
                const SizedBox(height: 16),
                SysCard(
                  child: Column(
                    children: [
                      _healthRow(context, 'CPU 健康', cpu),
                      const Divider(),
                      _healthRow(context, '内存健康', mem),
                      const Divider(),
                      _healthRow(context, '磁盘健康', disk),
                      const Divider(),
                      _healthRow(context, '网络健康', 0, fixed: 'Good'),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String text) {
    final cs = Theme.of(context).colorScheme;
    return Text(
      text,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: cs.onSurface,
      ),
    );
  }

  Widget _healthRow(
    BuildContext context,
    String title,
    double usage, {
    String? fixed,
  }) {
    final v = fixed != null ? 0.0 : usage;
    final badge = fixed != null ? SysBadgeVariant.success : _healthBadge(v);
    final text = fixed ?? _healthText(v);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title),
          SysBadge(label: text, variant: badge),
        ],
      ),
    );
  }
}
