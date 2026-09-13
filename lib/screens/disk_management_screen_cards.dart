// 磁盘管理页·卡片构建组：磁盘卡片/错误/空态。
part of 'disk_management_screen.dart';

extension _DiskManagementCards on _DiskManagementScreenState {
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
}
