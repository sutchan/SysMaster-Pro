import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../modules/task_scheduler.dart';
import '../widgets/app_bar.dart';
import '../widgets/side_navigation.dart';
import '../utils/date_time_util.dart';
import 'settings_screen.dart'; // 鐎电厧鍙嗚缃い鐢告桨閿涘瞼鏁ゆ禍搴☆嚤閼?
class TaskSchedulerScreen extends StatefulWidget {
  @override
  _TaskSchedulerScreenState createState() => _TaskSchedulerScreenState();
}

class _TaskSchedulerScreenState extends State<TaskSchedulerScreen> {
  final TaskScheduler _scheduler = TaskScheduler();
  List<ScheduledTask> _tasks = [];
  bool _isLoading = false;
  String? _selectedTaskId;
  List<TaskExecutionHistory>? _taskHistory;

  @override
  void initState() {
    super.initState();
    _loadTasks();
    
    // 閻╂垵鎯夋禒璇插閹笛嗩攽
    _scheduler.executionStream.listen((_) {
      _loadTasks();
    });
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

  Future<void> _showTaskDialog({ScheduledTask? task}) async {
    final isEdit = task != null;
    final TextEditingController nameController = TextEditingController(text: task?.name ?? '');
    final TextEditingController descriptionController = TextEditingController(text: task?.description ?? '');
    TaskType selectedType = task?.type ?? TaskType.systemMaintenance;
    TaskFrequency selectedFrequency = task?.frequency ?? TaskFrequency.daily;
    int customIntervalMinutes = task?.customIntervalMinutes ?? 60;
    DateTime selectedDateTime = task?.nextRunTime ?? DateTime.now().add(const Duration(hours: 1));
    
    // 娴犺濮熼崣鍌涙殶閿涘牊鐗撮幑顔绘崲閸旓紕琚崹瀣З閹礁褰夐崠鏍电礆
    Map<String, dynamic> parameters = Map.from(task?.parameters ?? {});
    
    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text(isEdit ? '缂傛牞绶禒璇插' : '閸掓稑缂撻弬棰佹崲閸?),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 娴犺濮熼崥宥囆?                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: '娴犺濮熼崥宥囆?),
                      autofocus: !isEdit,
                    ),
                    const SizedBox(height: 16),
                    
                    // 娴犺濮熼幓蹇氬牚
                    TextField(
                      controller: descriptionController,
                      decoration: const InputDecoration(labelText: '娴犺濮熼幓蹇氬牚'),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),
                    
                    // 娴犺濮熺猾璇茬€?                    DropdownButtonFormField<TaskType>(
                      value: selectedType,
                      decoration: const InputDecoration(labelText: '娴犺濮熺猾璇茬€?),
                      items: TaskType.values.map((type) {
                        String typeName;
                        switch (type) {
                          case TaskType.systemMaintenance:
                            typeName = '缁崵绮虹紒瀛樺Б';
                            break;
                          case TaskType.analysis:
                            typeName = '缁崵绮洪崚鍡樼€?;
                            break;
                          case TaskType.customScript:
                            typeName = '閼奉亜鐣炬稊澶庡壖閺?;
                            break;
                          case TaskType.cleanup:
                            typeName = '缁崵绮烘竻鐞?;
                            break;
                          case TaskType.monitoring:
                            typeName = '缁崵绮洪惄鎴炲付';
                            break;
                        }
                        return DropdownMenuItem(
                          value: type,
                          child: Text(typeName),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setStateDialog(() {
                            selectedType = value;
                            // 闁插秶鐤嗛崣鍌涙殶
                            parameters = {};
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // 閹笛嗩攽妫版垹宸?                    DropdownButtonFormField<TaskFrequency>(
                      value: selectedFrequency,
                      decoration: const InputDecoration(labelText: '閹笛嗩攽妫版垹宸?),
                      items: TaskFrequency.values.map((frequency) {
                        String frequencyName;
                        switch (frequency) {
                          case TaskFrequency.once:
                            frequencyName = '娑撯偓濞嗏剝鈧?;
                            break;
                          case TaskFrequency.daily:
                            frequencyName = '濮ｅ繐銇?;
                            break;
                          case TaskFrequency.weekly:
                            frequencyName = '濮ｅ繐鎳?;
                            break;
                          case TaskFrequency.monthly:
                            frequencyName = '濮ｅ繑婀€';
                            break;
                          case TaskFrequency.custom:
                            frequencyName = '閼奉亜鐣炬稊澶愭？闂?;
                            break;
                        }
                        return DropdownMenuItem(
                          value: frequency,
                          child: Text(frequencyName),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setStateDialog(() {
                            selectedFrequency = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // 閼奉亜鐣炬稊澶愭？闂呮棑绱欐禒鍛躬閼奉亜鐣炬稊澶愵暥閻滃洦妞傞弰鍓с仛閿?                    if (selectedFrequency == TaskFrequency.custom) ...[
                      TextField(
                        keyboardType: TextInputType.number,
                        initialValue: customIntervalMinutes.toString(),
                        decoration: const InputDecoration(labelText: '閼奉亜鐣炬稊澶愭？闂呮棑绱欓崚鍡涙寭閿?),
                        onChanged: (value) {
                          final minutes = int.tryParse(value);
                          if (minutes != null && minutes > 0) {
                            customIntervalMinutes = minutes;
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                    ],
                    
                    // 閹笛嗩攽閺冨爼妫块敍鍫滅濞嗏剝鈧傛崲閸斺剝妯夌粈鍝勭暚閺佸瓨妫╅張鐔告闂傝揪绱濋崗鏈电铂閸欘亝妯夌粈鐑樻闂傝揪绱?                    ListTile(
                      title: const Text('閹笛嗩攽閺冨爼妫?),
                      subtitle: Text(
                        DateFormat(selectedFrequency == TaskFrequency.once ? 'yyyy-MM-dd HH:mm' : 'HH:mm')
                            .format(selectedDateTime),
                      ),
                      onTap: () async {
                        final now = DateTime.now();
                        
                        if (selectedFrequency == TaskFrequency.once) {
                          final dateTime = await showDatePicker(
                            context: context,
                            initialDate: selectedDateTime,
                            firstDate: now,
                            lastDate: now.add(const Duration(days: 365)),
                          );
                          
                          if (dateTime != null) {
                            final time = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay.fromDateTime(selectedDateTime),
                            );
                            
                            if (time != null) {
                              setStateDialog(() {
                                selectedDateTime = DateTime(
                                  dateTime.year,
                                  dateTime.month,
                                  dateTime.day,
                                  time.hour,
                                  time.minute,
                                );
                              });
                            }
                          }
                        } else {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.fromDateTime(selectedDateTime),
                          );
                          
                          if (time != null) {
                            setStateDialog(() {
                              selectedDateTime = DateTime(
                                now.year,
                                now.month,
                                now.day,
                                time.hour,
                                time.minute,
                              );
                            });
                          }
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // 娴犺濮熼悧鐟扮暰閸欏倹鏆熼敍鍫仛娓氬绱扮化鑽ょ埠缂佸瓨濮㈡禒璇插閻ㄥ嫮娣幎銈囪閸ㄥ绱?                    if (selectedType == TaskType.systemMaintenance) ...[
                      DropdownButtonFormField<String>(
                        value: parameters['maintenanceType'] ?? 'general',
                        decoration: const InputDecoration(labelText: '缂佸瓨濮㈢猾璇茬€?),
                        items: const [
                          DropdownMenuItem(value: 'general', child: Text('娑撯偓閼割剛娣幎?)),
                          DropdownMenuItem(value: 'deep', child: Text('濞ｅ崬瀹崇紒瀛樺Б')),
                          DropdownMenuItem(value: 'quick', child: Text('韫囶偊鈧喓娣幎?)),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setStateDialog(() {
                              parameters['maintenanceType'] = value;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('鍙栨秷'),
                ),
                TextButton(
                  onPressed: () {
                    if (nameController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('娴犺濮熼崥宥囆炴稉宥堝厴娑撹櫣鈹?)),
                      );
                      return;
                    }
                    
                    final taskId = isEdit ? task!.id : 'task_${DateTime.now().millisecondsSinceEpoch}';
                    final newTask = ScheduledTask(
                      id: taskId,
                      name: nameController.text.trim(),
                      description: descriptionController.text.trim(),
                      type: selectedType,
                      frequency: selectedFrequency,
                      nextRunTime: selectedDateTime,
                      customIntervalMinutes: customIntervalMinutes,
                      parameters: parameters,
                      isEnabled: task?.isEnabled ?? true,
                      lastStatus: task?.lastStatus ?? TaskStatus.notStarted,
                      lastRunTime: task?.lastRunTime,
                    );
                    
                    if (isEdit) {
                      _scheduler.updateTask(newTask);
                    } else {
                      _scheduler.addTask(newTask);
                    }
                    
                    _loadTasks();
                    Navigator.pop(context);
                  },
                  child: Text(isEdit ? '娣囨繂鐡? : '閸掓稑缂?),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _deleteTask(String taskId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('閸掔娀娅庢禒璇插'),
          content: const Text('绾喖鐣剧憰浣稿灩闂勩倛绻栨稉顏冩崲閸斺€虫偋閿涚喐顒濋幙宥勭稊閺冪姵纭堕幘銈夋敘閵?),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('鍙栨秷'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('閸掔娀娅?, style: TextStyle(color: Colors.red)),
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
    }
  }

  Future<void> _executeTaskManually(String taskId) async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      await _scheduler.executeTaskManually(taskId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('娴犺濮熷鎻掔磻婵澧界悰?)),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('閹笛嗩攽娴犺濮熼敊璇? $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _toggleTaskEnabled(String taskId, bool enabled) {
    _scheduler.toggleTaskEnabled(taskId, enabled);
    _loadTasks();
  }

  void _viewTaskHistory(String taskId) {
    setState(() {
      _selectedTaskId = taskId;
      _loadTaskHistory(taskId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: '鐎规碍妞傛禒璇插缁狅紕鎮?),
      drawer: SideNavigation(currentIndex: 7), // 閸嬪洩顔曠€规碍妞傛禒璇插閸︺劋鏅舵潏瑙勭埉閻ㄥ嫮顑?娑擃亙缍呯純?      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 娴犺濮熼崚妤勩€冮崪灞炬惙娴ｆ粌灏崺?            Expanded(
              flex: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('娴犺濮熼崚妤勩€?, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ElevatedButton(
                        onPressed: () => _showTaskDialog(),
                        child: const Text('閸掓稑缂撻弬棰佹崲閸?),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: _tasks.isEmpty
                        ? const Center(child: Text('閺嗗倹妫ゆ禒璇插閿涘瞼鍋ｉ崙?閸掓稑缂撻弬棰佹崲閸?濞ｈ濮?))
                        : ListView.builder(
                            itemCount: _tasks.length,
                            itemBuilder: (context, index) {
                              final task = _tasks[index];
                              return Card(
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                child: ListTile(
                                  title: Text(task.name),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      if (task.description.isNotEmpty)
                                        Text(task.description, style: TextStyle(color: Colors.grey[600])),
                                      const SizedBox(height: 4),
                                      Text(
                                        '娑撳顐奸幍褑顢? ${DateFormat('yyyy-MM-dd HH:mm').format(task.nextRunTime)}',
                                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                      ),
                                      Text(
                                        '閻樿埖鈧? ${_getStatusText(task.lastStatus)}',
                                        style: TextStyle(
                                          color: _getStatusColor(task.lastStatus),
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
                                        child: Text('缂傛牞绶?),
                                      ),
                                      const PopupMenuItem(
                                        value: 'execute',
                                        child: Text('缁斿宓嗛幍褑顢?),
                                      ),
                                      const PopupMenuItem(
                                        value: 'history',
                                        child: Text('閺屻儳婀呴崢鍡楀蕉'),
                                      ),
                                      const PopupMenuItem(
                                        value: 'delete',
                                        child: Text('閸掔娀娅?, style: TextStyle(color: Colors.red)),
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
            
            // 娴犺濮熼崢鍡楀蕉鐠佹澘缍嶉崠鍝勭厵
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
                          '閹笛嗩攽閸樺棗褰剁拋鏉跨秿 - ${_tasks.firstWhere((t) => t.id == _selectedTaskId)?.name}',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
                      child: _taskHistory!.isEmpty
                          ? const Center(child: Text('閺嗗倹妫ら幍褑顢戦崢鍡楀蕉鐠佹澘缍?))
                          : ListView.builder(
                              itemCount: _taskHistory!.length,
                              itemBuilder: (context, index) {
                                final history = _taskHistory![index];
                                return Card(
                                  margin: const EdgeInsets.symmetric(vertical: 8),
                                  child: ListTile(
                                    title: Text(
                                      '閹笛嗩攽閺冨爼妫? ${DateFormat('yyyy-MM-dd HH:mm:ss').format(history.startTime)}',
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '閻樿埖鈧? ${history.result.success ? '鎴愬姛' : '閿欒'}',
                                          style: TextStyle(
                                            color: history.result.success ? Colors.green : Colors.red,
                                          ),
                                        ),
                                        Text(
                                          '閼版妞? ${history.result.executionTimeMs}ms',
                                          style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                        ),
                                        if (!history.result.success && history.result.errorMessage.isNotEmpty)
                                          Text(
                                            '闁挎瑨顕? ${history.result.errorMessage}',
                                            style: const TextStyle(color: Colors.red, fontSize: 12),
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
      case TaskStatus.notStarted:
        return '閺堫亜鎯庨崝?;
      case TaskStatus.running:
        return '鏉╂劘顢戞稉?;
      case TaskStatus.completed:
        return '瀹告彃鐣幋?;
      case TaskStatus.failed:
        return '閿欒';
      case TaskStatus.paused:
        return '瀹稿弶娈忛崑?;
      case TaskStatus.disabled:
        return '瀹歌尙顩﹂悽?;
      default:
        return '閺堫亞鐓?;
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
      case TaskStatus.disabled:
        return Colors.grey;
      default:
        return Colors.grey[600]!;
    }
  }
}

