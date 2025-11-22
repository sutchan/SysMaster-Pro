/// 文件名: systemOptimizerScreen.dart
import 'package:flutter/material.dart';
import 'dart:math';
import 'package:provider/provider.dart';
import '../../modules/logManager.dart' as log;
import '../../providers/system_optimizer_provider.dart';

class SystemOptimizerScreen extends StatefulWidget {
  const SystemOptimizerScreen({super.key});

  @override
  State<SystemOptimizerScreen> createState() => _SystemOptimizerScreenState();
}

class _SystemOptimizerScreenState extends State<SystemOptimizerScreen> {
  bool _isScanning = false;
  bool _isOptimizing = false;
  double _progress = 0.0;
  String _statusMessage = '';
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _initializeData() async {
    try {
      // 初始化Provider数据
      final provider = Provider.of<SystemOptimizerProvider>(context, listen: false);
      await provider.initialize();
    } catch (e) {
      log.LogManager.logError('初始化系统优化数据失败: $e', 'SystemOptimizerScreen');
      setState(() {
        _errorMessage = '数据初始化失败，请检查系统状态';
      });
    }
  }

  Future<void> _startFullOptimization() async {
    if (_isOptimizing) return;

    // 保存上下文以避免跨异步使用
    final buildContext = context;

    setState(() {
      _isOptimizing = true;
      _progress = 0.0;
      _statusMessage = '正在进行全面优化...';
    });

    try {
      final provider = Provider.of<SystemOptimizerProvider>(buildContext, listen: false);
      await provider.performFullOptimization((progress, message) {
        setState(() {
          _progress = progress;
          _statusMessage = message;
        });
      });

      if (buildContext.mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ScaffoldMessenger.of(buildContext).showSnackBar(
            const SnackBar(content: Text('全面优化完成')),
          );
        });
      }
    } catch (e) {
      log.LogManager.logError('全面优化失败: $e', 'SystemOptimizerScreen');
      if (buildContext.mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ScaffoldMessenger.of(buildContext).showSnackBar(
            SnackBar(content: Text('优化失败: $e')),
          );
        });
      }
    } finally {
      setState(() {
        _isOptimizing = false;
      });
    }
  }

  Future<void> _cleanJunkFiles() async {
    // 保存上下文以避免跨异步使用
    final buildContext = context;

    setState(() {
      _isOptimizing = true;
      _progress = 0.0;
      _statusMessage = '正在清理垃圾文件...';
    });

    try {
      final provider = Provider.of<SystemOptimizerProvider>(buildContext, listen: false);
      await provider.cleanJunkFiles((progress, message) {
        setState(() {
          _progress = progress;
          _statusMessage = message;
        });
      });

      if (buildContext.mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ScaffoldMessenger.of(buildContext).showSnackBar(
            const SnackBar(content: Text('垃圾文件清理完成')),
          );
        });
      }
    } catch (e) {
      log.LogManager.logError('清理垃圾文件失败: $e', 'SystemOptimizerScreen');
      if (buildContext.mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ScaffoldMessenger.of(buildContext).showSnackBar(
            SnackBar(content: Text('清理失败: $e')),
          );
        });
      }
    } finally {
      setState(() {
        _isOptimizing = false;
      });
    }
  }

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB'];
    var i = 0;
    var size = bytes.toDouble();
    
    while (size >= 1024 && i < suffixes.length - 1) {
      size /= 1024;
      i++;
    }
    
    return '${size.toStringAsFixed(2)} ${suffixes[i]}';
  }

  @override
  Widget build(BuildContext context) {
    final optimizerData = Provider.of<SystemOptimizerProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('系统优化'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 优化概览卡片
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('系统优化概览',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),

                    // 优化按钮
                    ElevatedButton.icon(
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('开始全面优化'),
                      onPressed: _isOptimizing ? null : _startFullOptimization,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                    ),

                    // 进度条
                    if (_isOptimizing)
                      Column(
                        children: [
                          const SizedBox(height: 16),
                          LinearProgressIndicator(value: _progress),
                          const SizedBox(height: 8),
                          Text(_statusMessage),
                        ],
                      ),

                    // 错误信息
                    if (_errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 垃圾文件清理
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('垃圾文件清理',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),

                    // 垃圾文件列表
                    if (optimizerData.junkFiles.isEmpty)
                      const Center(child: Text('未检测到垃圾文件'))
                    else
                      Column(
                        children: [
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: optimizerData.junkFiles.length,
                            itemBuilder: (context, index) {
                              final fileInfo = optimizerData.junkFiles[index];
                              return ListTile(
                                title: Text(fileInfo.type),
                                subtitle: Text(fileInfo.path),
                                trailing: Text(_formatBytes(fileInfo.size)),
                              );
                            },
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.delete_outline),
                            label: const Text('清理垃圾文件'),
                            onPressed: optimizerData.junkFiles.isNotEmpty ? _cleanJunkFiles : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 启动项管理
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('启动项管理',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),

                    // 启动项列表
                    if (optimizerData.startupApps.isEmpty)
                      const Center(child: Text('未检测到启动项'))
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: optimizerData.startupApps.length,
                        itemBuilder: (context, index) {
                          final app = optimizerData.startupApps[index];
                          return ListTile(
                            title: Text(app.name),
                            subtitle: Text('${app.executable} - ${app.source}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(app.priority,
                                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                const SizedBox(width: 16),
                                Switch(
                                  value: app.isEnabled,
                                  onChanged: (value) async {
                                    // 保存上下文以避免跨异步使用
                                    final localContext = context;

                                    try {
                                      // 获取Provider实例并切换启动项
                                      final provider = Provider.of<SystemOptimizerProvider>(localContext, listen: false);
                                      await provider.toggleStartupApp(app.name, value);

                                      log.LogManager.logInfo(
                                          '切换启动项 ${app.name} 状态: ${value ? '启用' : '禁用'}',
                                          'SystemOptimizerScreen');

                                      // 使用WidgetsBinding确保在正确的时机显示SnackBar
                                      if (localContext.mounted) {
                                        WidgetsBinding.instance.addPostFrameCallback((_) {
                                          ScaffoldMessenger.of(localContext)
                                              .showSnackBar(
                                            SnackBar(
                                                content: Text(
                                                    '启动项 ${app.name} ${value ? '已启用' : '已禁用'}')),
                                          );
                                        });
                                      }
                                    } catch (e) {
                                      log.LogManager.logError(
                                          '切换启动项 ${app.name} 状态失败: $e',
                                          'SystemOptimizerScreen');

                                      // 使用WidgetsBinding确保在正确的时机显示SnackBar
                                      if (localContext.mounted) {
                                        WidgetsBinding.instance.addPostFrameCallback((_) {
                                          ScaffoldMessenger.of(localContext)
                                              .showSnackBar(
                                            SnackBar(
                                                content: Text('操作失败，请重试')),
                                          );
                                        });
                                      }
                                    }
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 系统服务管理
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('系统服务管理',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),

                    // 服务列表
                    if (optimizerData.services.isEmpty)
                      const Center(child: Text('未检测到系统服务'))
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: optimizerData.services.length,
                        itemBuilder: (context, index) {
                          final service = optimizerData.services[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(service.name,
                                          style: const TextStyle(fontWeight: FontWeight.bold)),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: service.status == 'Running'
                                              ? Colors.green
                                              : Colors.grey,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          service.status,
                                          style: const TextStyle(
                                              color: Colors.white, fontSize: 12),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(service.displayName,
                                      style: const TextStyle(
                                          fontSize: 12, color: Colors.grey)),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('启动类型: ${service.startupType}'),
                                      // 获取Provider实例并切换服务自启动
                                      Switch(
                                        value: service.isAutoStart,
                                        onChanged: (value) async {
                                          // 保存上下文以避免跨异步使用
                                          final localContext = context;

                                          try {
                                            // 获取Provider实例并切换服务自启动状态
                                            final provider = Provider.of<SystemOptimizerProvider>(localContext, listen: false);
                                            await provider.toggleServiceAutoStart(service.displayName, value);

                                            log.LogManager.logInfo(
                                                '切换服务 ${service.name} 自启动状态: ${value ? '启用' : '禁用'}',
                                                'SystemOptimizerScreen');

                                            if (localContext.mounted) {
                                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                                ScaffoldMessenger.of(localContext)
                                                    .showSnackBar(
                                                  const SnackBar(
                                                      content: Text('操作成功')
                                                  ),
                                                );
                                              });
                                            }
                                          } catch (e) {
                                            log.LogManager.logError(
                                                '切换服务 ${service.name} 自启动状态失败: $e',
                                                'SystemOptimizerScreen');

                                            if (localContext.mounted) {
                                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                                ScaffoldMessenger.of(localContext)
                                                    .showSnackBar(
                                                  SnackBar(
                                                      content: Text('操作失败，请重试')
                                                  ),
                                                );
                                              });
                                            }
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 优化项模型
class OptimizationItem {
  final String title;
  final String description;
  bool isSelected;
  final IconData icon;

  OptimizationItem(this.title, this.description, this.isSelected, this.icon);
}

class StartupApp {
  final String name;
  final String executable;
  bool isEnabled;
  final String priority;
  final String source;

  StartupApp(
      this.name, this.executable, this.isEnabled, this.priority, this.source);
}

class ServiceInfo {
  final String name;
  final String displayName;
  final String status;
  String startupType;
  bool isAutoStart;

  ServiceInfo(this.name, this.displayName, this.status, this.startupType,
      this.isAutoStart);
}

class JunkFileInfo {
  final String type;
  final String path;
  final int size; // 文件大小(字节)
  JunkFileInfo(this.type, this.path, this.size);
}