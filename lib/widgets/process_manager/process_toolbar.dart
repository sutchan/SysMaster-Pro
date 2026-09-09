// 进程工具栏：搜索框、排序下拉与方向切换。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/models/process_info.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

/// 进程工具栏组件。
class ProcessToolbar extends StatelessWidget {
  /// 搜索输入控制器。
  final TextEditingController controller;
  /// 当前排序类型。
  final ProcessSortType sortType;
  /// 是否升序。
  final bool isAscending;
  /// 搜索关键字变更回调。
  final ValueChanged<String> onSearchChanged;
  /// 排序类型/方向变更回调。
  final ValueChanged<ProcessSortType> onSortChanged;

  const ProcessToolbar({
    super.key,
    required this.controller,
    required this.sortType,
    required this.isAscending,
    required this.onSearchChanged,
    required this.onSortChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: SysTextField(
              controller: controller,
              hint: '搜索进程名 / 用户 / 描述',
              prefixIcon: const Icon(Icons.search, size: 18),
              onChanged: onSearchChanged,
            ),
          ),
          const SizedBox(width: 12),
          DropdownButton<ProcessSortType>(
            value: sortType,
            underline: const SizedBox.shrink(),
            items: const [
              DropdownMenuItem(
                value: ProcessSortType.cpuUsage,
                child: Text('CPU'),
              ),
              DropdownMenuItem(
                value: ProcessSortType.memoryUsage,
                child: Text('内存'),
              ),
              DropdownMenuItem(value: ProcessSortType.name, child: Text('名称')),
              DropdownMenuItem(value: ProcessSortType.pid, child: Text('PID')),
              DropdownMenuItem(
                value: ProcessSortType.status,
                child: Text('状态'),
              ),
            ],
            onChanged: (v) {
              if (v != null) onSortChanged(v);
            },
          ),
          IconButton(
            icon: Icon(
              isAscending ? Icons.arrow_upward : Icons.arrow_downward,
            ),
            tooltip: '排序方向',
            onPressed: () => onSortChanged(sortType),
          ),
        ],
      ),
    );
  }
}