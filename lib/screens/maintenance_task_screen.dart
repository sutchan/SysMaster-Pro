// 缁存姢浠诲姟灞忓箷
// 鏂囦欢鐗堟湰: 1.0.0
// 鏇存柊鏃ユ湡: 2025-12-27 17:00
// 浣滆€? Sut
// 鍔熻兘: 绠＄悊鍜屾墽琛岀郴缁熺淮鎶や换鍔★紝鍖呮嫭浠诲姟鍒楄〃銆佽皟搴﹁鍒掑拰浠诲姟妯℃澘
import 'package:flutter/material.dart';
import '../modules/maintenance_task_manager.dart';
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
// 鏃ュ織绠＄悊鍣ㄥ疄渚嬪凡绉婚櫎锛屾湭浣跨敤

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
        _showError('鍔犺浇鏁版嵁澶辫触: $e');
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
        _showSuccess('浠诲姟鎵ц瀹屾垚: ${result.message}');
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MaintenanceResultScreen(resultId: result.id),
          ),
        );
      }
    } catch (e) {
      _showError('浠诲姟鎵ц澶辫触: $e');
    }
  }

  Future<void> _deleteTask(String taskId) async {
    final confirmed = await _showConfirmDialog('纭鍒犻櫎', '纭畾瑕佸垹闄ゆ浠诲姟鍚楋紵');
    if (confirmed != true) return;

    final success = await _taskService.deleteTask(taskId);
    if (success) {
      _showSuccess('浠诲姟宸插垹闄?);
      _loadAllData();
    } else {
      _showError('鍒犻櫎浠诲姟澶辫触');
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
            child: const Text('鍙栨秷'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('纭'),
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
        title: const Text('鍒涘缓鏂颁换鍔?),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: '浠诲姟鍚嶇О',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: '浠诲姟鎻忚堪',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<MaintenanceTaskType>(
                initialValue: selectedType,
                decoration: const InputDecoration(
                  labelText: '浠诲姟绫诲瀷',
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
                initialValue: selectedPriority,
                decoration: const InputDecoration(
                  labelText: '浼樺厛绾?,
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
            child: const Text('鍙栨秷'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.isEmpty) {
                _showError('璇疯緭鍏ヤ换鍔″悕绉?);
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
                  _showSuccess('浠诲姟鍒涘缓鎴愬姛');
                  _loadAllData();
                } else {
                  _showError('鍒涘缓浠诲姟澶辫触');
                }
              }
            },
            child: const Text('鍒涘缓'),
          ),
        ],
      ),
    );
  }

  String _getTaskTypeName(MaintenanceTaskType type) {
    switch (type) {
      case MaintenanceTaskType.systemOptimization:
        return '绯荤粺浼樺寲';
      case MaintenanceTaskType.systemCleanup:
        return '绯荤粺娓呯悊';
      case MaintenanceTaskType.memoryCleanup:
        return '鍐呭瓨娓呯悊';
      case MaintenanceTaskType.diskManagement:
        return '纾佺洏绠＄悊';
      case MaintenanceTaskType.startupOptimization:
        return '鍚姩浼樺寲';
      case MaintenanceTaskType.serviceOptimization:
        return '鏈嶅姟浼樺寲';
    }
  }

  String _getStatusName(MaintenanceTaskStatus status) {
    switch (status) {
      case MaintenanceTaskStatus.pending:
        return '绛夊緟涓?;
      case MaintenanceTaskStatus.running:
        return '杩愯涓?;
      case MaintenanceTaskStatus.completed:
        return '宸插畬鎴?;
      case MaintenanceTaskStatus.failed:
        return '澶辫触';
      case MaintenanceTaskStatus.paused:
        return '宸叉殏鍋?;
      case MaintenanceTaskStatus.cancelled:
        return '宸插彇娑?;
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
        title: const Text('缁存姢浠诲姟'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '浠诲姟鍒楄〃'),
            Tab(text: '璋冨害璁″垝'),
            Tab(text: '浠诲姟妯℃澘'),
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
        label: const Text('鍒涘缓浠诲姟'),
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
              Text('缁存姢浠诲姟 (${_tasks.length}涓?',
                  style:
                      const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.play_circle),
                    tooltip: '鎵ц閫変腑浠诲姟',
                    onPressed: _selectedTaskIndex >= 0 &&
                            _selectedTaskIndex < _tasks.length
                        ? () =>
                            _executeTask(_tasks[_selectedTaskIndex].id)
                        : null,
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    tooltip: '鍒锋柊',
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
                      Text('鏆傛棤浠诲姟',
                          style: TextStyle(color: Colors.grey, fontSize: 16)),
                      Text('鐐瑰嚮鍙充笅瑙掓寜閽垱寤烘柊浠诲姟',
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
                                Text('浼樺厛绾? ${task.priority}',
                                    style: const TextStyle(fontSize: 12)),
                                const SizedBox(width: 8),
                                Text(
                                    '鍒涘缓鏃堕棿: ${task.createdAt.toString().substring(0, 10)}',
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
                                value: 'execute', child: Text('鎵ц')),
                            if (task.status == MaintenanceTaskStatus.running ||
                                task.status == MaintenanceTaskStatus.pending)
                              const PopupMenuItem(
                                  value: 'pause', child: Text('鏆傚仠')),
                            if (task.status == MaintenanceTaskStatus.paused)
                              const PopupMenuItem(
                                  value: 'resume', child: Text('缁х画')),
                            const PopupMenuItem(
                                value: 'delete', child: Text('鍒犻櫎')),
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
              Text('璋冨害璁″垝 (${_schedules.length}涓?',
                  style:
                      const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              TextButton.icon(
                onPressed: _loadAllData,
                icon: const Icon(Icons.refresh),
                label: const Text('鍒锋柊'),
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
                      Text('鏆傛棤璋冨害璁″垝',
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
                                      '涓嬫杩愯: ${schedule.nextRunAt.toString().substring(0, 16)}'),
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
        return '姣忓皬鏃舵墽琛屼竴娆?;
      case 'daily':
        final hour = schedule.schedule['hour'] as int? ?? 2;
        final minute = schedule.schedule['minute'] as int? ?? 0;
        return '姣忓ぉ $hour:${minute.toString().padLeft(2, '0')} 鎵ц';
      case 'weekly':
        final dayOfWeek = schedule.schedule['dayOfWeek'] as int? ?? 1;
        final days = ['鏃?, '涓€', '浜?, '涓?, '鍥?, '浜?, '鍏?];
        return '姣忓懆${days[dayOfWeek]}鎵ц';
      case 'monthly':
        final dayOfMonth = schedule.schedule['dayOfMonth'] as int? ?? 1;
        return '姣忔湀$dayOfMonth鏃ユ墽琛?;
      default:
        return '姣忓ぉ鎵ц';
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
              Text('浠诲姟妯℃澘 (${_templates.length}涓?',
                  style:
                      const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              TextButton.icon(
                onPressed: _loadAllData,
                icon: const Icon(Icons.refresh),
                label: const Text('鍒锋柊'),
              ),
            ],
          ),
        ),
        Expanded(
          child: _templates.isEmpty
              ? const Center(child: Text('鏆傛棤妯℃澘'))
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
                              _showSuccess('宸蹭粠妯℃澘鍒涘缓浠诲姟');
                              _loadAllData();
                              _tabController?.animateTo(0);
                            }
                          },
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('浣跨敤'),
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

