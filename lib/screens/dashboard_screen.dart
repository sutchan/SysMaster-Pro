import 'package:flutter/material.dart';
import '../models/system_models.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/fluent_widgets.dart';

class DashboardScreen extends StatelessWidget {
  final SystemMetric metric;
  final List<double> cpuHistory;
  final List<double> ramHistory;
  final List<double> gpuHistory;
  final List<double> netHistory;
  final double cumulativeRamReclaimedGB;
  final double cumulativeDiskCleanedGB;
  final double bootTimeSavedSec;
  final VoidCallback onQuickOptimize;
  final VoidCallback onNavigateCleaner;
  final VoidCallback onNavigateProcess;
  final VoidCallback onNavigateStartup;
  final VoidCallback onNavigateOptimizer;
  final bool isExpert;

  const DashboardScreen({
    super.key,
    required this.metric,
    required this.cpuHistory,
    required this.ramHistory,
    required this.gpuHistory,
    required this.netHistory,
    required this.cumulativeRamReclaimedGB,
    required this.cumulativeDiskCleanedGB,
    required this.bootTimeSavedSec,
    required this.onQuickOptimize,
    required this.onNavigateCleaner,
    required this.onNavigateProcess,
    required this.onNavigateStartup,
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
          // T-21：健康分可能为 null（未测得）。此时如实说明而非显示伪造分数，
          // 也不套用「>=85 优异 / 否则有瓶颈」的语义——那会把「没测到」
          // 渲染成「系统有可优化项」，同样是编造结论。
          HealthScoreDial(
            score: metric.healthScore ?? 0,
            isMeasured: metric.healthScore != null,
            title: metric.healthScore == null
                ? '尚未采集到健康评分'
                : (metric.healthScore! >= 85 ? '系统运行状态优异' : '发现可优化项与潜在瓶颈'),
            subtitle: metric.healthScore == null
                ? 'CPU负载 ${fmtMetricInt(metric.cpuPercent)}% · 内存占用 ${fmtMetricInt(metric.ramPercent)}% · GPU核心 ${fmtMetricInt(metric.gpuPercent)}% · C盘剩余 ${fmtMetric(metric.diskFreeGB)} GB。'
                    '当前为未测得项占位显示，点击体检可触发真实采集。'
                : 'CPU负载 ${fmtMetricInt(metric.cpuPercent)}% · 内存占用 ${fmtMetricInt(metric.ramPercent)}% · GPU核心 ${fmtMetricInt(metric.gpuPercent)}% · C盘剩余 ${fmtMetric(metric.diskFreeGB)} GB。',
            onScan: onQuickOptimize,
          ),
          const SizedBox(height: 14),

          // 今日累计优化成果看板
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [AppTheme.primaryBlue.withValues(alpha: 0.12), AppTheme.accentIndigo.withValues(alpha: 0.08)]
                    : [AppTheme.primaryBlue.withValues(alpha: 0.08), AppTheme.accentIndigo.withValues(alpha: 0.04)],
              ),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppTheme.primaryLight.withValues(alpha: 0.25)),
            ),
            child: Row(
              children: [
                const Icon(Icons.verified, size: 18, color: AppTheme.primaryLight),
                const SizedBox(width: 10),
                const Text(
                  // T-20：改为「本次会话」，明确这是**本次运行累计**而非
                  // 「今日」持久化统计（原措辞暗示有跨会话落盘，实际无）。
                  '本次会话已累计优化：',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                _buildGainChip('释放内存', '${cumulativeRamReclaimedGB.toStringAsFixed(1)} GB', AppTheme.primaryLight),
                const SizedBox(width: 8),
                _buildGainChip('清理垃圾', '${cumulativeDiskCleanedGB.toStringAsFixed(1)} GB', AppTheme.accentCyan),
                const SizedBox(width: 8),
                // 本轮审查修复：原为 `'-${bootTimeSavedSec.toStringAsFixed(1)} 秒'`
                // —— 首值为 **-0.0 秒**。
                // 两个问题：①负号表示「提速了 0 秒」，是纯噪声；
                // ②`_bootTimeSavedSec` 在整个代码库中**从未被写入**
                // （grep 确认只有声明与本处读取），即它恒为 0 且永不变化，
                // 却在绿色（= 已达成）语义色下渲染成一个「成果」指标。
                // 本工具不采集开机耗时、也未写注册表，真实收益无从产生，
                // 故改为如实显示「未接入」。
                _buildGainChip(
                  '开机提速',
                  bootTimeSavedSec > 0 ? '-${bootTimeSavedSec.toStringAsFixed(1)} 秒' : '未接入',
                  bootTimeSavedSec > 0 ? AppTheme.successGreen : AppTheme.darkTextMuted,
                ),
                const Spacer(),
                const StatusBadge(text: '实时守护已激活', color: AppTheme.successGreen, icon: Icons.shield_outlined),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 核心指标网格 (CPU / 内存 / GPU 独立显卡 / C盘 / 网络)
          LayoutBuilder(
            builder: (context, constraints) {
              final crossCount = constraints.maxWidth > 1050 ? 5 : (constraints.maxWidth > 700 ? 3 : (constraints.maxWidth > 480 ? 2 : 1));
              return GridView.count(
                crossAxisCount: crossCount,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: crossCount >= 4 ? 1.35 : 1.55,
                children: [
                  MetricCard(
                    title: 'CPU 处理器',
                    value: fmtMetric(metric.cpuPercent, digits: 0),
                    unit: '%',
                    subtext: '${fmtMetric(metric.cpuFreqGHz, digits: 2)} GHz · ${fmtMetricInt(metric.cpuTemp)}°C',
                    progress: metricProgress(metric.cpuPercent),
                    icon: Icons.memory,
                    // T-21：`?? 0` 会把「未测得」静默退化成「实测 0%」并落入
                    // 「正常」色（见 utils/format.dart 中关于空安全运算符的说明）。
                    // 未测得时用中性色，与「正常」区分。
                    color: metric.cpuPercent == null
                        ? AppTheme.darkTextMuted
                        : (metric.cpuPercent! > 80
                            ? AppTheme.dangerRose
                            : (metric.cpuPercent! > 60
                                ? AppTheme.warningAmber
                                : AppTheme.primaryLight)),
                    statusText: metric.cpuPercent == null
                        ? '未测得'
                        : (metric.cpuPercent! > 80 ? '高负载' : '正常'),
                    sparklineData: cpuHistory,
                  ),
                  MetricCard(
                    title: '物理内存 (RAM)',
                    value: fmtMetric(metric.ramUsedGB),
                    unit: '/ ${fmtMetricInt(metric.ramTotalGB)} GB',
                    subtext: '已用 ${fmtMetricInt(metric.ramPercent)}% · 剩余 ${fmtMetric(metric.ramFreeGB)}G',
                    progress: metricProgress(metric.ramPercent),
                    icon: Icons.storage,
                    // 同 CPU 卡片：未测得不落入「正常」语义色。
                    color: metric.ramPercent == null
                        ? AppTheme.darkTextMuted
                        : (metric.ramPercent! > 85
                            ? AppTheme.dangerRose
                            : (metric.ramPercent! > 70
                                ? AppTheme.warningAmber
                                : AppTheme.accentIndigo)),
                    statusText: metric.ramPercent == null
                        ? '未测得'
                        : '${fmtMetricInt(metric.ramPercent)}%',
                    sparklineData: ramHistory,
                  ),
                  MetricCard(
                    title: 'GPU 显卡核心',
                    value: fmtMetric(metric.gpuPercent, digits: 0),
                    unit: '%',
                    // GPU 指标尚未接入真实来源，如实显示「未接入」而非编造。
                    subtext: '${fmtMetricInt(metric.gpuTemp)}°C · 显存 ${fmtMetric(metric.vramUsedGB)}/${fmtMetricInt(metric.vramTotalGB)}G',
                    progress: metricProgress(metric.gpuPercent),
                    icon: Icons.videogame_asset,
                    color: AppTheme.accentCyan,
                    statusText: metric.gpuPercent == null ? '未接入' : '已接入',
                    sparklineData: gpuHistory,
                  ),
                  MetricCard(
                    title: '系统主盘 (C:)',
                    value: fmtMetric(metric.diskUsedGB, digits: 0),
                    unit: '/ ${fmtMetricInt(metric.diskTotalGB)} GB',
                    // 原写死「SSD 98%」——无任何数据来源（未探测介质类型），
                    // 本轮审查移除，避免把猜测当实测。
                    subtext: '剩余 ${fmtMetric(metric.diskFreeGB)} GB',
                    progress: metricProgress(metric.diskPercent),
                    icon: Icons.pie_chart_outline,
                    // T-21：原为 `(diskPercent ?? 0) > 90 ? rose : amber`——
                    // 未测得时落到琥珀色（=「警告」语义），把「没测到」渲染成
                    // 「磁盘状态需要注意」。未测得时改用中性色。
                    color: metric.diskPercent == null
                        ? AppTheme.darkTextMuted
                        : (metric.diskPercent! > 90
                            ? AppTheme.dangerRose
                            : AppTheme.warningAmber),
                    // T-21：原写死「NTFS」——本工具未查询文件系统类型。
                    statusText: metric.diskPercent == null ? '未测得' : '本机系统盘',
                  ),
                  MetricCard(
                    title: '网络下行吞吐',
                    value: fmtMetric(metric.netDownloadMBs),
                    unit: 'MB/s',
                    subtext: '↑ ${fmtMetric(metric.netUploadMBs)} MB/s · ${fmtMetricIntOrNull(metric.pingMs)}ms',
                    progress: metricProgress(metric.netDownloadMBs, scale: kNetFullScaleMBs),
                    icon: Icons.wifi,
                    color: AppTheme.successGreen,
                    statusText: '本机网卡',
                    sparklineData: netHistory,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 18),

          // 多核心 16 核热度分布 (专家模式) 与 快捷操作卡片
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
                            '快捷维护与一键加速箱',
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
                            label: 'C 盘瘦身与大文件',
                            sublabel: '清理临时包与大文件',
                            color: AppTheme.accentCyan,
                            onTap: onNavigateCleaner,
                          ),
                          _buildQuickActionButton(
                            context: context,
                            icon: Icons.rocket_launch,
                            label: '开机自启提速',
                            sublabel: '管理服务与启动项',
                            color: AppTheme.primaryLight,
                            onTap: onNavigateStartup,
                          ),
                          _buildQuickActionButton(
                            context: context,
                            icon: Icons.memory,
                            label: '内存碎片深度整理',
                            sublabel: '释放待机列表缓存',
                            color: AppTheme.accentIndigo,
                            onTap: onQuickOptimize,
                          ),
                          _buildQuickActionButton(
                            context: context,
                            icon: Icons.tune,
                            label: '查看高负载进程',
                            sublabel: '实时监控与白名单保护',
                            color: AppTheme.warningAmber,
                            onTap: onNavigateProcess,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // CPU 16 核心多线程负载瀑布图 (专家模式专属)
              if (isExpert) ...[
                const SizedBox(width: 14),
                Expanded(
                  flex: 5,
                  child: GlassCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.grain, size: 18, color: AppTheme.primaryLight),
                                const SizedBox(width: 8),
                                Text(
                                  // T-21：原写死「CPU 16 逻辑核心负载瀑布图」，
                                  // 而真实核数由采集决定（本机实测 3 核）。
                                  // 标题写死 16 会与下方实际渲染的格子数矛盾。
                                  // 未采集到核数时不说「0 核」——那会被读成
                                  // 「本机没有 CPU」。
                                  metric.cpuCoreUsages.isEmpty
                                      ? 'CPU 逐核心负载'
                                      : 'CPU ${metric.cpuCoreUsages.length} 逻辑核心负载',
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            // T-21：原写死 CPU 型号「i7-13700K」。本工具从未
                            // 探测 CPU 型号（该信息在 hardware_service 中采集，
                            // 但未传给本页），属凭空断言。核数改为实测值。
                            Text(
                              metric.cpuCoreUsages.isEmpty
                                  ? '核心数未采集'
                                  : '实测 ${metric.cpuCoreUsages.length} 核',
                              style: TextStyle(fontSize: 11, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted, fontFamily: 'monospace'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        //核心格子列数随可用宽度自适应：窄视口下固定 8 列会把
                        // 每格压到 20px 宽，格子高度随之不足，T18 的
                        // RenderFlex overflowed 即由此而来。
                        LayoutBuilder(
                          builder: (context, cellConstraints) {
                            final int columns = cellConstraints.maxWidth >= 420
                                ? 8
                                : (cellConstraints.maxWidth >= 280 ? 4 : 2);
                            return GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columns,
                                crossAxisSpacing: 6,
                                mainAxisSpacing: 6,
                                childAspectRatio: 2.2,
                              ),
                              itemCount: metric.cpuCoreUsages.length,
                              itemBuilder: (context, index) {
                                final usage = metric.cpuCoreUsages[index];
                                final color = usage > 80
                                    ? AppTheme.dangerRose
                                    : (usage > 50 ? AppTheme.warningAmber : AppTheme.primaryLight);
                                return Container(
                                  decoration: BoxDecoration(
                                    color: color.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: color.withValues(alpha: 0.35), width: 0.8),
                                  ),
                                  // FittedBox 保证「核名 + 负载」两行文字在极小格子里
                                  // 等比缩小而不是溢出（T-18 修复）。
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Padding(
                                      padding: const EdgeInsets.all(2),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'C${index + 1}',
                                            style: TextStyle(fontSize: 9, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
                                          ),
                                          Text(
                                            '${usage.toInt()}%',
                                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color, fontFamily: 'monospace'),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        // T-21：原写死「P-Core 性能核: C1-C8 · E-Core 能效核:
                        // C9-C16 · 当前线程调度平稳」。前两项是**按核数臆测的
                        // 拓扑**（本工具不采集 CPU 架构，无法知道有无 P/E 核
                        // 划分），第三项「调度平稳」是无依据的状态断言。
                        // 改为只陈述可由数据直接得出的事实。
                        Text(
                          metric.cpuCoreUsages.isEmpty
                              ? '逐核心负载未采集到数据（不代表负载为 0）'
                              : '逐核心负载为实测值；核心类型划分与调度状态未接入采集',
                          style: TextStyle(fontSize: 11, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
                        ),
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

  Widget _buildGainChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '$label: $value',
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color, fontFamily: 'monospace'),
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
        focusColor: AppTheme.primaryBlue.withValues(alpha: 0.15),
        child: Container(
          width: 175,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.02),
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
                  color: color.withValues(alpha: 0.15),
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
}
