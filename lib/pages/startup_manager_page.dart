/// 文件名: startup_manager_page.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-29
/// 作者: Sut
/// 描述: 启动项管理页面，用于查看和管理系统启动项

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/startup_manager_provider.dart';
import '../models/startup_app.dart';

class StartupManagerPage extends StatefulWidget {
  const StartupManagerPage({Key? key}) : super(key: key);

  @override
  State<StartupManagerPage> createState() => _StartupManagerPageState();
}

class _StartupManagerPageState extends State<StartupManagerPage> {
  String _searchQuery = '';
  bool _showEnabledOnly = false;
  bool _showDisabledOnly = false;

  @override
  void initState() {
    super.initState();
    // 加载启动项数据
    Provider.of<StartupManagerProvider>(context, listen: false).loadStartupApps();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('启动项管理'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              // 显示添加启动项对话框
              _showAddStartupAppDialog(context, Provider.of<StartupManagerProvider>(context, listen: false));
            },
            tooltip: '添加启动项',
          ),
        ],
      ),
      body: Consumer<StartupManagerProvider>(
        builder: (context, provider, child) {
          final state = provider.state;
          
          // 过滤启动项
          List<StartupApp> filteredApps = state.startupApps;
          if (_searchQuery.isNotEmpty) {
            filteredApps = filteredApps.where((app) => 
              app.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              app.executable.toLowerCase().contains(_searchQuery.toLowerCase())
            ).toList();
          }
          if (_showEnabledOnly) {
            filteredApps = filteredApps.where((app) => app.isEnabled).toList();
          }
          if (_showDisabledOnly) {
            filteredApps = filteredApps.where((app) => !app.isEnabled).toList();
          }

          return Column(
            children: [
              // 搜索和过滤栏
              _buildSearchAndFilterBar(),
              
              // 加载状态
              if (state.isLoading) const Expanded(
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
              // 错误信息
              else if (state.error != null) Expanded(
                child: Center(
                  child: Text(
                    state.error!, 
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              )
              // 启动项列表
              else Expanded(
                child: ListView.builder(
                  itemCount: filteredApps.length,
                  itemBuilder: (context, index) {
                    final app = filteredApps[index];
                    return _buildStartupAppItem(app, provider);
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // 刷新启动项列表
          Provider.of<StartupManagerProvider>(context, listen: false).refresh();
        },
        tooltip: '刷新',
        child: const Icon(Icons.refresh),
      )
    );
  }

  /// 构建搜索和过滤栏
  Widget _buildSearchAndFilterBar() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          // 搜索框
          TextField(
            decoration: const InputDecoration(
              labelText: '搜索启动项',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
          ),
          const SizedBox(height: 8.0),
          
          // 过滤选项
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Checkbox(
                    value: _showEnabledOnly,
                    onChanged: (value) {
                      setState(() {
                        _showEnabledOnly = value ?? false;
                        if (_showEnabledOnly) {
                          _showDisabledOnly = false;
                        }
                      });
                    },
                  ),
                  const Text('仅显示启用的'),
                ],
              ),
              Row(
                children: [
                  Checkbox(
                    value: _showDisabledOnly,
                    onChanged: (value) {
                      setState(() {
                        _showDisabledOnly = value ?? false;
                        if (_showDisabledOnly) {
                          _showEnabledOnly = false;
                        }
                      });
                    },
                  ),
                  const Text('仅显示禁用的'),
                ],
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _searchQuery = '';
                    _showEnabledOnly = false;
                    _showDisabledOnly = false;
                  });
                },
                child: const Text('清除筛选'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 构建启动项列表项
  Widget _buildStartupAppItem(StartupApp app, StartupManagerProvider provider) {
    return Card(
      elevation: 2.0,
      margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 启动项名称和状态
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    app.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16.0,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Switch(
                  value: app.isEnabled,
                  onChanged: (value) {
                    _toggleStartupApp(app, value, provider);
                  },
                ),
              ],
            ),
            
            const SizedBox(height: 8.0),
            
            // 可执行文件路径
            Text(
              app.executable,
              style: TextStyle(
                fontSize: 14.0,
                color: Colors.grey[600],
              ),
              overflow: TextOverflow.ellipsis,
            ),
            
            const SizedBox(height: 8.0),
            
            // 启动项详细信息
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '位置: ${app.startupLocation ?? '未知'}',
                  style: TextStyle(
                    fontSize: 12.0,
                    color: Colors.grey[500],
                  ),
                ),
                Text(
                  app.isEnabled ? '已启用' : '已禁用',
                  style: TextStyle(
                    fontSize: 12.0,
                    color: app.isEnabled ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 8.0),
            
            // 操作按钮
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    _showStartupAppDetails(app);
                  },
                  child: const Text('详情'),
                ),
                TextButton(
                  onPressed: () {
                    _showEditStartupAppDialog(context, provider, app);
                  },
                  child: const Text('编辑'),
                ),
                TextButton(
                  onPressed: () {
                    _deleteStartupApp(app, provider);
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red,
                  ),
                  child: const Text('删除'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 切换启动项状态
  Future<void> _toggleStartupApp(StartupApp app, bool isEnabled, StartupManagerProvider provider) async {
    final currentContext = context;
    try {
      await provider.toggleStartupApp(app, isEnabled);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(currentContext).showSnackBar(
          SnackBar(
            content: Text('操作失败: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// 删除启动项
  void _deleteStartupApp(StartupApp app, StartupManagerProvider provider) {
    final currentContext = context;
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('确认删除'),
          content: Text('确定要删除启动项 "${app.name}" 吗？'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                try {
                  // 调用provider的deleteStartupApp方法删除启动项
                  await provider.deleteStartupApp(app);
                  if (mounted) {
                    ScaffoldMessenger.of(currentContext).showSnackBar(
                      SnackBar(
                        content: Text('删除启动项 "${app.name}" 成功'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(currentContext).showSnackBar(
                      SnackBar(
                        content: Text('删除失败: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: const Text('删除'),
            ),
          ],
        );
      },
    );
  }

  /// 显示添加启动项对话框
  void _showAddStartupAppDialog(BuildContext context, StartupManagerProvider provider) {
    final nameController = TextEditingController();
    final executableController = TextEditingController();
    final argumentsController = TextEditingController();
    final registryPathController = TextEditingController(text: r'HKCU\Software\Microsoft\Windows\CurrentVersion\Run');
    
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('添加启动项'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: '名称',
                    hintText: '输入启动项名称',
                  ),
                ),
                const SizedBox(height: 16.0),
                TextField(
                  controller: executableController,
                  decoration: const InputDecoration(
                    labelText: '可执行文件路径',
                    hintText: '输入可执行文件的完整路径',
                  ),
                ),
                const SizedBox(height: 16.0),
                TextField(
                  controller: argumentsController,
                  decoration: const InputDecoration(
                    labelText: '启动参数 (可选)',
                    hintText: '输入启动参数',
                  ),
                ),
                const SizedBox(height: 16.0),
                TextField(
                  controller: registryPathController,
                  decoration: const InputDecoration(
                    labelText: '注册表路径',
                    hintText: '输入注册表路径',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () async {
                final app = StartupApp(
                  id: 'new_${DateTime.now().millisecondsSinceEpoch}',
                  name: nameController.text.trim(),
                  executable: executableController.text.trim(),
                  isEnabled: true,
                  arguments: argumentsController.text.trim(),
                  registryPath: registryPathController.text.trim(),
                  startupLocation: '注册表',
                );
                
                try {
                  await provider.addStartupApp(app);
                  Navigator.of(dialogContext).pop();
                  
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('添加启动项 "${app.name}" 成功'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('添加失败: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              child: const Text('添加'),
            ),
          ],
        );
      },
    );
  }

  /// 显示编辑启动项对话框
  void _showEditStartupAppDialog(BuildContext context, StartupManagerProvider provider, StartupApp app) {
    final nameController = TextEditingController(text: app.name);
    final executableController = TextEditingController(text: app.executable);
    final argumentsController = TextEditingController(text: app.arguments ?? '');
    final registryPathController = TextEditingController(text: app.registryPath ?? '');
    
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('编辑启动项: ${app.name}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: '名称',
                    hintText: '输入启动项名称',
                  ),
                ),
                const SizedBox(height: 16.0),
                TextField(
                  controller: executableController,
                  decoration: const InputDecoration(
                    labelText: '可执行文件路径',
                    hintText: '输入可执行文件的完整路径',
                  ),
                ),
                const SizedBox(height: 16.0),
                TextField(
                  controller: argumentsController,
                  decoration: const InputDecoration(
                    labelText: '启动参数 (可选)',
                    hintText: '输入启动参数',
                  ),
                ),
                const SizedBox(height: 16.0),
                TextField(
                  controller: registryPathController,
                  decoration: const InputDecoration(
                    labelText: '注册表路径',
                    hintText: '输入注册表路径',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () async {
                final updatedApp = app.copyWith(
                  name: nameController.text.trim(),
                  executable: executableController.text.trim(),
                  arguments: argumentsController.text.trim(),
                  registryPath: registryPathController.text.trim(),
                );
                
                try {
                  await provider.editStartupApp(updatedApp);
                  Navigator.of(dialogContext).pop();
                  
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('编辑启动项 "${updatedApp.name}" 成功'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('编辑失败: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              child: const Text('保存'),
            ),
          ],
        );
      },
    );
  }

  /// 显示启动项详细信息
  void _showStartupAppDetails(StartupApp app) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('启动项详情: ${app.name}'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow('名称', app.name),
                _buildDetailRow('可执行文件', app.executable),
                _buildDetailRow('状态', app.isEnabled ? '已启用' : '已禁用'),
                _buildDetailRow('启动位置', app.startupLocation ?? '未知'),
                _buildDetailRow('注册表路径', app.registryPath ?? '未知'),
                _buildDetailRow('启动参数', app.arguments ?? '无'),
                _buildDetailRow('发布者', app.publisher ?? '未知'),
                _buildDetailRow('版本', app.version ?? '未知'),
                _buildDetailRow('影响分数', app.impactScore.toString()),
                _buildDetailRow('文件大小', app.fileSize != null ? '${app.fileSize} 字节' : '未知'),
                _buildDetailRow('最后修改时间', app.lastModified?.toString() ?? '未知'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('关闭'),
            ),
          ],
        );
      },
    );
  }

  /// 构建详情行
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100.0,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }
}
