import 'package:flutter/material.dart';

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

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    _processManager = ProcessManager();
    await _loadProcesses();
    // 设置定期刷新
    // Timer.periodic(const Duration(seconds: 3), (timer) => _loadProcesses());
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
    final lowerName = process.name.toLowerCase();
    return systemNames.any((name) => lowerName.contains(name)) || 
           process.pid < 1000;
  }

  void _applySearchAndSort() {
    // 搜索过滤
    var filtered = _processes;
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = _processes.where((p) => 
        p.name.toLowerCase().contains(query) ||
        p.description?.toLowerCase().contains(query) == true
      ).toList();
    }

    // 排序
    switch (_sortBy) {
      case 'cpu':
        filtered.sort((a, b) => _sortAscending ? 
            a.cpuUsage.compareTo(b.cpuUsage) : 
            b.cpuUsage.compareTo(a.cpuUsage));
        break;
      case 'memory':
        filtered.sort((a, b) => _sortAscending ? 
            a.memoryUsage.compareTo(b.memoryUsage) : 
            b.memoryUsage.compareTo(a.memoryUsage));
        break;
      case 'pid':
        filtered.sort((a, b) => _sortAscending ? 
            a.pid.compareTo(b.pid) : 
            b.pid.compareTo(a.pid));
        break;
      case 'name':
        filtered.sort((a, b) => _sortAscending ? 
            a.name.compareTo(b.name) : 
            b.name.compareTo(a.name));
        break;
    }

    _filteredProcesses = filtered;
  }

  Future<void> _terminateProcess(int pid, String name) async {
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
    ) ?? false;

    if (confirmed) {
      try {
        final success = await _processManager?.terminateProcess(pid) ?? false;
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('进程 $name 已成功结束')),
          );
          await _loadProcesses();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('结束进程失败')),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('结束进程时出错: $e')),
        );
      }
    }
  }

  String _formatMemory(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(2)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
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
                    _buildStatItem('占用CPU', '${_processes.map((p) => p.cpuUsage).fold(0.0, (a, b) => a + b).round()}%'),
                    _buildStatItem('占用内存', 
                      _formatMemory(_processes.map((p) => p.memoryUsage).fold(0, (a, b) => a + b))),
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
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
            label: const Text('状态'),
          ),
          DataColumn(
            label: const Text('操作'),
          ),
        ],
        rows: _filteredProcesses.map((process) {
          return DataRow(
            cells: [
              DataCell(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(process.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    if (process.description != null) 
                      Text(process.description!, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
              DataCell(Text(process.pid.toString())),
              DataCell(
                Stack(
                  children: [
                    Text(process.cpuUsage.toStringAsFixed(1)),
                    LinearProgressIndicator(
                      value: process.cpuUsage / 100,
                      minHeight: 4,
                      backgroundColor: Colors.transparent,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        process.cpuUsage > 70 ? Colors.red : 
                        process.cpuUsage > 40 ? Colors.orange : Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
              DataCell(Text(_formatMemory(process.memoryUsage))),
              DataCell(
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: process.status == 'Running' ? Colors.green : Colors.grey,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    process.status,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ),
              DataCell(
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.red),
                  onPressed: () => _terminateProcess(process.pid, process.name),
                  tooltip: '结束进程',
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

// 模拟数据类
class ProcessInfo {
  final int pid;
  final String name;
  final String? description;
  final double cpuUsage;
  final int memoryUsage; // 字节
  final String status;
  final String username;

  ProcessInfo({
    required this.pid,
    required this.name,
    this.description,
    required this.cpuUsage,
    required this.memoryUsage,
    required this.status,
    required this.username,
  });
}

// 为了确保代码能运行，扩展ProcessManager类
class ProcessManager {
  Future<List<ProcessInfo>> getRunningProcesses() async {
    // 模拟数据
    return [
      ProcessInfo(
        pid: 1234,
        name: 'chrome.exe',
        description: 'Google Chrome',
        cpuUsage: 15.3,
        memoryUsage: 512 * 1024 * 1024,
        status: 'Running',
        username: 'user',
      ),
      ProcessInfo(
        pid: 2345,
        name: 'firefox.exe',
        description: 'Mozilla Firefox',
        cpuUsage: 8.7,
        memoryUsage: 400 * 1024 * 1024,
        status: 'Running',
        username: 'user',
      ),
      ProcessInfo(
        pid: 3456,
        name: 'explorer.exe',
        description: 'Windows Explorer',
        cpuUsage: 2.1,
        memoryUsage: 150 * 1024 * 1024,
        status: 'Running',
        username: 'user',
      ),
      ProcessInfo(
        pid: 4567,
        name: 'notepad.exe',
        description: 'Notepad',
        cpuUsage: 0.5,
        memoryUsage: 10 * 1024 * 1024,
        status: 'Running',
        username: 'user',
      ),
      ProcessInfo(
        pid: 5678,
        name: 'vscode.exe',
        description: 'Visual Studio Code',
        cpuUsage: 12.8,
        memoryUsage: 250 * 1024 * 1024,
        status: 'Running',
        username: 'user',
      ),
    ];
  }

  Future<bool> terminateProcess(int pid) async {
    // 模拟终止进程
    print('终止进程 $pid');
    return true;
  }

  Future<int> getRunningProcessesCount() async {
    return 5;
  }
}