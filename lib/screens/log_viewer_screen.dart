// lib/screens/log_viewer_screen.dart v1.7.1
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/sysmaster_widgets.dart';
import 'log_viewer/log_clear_dialog.dart';
import 'log_viewer/log_entry_tile.dart';
import 'log_viewer/log_filter_bar.dart';
import 'log_viewer/log_models.dart';
import 'log_viewer/log_viewer_utils.dart';
import 'log_viewer/mock_logs.dart';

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
      final mockLogs = generateMockLogs();
      setState(() {
        _logEntries.clear();
        _logEntries.addAll(mockLogs);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = '加载日志失败: $e';
        _isLoading = false;
      });
    }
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

  @override
  Widget build(BuildContext context) {
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final isDark = settingsProvider.settings.themeMode == 'dark';

    return Scaffold(
      key: const Key('screen-logs'),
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
    return LogFilterBar(
      isDark: isDark,
      searchController: _searchController,
      selectedLevel: _selectedLevel,
      logCount: _getFilteredLogs().length,
      onSearchChanged: (value) => setState(() => _searchQuery = value),
      onLevelChanged: (value) => setState(() => _selectedLevel = value),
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
        return LogEntryTile(entry: entry, isDark: isDark);
      },
    );
  }

  void _showClearDialog() {
    showClearLogDialog(
      context,
      () => setState(_logEntries.clear),
    );
  }
}
