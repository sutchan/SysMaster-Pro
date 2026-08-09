// lib/screens/disk_management_screen.dart v1.5.0

import 'package:flutter/material.dart';
import '../models/disk_info.dart';
import '../modules/disk_space_analyzer.dart';
import '../l10n/app_localizations.dart';

/// 磁盘管理页面
/// 展示各磁盘占用情况，支持手动重新扫描
class DiskManagementScreen extends StatefulWidget {
  const DiskManagementScreen({super.key});

  @override
  State<DiskManagementScreen> createState() => _DiskManagementScreenState();
}

class _DiskManagementScreenState extends State<DiskManagementScreen> {
  final DiskSpaceAnalyzer _analyzer = DiskSpaceAnalyzer();
  List<DiskInfo> _disks = [];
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
      final result = await _analyzer.getDiskInfo(simulate: true);
      if (mounted) {
        setState(() {
          _disks = result;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(loc.diskManagement),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: loc.refresh,
            onPressed: _loading ? null : _load,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text('${loc.error}: $_error'))
              : _disks.isEmpty
                  ? Center(child: Text(loc.noData))
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _disks.length,
                      separatorBuilder: (_, __) => const Divider(),
                      itemBuilder: (context, index) {
                        final disk = _disks[index];
                        final percent = disk.usagePercent.toStringAsFixed(1);
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${disk.driveLetter} · ${disk.name}',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 8),
                                LinearProgressIndicator(
                                  value: disk.usagePercent / 100,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${loc.used}: ${_formatBytes(disk.usedSize)} / '
                                  '${loc.free}: ${_formatBytes(disk.freeSize)}',
                                ),
                                Text('${loc.total}: $percent%'),
                              ],
                            ),
                          ),
                        );
                      },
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
