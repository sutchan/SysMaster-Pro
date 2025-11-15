import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../modules/log_manager.dart' as log;

class LogViewerScreen extends StatefulWidget {
  const LogViewerScreen({super.key});

  @override
  State<LogViewerScreen> createState() => _LogViewerScreenState();
}

class _LogViewerScreenState extends State<LogViewerScreen> {
  List<log.LogEntry> _logs = [];
  List<log.LogEntry> _filteredLogs = [];
  String _searchQuery = '';
  String _selectedLogLevel = 'All';
  DateTimeRange? _dateRange;
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    try {
      setState(() {
        _isLoading = true;
      });
      try {
        log.LogManager.init();
      } catch (_) {}
      _logs = await log.LogManager.getRecentLogs(1000);
      _applyFilters();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('鍔犺浇鏃ュ織閿欒: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _applyFilters() {
    _filteredLogs = _logs.where((entry) {
      if (_selectedLogLevel != 'All') {
        log.LogLevel? level;
        switch (_selectedLogLevel.toLowerCase()) {
          case 'debug':
            level = log.LogLevel.debug;
            break;
          case 'info':
            level = log.LogLevel.info;
            break;
          case 'warning':
            level = log.LogLevel.warning;
            break;
          case 'error':
            level = log.LogLevel.error;
            break;
          case 'fatal':
            level = log.LogLevel.fatal;
            break;
        }
        if (level != null && entry.level != level) return false;
      }
      if (_dateRange != null) {
        if (entry.timestamp.isBefore(_dateRange!.start) ||
            entry.timestamp.isAfter(_dateRange!.end)) {
          return false;
        }
      }
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        if (!entry.message.toLowerCase().contains(q) &&
            !entry.source.toLowerCase().contains(q) &&
            !entry.level.name.toLowerCase().contains(q)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  void _clearFilters() {
    setState(() {
      _searchQuery = '';
      _searchController.clear();
      _selectedLogLevel = 'All';
      _dateRange = null;
      _applyFilters();
    });
  }

  Color _getLogLevelColor(String level) {
    switch (level.toLowerCase()) {
      case 'error':
      case 'fatal':
        return Colors.red;
      case 'warning':
        return Colors.orange;
      case 'info':
        return Colors.blue;
      case 'debug':
        return Colors.green;
      default:
        return Colors.black;
    }
  }

  Future<void> _showDateRangePicker() async {
    if (!mounted) return;
    final NavigatorState nav = Navigator.of(context);
    final DateTime now = DateTime.now();
    final DateTime firstDate = now.subtract(const Duration(days: 30));
    final DateTimeRange? result = await _selectDateRange(nav, now, firstDate);
    if (result != null && mounted) {
      setState(() {
        _dateRange = result;
        _applyFilters();
      });
    }
  }

  Future<DateTimeRange?> _selectDateRange(
      NavigatorState navigator, DateTime now, DateTime firstDate) async {
    if (!mounted) return null;
    final DateTime? startDate = await showDatePicker(
      context: navigator.context,
      initialDate: _dateRange?.start ?? now.subtract(const Duration(days: 7)),
      firstDate: firstDate,
      lastDate: now,
      helpText: '閫夋嫨寮€濮嬫棩鏈?',
    );
    if (startDate == null || !mounted) return null;
    final DateTime? endDate = await showDatePicker(
      context: navigator.context,
      initialDate: _dateRange?.end ?? now,
      firstDate: startDate,
      lastDate: now,
      helpText: '閫夋嫨缁撴潫鏃ユ湡',
    );
    if (endDate == null || !mounted) return null;
    return DateTimeRange(
      start: startDate,
      end: endDate.add(const Duration(days: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('鏃ュ織鏌ョ湅鍣?'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadLogs,
            tooltip: '鏇存柊鏃ュ織',
          ),
          IconButton(
            icon: const Icon(Icons.filter_alt),
            onPressed: _clearFilters,
            tooltip: '娓呴櫎绛涢€?',
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: _clearAllLogs,
            tooltip: '娓呯┖鎵€鏈夋棩蹇?',
            color: Colors.red,
          ),
        ],
      ),
      body: Column(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      labelText: '鎼滅储鏃ュ織',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                        _applyFilters();
                      });
                    },
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _selectedLogLevel,
                          decoration:
                              const InputDecoration(labelText: '鏃ュ織绛夌骇'),
                          items: [
                            'All',
                            'Error',
                            'Warning',
                            'Info',
                            'Debug',
                            'Fatal',
                          ]
                              .map((level) => DropdownMenuItem(
                                    value: level,
                                    child: Text(level),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                _selectedLogLevel = value;
                                _applyFilters();
                              });
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _showDateRangePicker,
                        child: const Text('閫夋嫨鏃ユ湡鑼冨洿'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredLogs.isEmpty
                    ? const Center(child: Text('娌℃湁鎵惧埌鏃ュ織鏉＄洰'))
                    : ListView.builder(
                        itemCount: _filteredLogs.length,
                        itemBuilder: (context, index) {
                          final item = _filteredLogs[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 8.0, vertical: 4.0),
                            elevation: 2,
                            child: ListTile(
                              title: Text(item.message,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis),
                              subtitle: Text(
                                '${DateFormat('yyyy-MM-dd HH:mm:ss').format(item.timestamp)} [${item.source}]',
                                style: const TextStyle(fontSize: 12),
                              ),
                              textColor:
                                  _getLogLevelColor(item.level.name),
                              dense: true,
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (dialogContext) => AlertDialog(
                                    title: Text(
                                        '${item.level.name.toUpperCase()} - ${item.source}'),
                                    content: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                            '鏃堕棿: ${DateFormat('yyyy-MM-dd HH:mm:ss.SSS').format(item.timestamp)}'),
                                        const SizedBox(height: 8),
                                        const Text('鍐呭:',
                                            style: TextStyle(
                                                fontWeight:
                                                    FontWeight.bold)),
                                        Text(item.message),
                                      ],
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(dialogContext),
                                        child: const Text('鍏抽棴'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Future<void> _clearAllLogs() async {
    try {
      showDialog(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('纭娓呯┖鏃ュ織'),
          content:
              const Text('纭瑕佹竻绌烘墍鏈夋棩蹇楁枃浠跺悧锛熸鎿嶄綔涓嶅彲鎾ら攢銆?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('鍙栨秷'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                if (mounted) {
                  setState(() {
                    _isLoading = true;
                  });
                  await log.LogManager.clearAllLogs();
                  _logs = [];
                  _applyFilters();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('鎵€鏈夋棩蹇楀凡娓呯┖')),
                    );
                    setState(() {
                      _isLoading = false;
                    });
                  }
                }
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('纭'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('娓呯┖鏃ュ織閿欒: $e')),
        );
      }
    }
  }
}
