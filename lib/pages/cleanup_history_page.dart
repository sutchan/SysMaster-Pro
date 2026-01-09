// 鏂囦欢鍚? cleanup_history_page.dart
// 鐗堟湰: 1.0.11
// 鏇存柊鏃ユ湡: 2025-12-29
// 浣滆€? Trae AI Assistant
// 鎻忚堪: SysMaster-Pro 娓呯悊鍘嗗彶椤甸潰
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/settings_provider.dart';

class CleanupHistoryPage extends StatefulWidget {
  const CleanupHistoryPage({Key? key}) : super(key: key);

  @override
  State<CleanupHistoryPage> createState() => _CleanupHistoryPageState();
}

class _CleanupHistoryPageState extends State<CleanupHistoryPage> {
  final List<CleanupRecord> _cleanupRecords = [];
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
      await Future.delayed(const Duration(milliseconds: 500));
      final mockRecords = _generateMockRecords();
      setState(() {
        _cleanupRecords.clear();
        _cleanupRecords.addAll(mockRecords);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = '鍔犺浇娓呯悊鍘嗗彶澶辫触: $e';
        _isLoading = false;
      });
    }
  }

  List<CleanupRecord> _generateMockRecords() {
    final now = DateTime.now();
    return [
      CleanupRecord(
        id: '1',
        type: CleanupType.memory,
        title: '鍐呭瓨娓呯悊',
        description: '閲婃斁绯荤粺鍐呭瓨璧勬簮',
        freedSpace: 512 * 1024 * 1024,
        duration: const Duration(seconds: 5),
        timestamp: now.subtract(const Duration(hours: 1)),
        status: CleanupStatus.success,
      ),
      CleanupRecord(
        id: '2',
        type: CleanupType.system,
        title: '绯荤粺鍨冨溇娓呯悊',
        description: '娓呯悊涓存椂鏂囦欢鍜岀紦瀛?,
        freedSpace: 2 * 1024 * 1024 * 1024,
        duration: const Duration(seconds: 15),
        timestamp: now.subtract(const Duration(hours: 3)),
        status: CleanupStatus.success,
      ),
      CleanupRecord(
        id: '3',
        type: CleanupType.registry,
        title: '娉ㄥ唽琛ㄦ竻鐞?,
        description: '淇娉ㄥ唽琛ㄩ敊璇?,
        freedSpace: 128 * 1024 * 1024,
        duration: const Duration(seconds: 30),
        timestamp: now.subtract(const Duration(days: 1)),
        status: CleanupStatus.success,
      ),
      CleanupRecord(
        id: '4',
        type: CleanupType.browser,
        title: '娴忚鍣ㄧ紦瀛樻竻鐞?,
        description: '娓呯悊娴忚鍣ㄧ紦瀛樺拰Cookie',
        freedSpace: 256 * 1024 * 1024,
        duration: const Duration(seconds: 8),
        timestamp: now.subtract(const Duration(days: 1)),
        status: CleanupStatus.success,
      ),
      CleanupRecord(
        id: '5',
        type: CleanupType.startup,
        title: '鍚姩椤逛紭鍖?,
        description: '浼樺寲绯荤粺鍚姩椤?,
        freedSpace: 0,
        duration: const Duration(seconds: 12),
        timestamp: now.subtract(const Duration(days: 2)),
        status: CleanupStatus.success,
      ),
    ];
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
      return '${minutes}鍒?{seconds}绉?;
    }
    return '${seconds}绉?;
  }

  Color _getCleanupTypeColor(CleanupType type) {
    switch (type) {
      case CleanupType.memory:
        return Colors.blue;
      case CleanupType.system:
        return Colors.green;
      case CleanupType.registry:
        return Colors.orange;
      case CleanupType.browser:
        return Colors.purple;
      case CleanupType.startup:
        return Colors.red;
      case CleanupType.network:
        return Colors.teal;
      case CleanupType.disk:
        return Colors.indigo;
    }
  }

  IconData _getCleanupTypeIcon(CleanupType type) {
    switch (type) {
      case CleanupType.memory:
        return Icons.memory;
      case CleanupType.system:
        return Icons.cleaning_services;
      case CleanupType.registry:
        return Icons.build;
      case CleanupType.browser:
        return Icons.web;
      case CleanupType.startup:
        return Icons.launch;
      case CleanupType.network:
        return Icons.network_check;
      case CleanupType.disk:
        return Icons.storage;
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final isDark = settingsProvider.settings.themeMode == 'dark';

    return Scaffold(
      appBar: AppBar(
        title: const Text('娓呯悊鍘嗗彶'),
        actions: [
          IconButton(
            onPressed: _loadCleanupHistory,
            icon: const Icon(Icons.refresh),
            tooltip: '鍒锋柊',
          ),
        ],
      ),
      body: _buildBody(isDark),
    );
  }

  Widget _buildBody(bool isDark) {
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
              onPressed: _loadCleanupHistory,
              icon: const Icon(Icons.refresh),
              label: const Text('閲嶈瘯'),
            ),
          ],
        ),
      );
    }

    if (_cleanupRecords.isEmpty) {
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
              '鏆傛棤娓呯悊鍘嗗彶璁板綍',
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
                '鍏?${_cleanupRecords.length} 鏉¤褰?,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              ),
              Text(
                '鍏遍噴鏀剧┖闂? ${_formatBytes(_cleanupRecords.fold(0, (sum, r) => sum + r.freedSpace))}',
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
            itemCount: _cleanupRecords.length,
            itemBuilder: (context, index) {
              final record = _cleanupRecords[index];
              return _buildCleanupRecordCard(record, isDark);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCleanupRecordCard(CleanupRecord record, bool isDark) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _getCleanupTypeColor(record.type).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getCleanupTypeIcon(record.type),
                    color: _getCleanupTypeColor(record.type),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        record.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        record.description,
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
                    record.status == CleanupStatus.success ? '鎴愬姛' : '澶辫触',
                  ),
                  backgroundColor: record.status == CleanupStatus.success
                      ? Colors.green[100]
                      : Colors.red[100],
                  labelStyle: TextStyle(
                    color: record.status == CleanupStatus.success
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
                      _formatDuration(record.duration),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                if (record.freedSpace > 0) ...[
                  Row(
                    children: [
                      Icon(
                        Icons.delete_outline,
                        size: 14,
                        color: Colors.green[500],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '閲婃斁 ${_formatBytes(record.freedSpace)}',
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
                      _formatTimestamp(record.timestamp),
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

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final diff = now.difference(timestamp);

    if (diff.inMinutes < 1) {
      return '鍒氬垰';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes}鍒嗛挓鍓?;
    } else if (diff.inHours < 24) {
      return '${diff.inHours}灏忔椂鍓?;
    } else if (diff.inDays < 7) {
      return '${diff.inDays}澶╁墠';
    } else {
      return '${timestamp.year}-${timestamp.month.toString().padLeft(2, '0')}-${timestamp.day.toString().padLeft(2, '0')}';
    }
  }
}

enum CleanupType {
  memory,
  system,
  registry,
  browser,
  startup,
  network,
  disk,
}

enum CleanupStatus {
  success,
  failed,
  cancelled,
}

class CleanupRecord {
  final String id;
  final CleanupType type;
  final String title;
  final String description;
  final int freedSpace;
  final Duration duration;
  final DateTime timestamp;
  final CleanupStatus status;

  CleanupRecord({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.freedSpace,
    required this.duration,
    required this.timestamp,
    required this.status,
  });
}

