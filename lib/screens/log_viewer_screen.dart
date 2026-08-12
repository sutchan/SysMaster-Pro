// lib/screens/log_viewer_screen.dart v1.6.3
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/sysmaster_widgets.dart';

class LogViewerScreen extends StatefulWidget {
  const LogViewerScreen({super.key});

  @override
  State<LogViewerScreen> createState() => _LogViewerScreenState();
}

class _LogViewerScreenState extends State<LogViewerScreen> {
  final List<LogEntry> _logEntries = [];
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  String? _errorMessage;
  LogLevel _selectedLevel = LogLevel.all;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadLogs() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await Future.delayed(const Duration(milliseconds: 300));
      final mockLogs = _generateMockLogs();
      setState(() {
        _logEntries.clear();
        _logEntries.addAll(mockLogs);
        _isLoading = false;
      });
    } catch (e, stackTrace) {
      setState(() {
        _errorMessage = '加载日志失败: $e';
        _isLoading = false;
      });
    }
  }

  List<LogEntry> _generateMockLogs() {
    final now = DateTime.now();
    return [
      LogEntry(
        id: '1',
        timestamp: now.subtract(const Duration(minutes: 5)),
        level: LogLevel.info,
        source: 'MainApp',
        message: 'SysMaster-Pro 应用程序启动',
      ),
      LogEntry(
        id: '2',
        timestamp: now.subtract(const Duration(minutes: 4)),
        level: LogLevel.info,
        source: 'PerformanceMonitor',
        message: '性能监控服务已初始化',
      ),
      LogEntry(
        id: '3',
        timestamp: now.subtract(const Duration(minutes: 3)),
        level: LogLevel.info,
        source: 'MemoryCleaner',
        message: '内存清理服务已启动',
      ),
      LogEntry(
        id: '4',
        timestamp: now.subtract(const Duration(minutes: 2)),
        level: LogLevel.warning,
        source: 'NetworkMonitor',
        message: '网络速度测试超时，使用默认值',
      ),
      LogEntry(
        id: '5',
        timestamp: now.subtract(const Duration(minutes: 1)),
        level: LogLevel.info,
        source: 'SystemOptimizer',
        message: '系统优化检查完成，发现 3 个可优化项',
      ),
      LogEntry(
        id: '6',
        timestamp: now.subtract(const Duration(seconds: 30)),
        level: LogLevel.error,
        source: 'DiskAnalyzer',
        message: '无法访问磁盘 D: 的某些目录，权限被拒绝',
      ),
      LogEntry(
        id: '7',
        timestamp: now.subtract(const Duration(seconds: 20)),
        level: LogLevel.info,
        source: 'MaintenanceManager',
        message: '计划任务执行完成',
      ),
      LogEntry(
        id: '8',
        timestamp: now.subtract(const Duration(seconds: 10)),
        level: LogLevel.info,
        source: 'StartupManager',
        message: '启动项分析完成，发现 12 个启动项',
      ),
    ];
  }

  List<LogEntry> _getFilteredLogs() {
    return _logEntries.where((entry) {
      if (_selectedLevel != LogLevel.all && entry.level != _selectedLevel) {
        return false;
      }
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        return entry.message.toLowerCase().contains(query) ||
            entry.source.toLowerCase().contains(query);
      }
      return true;
    }).toList();
  }

  Color _getLevelColor(LogLevel level) {
    switch (level) {
      case LogLevel.info:
        return Colors.blue;
      case LogLevel.warning:
        return Colors.orange;
      case LogLevel.error:
        return Colors.red;
      case LogLevel.debug:
        return Colors.grey;
      case LogLevel.all:
        return Colors.blue;
    }
  }

  IconData _getLevelIcon(LogLevel level) {
    switch (level) {
      case LogLevel.info:
        return Icons.info;
      case LogLevel.warning:
        return Icons.warning;
      case LogLevel.error:
        return Icons.error;
      case LogLevel.debug:
        return Icons.bug_report;
      case LogLevel.all:
        return Icons.list;
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final diff = now.difference(timestamp);

    if (diff.inSeconds < 60) {
      return '刚刚';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes}分钟前';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}小时前';
    } else {
      return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final isDark = settingsProvider.settings.themeMode == 'dark';

    return Scaffold(
      key: const Key('screen-log-viewer'),
      appBar: AppBar(
        title: const Text('日志查看器'),
        actions: [
          IconButton(
            onPressed: _loadLogs,
            icon: const Icon(Icons.refresh),
            tooltip: '刷新',
          ),
          IconButton(
            onPressed: _showClearDialog,
            icon: const Icon(Icons.delete_sweep),
            tooltip: '清理日志',
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterBar(isDark),
          Expanded(child: _buildLogList(isDark)),
        ],
      ),
    );
  }

  Widget _buildFilterBar(bool isDark) {
    return Semantics(
      identifier: 'log_filter_bar',
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[800] : Colors.grey[100],
        border: Border(
          bottom: BorderSide(
            color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: '搜索日志...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              DropdownButton<LogLevel>(
                value: _selectedLevel,
                onChanged: (value) {
                  setState(() {
                    _selectedLevel = value ?? LogLevel.all;
                  });
                },
                items: [
                  DropdownMenuItem(
                    value: LogLevel.all,
                    child: const Text('全部'),
                  ),
                  DropdownMenuItem(
                    value: LogLevel.info,
                    child: const Text('信息'),
                  ),
                  DropdownMenuItem(
                    value: LogLevel.warning,
                    child: const Text('警告'),
                  ),
                  DropdownMenuItem(
                    value: LogLevel.error,
                    child: const Text('错误'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '共 ${_getFilteredLogs().length} 条日志',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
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
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.description,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              '无日志记录',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: filteredLogs.length,
      itemBuilder: (context, index) {
        final entry = filteredLogs[index];
        return _buildLogCard(entry, isDark);
      },
    );
  }

  Widget _buildLogCard(LogEntry entry, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SysCard(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              identifier: 'log_level_icon',
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: _getLevelColor(entry.level).withAlpha(10),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Icon(
                _getLevelIcon(entry.level),
                color: _getLevelColor(entry.level),
                size: 16,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        entry.source,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      Text(
                        _formatTimestamp(entry.timestamp),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    entry.message,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.grey[300] : Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showClearDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('清理日志'),
        content: const Text('确定要清除所有日志吗？此操作不可恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _logEntries.clear();
              });
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }
}

enum LogLevel {
  all,
  info,
  warning,
  error,
  debug,
}

class LogEntry {
  final String id;
  final DateTime timestamp;
  final LogLevel level;
  final String source;
  final String message;

  LogEntry({
    required this.id,
    required this.timestamp,
    required this.level,
    required this.source,
    required this.message,
  });
}
