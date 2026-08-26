// lib/screens/log_viewer/log_entry_tile.dart v1.7.1
// 日志条目卡片组件（从 log_viewer_screen.dart 抽离）。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';
import 'package:sysmaster_pro/screens/log_viewer/log_models.dart';
import 'package:sysmaster_pro/screens/log_viewer/log_viewer_utils.dart';

/// 单条日志的卡片展示。
class LogEntryTile extends StatelessWidget {
  final LogEntry entry;
  final bool isDark;

  const LogEntryTile({super.key, required this.entry, required this.isDark});

  @override
  Widget build(BuildContext context) {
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
                    color: levelColor(entry.level).withAlpha(10),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Icon(
                    levelIcon(entry.level),
                    color: levelColor(entry.level),
                    size: 16,
                  ),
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
                          formatTimestamp(entry.timestamp),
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
      ),
    );
  }
}
