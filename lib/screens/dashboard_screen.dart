import 'package:flutter/material.dart';
import '../models/system_models.dart';
import '../theme/app_theme.dart';
import '../widgets/fluent_widgets.dart';

class DashboardScreen extends StatelessWidget {
  final SystemMetric metric;
  final List<double> cpuHistory;
  final List<double> ramHistory;
  final List<double> netHistory;
  final VoidCallback onQuickOptimize;
  final VoidCallback onNavigateCleaner;
  final VoidCallback onNavigateProcess;
  final VoidCallback onNavigateOptimizer;
  final bool isExpert;

  const DashboardScreen({
    super.key,
    required this.metric,
    required this.cpuHistory,
    required this.ramHistory,
    required this.netHistory,
    required this.onQuickOptimize,
    required this.onNavigateCleaner,
    required this.onNavigateProcess,
    required this.onNavigateOptimizer,
    this.isExpert = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 顶部健康状态卡片
          HealthScoreDial(
            score: metric.healthScore,
            title: metric.healthScore >= 85 ? '系统运行状态良好' : '发现可优化项',
            subtitle: 'CPU负载 ${metric.cpuPercent.toInt()}% · 内存占用 ${metric.ramPercent.toInt()}% · C盘剩余 ${metric.diskFreeGB.toStringAsFixed(1)} GB。建议执行常规维护以保持系统最佳响应速度。',
            onScan: onQuickOptimize,
          ),
          const SizedBox(height: 18),

          // 核心 4 维指标网格 (CPU / 内存 / C盘 / 网络)
          LayoutBuilder(
            builder: (context, constraints) {
              final crossCount = constraints.maxWidth > 900 ? 4 : (constraints.maxWidth > 500 ? 2 : 1);
              return GridView.count(
                crossAxisCount: crossCount,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: crossCount >= 4 ? 1.45 : 1.7,
                children: [
                  MetricCard(
                    title: 'CPU 处理器',
                    value: metric.cpuPercent.toStringAsFixed(0),
                    unit: '%',
                    subtext: '${metric.cpuFreqGHz} GHz · ${metric.cpuTemp.toInt()}°C',
                    progress: metric.cpuPercent / 100.0,
                    icon: Icons.memory,
                    color: metric.cpuPercent > 80 ? AppTheme.dangerRose : (metric.cpuPercent > 60 ? AppTheme.warningAmber : AppTheme.primaryLight),
                    statusText: metric.cpuPercent > 80 ? '高负载' : (metric.cpuPercent > 60 ? '中等' : '正常'),
                    sparklineData: cpuHistory,
                  ),
                  MetricCard(
                    title: '物理内存 (RAM)',
                    value: metric.ramUsedGB.toStringAsFixed(1),
                    unit: '/ ${metric.ramTotalGB.toInt()} GB',
                    subtext: '已用 ${metric.ramPercent.toInt()}% · 可用 ${metric.ramFreeGB.toStringAsFixed(1)} GB',
                    progress: metric.ramPercent / 100.0,
                    icon: Icons.storage,
                    color: metric.ramPercent > 85 ? AppTheme.dangerRose : (metric.ramPercent > 70 ? AppTheme.warningAmber : AppTheme.accentIndigo),
                    statusText: '${metric.ramPercent.toInt()}%',
                    sparklineData: ramHistory,
                  ),
                  MetricCard(
                    title: '系统盘 (C:)',
                    value: metric.diskUsedGB.toStringAsFixed(0),
                    unit: '/ ${metric.diskTotalGB.toInt()} GB',
                    subtext: '剩余 ${metric.diskFreeGB.toStringAsFixed(1)} GB · SSD 健康度 98%',
                    progress: metric.diskPercent / 100.0,
                    icon: Icons.pie_chart_outline,
                    color: metric.diskPercent > 90 ? AppTheme.dangerRose : (metric.diskPercent > 75 ? AppTheme.warningAmber : AppTheme.accentCyan),
                    statusText: 'NTFS',
                  ),
                  MetricCard(
                    title: '网络吞吐',
                    value: metric.netDownloadMBs.toStringAsFixed(1),
                    unit: 'MB/s',
                    subtext: '↑ ${metric.netUploadMBs.toStringAsFixed(1)} MB/s · 延迟 ${metric.pingMs} ms',
                    progress: (metric.netDownloadMBs / 15.0).clamp(0.0, 1.0),
                    icon: Icons.wifi,
                    color: AppTheme.successGreen,
                    statusText: 'Wi-Fi 6',
                    sparklineData: netHistory,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 18),

          // 快捷功能与诊断建议
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 快捷操作卡片
              Expanded(
                flex: 5,
                child: GlassCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.flash_on, size: 18, color: AppTheme.warningAmber),
                          const SizedBox(width: 8),
                          const Text(
                            '快捷维护工具',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _buildQuickActionButton(
                            context: context,
                            icon: Icons.cleaning_services,
                            label: 'C 盘空间清理',
                            sublabel: '预计可释放 14.8 GB',
                            color: AppTheme.accentCyan,
                            onTap: onNavigateCleaner,
                          ),
                          _buildQuickActionButton(
                            context: context,
                            icon: Icons.rocket_launch,
                            label: '开机自启提速',
                            sublabel: '已启用 8 个自启程序',
                            color: AppTheme.primaryLight,
                            onTap: onNavigateOptimizer,
                          ),
                          _buildQuickActionButton(
                            context: context,
                            icon: Icons.memory,
                            label: '内存碎片深度整理',
                            sublabel: '立即回收非活跃内存',
                            color: AppTheme.accentIndigo,
                            onTap: onQuickOptimize,
                          ),
                          _buildQuickActionButton(
                            context: context,
                            icon: Icons.tune,
                            label: '查看高负载进程',
                            sublabel: '实时监控与异常拦截',
                            color: AppTheme.warningAmber,
                            onTap: onNavigateProcess,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // 仅专家版或大屏下展示硬件配置卡片
              if (isExpert) ...[
                const SizedBox(width: 14),
                Expanded(
                  flex: 4,
                  child: GlassCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.computer, size: 18, color: AppTheme.primaryLight),
                            const SizedBox(width: 8),
                            const Text(
                              '设备硬件规格',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _buildSpecRow(context, '操作系统', 'Windows 11 Pro 23H2 (x64)'),
                        _buildSpecRow(context, '处理器', '13th Gen Intel Core i7-13700K (16C/24T)'),
                        _buildSpecRow(context, '系统内存', '32.0 GB DDR5 5600MHz 双通道'),
                        _buildSpecRow(context, '独立显卡', 'NVIDIA GeForce RTX 4070 Ti (12GB)'),
                        _buildSpecRow(context, '主系统盘', 'Samsung SSD 990 PRO 512GB (NVMe 4.0)'),
                        _buildSpecRow(context, '系统引导', 'UEFI Secure Boot · TPM 2.0 已启用'),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String sublabel,
    required Color color,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        focusColor: AppTheme.primaryBlue.withOpacity(0.15),
        child: Container(
          width: 180,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.02),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, size: 16, color: color),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 2),
              Text(
                sublabel,
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpecRow(BuildContext context, String label, String value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 70,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                fontFamily: 'monospace',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
