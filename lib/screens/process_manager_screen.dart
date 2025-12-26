// 文件 process_manager_screen.dart
// 版本: 1.0.14
// 更新日期: 2025-12-20
// 作者: Sut
// 描述: 进程管理屏幕组件，用于显示和管理系统进程

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/modules/process_manager.dart';

/// 进程管理屏幕
class ProcessManagerScreen extends StatefulWidget {
  const ProcessManagerScreen({Key? key}) : super(key: key);

  @override
  ProcessManagerScreenState createState() => ProcessManagerScreenState();
}

class ProcessManagerScreenState extends State<ProcessManagerScreen> {
  /// 进程管理服务实例
  final ProcessManagerService _processManager = ProcessManagerService();

  /// 进程列表
  List<ProcessInfo> _processList = [];

  /// 过滤后的进程列表
  List<ProcessInfo> _filteredProcessList = [];

  /// 加载状态
  bool _isLoading = true;

  /// 排序方式
  String _sortBy = 'name';

  /// 排序顺序
  bool _sortAscending = true;

  @override
  void initState() {
    super.initState();
    _loadProcessList();
  }

  /// 加载进程列表
  Future<void> _loadProcessList() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final processes = await _processManager.getProcessList();
      setState(() {
        _processList = processes;
        _filteredProcessList = processes;
        _isLoading = false;
      });
    } catch (e) {
      print('加载进程列表失败: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// 搜索进程
  void _searchProcesses(String keyword) {
    setState(() {
      _filteredProcessList = _processList.where((process) {
        return process.name.toLowerCase().contains(keyword.toLowerCase()) ||
            process.path.toLowerCase().contains(keyword.toLowerCase()) ||
            process.pid.toString().contains(keyword);
      }).toList();
      _sortProcesses();
    });
  }

  /// 排序进程
  void _sortProcesses() {
    setState(() {
      _filteredProcessList.sort((a, b) {
        int result = 0;

        switch (_sortBy) {
          case 'name':
            result = a.name.compareTo(b.name);
            break;
          case 'pid':
            result = a.pid.compareTo(b.pid);
            break;
          case 'memory':
            result = a.memoryUsage.compareTo(b.memoryUsage);
            break;
          case 'thread':
            result = a.threadCount.compareTo(b.threadCount);
            break;
        }

        return _sortAscending ? result : -result;
      });
    });
  }

  /// 切换排序方式
  void _toggleSort(String sortBy) {
    setState(() {
      if (_sortBy == sortBy) {
        _sortAscending = !_sortAscending;
      } else {
        _sortBy = sortBy;
        _sortAscending = true;
      }
      _sortProcesses();
    });
  }

  /// 结束进程
  Future<void> _terminateProcess(int pid, String processName) async {
    // 显示确认对话框
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认结束进程'),
        content: Text('确定要结束进程 $processName (PID: $pid) 吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('确定'),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final success = await _processManager.terminateProcess(pid, true);
        if (success) {
          // 重新加载进程列表
          await _loadProcessList();
          // 显示成功消息
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('进程 $processName 已成功结束'),
              duration: const Duration(seconds: 2),
            ),
          );
        } else {
          // 显示失败消息
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('结束进程 $processName 失败'),
              duration: const Duration(seconds: 2),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        print('结束进程失败: $e');
        // 显示错误消息
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('结束进程 $processName 时发生错误'),
            duration: const Duration(seconds: 2),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// 格式化内存大小
  String _formatMemory(int bytes) {
    if (bytes == 0) return '0 B';

    const k = 1024;
    const sizes = ['B', 'KB', 'MB', 'GB'];

    final i = (log(bytes.abs().toDouble()) / log(k)).floor();

    return '${(bytes.abs() / pow(k, i).toDouble()).toStringAsFixed(2)} ${sizes[i]}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('进程管理'),
        actions: [
          IconButton(
            onPressed: _loadProcessList,
            icon: const Icon(Icons.refresh),
            tooltip: '刷新进程列表',
          ),
          PopupMenuButton<String>(
            onSelected: _toggleSort,
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'name',
                child: Row(
                  children: [
                    const Text('按名称排序'),
                    if (_sortBy == 'name')
                      Icon(
                        _sortAscending
                            ? Icons.arrow_upward
                            : Icons.arrow_downward,
                        size: 16,
                      ),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'pid',
                child: Row(
                  children: [
                    const Text('按PID排序'),
                    if (_sortBy == 'pid')
                      Icon(
                        _sortAscending
                            ? Icons.arrow_upward
                            : Icons.arrow_downward,
                        size: 16,
                      ),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'memory',
                child: Row(
                  children: [
                    const Text('按内存使用排序'),
                    if (_sortBy == 'memory')
                      Icon(
                        _sortAscending
                            ? Icons.arrow_upward
                            : Icons.arrow_downward,
                        size: 16,
                      ),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'thread',
                child: Row(
                  children: [
                    const Text('按线程数排序'),
                    if (_sortBy == 'thread')
                      Icon(
                        _sortAscending
                            ? Icons.arrow_upward
                            : Icons.arrow_downward,
                        size: 16,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // 搜索栏
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                labelText: '搜索进程',
                hintText: '输入进程名称、路径或PID',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
              onChanged: _searchProcesses,
            ),
          ),

          // 进程统计
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Text(
              '共 ${_filteredProcessList.length} 个进程',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14.0,
              ),
            ),
          ),

          // 进程列表
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _loadProcessList,
                    child: ListView.builder(
                      itemCount: _filteredProcessList.length,
                      itemBuilder: (context, index) {
                        final process = _filteredProcessList[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 4),
                          elevation: 1.0,
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // 进程基本信息
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Row(
                                        children: [
                                          const Icon(Icons.circle,
                                              size: 8, color: Colors.green),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              process.name,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      'PID: ${process.pid}',
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 8),

                                // 进程路径
                                if (process.path.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(left: 16.0),
                                    child: Text(
                                      process.path,
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 12,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),

                                const SizedBox(height: 12),

                                // 进程资源使用
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    // 内存使用
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '内存',
                                            style: TextStyle(
                                              color: Colors.grey[600],
                                              fontSize: 12,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            _formatMemory(process.memoryUsage),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // 线程数
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '线程',
                                            style: TextStyle(
                                              color: Colors.grey[600],
                                              fontSize: 12,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            process.threadCount.toString(),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // 优先级
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '优先级',
                                            style: TextStyle(
                                              color: Colors.grey[600],
                                              fontSize: 12,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            process.priority.name,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // 结束进程按钮
                                    IconButton(
                                      onPressed: () => _terminateProcess(
                                          process.pid, process.name),
                                      icon: const Icon(Icons.close,
                                          color: Colors.red),
                                      tooltip: '结束进程',
                                      padding: EdgeInsets.zero,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
