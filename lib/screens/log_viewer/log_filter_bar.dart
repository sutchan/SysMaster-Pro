// lib/screens/log_viewer/log_filter_bar.dart v1.7.3
// 日志查看器的筛选栏组件（从 log_viewer_screen.dart 抽离）。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/screens/log_viewer/log_models.dart';

/// 日志筛选栏：搜索框 + 级别下拉 + 日志计数。
class LogFilterBar extends StatelessWidget {
  final bool isDark;
  final TextEditingController searchController;
  final LogLevel selectedLevel;
  final int logCount;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<LogLevel> onLevelChanged;

  const LogFilterBar({
    super.key,
    required this.isDark,
    required this.searchController,
    required this.selectedLevel,
    required this.logCount,
    required this.onSearchChanged,
    required this.onLevelChanged,
  });

  @override
  Widget build(BuildContext context) {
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
                    controller: searchController,
                    onChanged: onSearchChanged,
                    decoration: InputDecoration(
                      hintText: '搜索日志...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                DropdownButton<LogLevel>(
                  value: selectedLevel,
                  onChanged: (value) =>
                      onLevelChanged(value ?? LogLevel.all),
                  items: const [
                    DropdownMenuItem(
                      value: LogLevel.all,
                      child: Text('全部'),
                    ),
                    DropdownMenuItem(
                      value: LogLevel.debug,
                      child: Text('调试'),
                    ),
                    DropdownMenuItem(
                      value: LogLevel.info,
                      child: Text('信息'),
                    ),
                    DropdownMenuItem(
                      value: LogLevel.warning,
                      child: Text('警告'),
                    ),
                    DropdownMenuItem(
                      value: LogLevel.error,
                      child: Text('错误'),
                    ),
                    DropdownMenuItem(
                      value: LogLevel.critical,
                      child: Text('严重'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '共 $logCount 条日志',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
