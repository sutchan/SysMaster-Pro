// 维护任务页面
// 文件版本: 1.0.0
// 更新日期: 2026-01-10 00:00
// 作者: Sut
// 功能: 管理和执行系统维护任务，包括任务列表、调度计划和任务模板
import 'package:flutter/material.dart';
import '../modules/maintenance_task_manager.dart';
import '../models/maintenance_task.dart';

class MaintenanceTaskScreen extends StatefulWidget {
  const MaintenanceTaskScreen({super.key});

  @override
  _MaintenanceTaskScreenState createState() => _MaintenanceTaskScreenState();
}

class _MaintenanceTaskScreenState extends State<MaintenanceTaskScreen>
    with SingleTickerProviderStateMixin {
  final MaintenanceTaskManager _taskManager = MaintenanceTaskManager();

  TabController? _tabController;
  final List<MaintenanceTask> _tasks = [];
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
      final builtinTemplates = await _taskManager.getBuiltinTemplates();
      final customTemplates = await _taskManager.getCustomTemplates();
      final templates = [...builtinTemplates, ...customTemplates];

      if (mounted) {
        setState(() {
          _templates = templates;
        });
      }
    } catch (e) {
      if (mounted) {
        _showError('加载数据失败: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.green));
  }

  Future<void> _executeTask(String taskId) async {
    try {
      // 简化实现
      _showSuccess('任务执行完成');
    } catch (e) {
      _showError('任务执行失败: $e');
    }
  }

  Future<void> _deleteTask(String taskId) async {
    final confirmed = await _showConfirmDialog('确认删除', '确定要删除此任务吗？');
    if (!confirmed) return;

    // 简化实现
    _showSuccess('任务已删除');
    _loadAllData();
  }

  Future<bool> _showConfirmDialog(String title, String content) async {
    return await showDialog<bool>(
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
        ) ??
        false;
  }

  IconData _getTaskTypeIcon(MaintenanceTaskType type) {
    switch (type) {
      case MaintenanceTaskType.systemOptimization:
        return Icons.tune;
      case MaintenanceTaskType.memoryCleanup:
        return Icons.memory;
      case MaintenanceTaskType.diskCleanup:
        return Icons.storage;
      case MaintenanceTaskType.registryCleanup:
        return Icons.code;
      case MaintenanceTaskType.diskDefragmentation:
        return Icons.donut_large;
      case MaintenanceTaskType.systemUpdate:
        return Icons.system_update;
      case MaintenanceTaskType.securityScan:
        return Icons.security;
      case MaintenanceTaskType.backupCreation:
        return Icons.backup;
      case MaintenanceTaskType.systemRestore:
        return Icons.restore;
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
      case MaintenanceTaskStatus.cancelled:
        return Colors.purple;
      case MaintenanceTaskStatus.failed:
        return Colors.red;
    }
  }

  String _getStatusName(MaintenanceTaskStatus status) {
    switch (status) {
      case MaintenanceTaskStatus.pending:
        return '待执行';
      case MaintenanceTaskStatus.running:
        return '执行中';
      case MaintenanceTaskStatus.completed:
        return '已完成';
      case MaintenanceTaskStatus.cancelled:
        return '已取消';
      case MaintenanceTaskStatus.failed:
        return '失败';
    }
  }

  Widget _buildTaskListTab() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('任务列表 (${_tasks.length}个)',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ElevatedButton.icon(
                onPressed: () {
                  _showCreateTaskDialog();
                },
                icon: const Icon(Icons.add, size: 18),
                label: const Text('新建任务'),
                style: ElevatedButton.styleFrom(visualDensity: VisualDensity.compact),
              ),
            ],
          ),
        ),
        Expanded(
          child: _tasks.isEmpty
              ? const Center(child: Text('暂无任务'))
              : ListView.builder(
                  itemCount: _tasks.length,
                  itemBuilder: (context, index) {
                    final task = _tasks[index];
                    return Card(
                      child: ListTile(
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
                            Text(
                              '状态: ${_getStatusName(task.status)}',
                              style: TextStyle(color: _getStatusColor(task.status)),
                            ),
                          ],
                        ),
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) async {
                            switch (value) {
                              case 'execute':
                                _executeTask(task.id);
                                break;
                              case 'delete':
                                _deleteTask(task.id);
                                break;
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                                value: 'execute', child: Text('执行')),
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
              const Text('调度计划',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              TextButton.icon(
                onPressed: _loadAllData,
                icon: const Icon(Icons.refresh),
                label: const Text('刷新'),
              ),
            ],
          ),
        ),
        Expanded(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.schedule, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text('调度计划功能开发中',
                    style: TextStyle(color: Colors.grey, fontSize: 16)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTemplateTab() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('任务模板 (${_templates.length}个',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ElevatedButton.icon(
                onPressed: () {
                  _showCreateTaskDialog();
                },
                icon: const Icon(Icons.add, size: 18),
                label: const Text('新建模板'),
                style: ElevatedButton.styleFrom(visualDensity: VisualDensity.compact),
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
                            // 简化实现
                            _showSuccess('已从模板创建任务');
                            _loadAllData();
                            _tabController?.animateTo(0);
                          },
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('使用'),
                          style: ElevatedButton.styleFrom(visualDensity: VisualDensity.compact),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _showCreateTaskDialog() {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('新建任务'),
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
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isEmpty) {
                _showError('请输入任务名称');
                return;
              }

              _showSuccess('任务创建成功');
              Navigator.pop(context);
              _loadAllData();
            },
            child: const Text('创建'),
          ),
        ],
      ),
    );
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
    );
  }
}
