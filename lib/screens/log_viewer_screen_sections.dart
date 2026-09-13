// 日志查看页·导出与列表构建组：日志导出/筛选条/列表。
part of 'log_viewer_screen.dart';

extension _LogViewerSections on _LogViewerScreenState {
  Future<void> _exportLogs() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final dateStr = DateTime.now().toString().split(' ')[0];
      final path = '${dir.path}/logs/export_$dateStr.json';
      final file = await _logManager.exportLogs(path);
      if (!mounted) return;
      if (file != null) {
        SysToast.show(
          context,
          '日志已导出至: ${file.path}',
          type: SysToastType.success,
        );
      } else {
        SysToast.show(context, '导出失败：路径不合法或写入被拒绝', type: SysToastType.error);
      }
    } on Object catch (e) {
      if (!mounted) return;
      SysToast.show(context, '导出失败: $e', type: SysToastType.error);
    }
  }


  Widget _buildFilterBar(bool isDark) {
    return LogFilterBar(
      isDark: isDark,
      searchController: _searchController,
      selectedLevel: _selectedLevel,
      logCount: _getFilteredLogs().length,
      onSearchChanged: (value) => refreshState(() => _searchQuery = value),
      onLevelChanged: (value) => refreshState(() => _selectedLevel = value),
    );
  }

  Widget _buildLogList(bool isDark) {
    if (_isLoading) {
      return const Center(child: SysSkeleton());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              style: TextStyle(
                color: isDark
                    ? Theme.of(context).colorScheme.error.withAlpha(220)
                    : Theme.of(context).colorScheme.error,
              ),
            ),
            const SizedBox(height: 16),
            SysButton(
              onPressed: _loadLogs,
              leadingIcon: const Icon(Icons.refresh),
              label: '重试',
            ),
          ],
        ),
      );
    }

    final filteredLogs = _getFilteredLogs();

    if (filteredLogs.isEmpty) {
      return const SysEmptyState(
        icon: Icons.description,
        title: '无日志记录',
        description: '当前筛选条件下暂无日志，可调整筛选或稍后重试。',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: filteredLogs.length,
      itemBuilder: (context, index) {
        final entry = filteredLogs[index];
        return LogEntryTile(entry: entry, isDark: isDark);
      },
    );
  }

  void _showClearDialog() {
    showClearLogDialog(context, () {
      _logManager.clearLogs();
      refreshState(() => _snapshot = const []);
    });
  }
}
