import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sysmaster_pro/providers/settings_provider.dart';
import 'package:sysmaster_pro/services/file/cleanup_history_service.dart';
import 'package:sysmaster_pro/models/cleanup_history.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';
import 'package:sysmaster_pro/screens/cleanup_history/cleanup_history_card.dart';
import 'package:sysmaster_pro/screens/cleanup_history/cleanup_history_utils.dart';
import 'package:sysmaster_pro/theme/sysmaster_theme.dart';

class CleanupHistoryScreen extends StatefulWidget {
  const CleanupHistoryScreen({super.key});

  @override
  State<CleanupHistoryScreen> createState() => _CleanupHistoryScreenState();
}

class _CleanupHistoryScreenState extends State<CleanupHistoryScreen> {
  final List<CleanupHistory> _cleanupHistory = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadCleanupHistory();
  }

  Future<void> _loadCleanupHistory() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final historyService = CleanupHistoryService();
      final historyList = await historyService.getAllHistory();
      if (!mounted) return;
      setState(() {
        _cleanupHistory.clear();
        _cleanupHistory.addAll(historyList);
        _isLoading = false;
      });
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = '加载清理历史失败: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final isDark = settingsProvider.settings.themeMode == 'dark';

    return Scaffold(
      key: const Key('screen-cleanup-history'),
      appBar: AppBar(
        title: const Text('清理历史'),
        actions: [
          IconButton(
            onPressed: _loadCleanupHistory,
            icon: const Icon(Icons.refresh),
            tooltip: '刷新',
          ),
        ],
      ),
      body: _buildBody(isDark),
    );
  }

  Widget _buildBody(bool isDark) {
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
              onPressed: _loadCleanupHistory,
              leadingIcon: const Icon(Icons.refresh),
              label: '重试',
            ),
          ],
        ),
      );
    }

    if (_cleanupHistory.isEmpty) {
      return const SysEmptyState(
        icon: Icons.history,
        title: '暂无清理历史记录',
        description: '执行过清理后，历史记录会展示在这里。',
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '共 ${_cleanupHistory.length} 条记录',
                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 14),
              ),
              Text(
                '共释放空间 ${formatBytes(_cleanupHistory.fold(0, (sum, h) => sum + h.freedSpace))}',
                style: TextStyle(
                  color: Theme.of(context).extension<ExtraTokens>()!.success,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _cleanupHistory.length,
            itemBuilder: (context, index) {
              final history = _cleanupHistory[index];
              return CleanupHistoryCard(history: history, isDark: isDark);
            },
          ),
        ),
      ],
    );
  }
}
