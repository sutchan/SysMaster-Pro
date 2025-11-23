/// 文件名: processManagerScreen.dart
/// 版本号: 1.0.4
/// 更新日期: 2025-06-17
/// 描述: 进程管理界面，显示系统进程列表、资源使用情况，支持进程管理和操作
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;

// Process state and priority constants
// 进程状态常量
const String processStateRunning = 'running';
const String processStateStopped = 'stopped';
const String processStateZombie = 'zombie';

// 进程优先级常量
const String processPriorityLow = 'low';
const String processPriorityNormal = 'normal';
const String processPriorityHigh = 'high';
const String processPriorityRealtime = 'realtime';
const String processPriorityBelowNormal = 'below_normal';
const String processPriorityAboveNormal = 'above_normal';
const String processPriorityIdle = 'idle';

class ProcessManagerScreen extends StatefulWidget {
  const ProcessManagerScreen({super.key});

  @override
  State<ProcessManagerScreen> createState() => _ProcessManagerScreenState();
}

class _ProcessManagerScreenState extends State<ProcessManagerScreen> {
  List<dynamic> _processes = [];
  List<dynamic> _filteredProcesses = [];
  String _searchQuery = '';
  bool _isLoading = true;
  bool _showSystemProcesses = false;
  String _sortBy = 'cpu'; // 'cpu', 'memory', 'pid', 'name'
  bool _sortAscending = false;
  dynamic _processManager;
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
    setState(() {
      _isLoading = true;
    });

    if (kIsWeb) {
      // Web平台不支持进程管理功能
      setState(() {
        _isLoading = false;
        _processes = [];
        _filteredProcesses = [];
      });
      _showWebUnsupportedMessage();
      return;
    }

