/// 文件名: taskSchedulerScreen.dart
/// 版本号: 1.0.4
/// 更新日期: 2025-06-17
/// 描述: 任务调度屏幕，提供任务创建、编辑、执行和历史记录查看功能

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/side_navigation.dart';
import '../modules/task_scheduler.dart';

class TaskSchedulerScreen extends StatefulWidget {
  const TaskSchedulerScreen({Key? key}) : super(key: key);

  @override
  State<TaskSchedulerScreen> createState() => _TaskSchedulerScreenState();
}

class _TaskSchedulerScreenState extends State<TaskSchedulerScreen> {
  final TaskScheduler _scheduler = TaskScheduler();
  List<ScheduledTask> _tasks = [];
  String? _selectedTaskId;
  List<TaskExecutionHistory>? _taskHistory;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  void _loadTasks() {
    setState(() {
      _tasks = _scheduler.getAllTasks();
      if (_selectedTaskId != null) {
        _loadTaskHistory(_selectedTaskId!);
      }
    });
  }

  void _loadTaskHistory(String taskId) {
    _taskHistory = _scheduler.getTaskHistory(taskId);
  }

  void _showTaskDialog({ScheduledTask? task}) {
    // Implement task creation/editing dialog
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(task != null ? '编辑任务功能待实现' : '创建任务功能待实现')),
    );
  }

  void _toggleTaskEnabled(String taskId, bool enabled) {
    _scheduler.toggleTaskEnabled(taskId, enabled);
    _loadTasks();
  }

  Future<void> _executeTaskManually(String taskId) async {
    try {
      await _scheduler.executeTaskManually(taskId);
      _loadTasks();
      if (_selectedTaskId == taskId) {
        _loadTaskHistory(taskId);
      }
      // 使用WidgetsBinding确保在正确的时机显示SnackBar
      if (context.mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('任务执行成功')),
          );
        });
      }
    } catch (e) {
      // Handle error
      if (context.mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('任务执行失败: $e')),
          );
        });
      }
    }
  }

  void _viewTaskHistory(String taskId) {
    setState(() {
      _selectedTaskId = taskId;
      _loadTaskHistory(taskId);
    });
  }

  Future<void> _deleteTask(String taskId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('删除任务'),
          content: const Text('确定要删除此任务吗？此操作不可恢复。'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('删除', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (confirmed ?? false) {
      _scheduler.deleteTask(taskId);
      if (_selectedTaskId == taskId) {
        setState(() {
          _selectedTaskId = null;
          _taskHistory = null;
        });
      }
      _loadTasks();
      // 显示删除成功提示
      if (context.mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('任务已删除')),
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: '任务调度'),
      drawer: SideNavigation(
        selectedIndex: 7,
        onItemSelected: (index) {},
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 任务列表
            Expanded(
              flex: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('任务列表',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      ElevatedButton(
                        onPressed: () => _showTaskDialog(),
                        child: const Text('添加任务'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: _tasks.isEmpty
                        ? const Center(child: Text('没有任务，请添加任务'))
                        : ListView.builder(
                            itemCount: _tasks.length,
                            itemBuilder: (context, index) {
                              final task = _tasks[index];
                              return Card(
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                child: ListTile(
                                  title: Text(task.name),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (task.description.isNotEmpty)
                                        Text(task.description,
                                            style: TextStyle(
                                                color: Colors.grey[600])),
                                      const SizedBox(height: 4),
                                      Text(
                                        '下次运行时间: ${DateFormat('yyyy-MM-dd HH:mm').format(task.nextRunTime)}',
                                        style: TextStyle(
                                            color: Colors.grey[600],
                                            fontSize: 12),
                                      ),
                                      Text(
                                        '状态: ${_getStatusText(task.lastStatus)}',
                                        style: TextStyle(
                                          color:
                                              _getStatusColor(task.lastStatus),
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                  leading: Checkbox(
                                    value: task.isEnabled,
                                    onChanged: (value) {
                                      if (value != null) {
                                        _toggleTaskEnabled(task.id, value);
                                      }
                                    },
                                  ),
                                  trailing: PopupMenuButton(
                                    itemBuilder: (context) => [
                                      const PopupMenuItem(
                                        value: 'edit',
                                        child: Text('编辑'),
                                      ),
                                      const PopupMenuItem(
                                        value: 'execute',
                                        child: Text('执行'),
                                      ),
                                      const PopupMenuItem(
                                        value: 'history',
                                        child: Text('历史记录'),
                                      ),
                                      const PopupMenuItem(
                                        value: 'delete',
                                        child: Text('删除',
                                            style:
                                                TextStyle(color: Colors.red)),
                                      ),
                                    ],
                                    onSelected: (value) {
                                      switch (value) {
                                        case 'edit':
                                          _showTaskDialog(task: task);
                                          break;
                                        case 'execute':
                                          _executeTaskManually(task.id);
                                          break;
                                        case 'history':
                                          _viewTaskHistory(task.id);
                                          break;
                                        case 'delete':
                                          _deleteTask(task.id);
                                          break;
                                      }
                                    },
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),

            // 任务历史记录
            if (_selectedTaskId != null) ...[
              const Divider(height: 32),
              Expanded(
                flex: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '任务历史 - ${_tasks.firstWhere((t) => t.id == _selectedTaskId).name}',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            setState(() {
                              _selectedTaskId = null;
                              _taskHistory = null;
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: (_taskHistory?.isEmpty ?? true)
                          ? const Center(child: Text('没有任务历史记录'))
                          : ListView.builder(
                              itemCount: _taskHistory!.length,
                              itemBuilder: (context, index) {
                                final history = _taskHistory![index];
                                return Card(
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 8),
                                  child: ListTile(
                                    title: Text(
                                      '执行时间: ${DateFormat('yyyy-MM-dd HH:mm:ss').format(history.startTime)}',
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '状态: ${history.result.success ? '成功' : '失败'}',
                                          style: TextStyle(
                                            color: history.result.success
                                                ? Colors.green
                                                : Colors.red,
                                          ),
                                        ),
                                        Text(
                                          '执行时间: ${history.result.executionTimeMs}ms',
                                          style: TextStyle(
                                              color: Colors.grey[600],
                                              fontSize: 12),
                                        ),
                                        if (!history.result.success &&
                                            history
                                                .result.errorMessage.isNotEmpty)
                                          Text(
                                            '错误: ${history.result.errorMessage}',
                                            style: const TextStyle(
                                                color: Colors.red,
                                                fontSize: 12),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getStatusText(TaskStatus status) {
    switch (status) {
      case TaskStatus.pending:
        return '等待中';
      case TaskStatus.running:
        return '运行中';
      case TaskStatus.completed:
        return '已完成';
      case TaskStatus.failed:
        return '失败';
      case TaskStatus.cancelled:
        return '已取消';
      case TaskStatus.paused:
        return '已暂停';
      case TaskStatus.skipped:
        return '已跳过';
    }
  }

  Color _getStatusColor(TaskStatus status) {
    switch (status) {
      case TaskStatus.running:
        return Colors.blue;
      case TaskStatus.completed:
        return Colors.green;
      case TaskStatus.failed:
        return Colors.red;
      case TaskStatus.paused:
        return Colors.orange;
      case TaskStatus.cancelled:
        return Colors.grey;
      case TaskStatus.skipped:
        return Colors.grey[600]!;
      case TaskStatus.pending:
        return Colors.amber;
    }
  }
}
