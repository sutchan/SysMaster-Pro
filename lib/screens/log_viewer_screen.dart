// lib/screens/log_viewer_screen.dart v1.8.55
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:sysmaster_pro/providers/settings_provider.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/screens/log_viewer/log_clear_dialog.dart';
import 'package:sysmaster_pro/screens/log_viewer/log_entry_tile.dart';
import 'package:sysmaster_pro/screens/log_viewer/log_filter_bar.dart';
import 'package:sysmaster_pro/screens/log_viewer/log_viewer_utils.dart';

class LogViewerScreen extends StatefulWidget {
  const LogViewerScreen({super.key});

  @override
  State<LogViewerScreen> createState() => _LogViewerScreenState();
}

class _LogViewerScreenState extends State<LogViewerScreen> {
  final TextEditingController _searchController = TextEditingController();
  final LogManager _logManager = LogManager();

  bool _isLoading = true;
  String? _errorMessage;
  LogLevel? _selectedLevel;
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

  // 从 LogManager 单例读取内存日志（应用运行期累计），并兜底读取当日落盘日志文件。
  Future<void> _loadLogs() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // 内存中的实时日志（LogManager 单例已在 main.dart 初始化并持续记录）。
      final entries = List<LogEntry>.from(_logManager.logEntries);

      // 若内存日志为空（如刚启动尚未产生），兜底读取当日落盘日志文件，
      // 避免"无日志"空状态掩盖历史记录。
      if (entries.isEmpty) {
        entries.addAll(await _readLogFileFallback());
      }

      // 以只读快照持有，避免后续过滤时改动单例内部状态。
      _snapshot = entries.reversed.toList();
      setState(() {
        _isLoading = false;
      });
    } on Exception catch (e) {
      setState(() {
        _errorMessage = '加载日志失败: $e';
        _isLoading = false;
      });
    }
  }

  // 兜底：读取当日日志文件（app_YYYY-MM-DD.log，每行一个 JSON）。
  // SEC-009：仅用于展示，读取失败静默忽略，不暴露路径细节。
  Future<List<LogEntry>> _readLogFileFallback() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final dateStr = DateTime.now().toString().split(' ')[0];
      final file = File('${dir.path}/logs/app_$dateStr.log');
      if (!await file.exists()) return const [];
      final lines = await file.readAsLines();
      final List<LogEntry> result = [];
      for (final line in lines) {
        if (line.trim().isEmpty) continue;
        try {
          result.add(LogEntry.fromJson(jsonDecode(line) as Map<String, dynamic>));
        } on Exception {
          // 跳过单行解析失败的脏数据，不影响整体展示。
        }
      }
      return result;
    } on Exception {
      return const [];
    }
  }

  List<LogEntry> _snapshot = const [];

  List<LogEntry> _getFilteredLogs() {
    return _snapshot.where((entry) {
      if (_selectedLevel != null && entry.level != _selectedLevel) {
        return false;
      }
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        return entry.message.toLowerCase().contains(query) ||
            entry.tag.toLowerCase().contains(query);
      }
      return true;
    }).toList();
  }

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
        SysToast.show(
          context,
          '导出失败：路径不合法或写入被拒绝',
          type: SysToastType.error,
        );
      }
    } on Exception catch (e) {
      if (!mounted) return;
      SysToast.show(context, '导出失败: $e', type: SysToastType.error);
    }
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
            onPressed: _exportLogs,
            icon: const Icon(Icons.download),
            tooltip: '导出日志',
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
            Icon(Icons.error_outline, size: 48, color: Colors.red[400]),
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
      setState(() => _snapshot = const []);
    });
  }
}
