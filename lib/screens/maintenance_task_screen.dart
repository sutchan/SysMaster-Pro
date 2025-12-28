// 维护任务屏幕
// 文件版本: 1.0.0
// 更新日期: 2025-12-27 17:00
// 作者: Sut
// 功能: 管理和执行系统维护任务，包括任务列表、调度计划和任务模板
import 'package:flutter/material.dart';
import '../modules/maintenance_task_manager.dart';
import '../modules/log_manager.dart';
import 'maintenance_result_screen.dart';

class MaintenanceTaskScreen extends StatefulWidget {
  const MaintenanceTaskScreen({super.key});

  @override
  State<MaintenanceTaskScreen> createState() => _MaintenanceTaskScreenState();
}

class _MaintenanceTaskScreenState extends State<MaintenanceTaskScreen>
    with SingleTickerProviderStateMixin {
  final MaintenanceTaskService _taskService = MaintenanceTaskService();
  final TaskSchedulerService _schedulerService = TaskSchedulerService();
  final MaintenanceTaskTemplateService _templateService =
      MaintenanceTaskTemplateService();
  final LogManager _logManager = LogManager();

  TabController? _tabController;
  List<MaintenanceTask> _tasks = [];
  List<ScheduledMaintenance> _schedules = [];
  List<MaintenanceTask> _templates = [];
  bool _isLoading = false;
  int _selectedTaskIndex = -1;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadAllData();
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  Future<void> _loadAllData() async {
    setState(() => _isLoading = true);
    try {
      final tasks = await _taskService.getTasks();
      final schedules = await _schedulerService.getSchedules();
      final builtinTemplates = await _templateService.getBuiltinTemplates();
      final customTemplates = await _templateService.getCustomTemplates();
      final templates = [...builtinTemplates, ...customTemplates];

      if (mounted) {
        setState(() {
          _tasks = tasks;
          _schedules = schedules;
          _templates = templates;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showError('加载数据失败: $e');
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.green));
  }

  Future<void> _executeTask(String taskId) async {
    try {
      final result = await _taskService.executeTask(taskId);
      if (mounted) {
        _showSuccess('任务执行完成: ${result.message}');
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MaintenanceResultScreen(resultId: result.id),
          ),
        );
      }
    } catch (e) {
      _showError('任务执行失败: $e');
    }
  }

  Future<void> _deleteTask(String taskId) async {
    final confirmed = await _showConfirmDialog('确认删除', '确定要删除此任务吗？');
    if (confirmed != true) return;

    final success = await _taskService.deleteTask(taskId);
    if (success) {
      _showSuccess('任务已删除');
      _loadAllData();
    } else {
      _showError('删除任务失败');
    }
  }

  Future<bool?> _showConfirmDialog(String title, String content) async {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('确认'),
          ),
        ],
      ),
    );
  }

  void _showCreateTaskDialog() {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    MaintenanceTaskType selectedType = MaintenanceTaskType.systemOptimization;
    int selectedPriority = 3;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('创建新任务'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: '任务名称',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: '任务描述',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<MaintenanceTaskType>(
                value: selectedType,
                decoration: const InputDecoration(
                  labelText: '任务类型',
                  border: OutlineInputBorder(),
                ),
                items: MaintenanceTaskType.values.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(_getTaskTypeName(type)),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) selectedType = value;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: selectedPriority,
                decoration: const InputDecoration(
                  labelText: '优先级',
                  border: OutlineInputBorder(),
                ),
                items: List.generate(5, (index) {
                  final priority = index + 1;
                  return DropdownMenuItem(
                    value: priority,
                    child: Text(priority.toString()),
                  );
                }),
                onChanged: (value) {
                  if (value != null) selectedPriority = value;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.isEmpty) {
                _showError('请输入任务名称');
                return;
              }

              final task = MaintenanceTask(
                id: 'task_${DateTime.now().millisecondsSinceEpoch}',
                name: nameController.text,
                description: descriptionController.text,
                type: selectedType,
                status: MaintenanceTaskStatus.pending,
                createdAt: DateTime.now(),
                priority: selectedPriority,
                parameters: {},
                dependencies: [],
              );

              final success = await _taskService.createTask(task);
              if (mounted) {
                Navigator.pop(context);
                if (success) {
                  _showSuccess('任务创建成功');
                  _loadAllData();
                } else {
                  _showError('创建任务失败');
                }
              }
            },
            child: const Text('创建'),
          ),
        ],
      ),
    );
  }

  String _getTaskTypeName(MaintenanceTaskType type) {
    switch (type) {
      case MaintenanceTaskType.systemOptimization:
        return '系统优化';
      case MaintenanceTaskType.systemCleanup:
        return '系统清理';
      case MaintenanceTaskType.memoryCleanup:
        return '内存清理';
      case MaintenanceTaskType.diskManagement:
        return '磁盘管理';
      case MaintenanceTaskType.startupOptimization:
        return '启动优化';
      case MaintenanceTaskType.serviceOptimization:
        return '服务优化';
    }
  }

  String _getStatusName(MaintenanceTaskStatus status) {
    switch (status) {
      case MaintenanceTaskStatus.pending:
        return '等待中';
      case MaintenanceTaskStatus.running:
        return '运行中';
      case MaintenanceTaskStatus.completed:
        return '已完成';
      case MaintenanceTaskStatus.failed:
        return '失败';
      case MaintenanceTaskStatus.paused:
        return '已暂停';
      case MaintenanceTaskStatus.cancelled:
        return '已取消';
    }
  }

  Color _getStatusColor(MaintenanceTaskStatus status) {
    switch (status) {
      case MaintenanceTaskStatus.pending:
        return Colors.grey;
      case MaintenanceTaskStatus.running:
        return Colors.blue;
      case MaintenanceTaskStatus.completed:
        return Colors.green;
      case MaintenanceTaskStatus.failed:
        return Colors.red;
      case MaintenanceTaskStatus.paused:
        return Colors.orange;
      case MaintenanceTaskStatus.cancelled:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('维护任务'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '任务列表'),
            Tab(text: '调度计划'),
            Tab(text: '任务模板'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildTaskListTab(),
          _buildScheduleTab(),
          _buildTemplateTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateTaskDialog,
        label: const Text('创建任务'),
        icon: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildTaskListTab() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('维护任务 (${_tasks.length}个)',
                  style:
                      const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.play_circle),
                    tooltip: '执行选中任务',
                    onPressed: _selectedTaskIndex >= 0 &&
                            _selectedTaskIndex < _tasks.length
                        ? () =>
                            _executeTask(_tasks[_selectedTaskIndex].id)
                        : null,
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    tooltip: '刷新',
                    onPressed: _loadAllData,
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: _tasks.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.task_alt, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('暂无任务',
                          style: TextStyle(color: Colors.grey, fontSize: 16)),
                      Text('点击右下角按钮创建新任务',
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _tasks.length,
                  itemBuilder: (context, index) {
                    final task = _tasks[index];
                    final isSelected = index == _selectedTaskIndex;
                    return Card(
                      color: isSelected ? Colors.blue.shade50 : null,
                      child: ListTile(
                        selected: isSelected,
                        selectedTileColor: Colors.blue.shade100,
                        leading: CircleAvatar(
                          backgroundColor: _getStatusColor(task.status),
                          child: Icon(
                            _getTaskTypeIcon(task.type),
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          task.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(task.description),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: _getStatusColor(task.status)
                                        .withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    _getStatusName(task.status),
                                    style: TextStyle(
                                        color: _getStatusColor(task.status),
                                        fontSize: 12),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text('优先级: ${task.priority}',
                                    style: const TextStyle(fontSize: 12)),
                                const SizedBox(width: 8),
                                Text(
                                    '创建时间: ${task.createdAt.toString().substring(0, 10)}',
                                    style: const TextStyle(fontSize: 12)),
                              ],
                            ),
                          ],
                        ),
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) async {
                            switch (value) {
                              case 'execute':
                                _executeTask(task.id);
                                break;
                              case 'pause':
                                await _taskService.pauseTask(task.id);
                                _loadAllData();
                                break;
                              case 'resume':
                                await _taskService.resumeTask(task.id);
                                _loadAllData();
                                break;
                              case 'delete':
                                _deleteTask(task.id);
                                break;
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                                value: 'execute', child: Text('执行')),
                            if (task.status == MaintenanceTaskStatus.running ||
                                task.status == MaintenanceTaskStatus.pending)
                              const PopupMenuItem(
                                  value: 'pause', child: Text('暂停')),
                            if (task.status == MaintenanceTaskStatus.paused)
                              const PopupMenuItem(
                                  value: 'resume', child: Text('继续')),
                            const PopupMenuItem(
                                value: 'delete', child: Text('删除')),
                          ],
                        ),
                        onTap: () {
                          setState(() {
                            _selectedTaskIndex =
                                _selectedTaskIndex == index ? -1 : index;
                          });
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  IconData _getTaskTypeIcon(MaintenanceTaskType type) {
    switch (type) {
      case MaintenanceTaskType.systemOptimization:
        return Icons.speed;
      case MaintenanceTaskType.systemCleanup:
        return Icons.cleaning_services;
      case MaintenanceTaskType.memoryCleanup:
        return Icons.memory;
      case MaintenanceTaskType.diskManagement:
        return Icons.storage;
      case MaintenanceTaskType.startupOptimization:
        return Icons.launch;
      case MaintenanceTaskType.serviceOptimization:
        return Icons.settings;
    }
  }

  Widget _buildScheduleTab() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('调度计划 (${_schedules.length}个)',
                  style:
                      const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              TextButton.icon(
                onPressed: _loadAllData,
                icon: const Icon(Icons.refresh),
                label: const Text('刷新'),
              ),
            ],
          ),
        ),
        Expanded(
          child: _schedules.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.schedule, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('暂无调度计划',
                          style: TextStyle(color: Colors.grey, fontSize: 16)),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _schedules.length,
                  itemBuilder: (context, index) {
                    final schedule = _schedules[index];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    schedule.name,
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                                Switch(
                                  value: schedule.enabled,
                                  onChanged: (value) async {
                                    await _schedulerService.toggleSchedule(
                                        schedule.id, value);
                                    _loadAllData();
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(schedule.description,
                                style: const TextStyle(color: Colors.grey)),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.calendar_today,
                                    size: 16, color: Colors.blue),
                                const SizedBox(width: 4),
                                Text(_getScheduleDescription(schedule)),
                              ],
                            ),
                            if (schedule.nextRunAt != null) ...[
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.timer,
                                      size: 16, color: Colors.orange),
                                  const SizedBox(width: 4),
                                  Text(
                                      '下次运行: ${schedule.nextRunAt.toString().substring(0, 16)}'),
                                ],
                              ),
                            ],
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              children: schedule.taskIds.map((taskId) {
                                return Chip(
                                  label: Text(taskId),
                                  visualDensity: VisualDensity.compact,
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  String _getScheduleDescription(ScheduledMaintenance schedule) {
    final type = schedule.schedule['type'] as String? ?? 'daily';
    switch (type) {
      case 'hourly':
        return '每小时执行一次';
      case 'daily':
        final hour = schedule.schedule['hour'] as int? ?? 2;
        final minute = schedule.schedule['minute'] as int? ?? 0;
        return '每天 $hour:${minute.toString().padLeft(2, '0')} 执行';
      case 'weekly':
        final dayOfWeek = schedule.schedule['dayOfWeek'] as int? ?? 1;
        final days = ['日', '一', '二', '三', '四', '五', '六'];
        return '每周${days[dayOfWeek]}执行';
      case 'monthly':
        final dayOfMonth = schedule.schedule['dayOfMonth'] as int? ?? 1;
        return '每月$dayOfMonth日执行';
      default:
        return '每天执行';
    }
  }

  Widget _buildTemplateTab() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('任务模板 (${_templates.length}个)',
                  style:
                      const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              TextButton.icon(
                onPressed: _loadAllData,
                icon: const Icon(Icons.refresh),
                label: const Text('刷新'),
              ),
            ],
          ),
        ),
        Expanded(
          child: _templates.isEmpty
              ? const Center(child: Text('暂无模板'))
              : ListView.builder(
                  itemCount: _templates.length,
                  itemBuilder: (context, index) {
                    final template = _templates[index];
                    final isBuiltin =
                        template.id.startsWith('template_');
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue,
                          child: Icon(
                            _getTaskTypeIcon(template.type),
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          template.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(template.description),
                        trailing: ElevatedButton.icon(
                          onPressed: () async {
                            final task = MaintenanceTask(
                              id:
                                  'task_${DateTime.now().millisecondsSinceEpoch}',
                              name: template.name,
                              description: template.description,
                              type: template.type,
                              status: MaintenanceTaskStatus.pending,
                              createdAt: DateTime.now(),
                              priority: template.priority,
                              parameters: template.parameters,
                              dependencies: template.dependencies,
                            );

                            final success =
                                await _taskService.createTask(task);
                            if (success) {
                              _showSuccess('已从模板创建任务');
                              _loadAllData();
                              _tabController?.animateTo(0);
                            }
                          },
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('使用'),
                          style: ElevatedButton.styleFrom(
                              visualDensity: VisualDensity.compact),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
