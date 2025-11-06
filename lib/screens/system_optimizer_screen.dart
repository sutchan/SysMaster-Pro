import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../modules/log_manager.dart' as log;
import '../../providers/system_optimizer_provider.dart';

class SystemOptimizerScreen extends StatefulWidget {
  const SystemOptimizerScreen({super.key});

  @override
  State<SystemOptimizerScreen> createState() => _SystemOptimizerScreenState();
}

class _SystemOptimizerScreenState extends State<SystemOptimizerScreen> {
  // 状态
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
      // 从provider加载初始数据
      final provider = Provider.of<SystemOptimizerProvider>(context, listen: false);
      await provider.initialize();
    } catch (e) {
      log.LogManager.logError('初始化系统优化器数据失败: $e', 'SystemOptimizerScreen');
      setState(() {
        _errorMessage = '数据加载失败，请检查系统权限';
      });
    }
  }

  Future<void> _startFullOptimization() async {
    if (_isOptimizing) return;

    // 创建本地context引用
    final buildContext = context;

    setState(() {
      _isOptimizing = true;
      _progress = 0.0;
      _statusMessage = '开始系统优化...';
      _errorMessage = null;
    });

    try {
      // 获取provider中的选中优化项
      final provider = Provider.of<SystemOptimizerProvider>(context, listen: false);
      final selectedItems = provider.state.optimizationItems
          .where((item) => item.isSelected)
          .toList();

      if (selectedItems.isEmpty) {
        if (buildContext.mounted) {
          ScaffoldMessenger.of(buildContext).showSnackBar(
            const SnackBar(content: Text('请至少选择一项优化操作')),
          );
        }
        setState(() {
          _isOptimizing = false;
          _statusMessage = '取消优化';
        });
        return;
      }

      // 通过provider执行优化操作
      await provider.runOptimization(
        selectedItems,
        onProgress: (progress, message) {
          setState(() {
            _progress = progress;
            _statusMessage = message;
          });
        },
      );

      // 完成优化
      setState(() {
        _isOptimizing = false;
        _progress = 1.0;
        _statusMessage = '优化完成';
      });

      // 检查context是否仍然有效
      if (buildContext.mounted) {
        ScaffoldMessenger.of(buildContext).showSnackBar(
          const SnackBar(content: Text('系统优化完成！')),
        );
      }
    } catch (e) {
      log.LogManager.logError('系统优化过程中出错: $e', 'SystemOptimizerScreen');

      setState(() {
        _isOptimizing = false;
        _statusMessage = '优化出错';
        _errorMessage = '优化过程中出错: $e';
      });

      if (buildContext.mounted) {
        ScaffoldMessenger.of(buildContext).showSnackBar(
          SnackBar(content: Text('优化过程中出错: $e')),
        );
      }
    }
  }

  Future<void> _scanJunkFiles() async {
    if (_isScanning) return;

    // 创建本地context引用
    final buildContext = context;

    setState(() {
      _isScanning = true;
      _progress = 0.0;
      _statusMessage = '开始扫描垃圾文件...';
      _errorMessage = null;
    });

    try {
      // 通过provider执行垃圾文件扫描
      final provider = Provider.of<SystemOptimizerProvider>(context, listen: false);
      await provider.scanJunkFiles(
        onProgress: (progress, message) {
          setState(() {
            _progress = progress;
            _statusMessage = message;
          });
        },
      );

      setState(() {
        _isScanning = false;
        _statusMessage = '扫描完成';
      });

      // 检查context是否仍然有效
      if (buildContext.mounted) {
        ScaffoldMessenger.of(buildContext).showSnackBar(
          const SnackBar(content: Text('垃圾文件扫描完成！')),
        );
      }
    } catch (e) {
      log.LogManager.logError('扫描垃圾文件时出错: $e', 'SystemOptimizerScreen');
      setState(() {
        _isScanning = false;
        _statusMessage = '扫描出错';
        _errorMessage = '扫描过程中出错: $e';
      });

      if (buildContext.mounted) {
        ScaffoldMessenger.of(buildContext).showSnackBar(
          SnackBar(content: Text('扫描过程中出错: $e')),
        );
      }
    }
  }

  Future<void> _cleanJunkFiles() async {
    // 显示确认对话框
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('清理垃圾文件'),
            content: const Text('确定要清理所有选中的垃圾文件吗？此操作不可恢复。'),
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
      // 使用Future.microtask确保在正确的时机更新UI和执行异步操作
      Future.microtask(() async {
        if (!mounted) return;
        
        // 在微任务中获取Provider实例
        final provider = Provider.of<SystemOptimizerProvider>(context, listen: false);
        
        setState(() {
          _isOptimizing = true;
          _progress = 0.0;
          _statusMessage = '开始清理垃圾文件...';
          _errorMessage = null;
        });
        
        try {
          await provider.cleanJunkFiles(
            onProgress: (progress, message) {
              if (mounted) {
                setState(() {
                  _progress = progress;
                  _statusMessage = message;
                });
              }
            },
          );

          if (mounted) {
            setState(() {
              _statusMessage = '清理完成';
            });

            log.LogManager.logInfo('垃圾文件清理成功', 'SystemOptimizerScreen');
            
            // 使用WidgetsBinding确保在build后调用
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('垃圾文件清理完成！')),
                );
              }
            });
          }
        } catch (e) {
          log.LogManager.logError('清理垃圾文件时出错: $e', 'SystemOptimizerScreen');
          if (mounted) {
            setState(() {
              _statusMessage = '清理出错';
              _errorMessage = '清理过程中出错: $e';
            });
            
            // 使用WidgetsBinding确保在build后调用
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('清理过程中出错: $e')),
                );
              }
            });
          }
        } finally {
          if (mounted) {
            setState(() {
              _isOptimizing = false;
            });
          }
        }
      });
      return; // 提前返回，因为实际工作已经在微任务中处理了
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(2)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  @override
  Widget build(BuildContext context) {
    // 从provider获取数据
    final optimizerData = Provider.of<SystemOptimizerProvider>(context).state;
    final isLoading = optimizerData.isLoading;
    final hasError = optimizerData.error != null;

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 错误提示
            if (_errorMessage != null || hasError)
              Card(
                elevation: 4,
                color: Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text('错误', style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold,
                          color: Colors.red)),
                      const SizedBox(height: 8),
                      Text(_errorMessage ?? optimizerData.error ?? '未知错误'),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: _initializeData,
                        child: const Text('重试'),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),

            // 加载提示
            if (isLoading && _errorMessage == null)
              const Card(
                elevation: 4,
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(
                    child: Column(
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('正在加载数据...'),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),

            // 快速优化区域
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('快速优化',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),

                    // 优化项选择
                    for (var item in optimizerData.optimizationItems)
                      CheckboxListTile(
                        title: Text(item.title),
                        subtitle: Text(item.description),
                        value: item.isSelected,
                        onChanged: (value) {
                  // 通过provider更新选中状态
                  final provider = Provider.of<SystemOptimizerProvider>(context, listen: false);
                  provider.toggleOptimizationItem(item.title, value ?? false);
                },
                        secondary: Icon(item.icon),
                      ),

                    // 优化按钮
                    const SizedBox(height: 16),
                    Center(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.auto_awesome),
                        label: const Text('一键优化'),
                        onPressed: _startFullOptimization,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).primaryColor,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 32, vertical: 12),
                          textStyle: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 进度和状态
            if (_isScanning || _isOptimizing)
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      LinearProgressIndicator(value: _progress),
                      const SizedBox(height: 16),
                      Text(_statusMessage,
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.cancel),
                        label: const Text('取消优化'),
                        onPressed: () async {
                          // 调用provider的取消方法
                          final provider = Provider.of<SystemOptimizerProvider>(context, listen: false);
                          provider.cancelOptimization();
                          
                          // 更新UI状态
                          setState(() {
                            _isScanning = false;
                            _isOptimizing = false;
                            _statusMessage = '操作已取消';
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        ),
                      ),
                      const SizedBox(height: 15),
                      ElevatedButton(
                        onPressed: () {
                          final provider = Provider.of<SystemOptimizerProvider>(context, listen: false);
                          provider.cancelOptimization();
                          setState(() {
                            _isScanning = false;
                            _isOptimizing = false;
                            _statusMessage = '操作已取消';
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        ),
                        child: const Text(
                          '取消优化',
                          style: TextStyle(fontSize: 16, color: Colors.white),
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('垃圾文件清理',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.search),
                          label: const Text('扫描'),
                          onPressed: (!_isScanning && !_isOptimizing) ? _scanJunkFiles : null,
                        )
                      ],
                    ),

                    const SizedBox(height: 16),

                    // 垃圾文件列表
                    optimizerData.junkFiles.isEmpty && !_isScanning
                        ? const Center(child: Text('请点击扫描按钮查找垃圾文件'))
                        : Column(
                            children: [
                              for (var fileInfo in optimizerData.junkFiles)
                                Card(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(fileInfo.type,
                                                style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold)),
                                            Text(fileInfo.path,
                                                style: const TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.grey)),
                                          ],
                                        ),
                                        Text(_formatBytes(fileInfo.size)),
                                      ],
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                icon: const Icon(Icons.delete_outline),
                                label: const Text('清理选中的垃圾文件'),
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
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),

                    // 启动项列表
                    optimizerData.startupApps.isEmpty
                        ? const Center(child: Text('未找到启动项'))
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: optimizerData.startupApps.length,
                            itemBuilder: (context, index) {
                              final app = optimizerData.startupApps[index];
                              return ListTile(
                                leading: const Icon(Icons.launch_outlined),
                                title: Text(app.name),
                                subtitle: Text('${app.executable} · ${app.source}'),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(app.priority,
                                        style: const TextStyle(
                                            fontSize: 12, color: Colors.grey)),
                                    const SizedBox(width: 16),
                                    Switch(
                                      value: app.isEnabled,
                                      onChanged: (value) async {
                                        // 创建本地context引用
                                        final localContext = context;

                                        try {
                                          // 通过provider修改启动项状态
                                          final provider = Provider.of<SystemOptimizerProvider>(localContext, listen: false);
                                          await provider.toggleStartupApp(app.name, value);

                                          log.LogManager.logInfo(
                                              '启动项${app.name}已${value ? '启用' : '禁用'}',
                                              'SystemOptimizerScreen');

                                          // 使用WidgetsBinding确保在build后调用
                                          if (localContext.mounted) {
                                            WidgetsBinding.instance.addPostFrameCallback((_) {
                                              ScaffoldMessenger.of(localContext)
                                                  .showSnackBar(
                                                SnackBar(
                                                    content: Text(
                                                        '启动项${app.name}已${value ? '启用' : '禁用'}')),
                                              );
                                            });
                                          }
                                        } catch (e) {
                                          log.LogManager.logError(
                                              '修改启动项${app.name}时出错: $e',
                                              'SystemOptimizerScreen');

                                          // 使用WidgetsBinding确保在build后调用
                                          if (localContext.mounted) {
                                            WidgetsBinding.instance.addPostFrameCallback((_) {
                                              ScaffoldMessenger.of(localContext)
                                                  .showSnackBar(
                                                SnackBar(
                                                    content:
                                                        Text('修改启动项失败，请以管理员身份运行')),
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

            // 服务管理
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('服务管理',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),

                    // 服务列表
                    optimizerData.services.isEmpty
                        ? const Center(child: Text('未找到系统服务'))
                        : ListView.builder(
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
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(service.name,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold)),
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
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text('启动类型: ${service.startupType}'),
                                          Switch(
                                            value: service.isAutoStart,
                                            onChanged: (value) async {
                                              // 创建本地context引用
                                              final localContext = context;

                                              try {
                                                // 通过provider修改服务启动类型
                                                final provider = Provider.of<SystemOptimizerProvider>(localContext, listen: false);
                                                await provider.toggleServiceAutoStart(service.displayName, value);

                                                log.LogManager.logInfo(
                                                    '服务${service.name}启动类型已更新',
                                                    'SystemOptimizerScreen');

                                                if (localContext.mounted) {
                                                  WidgetsBinding.instance.addPostFrameCallback((_) {
                                                    ScaffoldMessenger.of(localContext)
                                                        .showSnackBar(
                                                      SnackBar(
                                                          content: Text(
                                                              '服务${service.name}启动类型已更新')),
                                                    );
                                                  });
                                                }
                                              } catch (e) {
                                                log.LogManager.logError(
                                                    '修改服务${service.name}时出错: $e',
                                                    'SystemOptimizerScreen');

                                                if (localContext.mounted) {
                                                  ScaffoldMessenger.of(localContext)
                                                      .showSnackBar(
                                                    SnackBar(
                                                        content:
                                                            Text('修改服务失败，请以管理员身份运行')),
                                                  );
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
            )
          ],
        ),
      ),
    );
  }
}

// 辅助类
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
  final int size; // 字节

  JunkFileInfo(this.type, this.path, this.size);
}