    _processManager = null; // 初始化为 null，避免未就绪时误用
    await _loadProcesses();
    // 设置定时刷新，间隔 3 秒
    _refreshTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted) {
        _loadProcesses();
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> _loadProcesses() async {
    if (_processManager == null) {
      // 使用系统 ProcessManager（待接入）
      // _processManager = ProcessManager();
      // 目前使用模拟数据
      _processes = _generateMockProcesses();
    } else {
      try {
        // 调用 ProcessManager.getProcesses()
        // _processes = await _processManager.getProcesses();
        // 目前使用模拟数据
        _processes = _generateMockProcesses();
      } catch (e) {
        // 处理错误
        debugPrint('加载进程列表错误: $e');
      }
    }

    setState(() {
      _isLoading = false;
      _applySearchAndSort();
    });
  }

  void _applySearchAndSort() {
    // 应用过滤和排序
    List<dynamic> filtered = _processes;
    if (_searchQuery.isNotEmpty) {
      String query = _searchQuery.toLowerCase();
      filtered = _processes.where((process) {
        final processMap = process as Map<String, dynamic>;
        return (processMap['processName']?.toString().toLowerCase().contains(query) ?? false) ||
               (processMap['description']?.toString().toLowerCase().contains(query) ?? false) ||
               (processMap['userName']?.toString().toLowerCase().contains(query) ?? false) ||
               (processMap['processId']?.toString().contains(query) ?? false) ||
               (processMap['processState'] == processStateZombie && query.contains('未响应')));
      }).toList();
    }

    // 排序
    switch (_sortBy) {
      case 'cpu':
        filtered.sort((a, b) {
          final aCpu = (a['cpuUsage'] as num?) ?? 0;
          final bCpu = (b['cpuUsage'] as num?) ?? 0;
          return _sortAscending ? aCpu.compareTo(bCpu) : bCpu.compareTo(aCpu);
        });
        break;
      case 'memory':
        filtered.sort((a, b) {
          final aMemory = (a['memoryUsageMB'] as num?) ?? 0;
          final bMemory = (b['memoryUsageMB'] as num?) ?? 0;
          return _sortAscending ? aMemory.compareTo(bMemory) : bMemory.compareTo(aMemory);
        });
        break;
      case 'pid':
        filtered.sort((a, b) {
          final aPid = int.tryParse(a['processId'].toString()) ?? 0;
          final bPid = int.tryParse(b['processId'].toString()) ?? 0;
          return _sortAscending ? aPid.compareTo(bPid) : bPid.compareTo(aPid);
        });
        break;
      case 'name':
        filtered.sort((a, b) {
          final aName = (a['processName'] as String?) ?? '';
          final bName = (b['processName'] as String?) ?? '';
          return _sortAscending ? aName.compareTo(bName) : bName.compareTo(aName);
        });
        break;
      case 'state':
        // 未响应进程排在前面
        filtered.sort((a, b) {
          bool aIsNotResponding = a['processState'] == processStateZombie;
          bool bIsNotResponding = b['processState'] == processStateZombie;
          if (aIsNotResponding && !bIsNotResponding) return -1;
          if (!aIsNotResponding && bIsNotResponding) return 1;
          return 0;
        });
        break;
      default:
        // 默认按CPU使用率降序排列
        filtered.sort((a, b) {
          final aCpu = (a['cpuUsage'] as num?) ?? 0;
          final bCpu = (b['cpuUsage'] as num?) ?? 0;
          return bCpu.compareTo(aCpu);
        });
    }

    setState(() {
      _filteredProcesses = filtered;
    });
  }

  void _viewProcessDetails(dynamic process) {
    // 显示进程详情对话框
    // 在对话框中显示进程的详细信息
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(process['processName'] ?? '进程详情'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDetailRow('PID', process['processId']?.toString() ?? '未知'),
                _buildDetailRow('CPU使用', '${process['cpuUsage'] ?? 0}%'),
                _buildDetailRow('内存使用', '${process['memoryUsageMB'] ?? 0} MB'),
                _buildDetailRow('用户', process['userName'] ?? '未知'),
                _buildDetailRow('路径', process['path'] ?? '未知'),
                _buildDetailRow('描述', process['description'] ?? '未知'),
                _buildDetailRow('优先级', _mapPriorityText(process['priority'])),
                _buildDetailRow('状态', process['processState'] == processStateZombie ? '未响应' : '运行中',
                    process['processState'] == processStateZombie ? TextStyle(color: Colors.red) : null),
                _buildDetailRow('启动时间', process['startTime'] ?? '未知'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('关闭'),
            ),
          ],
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
            ),
          ),
        ],
      ),
    );
  }

  String _getPriorityText(String? priority) {
    return _mapPriorityText(priority);
  }

  String _mapPriorityText(String? priority) {
    switch (priority) {
      case processPriorityLow:
        return '低';
      case processPriorityBelowNormal:
        return '低于正常';
      case processPriorityNormal:
        return '正常';
      case processPriorityAboveNormal:
        return '高于正常';
      case processPriorityHigh:
        return '高';
      case processPriorityRealtime:
        return '实时';
      case processPriorityIdle:
        return '空闲';
      default:
        return '未知';
    }
  }

  Future<void> _terminateProcess(String processId, String processName, bool force) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(force ? '强制终止进程' : '终止进程'),
          content: Text('确认${force ? '强制' : ''}终止进程 "$processName" (PID: $processId)吗？'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: const Text('终止'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      try {
        setState(() {
          _isLoading = true;
        });
        // 使用系统ProcessManager的terminateProcess()方法
        // await _processManager.terminateProcess(processId, force);
        // 模拟进程终止
        await Future.delayed(const Duration(milliseconds: 500));
        // 重新加载进程列表
        await _loadProcesses();
        // 显示成功消息
        _showSuccessMessage('进程${force ? '强制' : ''}终止成功');
      } catch (e) {
        // 显示错误消息
        _showErrorMessage('终止进程失败: $e');
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  Future<void> _checkForUnresponsiveProcesses() async {
    try {
      setState(() {
        _isLoading = true;
      });
      // 使用系统ProcessManager的checkForUnresponsiveProcesses()
        // final unresponsiveCount = await _processManager.checkForUnresponsiveProcesses();
        // 模拟检查未响应进程
        await Future.delayed(const Duration(seconds: 2));
        final unresponsiveCount = _processes.where((p) => p['processState'] == processStateZombie).length;
        setState(() {
          _unresponsiveProcessCount = unresponsiveCount;
          _isLoading = false;
        });
        // 显示检查结果
        if (unresponsiveCount > 0) {
          _showInfoMessage('检测到 $unresponsiveCount 个未响应进程');
        } else {
          _showInfoMessage('没有检测到未响应进程');
        }
      } catch (e) {
        _showErrorMessage('检查未响应进程时发生错误: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showWebUnsupportedMessage() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('功能不支持'),
            content: const Text('Web 平台暂不支持进程管理功能，请在桌面环境使用。'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('关闭'),
              ),
            ],
          );
        },
      );
    });
  }

  void _showSuccessMessage(String message) {
    _showMessage(message, Colors.green);
  }

  void _showErrorMessage(String message) {
    _showMessage(message, Colors.red);
  }

  void _showInfoMessage(String message) {
    _showMessage(message, Colors.blue);
  }

  void _showMessage(String message, Color color) {
    final snackBar = SnackBar(
      content: Text(message),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  List<Map<String, dynamic>> _generateMockProcesses() {
    // 生成模拟进程数据
    return [
      {
        'processId': '1234',
        'processName': 'System',
        'description': '系统进程',
        'cpuUsage': 2.5,
        'memoryUsageMB': 128.4,
        'userName': 'SYSTEM',
        'path': 'C:\\Windows\\System32\\System.exe',
        'priority': processPriorityHigh,
        'processState': processStateRunning,
        'startTime': '2023-01-01 00:00:00',
      },
      {
        'processId': '2345',
        'processName': 'Chrome',
        'description': 'Web 浏览器',
        'cpuUsage': 15.2,
        'memoryUsageMB': 1245.7,
        'userName': 'User',
        'path': 'C:\\Program Files\\Google\\Chrome\\chrome.exe',
        'priority': processPriorityNormal,
        'processState': processStateRunning,
        'startTime': '2023-01-01 12:34:56',
      },
      {
        'processId': '3456',
        'processName': 'Explorer',
        'description': 'Windows 资源管理器',
        'cpuUsage': 3.1,
        'memoryUsageMB': 345.2,
        'userName': 'User',
        'path': 'C:\\Windows\\explorer.exe',
        'priority': processPriorityNormal,
        'processState': processStateRunning,
        'startTime': '2023-01-01 00:00:01',
      },
      {
        'processId': '4567',
        'processName': 'Notepad',
        'description': '记事本',
        'cpuUsage': 0.1,
        'memoryUsageMB': 15.8,
        'userName': 'User',
        'path': 'C:\\Windows\\System32\\notepad.exe',
        'priority': processPriorityBelowNormal,
        'processState': processStateRunning,
        'startTime': '2023-01-01 13:45:21',
      },
      {
        'processId': '5678',
        'processName': 'HangingApp',
        'description': '未响应的程序',
        'cpuUsage': 0.0,
        'memoryUsageMB': 120.5,
        'userName': 'User',
        'path': 'C:\\Program Files\\HangingApp\\HangingApp.exe',
        'priority': processPriorityNormal,
        'processState': processStateZombie,
        'startTime': '2023-01-01 10:23:45',
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('进程管理'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 搜索框
            TextField(
              decoration: const InputDecoration(
                labelText: '搜索进程',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                  _applySearchAndSort();
                });
              },
            ),
            const SizedBox(height: 16),

            // 系统进程显示开关
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('仅显示系统进程'),
                Switch(
                  value: _showSystemProcesses,
                  onChanged: (value) {
                    setState(() {
                      _showSystemProcesses = value;
                      _applySearchAndSort();
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 统计信息
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem('总进程数', '${_filteredProcesses.length}'),
                    _buildStatItem('CPU总占用', '${_calculateTotalCpuUsage()}%'),
                    _buildStatItem('内存总占用', '${_calculateTotalMemoryUsage()} MB'),
                    if (_unresponsiveProcessCount != null)
                      _buildStatItem(
                        '未响应进程',
                        '$_unresponsiveProcessCount',
                        TextStyle(color: Colors.red),
                      );
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 操作按钮
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton(
                  onPressed: _isLoading ? null : () => _loadProcesses(),
                  child: const Text('刷新'),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  icon: const Icon(Icons.error_outline),
                  label: const Text('检查未响应'),
                  onPressed: _isLoading ? null : _checkForUnresponsiveProcesses,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 进程列表
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _filteredProcesses.isEmpty
                      ? const Center(child: Text('没有找到匹配的进程'))
                      : _buildProcessTable(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, [TextStyle? valueStyle]) {
    return Column(
      children: [
        Text(value,
            style: (valueStyle ?? const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  String _calculateTotalCpuUsage() {
    final totalCpu = _filteredProcesses.fold(0.0, (sum, process) {
      final processMap = process as Map<String, dynamic>;
      return sum + (processMap['cpuUsage'] as num? ?? 0);
    });
    return totalCpu.toStringAsFixed(1);
  }

  String _calculateTotalMemoryUsage() {
    final totalMemory = _filteredProcesses.fold(0.0, (sum, process) {
      final processMap = process as Map<String, dynamic>;
      return sum + (processMap['memoryUsageMB'] as num? ?? 0);
    });
    return totalMemory.toStringAsFixed(1);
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
            label: const Text('内存 (MB)'),
            numeric: true,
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
          final processMap = process as Map<String, dynamic>;
          final bool isNotResponding = processMap['processState'] == processStateZombie;
          return DataRow(
            cells: [
              DataCell(
                Row(
                  children: [
                    Icon(
                      isNotResponding ? Icons.warning : Icons.apps,
                      color: isNotResponding ? Colors.red : Colors.blue,
                    ),
                    const SizedBox(width: 8),
                    Text(processMap['processName'] ?? ''),
                  ],
                ),
              ),
              DataCell(Text(processMap['processId'] ?? '')),
              DataCell(
                Text(
                  isNotResponding ? '未响应' : '运行中',
                  style: TextStyle(color: isNotResponding ? Colors.red : Colors.green),
                ),
              ),
              DataCell(
                Text(
                  '${processMap['cpuUsage'] ?? 0}%',
                  style: TextStyle(
                    fontWeight: (processMap['cpuUsage'] as num? ?? 0) > 50 ? FontWeight.bold : null,
                    color: (processMap['cpuUsage'] as num? ?? 0) > 80 ? Colors.red : null,
                  ),
                ),
              ),
              DataCell(Text('${processMap['memoryUsageMB'] ?? 0} MB')),
              DataCell(Text(processMap['userName'] ?? '')),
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
                          processMap['processId'] ?? '', processMap['processName'] ?? '', false),
                      tooltip: '终止进程',
                    ),
                    if (isNotResponding)
                      IconButton(
                        icon: const Icon(Icons.delete_forever, color: Colors.redAccent),
                        onPressed: () => _terminateProcess(
                            processMap['processId'] ?? '', processMap['processName'] ?? '', true),
                        tooltip: '强制终止',
                      )
                  ],
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  /// 生成模拟进程数据
  List<Map<String, dynamic>> _generateMockProcesses() {
    final List<Map<String, dynamic>> mockProcesses = [
      {
        'processId': '1234',
        'processName': 'chrome.exe',
        'description': 'Google Chrome',
        'cpuUsage': 15.2,
        'memoryUsageMB': 512.3,
        'userName': 'User',
        'path': 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe',
        'priority': processPriorityNormal,
        'processState': processStateRunning,
        'startTime': '2023-11-22 09:30:00',
      },
      {
        'processId': '5678',
        'processName': 'code.exe',
        'description': 'Visual Studio Code',
        'cpuUsage': 8.7,
        'memoryUsageMB': 324.5,
        'userName': 'User',
        'path': 'C:\\Program Files\\Microsoft VS Code\\Code.exe',
        'priority': processPriorityNormal,
        'processState': processStateRunning,
        'startTime': '2023-11-22 09:15:00',
      },
      {
        'processId': '9012',
        'processName': 'explorer.exe',
        'description': 'Windows Explorer',
        'cpuUsage': 2.1,
        'memoryUsageMB': 98.7,
        'userName': 'User',
        'path': 'C:\\Windows\\explorer.exe',
        'priority': processPriorityNormal,
        'processState': processStateRunning,
        'startTime': '2023-11-22 08:00:00',
      },
      {
        'processId': '3456',
        'processName': 'not_responding.exe',
        'description': 'Not Responding Application',
        'cpuUsage': 0.0,
        'memoryUsageMB': 45.2,
        'userName': 'User',
        'path': 'C:\\Program Files\\Test\\not_responding.exe',
        'priority': processPriorityNormal,
        'processState': processStateZombie,
        'startTime': '2023-11-22 10:45:00',
      },
    ];

    // 更新未响应进程计数
    _unresponsiveProcessCount = mockProcesses
        .where((p) => p['processState'] == processStateZombie)
        .length;

    return mockProcesses;
  }

  /// 显示Web平台不支持的消息
  void _showWebUnsupportedMessage() {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Web平台不支持进程管理功能'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  /// 将进程优先级映射为显示文本
  String _mapPriorityText(String? priority) {
    switch (priority) {
      case processPriorityLow:
        return '低';
      case processPriorityNormal:
        return '正常';
      case processPriorityHigh:
        return '高';
      case processPriorityRealtime:
        return '实时';
      case processPriorityBelowNormal:
        return '低于正常';
      case processPriorityAboveNormal:
        return '高于正常';
      case processPriorityIdle:
        return '空闲';
      default:
        return '未知';
    }
  }

  /// 终止进程
  void _terminateProcess(String processId, String processName, bool force) {
    // 显示确认对话框
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('确认终止进程'),
        content: Text('确定要${force ? '强制' : ''}终止进程 "$processName" (PID: $processId) 吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // 这里应该调用实际的进程终止API
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('进程 "$processName" 已被${force ? '强制' : ''}终止'),
                ),
              );
              // 重新加载进程列表
              _loadProcesses();
            },
            child: Text(
              '确认',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  /// 检查未响应进程
  void _checkForUnresponsiveProcesses() {
    // 在实际应用中，这里应该检查进程的响应状态
    // 目前只是模拟
    setState(() {
      _unresponsiveProcessCount = _processes
          .where((p) => (p as Map<String, dynamic>)['processState'] == processStateZombie)
          .length;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('发现 $_unresponsiveProcessCount 个未响应进程'),
        backgroundColor: _unresponsiveProcessCount! > 0 ? Colors.orange : Colors.green,
      ),
    );
  }
}

