// lib/screens/disk_management_screen.dart v1.8.52 (shadcn/ui)
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/l10n/app_localizations.dart';
import 'package:sysmaster_pro/models/disk_info.dart';
import 'package:sysmaster_pro/modules/disk_space_analyzer.dart';
import 'package:sysmaster_pro/theme/sysmaster_theme.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

/// 磁盘管理页面
/// 展示各磁盘占用情况，支持手动重新扫描（对齐 shadcn/ui 组件库）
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
      final result = await _analyzer.getDiskInfo(simulate: false);
      if (mounted) {
        setState(() {
          _disks = result;
          _loading = false;
        });
      }
    } on Exception catch (_) {
      if (mounted) {
        setState(() {
          _error = '操作失败，详情见日志';
          _loading = false;
        });
      }
    }
  }

  Color _usageColor(BuildContext context, double percent) {
    final cs = Theme.of(context).colorScheme;
    if (percent >= 90) return cs.error;
    if (percent >= 75) {
      return Theme.of(context).extension<ExtraTokens>()!.warning;
    }
    return cs.primary;
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      key: const Key('screen-disk-management'),
      appBar: AppBar(
        title: Text(loc.diskManagement),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: loc.refresh,
            onPressed: _loading ? null : _load,
          ),
        ],
      ),
      body: _loading
          ? ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: 4,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, __) =>
                  const SysSkeleton(height: 96, borderRadius: 12),
            )
          : _error != null
          ? _buildError(loc, context)
          : _disks.isEmpty
          ? _buildEmpty(loc)
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _disks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) =>
                  _buildDiskCard(_disks[index], loc, context),
            ),
    );
  }

  Widget _buildDiskCard(
    DiskInfo disk,
    AppLocalizations loc,
    BuildContext context,
  ) {
    final percent = disk.usagePercent;
    final color = _usageColor(context, percent);
    return SysCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.storage, size: 18, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${disk.driveLetter} · ${disk.name}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
              SysBadge(
                label: '${percent.toStringAsFixed(0)}%',
                variant: percent >= 90
                    ? SysBadgeVariant.destructive
                    : percent >= 75
                    ? SysBadgeVariant.warning
                    : SysBadgeVariant.success,
              ),
            ],
          ),
          const SizedBox(height: 10),
          SysProgress(value: percent / 100, color: color),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${loc.used}: ${_formatBytes(disk.usedSize)}',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              Expanded(
                child: Text(
                  '${loc.free}: ${_formatBytes(disk.freeSize)}',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
          Text(
            '${loc.total}: ${_formatBytes(disk.totalSize)} · ${disk.fileSystem}',
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(AppLocalizations loc, BuildContext context) {
    return Center(
      child: SysCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 40,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(
              '${loc.error}: ${_error ?? ''}',
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 14),
            SysButton(
              label: loc.refresh,
              leadingIcon: const Icon(Icons.refresh),
              onPressed: _load,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty(AppLocalizations loc) {
    return Center(
      child: SysCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.storage_outlined, size: 40),
            const SizedBox(height: 12),
            Text(loc.noData, style: const TextStyle(fontSize: 14)),
          ],
        ),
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
