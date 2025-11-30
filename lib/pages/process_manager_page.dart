// :? process_manager_page.dart
// : 1.0.7
// : 2025-11-30
// : Sut
// : ?
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'dart:math';
import '../providers/process_manager_provider.dart';
import '../models/process_info.dart';

/// 
class ProcessManagerPage extends StatefulWidget {
  const ProcessManagerPage({Key? key}) : super(key: key);

  @override
  State<ProcessManagerPage> createState() => _ProcessManagerPageState();
}

class _ProcessManagerPageState extends State<ProcessManagerPage> {
  final TextEditingController _searchController = TextEditingController();
  
  @override
  void initState() {
    super.initState();
    // 
    final provider = Provider.of<ProcessManagerProvider>(context, listen: false);
    provider.loadProcesses();
    
    // 5
    _startAutoRefresh();
  }
  
  @override
  void dispose() {
    _searchController.dispose();
    _stopAutoRefresh();
    super.dispose();
  }
  
  Timer? _refreshTimer;
  
  void _startAutoRefresh() {
    _refreshTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      final provider = Provider.of<ProcessManagerProvider>(context, listen: false);
      provider.loadProcesses();
    });
  }
  
  /// 
  void _stopAutoRefresh() {
    _refreshTimer?.cancel();
  }
  
  /// 
  String _formatBytes(int bytes, int decimals) {
    if (bytes <= 0) return '0 B';
    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB', 'PB', 'EB', 'ZB', 'YB'];
    var i = (log(bytes) / log(1024)).floor();
    return '${(bytes / pow(1024, i)).toStringAsFixed(decimals)} ${suffixes[i]}';
  }
  
  /// 
  void _showProcessMenu(BuildContext context, ProcessInfo process) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text(''),
                onTap: () {
                  Navigator.pop(context);
                  _showProcessDetails(context, process);
                },
              ),
              ListTile(
                leading: const Icon(Icons.stop),
                title: const Text(''),
                textColor: Colors.red,
                onTap: () {
                  Navigator.pop(context);
                  _terminateProcess(context, process);
                },
              ),
              ListTile(
                leading: const Icon(Icons.speed),
                title: const Text('设置优先级'),
                onTap: () {
                  Navigator.pop(context);
                  _showPriorityDialog(context, process);
                },
              ),
              if (process.status == ProcessStatus.running) ...[
                ListTile(
                  leading: const Icon(Icons.pause),
                  title: const Text(''),
                  onTap: () {
                    Navigator.pop(context);
                    _suspendProcess(context, process);
                  },
                ),
              ] else ...[
                ListTile(
                  leading: const Icon(Icons.play_arrow),
                  title: const Text(''),
                  onTap: () {
                    Navigator.pop(context);
                    _resumeProcess(context, process);
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }
  
  /// 
  void _showProcessDetails(BuildContext context, ProcessInfo process) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(': ${process.name}'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDetailRow('PID', process.pid.toString()),
                _buildDetailRow('', process.name),
                _buildDetailRow('', process.path),
                _buildDetailRow('状态', _getStatusText(process.status)),
                _buildDetailRow('优先级', _getPriorityText(process.priority)),
                _buildDetailRow('CPU使用率', '${process.cpuUsage.toStringAsFixed(1)}%'),
                _buildDetailRow('', _formatBytes(process.memoryUsage, 2)),
                _buildDetailRow('用户名', process.username),
                _buildDetailRow('', process.description),
                _buildDetailRow('', process.startTime.toString()),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(''),
            ),
          ],
        );
      },
    );
  }
  
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }
  
  String _getStatusText(ProcessStatus status) {
    switch (status) {
      case ProcessStatus.running:
        return '运行中';
      case ProcessStatus.suspended:
        return '已暂停';
      case ProcessStatus.stopped:
        return '已停止';
      case ProcessStatus.zombie:
        return '';
      default:
        return '';
    }
  }
  
  String _getPriorityText(ProcessPriority priority) {
    switch (priority) {
      case ProcessPriority.realtime:
        return '';
      case ProcessPriority.high:
        return '高';
      case ProcessPriority.aboveNormal:
        return '';
      case ProcessPriority.normal:
        return '';
      case ProcessPriority.belowNormal:
        return '';
      case ProcessPriority.low:
        return '低';
      case ProcessPriority.idle:
        return '';
      default:
        return '';
    }
  }
  
  /// 
  void _terminateProcess(BuildContext context, ProcessInfo process) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(''),
          content: Text('确定要终止进程 "${process.name}" (PID: ${process.pid}) 吗？'),"${process.name}" (PID: ${process.pid}) '),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(''),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                final provider = Provider.of<ProcessManagerProvider>(context, listen: false);
                await provider.terminateProcess(process.pid, false);
              },
              child: const Text(''),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
            ),
          ],
        );
      },
    );
  }
  
  /// 
  void _showPriorityDialog(BuildContext context, ProcessInfo process) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('设置进程优先级'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: ProcessPriority.values.map((priority) {
                return RadioListTile<ProcessPriority>(
                  title: Text(_getPriorityText(priority)),
                  value: priority,
                  groupValue: process.priority,
                  onChanged: (value) {
                    if (value != null) {
                      Navigator.pop(context);
                      _setProcessPriority(context, process, value);
                    }
                  },
                );
              }).toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(''),
            ),
          ],
        );
      },
    );
  }
  
  void _setProcessPriority(BuildContext context, ProcessInfo process, ProcessPriority priority) {
    final provider = Provider.of<ProcessManagerProvider>(context, listen: false);
    provider.setProcessPriority(process.pid, priority);
  }
  
  /// 
  void _suspendProcess(BuildContext context, ProcessInfo process) {
    final provider = Provider.of<ProcessManagerProvider>(context, listen: false);
    provider.suspendProcess(process.pid);
  }
  
  /// 
  void _resumeProcess(BuildContext context, ProcessInfo process) {
    final provider = Provider.of<ProcessManagerProvider>(context, listen: false);
    provider.resumeProcess(process.pid);
  }
  
  /// 
  Widget _buildSortButton(BuildContext context, ProcessSortType sortType, String label) {
    final provider = Provider.of<ProcessManagerProvider>(context);
    final isActive = provider.sortType == sortType;
    
    return TextButton.icon(
      onPressed: () => provider.setSortType(sortType),
      icon: Icon(
        isActive ? (provider.isAscending ? Icons.arrow_upward : Icons.arrow_downward) : Icons.sort,
        size: 16,
      ),
      label: Text(
        label,
        style: TextStyle(
          color: isActive ? Theme.of(context).primaryColor : null,
          fontWeight: isActive ? FontWeight.bold : null,
        ),
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProcessManagerProvider(),
      child: Consumer<ProcessManagerProvider>(
        builder: (context, provider, child) {
          return Scaffold(
            appBar: AppBar(
              title: const Text(''),
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () => provider.loadProcesses(),
                  tooltip: '',
                ),
              ],
            ),
            body: Column(
              children: [
                // ?                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: '搜索进程...'
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                provider.setSearchKeyword('');
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                    onChanged: (value) => provider.setSearchKeyword(value),
                  ),
                ),
                
                // 
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildSortButton(context, ProcessSortType.name, ''),
                      _buildSortButton(context, ProcessSortType.cpuUsage, 'CPU'),
                      _buildSortButton(context, ProcessSortType.memoryUsage, ''),
                      _buildSortButton(context, ProcessSortType.pid, 'PID'),
                      _buildSortButton(context, ProcessSortType.startTime, ''),
                    ],
                  ),
                ),
                
                // 
                if (provider.resourceStats != null) ...[
                  Container(
                    padding: const EdgeInsets.all(8.0),
                    color: Theme.of(context).primaryColor.withOpacity(0.1),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Text(': ${provider.resourceStats!.totalProcesses}'),
                        Text('? ${provider.resourceStats!.runningProcesses}'),
                        Text('CPU ? ${provider.resourceStats!.totalCpuUsage.toStringAsFixed(1)}%'),
                        Text(': ${_formatBytes(provider.resourceStats!.totalMemoryUsage, 2)}'),
                      ],
                    ),
                  ),
                ],
                
                // 
                Expanded(
                  child: provider.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : provider.errorMessage != null
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(provider.errorMessage!),
                                  TextButton(
                                    onPressed: () => provider.loadProcesses(),
                                    child: const Text(''),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              itemCount: provider.processes.length,
                              itemBuilder: (context, index) {
                                final process = provider.processes[index];
                                return Card(
                                  margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                                  child: ListTile(
                                    leading: CircleAvatar(
                                      backgroundColor: _getStatusColor(process.status),
                                      radius: 12,
                                    ),
                                    title: Text(process.name),
                                    subtitle: Text('PID: ${process.pid} | ${process.username}'),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text('${process.cpuUsage.toStringAsFixed(1)}%'),
                                        const SizedBox(width: 16),
                                        Text(_formatBytes(process.memoryUsage, 1)),
                                      ],
                                    ),
                                    onTap: () => _showProcessMenu(context, process),
                                  ),
                                );
                              },
                            ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
  
  Color _getStatusColor(ProcessStatus status) {
    switch (status) {
      case ProcessStatus.running:
        return Colors.green;
      case ProcessStatus.suspended:
        return Colors.yellow;
      case ProcessStatus.stopped:
        return Colors.red;
      case ProcessStatus.zombie:
        return Colors.grey;
      default:
        return Colors.blueGrey;
    }
  }
}

