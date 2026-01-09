// 鏂囦欢鍚? log_viewer_page.dart
// 鐗堟湰: 1.0.11
// 鏇存柊鏃ユ湡: 2025-12-29
// 浣滆€? Trae AI Assistant
// 鎻忚堪: SysMaster-Pro 鏃ュ織鏌ョ湅鍣ㄩ〉闈?import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/settings_provider.dart';

class LogViewerPage extends StatefulWidget {
  const LogViewerPage({Key? key}) : super(key: key);

  @override
  State<LogViewerPage> createState() => _LogViewerPageState();
}

class _LogViewerPageState extends State<LogViewerPage> {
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
    } catch (e) {
      setState(() {
        _errorMessage = '鍔犺浇鏃ュ織澶辫触: $e';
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
        message: 'SysMaster-Pro 搴旂敤绋嬪簭鍚姩',
      ),
      LogEntry(
        id: '2',
        timestamp: now.subtract(const Duration(minutes: 4)),
        level: LogLevel.info,
        source: 'PerformanceMonitor',
        message: '鎬ц兘鐩戞帶鏈嶅姟宸插垵濮嬪寲',
      ),
      LogEntry(
        id: '3',
        timestamp: now.subtract(const Duration(minutes: 3)),
        level: LogLevel.info,
        source: 'MemoryCleaner',
        message: '鍐呭瓨娓呯悊鏈嶅姟宸插惎鍔?,
      ),
      LogEntry(
        id: '4',
        timestamp: now.subtract(const Duration(minutes: 2)),
        level: LogLevel.warning,
        source: 'NetworkMonitor',
        message: '缃戠粶閫熷害妫€娴嬭秴鏃讹紝浣跨敤榛樿鏁板€?,
      ),
      LogEntry(
        id: '5',
        timestamp: now.subtract(const Duration(minutes: 1)),
        level: LogLevel.info,
        source: 'SystemOptimizer',
        message: '绯荤粺浼樺寲妫€鏌ュ畬鎴愶紝鍙戠幇 3 涓彲浼樺寲椤?,
      ),
      LogEntry(
        id: '6',
        timestamp: now.subtract(const Duration(seconds: 30)),
        level: LogLevel.error,
        source: 'DiskAnalyzer',
        message: '鏃犳硶璁块棶纾佺洏 D: 鐨勬煇浜涚洰褰曪紝鏉冮檺琚嫆缁?,
      ),
      LogEntry(
        id: '7',
        timestamp: now.subtract(const Duration(seconds: 20)),
        level: LogLevel.info,
        source: 'MaintenanceManager',
        message: '璁″垝浠诲姟鎵ц瀹屾垚',
      ),
      LogEntry(
        id: '8',
        timestamp: now.subtract(const Duration(seconds: 10)),
        level: LogLevel.info,
        source: 'StartupManager',
        message: '鍚姩椤瑰垎鏋愬畬鎴愶紝鍙戠幇 12 涓惎鍔ㄩ」',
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
      return '鍒氬垰';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes}鍒嗛挓鍓?;
    } else if (diff.inHours < 24) {
      return '${diff.inHours}灏忔椂鍓?;
    } else {
      return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final isDark = settingsProvider.settings.themeMode == 'dark';

    return Scaffold(
      appBar: AppBar(
        title: const Text('鏃ュ織鏌ョ湅鍣?),
        actions: [
          IconButton(
            onPressed: _loadLogs,
            icon: const Icon(Icons.refresh),
            tooltip: '鍒锋柊',
          ),
          IconButton(
            onPressed: _showClearDialog,
            icon: const Icon(Icons.delete_sweep),
            tooltip: '娓呴櫎鏃ュ織',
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
    return Container(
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
                    hintText: '鎼滅储鏃ュ織...',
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
                    child: const Text('鍏ㄩ儴'),
                  ),
                  DropdownMenuItem(
                    value: LogLevel.info,
                    child: const Text('淇℃伅'),
                  ),
                  DropdownMenuItem(
                    value: LogLevel.warning,
                    child: const Text('璀﹀憡'),
                  ),
                  DropdownMenuItem(
                    value: LogLevel.error,
                    child: const Text('閿欒'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '鍏?${_getFilteredLogs().length} 鏉℃棩蹇?,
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
      return const Center(child: CircularProgressIndicator());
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
            ElevatedButton.icon(
              onPressed: _loadLogs,
              icon: const Icon(Icons.refresh),
              label: const Text('閲嶈瘯'),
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
              '鏆傛棤鏃ュ織璁板綍',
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
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: _getLevelColor(entry.level).withValues(alpha: 0.1),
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
        title: const Text('娓呴櫎鏃ュ織'),
        content: const Text('纭畾瑕佹竻闄ゆ墍鏈夋棩蹇楀悧锛熸鎿嶄綔涓嶅彲鎭㈠銆?),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('鍙栨秷'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _logEntries.clear();
              });
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('纭畾'),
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

