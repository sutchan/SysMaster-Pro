import 'package:flutter/material.dart';
import '../modules/process_manager.dart';
import 'dart:async';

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
  bool _showSystemProcesses = false;
  String _sortBy = 'cpu'; // 'cpu', 'memory', 'pid', 'name'
  bool _sortAscending = false;
  ProcessManager? _processManager;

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
              p.description.toLowerCase().contains(query))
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
            ? a.processName.compareTo(b.processName)
            : b.processName.compareTo(a.processName));
        break;
    }

    _filteredProcesses = filtered;
  }

  Future<void> _viewProcessDetails(ProcessInfo process) async {
    if (!mounted) return;

    final buildContext = context;
    // 计算进程运行时间
    final uptime = DateTime.now().difference(process.startTime);
    final formattedUptime = _formatDuration(uptime);

    await showDialog(
      context: buildContext,
      builder: (context) => AlertDialog(
        title: const Text('进程详情'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('进程名称', process.processName),
              _buildDetailRow('进程ID', process.processId.toString()),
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
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('结束进程'),
            content: Text('确定要结束进程 $name (PID: $pid) 吗？'),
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

    if (confirmed) {
      final buildContext = context;
      try {
        final success =
            await _processManager?.terminateProcess(pid, force: force) ?? false;

        if (!buildContext.mounted) return;

        if (success) {
          ScaffoldMessenger.of(buildContext).showSnackBar(
            SnackBar(content: Text('进程 $name 已成功结束')),
          );
          await _loadProcesses();
        } else {
          ScaffoldMessenger.of(buildContext).showSnackBar(
            SnackBar(content: Text('结束进程失败')),
          );
        }
      } catch (e) {
        if (buildContext.mounted) {
          ScaffoldMessenger.of(buildContext).showSnackBar(
            SnackBar(content: Text('结束进程时出错: $e')),
          );
        }
      }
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
                      onPressed: _loadProcesses,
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
                    Text(process.processName,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(process.description,
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey),
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              DataCell(Text(process.processId.toString())),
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
