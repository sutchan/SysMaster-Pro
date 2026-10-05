import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/system_models.dart';
import '../theme/app_theme.dart';
import '../widgets/fluent_widgets.dart';

class LogsScreen extends StatefulWidget {
  final List<LogRecord> logs;
  final VoidCallback onClearLogs;

  const LogsScreen({
    super.key,
    required this.logs,
    required this.onClearLogs,
  });

  @override
  State<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends State<LogsScreen> {
  String _levelFilter = 'ALL';
  String _searchQuery = '';

  List<LogRecord> get filteredLogs {
    return widget.logs.where((l) {
      if (_levelFilter == 'INFO' && l.level != LogLevel.info) return false;
      if (_levelFilter == 'SUCCESS' && l.level != LogLevel.success) return false;
      if (_levelFilter == 'WARN' && l.level != LogLevel.warning) return false;
      if (_levelFilter == 'ERROR' && l.level != LogLevel.error) return false;

      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        return l.message.toLowerCase().contains(q) || l.module.toLowerCase().contains(q);
      }
      return true;
    }).toList();
  }

  /// 当前已生成的报告正文（供「复制」按钮取用）。
  String? _lastReport;

  /// 真实写入系统剪贴板。
  ///
  /// 修复前此按钮只弹 SnackBar 宣称「已成功复制」却从未调用 Clipboard，
  /// 属于对用户的虚假成功提示——用户粘出来的是旧内容。
  Future<void> _copyReport(String report) async {
    final messenger = ScaffoldMessenger.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    try {
      await Clipboard.setData(ClipboardData(text: report));
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text('诊断报告已复制到剪贴板（${report.length} 字符）'),
          backgroundColor: isDark ? AppTheme.successGreen : null,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('复制失败：$e'), backgroundColor: AppTheme.dangerRose),
      );
    }
  }

  void _exportReport() {
    final buffer = StringBuffer();
    buffer.writeln('# SysMaster-Pro 系统维护与健康诊断报告');
    buffer.writeln('生成时间: ${DateTime.now().toIso8601String()}');
    buffer.writeln('日志总条数: ${widget.logs.length}');
    buffer.writeln('\n## 操作与审计流水记录\n');

    for (var log in widget.logs) {
      buffer.writeln('- [${log.timestamp.toIso8601String()}] [${log.level.name.toUpperCase()}] [${log.module}] ${log.message}');
    }

    final reportStr = buffer.toString();
    setState(() => _lastReport = reportStr);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.assessment, color: AppTheme.primaryLight),
            SizedBox(width: 8),
            Text('系统健康与审计诊断报告'),
          ],
        ),
        content: SizedBox(
          width: 550,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('已自动生成标准 Markdown 格式排障报告，便于技术归档与排错分析：', style: TextStyle(fontSize: 12)),
              const SizedBox(height: 10),
              Container(
                height: 240,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: SingleChildScrollView(
                  child: SelectableText(
                    reportStr,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('关闭')),
          ElevatedButton.icon(
            onPressed: () {
              final report = _lastReport;
              if (report == null) return;
              Navigator.pop(ctx);
              _copyReport(report);
            },
            icon: const Icon(Icons.copy, size: 14),
            label: const Text('一键复制报告'),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryBlue, foregroundColor: Colors.white),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 顶部栏
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                const Icon(Icons.history_edu, size: 20, color: AppTheme.primaryLight),
                const SizedBox(width: 8),
                const Text('系统维护与操作审计日志', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const Spacer(),
                // 搜索框
                SizedBox(
                  width: 180,
                  height: 32,
                  child: TextField(
                    onChanged: (val) => setState(() => _searchQuery = val),
                    decoration: InputDecoration(
                      hintText: '搜索日志内容...',
                      hintStyle: const TextStyle(fontSize: 11),
                      prefixIcon: const Icon(Icons.search, size: 14),
                      contentPadding: EdgeInsets.zero,
                      filled: true,
                      fillColor: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.03),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: BorderSide(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
                      ),
                    ),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: _exportReport,
                  icon: const Icon(Icons.download, size: 13),
                  label: const Text('导出报告'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: widget.onClearLogs,
                  icon: const Icon(Icons.delete_outline, size: 13),
                  label: const Text('清空日志'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 过滤器
          Row(
            children: [
              _buildFilter('全部 (${widget.logs.length})', 'ALL'),
              const SizedBox(width: 8),
              _buildFilter('成功', 'SUCCESS', color: AppTheme.successGreen),
              const SizedBox(width: 8),
              _buildFilter('信息', 'INFO', color: AppTheme.infoBlue),
              const SizedBox(width: 8),
              _buildFilter('警告', 'WARN', color: AppTheme.warningAmber),
              const SizedBox(width: 8),
              _buildFilter('错误', 'ERROR', color: AppTheme.dangerRose),
            ],
          ),
          const SizedBox(height: 12),

          // 日志流水表格
          Expanded(
            child: filteredLogs.isEmpty
                ? const Center(child: Text('暂无相关日志记录'))
                : ListView.separated(
                    itemCount: filteredLogs.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 6),
                    itemBuilder: (context, index) {
                      final log = filteredLogs[index];
                      final timeStr = '${log.timestamp.hour.toString().padLeft(2, '0')}:${log.timestamp.minute.toString().padLeft(2, '0')}:${log.timestamp.second.toString().padLeft(2, '0')}';

                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
                        ),
                        child: Row(
                          children: [
                            Text(
                              timeStr,
                              style: TextStyle(
                                fontSize: 12,
                                fontFamily: 'monospace',
                                color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
                              ),
                            ),
                            const SizedBox(width: 12),
                            _buildLevelBadge(log.level),
                            const SizedBox(width: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.04),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                log.module,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                log.message,
                                style: const TextStyle(fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilter(String label, String value, {Color? color}) {
    final isSelected = _levelFilter == value;
    return ChoiceChip(
      label: Text(label, style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      selected: isSelected,
      onSelected: (_) => setState(() => _levelFilter = value),
      selectedColor: (color ?? AppTheme.primaryBlue).withValues(alpha: 0.2),
      backgroundColor: Colors.transparent,
      side: BorderSide(color: isSelected ? (color ?? AppTheme.primaryBlue) : AppTheme.darkBorder),
    );
  }

  Widget _buildLevelBadge(LogLevel level) {
    switch (level) {
      case LogLevel.success:
        return const StatusBadge(text: 'SUCCESS', color: AppTheme.successGreen);
      case LogLevel.info:
        return const StatusBadge(text: 'INFO', color: AppTheme.infoBlue);
      case LogLevel.warning:
        return const StatusBadge(text: 'WARN', color: AppTheme.warningAmber);
      case LogLevel.error:
        return const StatusBadge(text: 'ERROR', color: AppTheme.dangerRose);
    }
  }
}
