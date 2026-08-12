// lib/screens/cleanup_history_screen.dart v1.6.3
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/file/cleanup_history_service.dart';
import '../../models/cleanup_history.dart';
import '../../widgets/sysmaster_widgets.dart';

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
      setState(() {
        _cleanupHistory.clear();
        _cleanupHistory.addAll(historyList);
        _isLoading = false;
      });
    } catch (e, stackTrace) {
      setState(() {
        _errorMessage = '加载清理历史失败: $e';
        _isLoading = false;
      });
    }
  }

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    const k = 1024;
    final units = ['B', 'KB', 'MB', 'GB', 'TB'];
    int i = 0;
    double dBytes = bytes.toDouble();
    while (dBytes >= k && i < units.length - 1) {
      dBytes /= k;
      i++;
    }
    return '${dBytes.toStringAsFixed(1)} ${units[i]}';
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    if (minutes > 0) {
      return '$minutes分$seconds秒';
    }
    return '$seconds秒';
  }

  Color _getCleanupTypeColor(CleanupType type) {
    switch (type) {
      case CleanupType.memory:
        return Colors.blue;
      case CleanupType.systemJunk:
        return Colors.green;
      case CleanupType.registry:
        return Colors.orange;
      case CleanupType.diskDefrag:
        return Colors.indigo;
      case CleanupType.full:
        return Colors.red;
    }
  }

  IconData _getCleanupTypeIcon(CleanupType type) {
    switch (type) {
      case CleanupType.memory:
        return Icons.memory;
      case CleanupType.systemJunk:
        return Icons.cleaning_services;
      case CleanupType.registry:
        return Icons.build;
      case CleanupType.diskDefrag:
        return Icons.storage;
      case CleanupType.full:
        return Icons.cleaning_services;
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
            Icon(
              Icons.error_outline,
              size: 48,
              color: Colors.red[400],
            ),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              style: TextStyle(
                color: isDark ? Colors.red[300] : Colors.red[700],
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
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              '暂无清理历史记录',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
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
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              ),
              Text(
                '共释放空间 ${_formatBytes(_cleanupHistory.fold(0, (sum, h) => sum + h.freedSpace))}',
                style: TextStyle(
                  color: Colors.green[600],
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
              return _buildCleanupHistoryCard(history, isDark);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCleanupHistoryCard(CleanupHistory history, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SysCard(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Row(
              children: [
                Semantics(
                  identifier: 'history_type_icon',
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getCleanupTypeColor(history.type).withAlpha(20),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getCleanupTypeIcon(history.type),
                    color: _getCleanupTypeColor(history.type),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getCleanupTitle(history.type),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        _getCleanupDescription(history.type, history.level),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Chip(
                  label: Text(
                    history.success ? '成功' : '失败',
                  ),
                  backgroundColor: history.success
                      ? Colors.green[100]
                      : Colors.red[100],
                  labelStyle: TextStyle(
                    color: history.success
                        ? Colors.green[700]
                        : Colors.red[700],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Divider(color: Colors.grey[200]),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 14,
                      color: Colors.grey[500],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _formatDuration(history.duration),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                if (history.freedSpace > 0) ...[
                  Row(
                    children: [
                      Icon(
                        Icons.delete_outline,
                        size: 14,
                        color: Colors.green[500],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '释放 ${_formatBytes(history.freedSpace)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.green[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 14,
                      color: Colors.grey[500],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _formatTimestamp(history.timestamp),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  String _getCleanupTitle(CleanupType type) {
    switch (type) {
      case CleanupType.memory:
        return '内存清理';
      case CleanupType.systemJunk:
        return '系统垃圾清理';
      case CleanupType.registry:
        return '注册表清理';
      case CleanupType.diskDefrag:
        return '磁盘碎片整理';
      case CleanupType.full:
        return '全面清理';
    }
  }
  
  String _getCleanupDescription(CleanupType type, CleanupLevel level) {
    String levelDesc = '';
    switch (level) {
      case CleanupLevel.light:
        levelDesc = '轻度';
        break;
      case CleanupLevel.medium:
        levelDesc = '中度';
        break;
      case CleanupLevel.deep:
        levelDesc = '深度';
        break;
    }
    
    switch (type) {
      case CleanupType.memory:
        return '释放系统内存资源';
      case CleanupType.systemJunk:
        return '$levelDesc清理系统垃圾文件';
      case CleanupType.registry:
        return '清理无效注册表项';
      case CleanupType.diskDefrag:
        return '整理磁盘碎片';
      case CleanupType.full:
        return '$levelDesc全面系统清理';
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final diff = now.difference(timestamp);

    if (diff.inMinutes < 1) {
      return '刚刚';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes}分钟前';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}小时前';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}天前';
    } else {
      return '${timestamp.year}-${timestamp.month.toString().padLeft(2, '0')}-${timestamp.day.toString().padLeft(2, '0')}';
    }
  }
}



