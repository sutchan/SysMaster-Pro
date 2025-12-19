// 文件 process_manager_screen.dart
// 版本: 1.0.0
// 更新日期: 2025-12-18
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

  /// 加载状态
  bool _isLoading = true;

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
        _isLoading = false;
      });
    } catch (e) {
      print('加载进程列表失败: $e');
      setState(() {
        _isLoading = false;
      });
    }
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
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadProcessList,
              child: ListView.builder(
                itemCount: _processList.length,
                itemBuilder: (context, index) {
                  final process = _processList[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      process.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'PID: ${process.pid}',
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () => _terminateProcess(process.pid, process.name),
                                icon: const Icon(Icons.close, color: Colors.red),
                                label: const Text('结束进程', style: TextStyle(color: Colors.red)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  process.path.isNotEmpty ? process.path : '路径未知',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 12,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '内存使用: ${_formatMemory(process.memoryUsage)}',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                '优先级: ${process.priority.name}',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                '线程数: ${process.threadCount}',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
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
    );
  }
}
