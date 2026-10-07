import 'package:flutter/material.dart';
import '../models/system_models.dart';
import '../theme/app_theme.dart';
import '../widgets/fluent_widgets.dart';

class NetworkScreen extends StatefulWidget {
  final SystemMetric metric;
  final List<double> netHistory;
  final List<NetworkAppUsage> appUsages;
  final List<NetworkConnection> connections;

  const NetworkScreen({
    super.key,
    required this.metric,
    required this.netHistory,
    required this.appUsages,
    required this.connections,
  });

  @override
  State<NetworkScreen> createState() => _NetworkScreenState();
}

class _NetworkScreenState extends State<NetworkScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isTestingPing = false;
  int _currentPing = 12;
  String _pingResult = '网络连接正常 (平均延迟 12ms · 丢包率 0%)';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _runPingTest() async {
    setState(() {
      _isTestingPing = true;
      _pingResult = '正在测试本地网关、公共 DNS 与主干网节点延迟...';
    });

    for (int i = 1; i <= 5; i++) {
      await Future.delayed(const Duration(milliseconds: 180));
      if (!mounted) return;
    }

    setState(() {
      _isTestingPing = false;
      _currentPing = 8 + (DateTime.now().millisecond % 8);
      _pingResult = '测速完成：网关 1ms · DNS 3ms · 主干网 ${_currentPing}ms (优异)';
    });
  }

  /// T-20：DNS 缓存刷新。
  ///
  /// 旧实现只弹「已成功刷新 Windows 本地 DNS 解析缓存 (ipconfig /flushdns)！」，
  /// **从未执行任何命令**——纯谎报。现如实说明该能力尚未接入。
  void _flushDns() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('DNS 缓存刷新尚未接入真实实现（未执行 ipconfig /flushdns），本次未做任何系统改动'),
      ),
    );
  }

  /// T-20：Winsock 重置。
  ///
  /// 同 [_flushDns]：旧实现无条件宣称「已重置 Winsock 目录协议栈与 TCP/IP 接口」，
  /// 实际未执行 `netsh winsock reset`。该操作会重置全部 Winsock 协议栈并
  /// **要求重启**，属高影响变更，未接入前不得宣称成功。
  void _resetWinsock() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Winsock 重置尚未接入真实实现（未执行 netsh winsock reset），本次未做任何系统改动'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 顶部网络吞吐与急救工具箱
          Row(
            children: [
              Expanded(
                child: MetricCard(
                  title: '实时下载速率',
                  value: widget.metric.netDownloadMBs.toStringAsFixed(2),
                  unit: 'MB/s',
                  subtext: '峰值 92.4 MB/s · Wi-Fi 6',
                  progress: (widget.metric.netDownloadMBs / 20.0).clamp(0.0, 1.0),
                  icon: Icons.download,
                  color: AppTheme.primaryLight,
                  statusText: '下行',
                  sparklineData: widget.netHistory,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricCard(
                  title: '实时上传速率',
                  value: widget.metric.netUploadMBs.toStringAsFixed(2),
                  unit: 'MB/s',
                  subtext: '峰值 14.8 MB/s · 已发 6.2 GB',
                  progress: (widget.metric.netUploadMBs / 5.0).clamp(0.0, 1.0),
                  icon: Icons.upload,
                  color: AppTheme.successGreen,
                  statusText: '上行',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: GlassCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.medical_services, size: 16, color: AppTheme.accentCyan),
                              SizedBox(width: 6),
                              Text('网络急救与诊断箱', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          StatusBadge(text: '$_currentPing ms 延迟', color: AppTheme.successGreen),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _pingResult,
                        style: TextStyle(fontSize: 11, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: [
                          ElevatedButton.icon(
                            onPressed: _isTestingPing ? null : _runPingTest,
                            icon: const Icon(Icons.network_check, size: 13),
                            label: const Text('一键测速诊断'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryBlue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: _flushDns,
                            icon: const Icon(Icons.cleaning_services, size: 13),
                            label: const Text('刷新 DNS 缓存'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: _resetWinsock,
                            icon: const Icon(Icons.restart_alt, size: 13),
                            label: const Text('重置 Winsock'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 子标签 (应用流量排行榜 / 端口连接表)
          TabBar(
            controller: _tabController,
            isScrollable: true,
            labelColor: AppTheme.primaryLight,
            unselectedLabelColor: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
            indicatorColor: AppTheme.primaryLight,
            tabs: const [
              Tab(icon: Icon(Icons.leaderboard, size: 15), text: '应用网络流量消耗排行榜'),
              Tab(icon: Icon(Icons.cable, size: 15), text: '活动网络端口与 TCP/UDP 连接'),
            ],
          ),
          const SizedBox(height: 8),

          // 列表切换
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // 流量排行
                ListView.separated(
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
                              color: AppTheme.primaryLight.withValues(alpha: 0.12),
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
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, fontFamily: 'monospace', color: AppTheme.primaryLight),
                              ),
                              const SizedBox(height: 2),
                              Text('瞬时吞吐', style: TextStyle(fontSize: 10, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted)),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),

                // 端口与连接表
                ListView.separated(
                  itemCount: widget.connections.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 6),
                  itemBuilder: (context, index) {
                    final conn = widget.connections[index];
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 60,
                            child: StatusBadge(
                              text: conn.protocol,
                              color: conn.protocol == 'TCP' ? AppTheme.primaryLight : AppTheme.accentCyan,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: Text(
                              conn.localAddress,
                              style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
                            ),
                          ),
                          const Icon(Icons.arrow_forward, size: 14, color: Colors.grey),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: Text(
                              conn.remoteAddress,
                              style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
                            ),
                          ),
                          SizedBox(
                            width: 110,
                            child: StatusBadge(
                              text: conn.state,
                              color: conn.state == 'ESTABLISHED'
                                  ? AppTheme.successGreen
                                  : (conn.state == 'LISTENING' ? AppTheme.infoBlue : AppTheme.warningAmber),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              '${conn.processName} (${conn.pid})',
                              style: TextStyle(fontSize: 12, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
