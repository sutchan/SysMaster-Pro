// 文件名: process_manager_page.dart
// 版本号: 1.0.6
// 更新日期: 2025-11-30
// 作者: Sut
// 描述: 进程管理页面，提供进程监控和管理功能

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/process_info.dart';
import '../providers/process_manager_provider.dart';

/// 进程管理页面
class ProcessManagerPage extends StatefulWidget {
  const ProcessManagerPage({Key? key}) : super(key: key);

  @override
  State<ProcessManagerPage> createState() => _ProcessManagerPageState();
}

class _ProcessManagerPageState extends State<ProcessManagerPage> {
  /// 视图模式：列表或树状
  String _viewMode = 'list';
  
  /// 初始化
  @override
  void initState() {
    super.initState();
    // 刷新进程列表
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProcessManagerProvider>(context, listen: false)
          .refreshProcessList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProcessManagerProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('进程管理'),
            actions: [
              // 刷新按钮
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () {
                  provider.refreshProcessList();
                },
                tooltip: '刷新进程列表',
              ),
              // 视图切换按钮
              PopupMenuButton<String>(
                icon: const Icon(Icons.view_list),
                onSelected: (value) {
                  setState(() {
                    _viewMode = value;
                  });
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'list',
                    child: Text('列表视图'),
                  ),
                  const PopupMenuItem(
                    value: 'tree',
                    child: Text('树状视图'),
                  ),
                ],
              ),
            ],
          ),
          body: provider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : Row(
                  children: [
                    // 左侧进程列表
                    Expanded(
                      flex: 1,
                      child: Column(
                        children: [
                          // 搜索栏
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: TextField(
                              decoration: const InputDecoration(
                                labelText: '搜索进程',
                                prefixIcon: Icon(Icons.search),
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (value) {
                                provider.setSearchKeyword(value);
                              },
                            ),
                          ),
                          // 进程列表
                          Expanded(
                            child: _viewMode == 'list'
                                ? _buildProcessList(provider)
                                : _buildProcessTree(provider),
                          ),
                        ],
                      ),
                    ),
                    // 右侧进程详情
                    if (provider.selectedProcess != null)
                      Expanded(
                        flex: 1,
                        child: _buildProcessDetail(provider),
                      ),
                  ],
                ),
        );
      },
    );
  }
  
  /// 构建进程列表
  Widget _buildProcessList(ProcessManagerProvider provider) {
    // 过滤进程列表
    final filteredProcesses = provider.processList.where((process) {
      return process.name.toLowerCase().contains(
            provider.searchKeyword.toLowerCase(),
          );
    }).toList();
    
    return SingleChildScrollView(
      child: DataTable(
        columns: [
          DataColumn(
            label: const Text('进程名称'),
            onSort: (columnIndex, ascending) {
              provider.setSortBy('name');
            },
          ),
          DataColumn(
            label: const Text('PID'),
            onSort: (columnIndex, ascending) {
              provider.setSortBy('pid');
            },
          ),
          DataColumn(
            label: const Text('CPU %'),
            onSort: (columnIndex, ascending) {
              provider.setSortBy('cpuUsage');
            },
          ),
          DataColumn(
            label: const Text('内存'),
            onSort: (columnIndex, ascending) {
              provider.setSortBy('memoryUsage');
            },
          ),
          DataColumn(
            label: const Text('优先级'),
            onSort: (columnIndex, ascending) {
              provider.setSortBy('priority');
            },
          ),
        ],
        rows: filteredProcesses.map((process) {
          return DataRow(
            selected: provider.selectedProcess?.pid == process.pid,
            onSelectChanged: (selected) {
              if (selected != null && selected) {
                provider.selectProcess(process);
              }
            },
            cells: [
              DataCell(Text(process.name)),
              DataCell(Text(process.pid.toString())),
              DataCell(Text(process.cpuUsage.toStringAsFixed(1))),
              DataCell(Text(_formatMemory(process.memoryUsage))),
              DataCell(Text(_getPriorityName(process.priority))),
            ],
          );
        }).toList(),
      ),
    );
  }
  
  /// 构建进程树
  Widget _buildProcessTree(ProcessManagerProvider provider) {
    return SingleChildScrollView(
      child: ExpansionPanelList(
        expansionCallback: (panelIndex, isExpanded) {
          // 这里可以实现进程树节点的展开/折叠逻辑
        },
        children: provider.processTree.map((treeItem) {
          return ExpansionPanel(
            headerBuilder: (context, isExpanded) {
              return ListTile(
                title: Text(treeItem.process.name),
                subtitle: Text('PID: ${treeItem.process.pid}'),
                onTap: () {
                  provider.selectProcess(treeItem.process);
                },
              );
            },
            body: Column(
              children: treeItem.children.map((childItem) {
                return ListTile(
                  title: Text(childItem.process.name),
                  subtitle: Text('PID: ${childItem.process.pid}'),
                  leading: const Icon(Icons.arrow_right),
                  onTap: () {
                    provider.selectProcess(childItem.process);
                  },
                );
              }).toList(),
            ),
            isExpanded: true,
          );
        }).toList(),
      ),
    );
  }
  
  /// 构建进程详情
  Widget _buildProcessDetail(ProcessManagerProvider provider) {
    final process = provider.selectedProcess!;
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 进程基本信息
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    process.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('PID: ${process.pid}'),
                  Text('父进程ID: ${process.parentPid}'),
                  Text('路径: ${process.path}'),
                  Text('所有者: ${process.owner}'),
                  Text('状态: ${process.status}'),
                  Text('创建时间: ${process.startTime}'),
                  Text('CPU使用率: ${process.cpuUsage.toStringAsFixed(1)}%'),
                  Text('内存使用: ${_formatMemory(process.memoryUsage)}'),
                  Text('优先级: ${_getPriorityName(process.priority)}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // 进程操作按钮
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton.icon(
                icon: const Icon(Icons.stop),
                label: const Text('结束进程'),
                onPressed: () {
                  _showTerminateDialog(provider, process.pid);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                ),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.pause),
                label: const Text('暂停'),
                onPressed: () {
                  provider.suspendProcess(process.pid);
                },
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.play_arrow),
                label: const Text('恢复'),
                onPressed: () {
                  provider.resumeProcess(process.pid);
                },
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.arrow_upward),
                label: const Text('优先级'),
                onPressed: () {
                  _showPriorityDialog(provider, process.pid);
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // 进程详细信息
          if (provider.processDetail != null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '进程详情',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('线程数: ${provider.processDetail!.threadCount}'),
                    Text('句柄数: ${provider.processDetail!.handleCount}'),
                    Text('模块数: ${provider.processDetail!.moduleCount}'),
                    Text('架构: ${provider.processDetail!.architecture}'),
                    Text('工作目录: ${provider.processDetail!.workingDirectory}'),
                    const SizedBox(height: 8),
                    const Text('命令行参数:'),
                    Text(provider.processDetail!.commandLine),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          
          // 风险评估
          if (provider.riskAssessment != null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '风险评估',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text('风险等级: '),
                        Text(
                          provider.riskAssessment!.riskLevel,
                          style: TextStyle(
                            color: _getRiskColor(provider.riskAssessment!.riskLevel),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Text('风险分数: ${provider.riskAssessment!.riskScore}/100'),
                    const SizedBox(height: 8),
                    const Text('风险描述:'),
                    Text(provider.riskAssessment!.description),
                    const SizedBox(height: 8),
                    const Text('风险因素:'),
                    ...provider.riskAssessment!.riskFactors.map((factor) {
                      return Text('- $factor');
                    }),
                    const SizedBox(height: 8),
                    const Text('建议操作:'),
                    ...provider.riskAssessment!.recommendations.map((recommendation) {
                      return Text('- $recommendation');
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          
          // 资源使用分析
          if (provider.resourceUsageAnalysis != null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '资源使用分析',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('平均CPU使用率: ${provider.resourceUsageAnalysis!.averageCpuUsage.toStringAsFixed(1)}%'),
                    Text('峰值CPU使用率: ${provider.resourceUsageAnalysis!.peakCpuUsage.toStringAsFixed(1)}%'),
                    Text('平均内存使用: ${_formatMemory(provider.resourceUsageAnalysis!.averageMemoryUsage)}'),
                    Text('峰值内存使用: ${_formatMemory(provider.resourceUsageAnalysis!.peakMemoryUsage)}'),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
  
  /// 格式化内存大小
  String _formatMemory(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    }
  }
  
  /// 获取优先级名称
  String _getPriorityName(ProcessPriority priority) {
    switch (priority) {
      case ProcessPriority.realtime:
        return '实时';
      case ProcessPriority.high:
        return '高';
      case ProcessPriority.aboveNormal:
        return '高于正常';
      case ProcessPriority.normal:
        return '正常';
      case ProcessPriority.belowNormal:
        return '低于正常';
      case ProcessPriority.idle:
        return '空闲';
    }
  }
  
  /// 获取风险等级颜色
  Color _getRiskColor(String riskLevel) {
    switch (riskLevel) {
      case '低':
        return Colors.green;
      case '中':
        return Colors.yellow;
      case '高':
        return Colors.red;
      default:
        return Colors.black;
    }
  }
  
  /// 显示结束进程对话框
  void _showTerminateDialog(ProcessManagerProvider provider, int pid) {
    showDialog(
      context: context,
      builder: (context) {
        bool forceTerminate = false;
        
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('结束进程'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('确定要结束该进程吗？'),
                  CheckboxListTile(
                    title: const Text('强制结束'),
                    value: forceTerminate,
                    onChanged: (value) {
                      setState(() {
                        forceTerminate = value ?? false;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('取消'),
                ),
                TextButton(
                  onPressed: () {
                    provider.terminateProcess(pid, forceTerminate);
                    Navigator.pop(context);
                  },
                  child: const Text('确定'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
  
  /// 显示优先级调整对话框
  void _showPriorityDialog(ProcessManagerProvider provider, int pid) {
    ProcessPriority selectedPriority = ProcessPriority.normal;
    
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('调整进程优先级'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: ProcessPriority.values.map((priority) {
                  return RadioListTile<ProcessPriority>(
                    title: Text(_getPriorityName(priority)),
                    value: priority,
                    groupValue: selectedPriority,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          selectedPriority = value;
                        });
                      }
                    },
                  );
                }).toList(),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('取消'),
                ),
                TextButton(
                  onPressed: () {
                    provider.setProcessPriority(pid, selectedPriority);
                    Navigator.pop(context);
                  },
                  child: const Text('确定'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

