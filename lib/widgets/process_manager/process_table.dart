// 进程表格：列表展示进程信息并提供分析/终止行操作。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/models/process_info.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';
import 'process_helpers.dart';

/// 进程表格组件。
class ProcessTable extends StatelessWidget {
  /// 进程列表（已过滤/排序）。
  final List<ProcessInfo> processes;
  /// 分析进程回调（参数为 PID）。
  final ValueChanged<int> onAnalyze;
  /// 终止进程回调。
  final Future<void> Function(ProcessInfo process) onTerminate;

  const ProcessTable({
    super.key,
    required this.processes,
    required this.onAnalyze,
    required this.onTerminate,
  });

  @override
  Widget build(BuildContext context) {
    // SysTable 内部使用 ListView.builder 懒加载，需置于有界高度（父级 Expanded）；
    // 此处仅保留外边距，不再包 SingleChildScrollView。
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: SysTable<ProcessInfo>(
        rows: processes,
        // PID 作为行稳定 Key：排序/刷新时框架可正确复用行元素
        rowKey: (p) => p.pid,
        columns: [
          SysTableColumn<ProcessInfo>(
            '进程',
            flex: 3,
            cellBuilder: (_, p) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        p.name,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    SysBadge(
                      label: processStatusText(p.status),
                      variant: processStatusBadge(p.status),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SysTableColumn<ProcessInfo>(
            'CPU',
            numeric: true,
            cellBuilder: (_, p) => Text(
              '${p.cpuUsage.toStringAsFixed(1)}%',
              style: const TextStyle(fontSize: 12.5),
            ),
          ),
          SysTableColumn<ProcessInfo>(
            '内存',
            numeric: true,
            cellBuilder: (_, p) => Text(
              formatProcessMemory(p.memoryUsage),
              style: const TextStyle(fontSize: 12.5),
            ),
          ),
          SysTableColumn<ProcessInfo>(
            'PID',
            numeric: true,
            cellBuilder: (_, p) =>
                Text('${p.pid}', style: const TextStyle(fontSize: 12.5)),
          ),
          SysTableColumn<ProcessInfo>(
            '用户',
            cellBuilder: (_, p) => Text(
              p.username,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12.5),
            ),
          ),
        ],
        rowActions: (context, p) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.search, size: 18),
              tooltip: '分析',
              onPressed: () => onAnalyze(p.pid),
            ),
            const SizedBox(width: 4),
            SysButton(
              variant: SysButtonVariant.destructive,
              size: SysButtonSize.icon,
              leadingIcon: const Icon(Icons.stop_circle, size: 18),
              onPressed: () => onTerminate(p),
            ),
          ],
        ),
      ),
    );
  }
}