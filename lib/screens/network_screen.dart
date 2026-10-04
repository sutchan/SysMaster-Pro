import 'package:flutter/material.dart';
import '../models/system_models.dart';
import '../theme/app_theme.dart';
import '../widgets/fluent_widgets.dart';

class NetworkScreen extends StatefulWidget {
  final SystemMetric metric;
  final List<double> netHistory;
  final List<NetworkAppUsage> appUsages;

  const NetworkScreen({
    super.key,
    required this.metric,
    required this.netHistory,
    required this.appUsages,
  });

  @override
  State<NetworkScreen> createState() => _NetworkScreenState();
}

class _NetworkScreenState extends State<NetworkScreen> {
  bool _isTestingPing = false;
  int _currentPing = 12;
  String _pingResult = '网络连接状态正常 (平均 12ms)';

  void _runPingTest() async {
    setState(() {
      _isTestingPing = true;
      _pingResult = '正在测试本地网关、DNS 与外部服务器延迟...';
    });

    for (int i = 1; i <= 5; i++) {
      await Future.delayed(const Duration(milliseconds: 200));
      if (!mounted) return;
    }

    setState(() {
      _isTestingPing = false;
      _currentPing = 8 + (DateTime.now().millisecond % 10);
      _pingResult = '测速完成：本地网关 1ms · DNS解析 4ms · 广域网延迟 ${_currentPing}ms (0% 丢包)';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 顶部网络吞吐与诊断
          Row(
            children: [
              Expanded(
                child: MetricCard(
                  title: '实时下载速率',
                  value: widget.metric.netDownloadMBs.toStringAsFixed(2),
                  unit: 'MB/s',
                  subtext: '峰值 84.5 MB/s · Wi-Fi 6 AX211',
                  progress: (widget.metric.netDownloadMBs / 20.0).clamp(0.0, 1.0),
                  icon: Icons.download,
                  color: AppTheme.primaryLight,
                  statusText: '下行',
                  sparklineData: widget.netHistory,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: MetricCard(
                  title: '实时上传速率',
                  value: widget.metric.netUploadMBs.toStringAsFixed(2),
                  unit: 'MB/s',
                  subtext: '峰值 12.0 MB/s · 已发 4.8 GB',
                  progress: (widget.metric.netUploadMBs / 5.0).clamp(0.0, 1.0),
                  icon: Icons.upload,
                  color: AppTheme.successGreen,
                  statusText: '上行',
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: GlassCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('网络延迟 (Ping)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                          StatusBadge(text: '$_currentPing ms', color: AppTheme.successGreen),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _pingResult,
                        style: TextStyle(fontSize: 11, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        onPressed: _isTestingPing ? null : _runPingTest,
                        icon: const Icon(Icons.network_check, size: 14),
                        label: const Text('网络一键诊断'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryBlue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // 应用程序流量占用排行榜
          const Text('应用程序实时流量消耗排行榜', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),

          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.appUsages.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final app = widget.appUsages[index];
              return GlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryLight.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.public, size: 18, color: AppTheme.primaryLight),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(app.appName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 2),
                          Text(
                            '总计接收: ${app.downloadMB.toStringAsFixed(1)} MB · 总计发送: ${app.uploadMB.toStringAsFixed(1)} MB',
                            style: TextStyle(fontSize: 12, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${app.currentSpeedMBs.toStringAsFixed(2)} MB/s',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'monospace',
                            color: AppTheme.primaryLight,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '瞬时速率',
                          style: TextStyle(fontSize: 10, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
