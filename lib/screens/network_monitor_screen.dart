// lib/screens/network_monitor_screen.dart v1.8.48

import 'package:flutter/material.dart';
import 'package:sysmaster_pro/models/network_monitor.dart';
import 'package:sysmaster_pro/modules/network_monitor.dart';
import 'package:sysmaster_pro/l10n/app_localizations.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

/// 网络监控页面
/// 展示实时网速、流量统计与活动连接
class NetworkMonitorScreen extends StatefulWidget {
  const NetworkMonitorScreen({super.key});

  @override
  State<NetworkMonitorScreen> createState() => _NetworkMonitorScreenState();
}

class _NetworkMonitorScreenState extends State<NetworkMonitorScreen> {
  final NetworkMonitorService _service = NetworkMonitorService();
  NetworkSpeed? _speed;
  NetworkTraffic? _traffic;
  List<NetworkConnection> _connections = [];
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _service.getNetworkSpeed(),
        _service.getNetworkTraffic(TimeRange.today),
        _service.getNetworkConnections(),
      ]);
      if (mounted) {
        setState(() {
          _speed = results[0] as NetworkSpeed;
          _traffic = results[1] as NetworkTraffic;
          _connections = results[2] as List<NetworkConnection>;
          _loading = false;
        });
      }
    } on Exception catch (e) {
      if (mounted) {
        setState(() {
          _error = '操作失败，详情见日志';
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      key: const Key('screen-network'),
      appBar: AppBar(
        title: Text(loc.networkMonitor),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: loc.refresh,
            onPressed: _loading ? null : _load,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: SysSkeleton())
          : _error != null
              ? Center(child: SysCard(child: Text('${loc.error}: $_error')))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    SysCard(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(loc.network,
                                style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 8),
                            Text(
                              '↓ ${_speed?.downloadSpeed.toStringAsFixed(1) ?? loc.noData} '
                              '↑ ${_speed?.uploadSpeed.toStringAsFixed(1) ?? loc.noData} B/s',
                            ),
                            if (_traffic != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                '${loc.used}: ${_formatBytes(_traffic!.totalTraffic)}',
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SysCard(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(loc.connections,
                                style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 8),
                            _connections.isEmpty
                                ? Text(loc.noData)
                                : ListView.separated(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: _connections.length,
                                    separatorBuilder: (_, __) =>
                                        const Divider(),
                                    itemBuilder: (context, index) {
                                      final c = _connections[index];
                                      return ListTile(
                                        dense: true,
                                        title: Text(
                                          '${c.protocol} ${c.localAddress}:${c.localPort}',
                                        ),
                                        subtitle: Text(
                                          '${c.remoteAddress}:${c.remotePort} (${c.state})',
                                        ),
                                        trailing: Text(c.processName),
                                      );
                                    },
                                  ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    final kb = bytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
    final mb = kb / 1024;
    if (mb < 1024) return '${mb.toStringAsFixed(1)} MB';
    return '${(mb / 1024).toStringAsFixed(2)} GB';
  }
}
