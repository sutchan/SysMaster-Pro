// lib/screens/process_manager_parts.dart v1.6.0
import 'package:flutter/material.dart';
import '../models/process_info.dart';
import '../l10n/app_localizations.dart';

// 进程详情对话框
Future<void> showProcessDetailDialog(
  BuildContext context,
  ProcessInfo process,
) async {
  final l10n = AppLocalizations.of(context);
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(process.name),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _DetailRow(l10n?.colPid ?? 'PID', '${process.pid}'),
            _DetailRow(l10n?.colName ?? '名称', process.name),
            _DetailRow(l10n?.pathLabel ?? '路径', process.path),
            _DetailRow(l10n?.colCpu ?? 'CPU',
                '${process.cpuUsage.toStringAsFixed(1)}%'),
            _DetailRow(l10n?.colMemory ?? '内存',
                _formatBytes(process.memoryUsage)),
            _DetailRow(l10n?.usernameLabel ?? '用户', process.username),
            _DetailRow(l10n?.descriptionLabel ?? '描述', process.description),
            _DetailRow(l10n?.startTimeLabel ?? '启动时间',
                process.startTime.toString()),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n?.close ?? '关闭'),
        ),
      ],
    ),
  );
}

// 优先级选择对话框
Future<ProcessPriority?> showPriorityDialog(
  BuildContext context,
  ProcessPriority current,
) async {
  final l10n = AppLocalizations.of(context);
  final options = <ProcessPriority, String>{
    ProcessPriority.idle: l10n?.priorityIdle ?? '空闲',
    ProcessPriority.belowNormal: l10n?.priorityBelowNormal ?? '低于标准',
    ProcessPriority.normal: l10n?.priorityNormal ?? '标准',
    ProcessPriority.aboveNormal: l10n?.priorityAboveNormal ?? '高于标准',
    ProcessPriority.high: l10n?.priorityHigh ?? '高',
    ProcessPriority.realTime: l10n?.priorityRealTime ?? '实时',
  };
  ProcessPriority? selected = current;
  return showDialog<ProcessPriority>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n?.setPriority ?? '设置优先级'),
      content: StatefulBuilder(
        builder: (context, setState) => Column(
          mainAxisSize: MainAxisSize.min,
          children: options.entries
              .map(
                (e) => RadioListTile<ProcessPriority>(
                  title: Text(e.value),
                  value: e.key,
                  groupValue: selected,
                  onChanged: (v) => setState(() => selected = v),
                ),
              )
              .toList(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(null),
          child: Text(l10n?.cancel ?? '取消'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(selected),
          child: Text(l10n?.confirm ?? '确定'),
        ),
      ],
    ),
  );
}

// 终止进程确认对话框
Future<bool?> showTerminateConfirmDialog(
  BuildContext context,
  String processName,
) async {
  final l10n = AppLocalizations.of(context);
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n?.terminate ?? '终止进程'),
      content: Text(
        '${l10n?.terminateConfirm ?? '确定要终止进程'} "$processName"?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n?.cancel ?? '取消'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n?.terminate ?? '终止'),
        ),
      ],
    ),
  );
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 72,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

String _formatBytes(int bytes) {
  if (bytes <= 0) return '0 B';
  const units = ['B', 'KB', 'MB', 'GB'];
  var size = bytes.toDouble();
  var i = 0;
  while (size >= 1024 && i < units.length - 1) {
    size /= 1024;
    i++;
  }
  return '${size.toStringAsFixed(1)} ${units[i]}';
}
