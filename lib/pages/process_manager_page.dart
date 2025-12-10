/// 文件名: process_manager_page.dart

/// 版本: 1.0.8

/// 更新日期: 2025-12-03

/// 作者: Sut

/// 描述: SysMaster-Pro 模块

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

    final provider =

        Provider.of<ProcessManagerProvider>(context, listen: false);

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

      final provider =

          Provider.of<ProcessManagerProvider>(context, listen: false);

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

                _buildDetailRow(

                    'CPU使用率', '${process.cpuUsage.toStringAsFixed(1)}%'),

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

        return '';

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

    }

  }

  ///

  void _terminateProcess(BuildContext context, ProcessInfo process) {

    showDialog(

      context: context,

      builder: (context) {

        return AlertDialog(

          title: const Text(''),

          content: Text('确定要终止进程 "${process.name}" (PID: ${process.pid}) 吗？'),

          actions: [

            TextButton(

              onPressed: () => Navigator.pop(context),

              child: const Text(''),

            ),

            TextButton(

              onPressed: () async {

                Navigator.pop(context);

                final provider =

                    Provider.of<ProcessManagerProvider>(context, listen: false);

                await provider.terminateProcess(process.pid, false);

              },

              style: TextButton.styleFrom(foregroundColor: Colors.red),

              child: const Text(''),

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

                return ListTile(

                  title: Text(_getPriorityText(priority)),

                  leading: Icon(

                    process.priority == priority

                        ? Icons.radio_button_checked

                        : Icons.radio_button_unchecked,

                    color: process.priority == priority

                        ? Theme.of(context).primaryColor

                        : null,

                  ),

                  onTap: () {

                    Navigator.pop(context);

                    _setProcessPriority(context, process, priority);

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

  void _setProcessPriority(

      BuildContext context, ProcessInfo process, ProcessPriority priority) {

    final provider =

        Provider.of<ProcessManagerProvider>(context, listen: false);

    provider.setProcessPriority(process.pid, priority);

  }

  ///

  void _suspendProcess(BuildContext context, ProcessInfo process) {

    final provider =

        Provider.of<ProcessManagerProvider>(context, listen: false);

    provider.suspendProcess(process.pid);

  }

  ///

  void _resumeProcess(BuildContext context, ProcessInfo process) {

    final provider =

        Provider.of<ProcessManagerProvider>(context, listen: false);

    provider.resumeProcess(process.pid);

  }

  ///

  Widget _buildSortButton(

      BuildContext context, ProcessSortType sortType, String label) {

    final provider = Provider.of<ProcessManagerProvider>(context);

    final isActive = provider.sortType == sortType;

    return TextButton.icon(

      onPressed: () => provider.setSortType(sortType),

      icon: Icon(

        isActive

            ? (provider.isAscending ? Icons.arrow_upward : Icons.arrow_downward)

            : Icons.sort,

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

  // 选中的进程

  ProcessInfo? _selectedProcess;

  @override

  Widget build(BuildContext context) {

    return ChangeNotifierProvider(

      create: (_) => ProcessManagerProvider(),

      child: Consumer<ProcessManagerProvider>(

        builder: (context, provider, child) {

          return Scaffold(

            appBar: AppBar(

              title: const Text('进程管理'),

              actions: [

                IconButton(

                  icon: const Icon(Icons.refresh),

                  onPressed: () => provider.loadProcesses(),

                  tooltip: '刷新进程列表',

                ),

              ],

            ),

            body: Row(

              children: [

                // 左侧：进程列表

                Expanded(

                  flex: 2,

                  child: Column(

                    children: [

                      Padding(

                        padding: const EdgeInsets.all(8.0),

                        child: TextField(

                          controller: _searchController,

                          decoration: InputDecoration(

                            hintText: '搜索进程...',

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

                          onChanged: (value) =>

                              provider.setSearchKeyword(value),

                        ),

                      ),

                      // 排序按钮

                      SingleChildScrollView(

                        scrollDirection: Axis.horizontal,

                        child: Row(

                          children: [

                            _buildSortButton(

                                context, ProcessSortType.name, '名称'),

                            _buildSortButton(

                                context, ProcessSortType.cpuUsage, 'CPU'),

                            _buildSortButton(

                                context, ProcessSortType.memoryUsage, '内存'),

                            _buildSortButton(

                                context, ProcessSortType.pid, 'PID'),

                            _buildSortButton(

                                context, ProcessSortType.startTime, '启动时间'),

                          ],

                        ),

                      ),

                      // 资源统计

                      if (provider.resourceStats != null) ...[

                        Container(

                          padding: const EdgeInsets.all(8.0),

                          color: Theme.of(context)

                              .primaryColor

                              .withValues(alpha: 0.1),

                          child: Row(

                            mainAxisAlignment: MainAxisAlignment.spaceAround,

                            children: [

                              Text(

                                  '总进程: ${provider.resourceStats!.totalProcesses}'),

                              Text(

                                  '运行中: ${provider.resourceStats!.runningProcesses}'),

                              Text(

                                  'CPU使用率: ${provider.resourceStats!.totalCpuUsage.toStringAsFixed(1)}%'),

                              Text(

                                  '内存使用: ${_formatBytes(provider.resourceStats!.totalMemoryUsage, 2)}'),

                            ],

                          ),

                        ),

                      ],

                      // 进程列表

                      Expanded(

                        child: provider.isLoading

                            ? const Center(child: CircularProgressIndicator())

                            : provider.errorMessage != null

                                ? Center(

                                    child: Column(

                                      mainAxisAlignment:

                                          MainAxisAlignment.center,

                                      children: [

                                        Text(provider.errorMessage!),

                                        TextButton(

                                          onPressed: () =>

                                              provider.loadProcesses(),

                                          child: const Text('重新加载'),

                                        ),

                                      ],

                                    ),

                                  )

                                : ListView.builder(

                                    itemCount: provider.processes.length,

                                    itemBuilder: (context, index) {

                                      final process = provider.processes[index];

                                      final isSelected =

                                          _selectedProcess?.pid == process.pid;

                                      return Card(

                                        margin: const EdgeInsets.symmetric(

                                            horizontal: 8.0, vertical: 4.0),

                                        color: isSelected

                                            ? Theme.of(context)

                                                .primaryColor

                                                .withValues(alpha: 0.1)

                                            : null,

                                        child: ListTile(

                                          leading: CircleAvatar(

                                            backgroundColor:

                                                _getStatusColor(process.status),

                                            radius: 12,

                                          ),

                                          title: Text(process.name),

                                          subtitle: Text(

                                              'PID: ${process.pid} | ${process.username}'),

                                          trailing: Row(

                                            mainAxisSize: MainAxisSize.min,

                                            children: [

                                              Text(

                                                  '${process.cpuUsage.toStringAsFixed(1)}%'),

                                              const SizedBox(width: 16),

                                              Text(_formatBytes(

                                                  process.memoryUsage, 1)),

                                            ],

                                          ),

                                          onTap: () {

                                            setState(() {

                                              _selectedProcess = process;

                                            });

                                          },

                                          onLongPress: () => _showProcessMenu(

                                              context, process),

                                        ),

                                      );

                                    },

                                  ),

                      ),

                    ],

                  ),

                ),

                // 右侧：进程详情

                Expanded(

                  flex: 1,

                  child: Container(

                    decoration: BoxDecoration(

                      border: Border(

                          left: BorderSide(

                              color: Colors.grey.shade300, width: 1)),

                    ),

                    child: _selectedProcess != null

                        ? _buildProcessDetails(_selectedProcess!)

                        : const Center(

                            child: Text(

                              '请选择一个进程查看详情',

                              style: TextStyle(color: Colors.grey),

                            ),

                          ),

                  ),

                ),

              ],

            ),

          );

        },

      ),

    );

  }

  /// 构建进程详情面板

  Widget _buildProcessDetails(ProcessInfo process) {

    return SingleChildScrollView(

      padding: const EdgeInsets.all(16.0),

      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          // 进程基本信息

          Text(

            process.name,

            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),

          ),

          const SizedBox(height: 8),

          Text(

            'PID: ${process.pid}',

            style: const TextStyle(fontSize: 16, color: Colors.grey),

          ),

          const SizedBox(height: 16),

          // 进程状态

          _buildDetailSection('状态信息', [

            _buildDetailRow('状态', _getStatusText(process.status)),

            _buildDetailRow('优先级', _getPriorityText(process.priority)),

            _buildDetailRow('用户名', process.username),

            _buildDetailRow('启动时间', process.startTime.toString()),

          ]),

          // 资源使用

          _buildDetailSection('资源使用', [

            _buildDetailRow(

                'CPU使用率', '${process.cpuUsage.toStringAsFixed(1)}%'),

            _buildDetailRow('内存使用', _formatBytes(process.memoryUsage, 2)),

          ]),

          // 文件信息

          _buildDetailSection('文件信息', [

            _buildDetailRow('文件路径', process.path),

            _buildDetailRow('描述', process.description),

          ]),

          // 操作按钮

          const SizedBox(height: 24),

          Row(

            mainAxisAlignment: MainAxisAlignment.spaceEvenly,

            children: [

              ElevatedButton.icon(

                onPressed: () => _terminateProcess(context, process),

                icon: const Icon(Icons.stop),

                label: const Text('终止进程'),

                style: ElevatedButton.styleFrom(

                  backgroundColor: Colors.red,

                  foregroundColor: Colors.white,

                ),

              ),

              ElevatedButton.icon(

                onPressed: () => _showPriorityDialog(context, process),

                icon: const Icon(Icons.speed),

                label: const Text('设置优先级'),

              ),

              if (process.status == ProcessStatus.running) ...[

                ElevatedButton.icon(

                  onPressed: () => _suspendProcess(context, process),

                  icon: const Icon(Icons.pause),

                  label: const Text('暂停'),

                ),

              ] else ...[

                ElevatedButton.icon(

                  onPressed: () => _resumeProcess(context, process),

                  icon: const Icon(Icons.play_arrow),

                  label: const Text('恢复'),

                ),

              ],

            ],

          ),

        ],

      ),

    );

  }

  /// 构建详情分组

  Widget _buildDetailSection(String title, List<Widget> children) {

    return Column(

      crossAxisAlignment: CrossAxisAlignment.start,

      children: [

        const SizedBox(height: 16),

        Text(

          title,

          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),

        ),

        const SizedBox(height: 8),

        Container(

          padding: const EdgeInsets.all(12.0),

          decoration: BoxDecoration(

            color: Colors.grey.shade100,

            borderRadius: BorderRadius.circular(8.0),

          ),

          child: Column(

            crossAxisAlignment: CrossAxisAlignment.start,

            children: children,

          ),

        ),

      ],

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
