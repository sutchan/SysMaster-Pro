import 'package:flutter/material.dart';
import '../modules/process_manager.dart';
import 'dart:async';
import '../utils/log_manager.dart' as log;

class ProcessManagerScreen extends StatefulWidget {
  const ProcessManagerScreen({super.key});

  @override
  State<ProcessManagerScreen> createState() => _ProcessManagerScreenState();
}

class _ProcessManagerScreenState extends State<ProcessManagerScreen> {
  List<ProcessInfo> _processes = [];
  List<ProcessInfo> _filteredProcesses = [];
  String _searchQuery = '';
  bool _isLoading = true;
  final bool _showSystemProcesses = false;
  final String _sortBy = 'cpu'; // 'cpu', 'memory', 'pid', 'name'
  final bool _sortAscending = false;
  ProcessManager? _processManager;
  int? _unresponsiveProcessCount;

  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _initialize() async {
    _processManager = ProcessManager();
    await _loadProcesses();
    // 设置定期刷新，每3秒更新一次
    _refreshTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted) {
        _loadProcesses();
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> _loadProcesses() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final processes = await _processManager?.getRunningProcesses() ?? [];

      // 过滤系统进程
      final filtered = _showSystemProcesses
          ? processes
          : processes.where((p) => !_isSystemProcess(p)).toList();

      // 计算无响应进程数量
    _unresponsiveProcessCount = filtered
        .where((p) => p.processState == ProcessState.notResponding)
        .length;

      setState(() {
        _processes = filtered;
        _applySearchAndSort();
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载进程失败: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _checkForUnresponsiveProcesses() async {
    if (_processManager == null || _isLoading) return;
    
    try {
      setState(() {
        _isLoading = true;
      });
      
      // 重新加载进程列表，这会自动检测无响应状态
      await _loadProcesses();
      
      if (mounted) {
        int unresponsiveCount = _unresponsiveProcessCount ?? 0;
        
        // 显示检测结果
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(unresponsiveCount > 0 
                ? '检测到 $unresponsiveCount 个无响应进程' 
                : '没有检测到无响应进程'),
            action: unresponsiveCount > 0 ? 
              SnackBarAction(
                label: '筛选',
                onPressed: () {
                  // 自动搜索无响应进程
                  setState(() {
                    _searchQuery = '未响应';
                    _applySearchAndSort();
                  });
                },
              ) : null,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('检测无响应进程失败: $e')),
        );
        log.LogManager.logError('检测无响应进程失败: $e', 'ProcessManagerScreen');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  bool _isSystemProcess(ProcessInfo process) {
    // 简单判断系统进程的逻辑
    final systemNames = ['system', 'svchost', 'winlogon', 'csrss', 'lsass'];
    final lowerName = process.processName.toLowerCase();
    return systemNames.any((name) => lowerName.contains(name)) ||
        process.processId < 1000;
  }

  void _applySearchAndSort() {
    // 搜索过滤
    var filtered = _processes;
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = _processes
          .where((p) =>
              p.processName.toLowerCase().contains(query) ||
              p.description.toLowerCase().contains(query) ||
              p.userName.toLowerCase().contains(query) ||
              p.processId.toString().contains(query) ||
              (p.processState == ProcessState.notResponding && query.contains('未响应')))
          .toList();
    }

    // 排序
    switch (_sortBy) {
      case 'cpu':
        filtered.sort((a, b) => _sortAscending
            ? a.cpuUsagePercent.compareTo(b.cpuUsagePercent)
            : b.cpuUsagePercent.compareTo(a.cpuUsagePercent));
        break;
      case 'memory':
        filtered.sort((a, b) => _sortAscending
            ? a.memoryUsageMB.compareTo(b.memoryUsageMB)
            : b.memoryUsageMB.compareTo(a.memoryUsageMB));
        break;
      case 'pid':
        filtered.sort((a, b) => _sortAscending
            ? a.processId.compareTo(b.processId)
            : b.processId.compareTo(a.processId));
        break;
      case 'name':
        filtered.sort((a, b) => _sortAscending
            ? a.processName.toLowerCase().compareTo(b.processName.toLowerCase())
            : b.processName.toLowerCase().compareTo(a.processName.toLowerCase()));
        break;
      case 'state':
        // 按状态排序：先显示未响应的进程，再显示正常进程
        filtered.sort((a, b) {
          if (_sortAscending) {
            // 升序：正常进程在前，未响应进程在后
            return a.processState == ProcessState.notResponding ? 1 : 
                   b.processState == ProcessState.notResponding ? -1 : 0;
          } else {
            // 降序：未响应进程在前，正常进程在后
            return a.processState == ProcessState.notResponding ? -1 : 
                   b.processState == ProcessState.notResponding ? 1 : 0;
          }
        });
        break;
      default:
        // 默认按CPU使用率降序排序
        filtered.sort((a, b) => b.cpuUsagePercent.compareTo(a.cpuUsagePercent));
    }

    setState(() {
      _filteredProcesses = filtered;
    });
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  /// 查看进程详情
  Future<void> _viewProcessDetails(ProcessInfo process) async {
    if (!mounted) return;

    final buildContext = context;
    String formattedUptime = '未知';
    
    try {
      final uptime = DateTime.now().difference(process.startTime);
      formattedUptime = _formatDuration(uptime);
    } catch (e) {
      formattedUptime = '无法计算';
    }

    // 检查进程是否无响应
      final isNotResponding = process.processState == ProcessState.notResponding;

    await showDialog(
      context: buildContext,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            ProcessPriority? selectedPriority;
            String priorityStatus = '';
            bool isLoading = false;

            void loadCurrentPriority() async {
              setState(() => isLoading = true);
              try {
                final priority = await _processManager?.getProcessPriority(process.processId);
                if (priority != null) {
                  // 简化优先级映射
                  selectedPriority = ProcessPriority.normal;
                }
              } catch (e) {
                if (mounted) {
                  log.LogManager.logError('加载进程优先级失败: $e', 'ProcessManagerScreen');
                }
              } finally {
                if (mounted) {
                  setState(() => isLoading = false);
                }
              }
            }

            void changePriority(ProcessPriority priority) async {
              setState(() {
                isLoading = true;
                priorityStatus = '正在修改优先级...';
              });
                
              try {
                final success = await _processManager?.setProcessPriority(process.processId, priority);
                if (mounted) {
                  if (success == true) {
                    selectedPriority = priority;
                    priorityStatus = '优先级修改成功';
                    // 刷新进程列表
                    _refreshProcesses();
                  } else {
                    priorityStatus = '优先级修改失败，可能是系统关键进程或权限不足';
                  }
                }
              } catch (e) {
                if (mounted) {
                  priorityStatus = '修改失败: $e';
                  log.LogManager.logError('修改进程优先级失败: $e', 'ProcessManagerScreen');
                }
              } finally {
                if (mounted) {
                  setState(() => isLoading = false);
                }
              }
            }

            // 初始加载优先级
            if (selectedPriority == null && !isLoading) {
              loadCurrentPriority();
            }

            return AlertDialog(
              title: Text('进程详情 - ${process.processName}'),
              content: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildDetailRow('进程名称', process.processName),
                    _buildDetailRow('进程ID', process.processId.toString()),
                    _buildDetailRow('状态', 
                      isNotResponding ? '未响应' : '正常',
                      isNotResponding
                        ? const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)
                        : null
                    ),
                    _buildDetailRow(
                        '可执行文件',
                        process.executablePath.isEmpty
                            ? '未知'
                            : process.executablePath),
                    _buildDetailRow(
                        'CPU使用率', '${process.cpuUsagePercent.toStringAsFixed(1)}%'),
                    _buildDetailRow('内存使用', '${process.memoryUsageMB} MB'),
                    _buildDetailRow('用户名', process.userName),
                    _buildDetailRow('启动时间', process.startTime.toString()),
                    _buildDetailRow('运行时间', formattedUptime),
                    _buildDetailRow('描述', process.description),
                    if (isNotResponding) 
                      const Padding(
                        padding: EdgeInsets.only(top: 16),
                        child: Text(
                          '警告: 该进程当前未响应。建议先尝试正常结束，如果失败可以使用强制结束功能。',
                          style: TextStyle(color: Colors.orange),
                        ),
                      ),
                    const SizedBox(height: 20),
                    const Text('进程优先级:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    isLoading ? const CircularProgressIndicator() : Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildPriorityButton(ProcessPriority.idle, '空闲', selectedPriority, changePriority, isLoading),
                            _buildPriorityButton(ProcessPriority.belowNormal, '低于正常', selectedPriority, changePriority, isLoading),
                            _buildPriorityButton(ProcessPriority.normal, '正常', selectedPriority, changePriority, isLoading),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildPriorityButton(ProcessPriority.aboveNormal, '高于正常', selectedPriority, changePriority, isLoading),
                            _buildPriorityButton(ProcessPriority.high, '高', selectedPriority, changePriority, isLoading),
                            _buildPriorityButton(ProcessPriority.realtime, '实时', selectedPriority, changePriority, isLoading, isDanger: true),
                          ],
                        ),
                        if (priorityStatus.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Text(
                              priorityStatus,
                              style: TextStyle(
                                color: priorityStatus.contains('成功') ? Colors.green : Colors.red,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('关闭'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _terminateProcess(process.processId, process.processName, false);
                  },
                  child: const Text('结束进程', style: TextStyle(color: Colors.red)),
                ),
                if (isNotResponding)
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _terminateProcess(process.processId, process.processName, true);
                    },
                    child: const Text('强制结束', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                  ),
              ],
            );
          },
        );
      },
    );
  }
  
  Widget _buildDetailRow(String label, String value, [TextStyle? valueStyle]) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(
              value,
              style: valueStyle,
              overflow: TextOverflow.visible,
              softWrap: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(
              value,
              overflow: TextOverflow.ellipsis,
              softWrap: true,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final days = duration.inDays;
    final hours = duration.inHours % 24;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;

    final parts = <String>[];
    if (days > 0) parts.add('$days天');
    if (hours > 0) parts.add('$hours小时');
    if (minutes > 0) parts.add('$minutes分钟');
    if (seconds > 0) parts.add('$seconds秒');

    return parts.isNotEmpty ? parts.join(' ') : '少于1秒';
  }

  Future<void> _terminateProcess(int pid, String name, bool force) async {
    final isSystemProcess = _isSystemProcess(
        _processes.firstWhere((p) => p.processId == pid));

    if (isSystemProcess) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('系统关键进程无法结束')),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(force ? '强制结束进程' : '结束进程'),
            content: Text(force 
                ? '确定要强制结束进程 "$name" (PID: $pid) 吗？\n\n强制结束可能会导致数据丢失！' 
                : '确定要结束进程 "$name" (PID: $pid) 吗？'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('取消'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('确定', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ) ??
        false;

    if (confirmed && _processManager != null) {
      try {
        setState(() {
          _isLoading = true;
        });
        
        final buildContext = context;
        bool success;
        if (force) {
          success = await _processManager!.terminateProcess(pid, force: true);
        } else {
          success = await _processManager!.terminateProcess(pid, force: false);
        }

        if (!buildContext.mounted) return;

        if (success) {
          ScaffoldMessenger.of(buildContext).showSnackBar(
            SnackBar(content: Text(force ? '进程 "$name" 已被强制结束' : '进程 "$name" 已成功结束')),
          );
          _refreshProcesses();
        } else {
          ScaffoldMessenger.of(buildContext).showSnackBar(
            SnackBar(content: Text('结束进程失败，请检查权限')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('结束进程时出错: $e')),
          );
          log.LogManager.logError('结束进程失败: $e', 'ProcessManagerScreen');
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  /// 构建优先级按钮
  Widget _buildPriorityButton(
    ProcessPriority priority,
    String label,
    ProcessPriority? selectedPriority,
    Function(ProcessPriority) onPressed,
    bool isLoading,
    {bool isDanger = false}
  ) {
    final isSelected = selectedPriority == priority;
    return ElevatedButton(
      onPressed: isLoading ? null : () => onPressed(priority),
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected
          ? (isDanger ? Colors.red : Colors.blue)
          : (isDanger ? Colors.red.shade100 : Colors.grey.shade100),
        foregroundColor: isSelected ? Colors.white : Colors.black87,
        minimumSize: const Size(80, 40),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }

  /// 刷新进程列表
  void _refreshProcesses() {
    // 立即刷新进程列表
    setState(() {
      _isLoading = true;
    });
    _loadProcesses();
  }
  }

  String _formatMemory(int mb) {
    if (mb < 1024) return '$mb MB';
    return '${(mb / 1024).toStringAsFixed(2)} GB';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 搜索和筛选栏
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: '搜索进程',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                        _applySearchAndSort();
                      });
                    },
                  ),
                ),
                const SizedBox(width: 16),
                SwitchListTile(
                  title: const Text('显示系统进程'),
                  value: _showSystemProcesses,
                  onChanged: (value) {
                    setState(() {
                      _showSystemProcesses = value;
                      _loadProcesses();
                    });
                  },
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 进程统计信息
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem('总进程数', _processes.length.toString()),
                    _buildStatItem('占用CPU',
                        '${(_processes.map((p) => p.cpuUsagePercent).fold(0.0, (a, b) => a + b)).round()}%'),
                    _buildStatItem(
                        '占用内存',
                        _formatMemory(_processes
                            .map((p) => p.memoryUsageMB * 1024 * 1024) // 转换为字节
                            .fold(0, (a, b) => a + b))),
                    ElevatedButton.icon(
              icon: const Icon(Icons.refresh),
              label: const Text('刷新'),
              onPressed: _isLoading ? null : _loadProcesses,
            ),
            ElevatedButton.icon(
              icon: const Icon(Icons.error_outline),
              label: const Text('检测无响应'),
              onPressed: _isLoading ? null : _checkForUnresponsiveProcesses,
            ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 进程列表
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _filteredProcesses.isEmpty
                      ? const Center(child: Text('没有找到进程'))
                      : _buildProcessTable(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildProcessTable() {
    return SingleChildScrollView(
      child: DataTable(
        columns: [
          DataColumn(
            label: const Text('进程名称'),
            onSort: (columnIndex, ascending) {
              setState(() {
                _sortBy = 'name';
                _sortAscending = ascending;
                _applySearchAndSort();
              });
            },
          ),
          DataColumn(
            label: const Text('PID'),
            numeric: true,
            onSort: (columnIndex, ascending) {
              setState(() {
                _sortBy = 'pid';
                _sortAscending = ascending;
                _applySearchAndSort();
              });
            },
          ),
          DataColumn(
            label: const Text('状态'),
            onSort: (columnIndex, ascending) {
              setState(() {
                _sortBy = 'state';
                _sortAscending = ascending;
                _applySearchAndSort();
              });
            },
          ),
          DataColumn(
            label: const Text('CPU (%)'),
            numeric: true,
            onSort: (columnIndex, ascending) {
              setState(() {
                _sortBy = 'cpu';
                _sortAscending = ascending;
                _applySearchAndSort();
              });
            },
          ),
          DataColumn(
            label: const Text('内存'),
            onSort: (columnIndex, ascending) {
              setState(() {
                _sortBy = 'memory';
                _sortAscending = ascending;
                _applySearchAndSort();
              });
            },
          ),
          DataColumn(
            label: const Text('用户'),
          ),
          DataColumn(
            label: const Text('操作'),
          ),
        ],
        rows: _filteredProcesses.map((process) {
          final isNotResponding = process.processState == 'notResponding';
          
          return DataRow(
            onSelectChanged: (selected) {
              if (selected != null && selected) {
                _viewProcessDetails(process);
              }
            },
            cells: [
              DataCell(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(process.processName,
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        if (isNotResponding)
                          const Padding(
                        padding: EdgeInsets.only(left: 8.0),
                        child: Icon(Icons.error_outline, 
                            color: Colors.red, size: 16),
                      ),
                      ],
                    ),
                    Text(process.description,
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              DataCell(Text(process.processId.toString())),
              DataCell(
                Text(
                  isNotResponding ? '未响应' : '正常',
                  style: TextStyle(
                    color: isNotResponding ? Colors.red : Colors.green,
                    fontWeight: isNotResponding ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
              DataCell(
                Stack(
                  children: [
                    Text(process.cpuUsagePercent.toStringAsFixed(1)),
                    LinearProgressIndicator(
                      value: process.cpuUsagePercent / 100,
                      minHeight: 4,
                      backgroundColor: Colors.transparent,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        process.cpuUsagePercent > 70
                            ? Colors.red
                            : process.cpuUsagePercent > 40
                                ? Colors.orange
                                : Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
              DataCell(Text('${process.memoryUsageMB} MB')),
              DataCell(Text(process.userName)),
              DataCell(
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.info_outline, color: Colors.blue),
                      onPressed: () => _viewProcessDetails(process),
                      tooltip: '查看详情',
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.red),
                      onPressed: () => _terminateProcess(
                          process.processId, process.processName, false),
                      tooltip: '结束进程',
                    ),
                    if (isNotResponding)
                      IconButton(
                        icon: const Icon(Icons.delete_forever, color: Colors.redAccent),
                        onPressed: () => _terminateProcess(
                            process.processId, process.processName, true),
                        tooltip: '强制结束',
                      ),
                  ],
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}
