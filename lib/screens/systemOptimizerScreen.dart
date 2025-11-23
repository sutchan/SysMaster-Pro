/// 文件名: systemOptimizerScreen.dart
/// 版本号: 1.0.4
/// 更新日期: 2025-06-17
/// 描述: 系统优化界面，提供系统优化项管理、垃圾文件清理和系统性能优化功能
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/systemOptimizerProvider.dart';
import '../models/systemOptimizer.dart';
import '../modules/logManager.dart' as log;

class SystemOptimizerScreen extends StatefulWidget {
  const SystemOptimizerScreen({super.key});

  @override
  State<SystemOptimizerScreen> createState() => _SystemOptimizerScreenState();
}

class _SystemOptimizerScreenState extends State<SystemOptimizerScreen> {
  bool _isOptimizing = false;
  double _progress = 0.0;
  String _statusMessage = '';

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  @override
  void dispose() {
    super.dispose();
  }

  /// 初始化数据
  Future<void> _initializeData() async {
    try {
      // 获取Provider实例
      final optimizerProvider = Provider.of<SystemOptimizerProvider>(context, listen: false);
      
      // 加载优化设置
      await optimizerProvider.loadOptimizationSettings();
      
      // 获取优化建议
      await optimizerProvider.getStartupOptimizationSuggestions();
      await optimizerProvider.getServiceOptimizationSuggestions();
      
      // 记录日志
      log.LogManager.logInfo('系统优化数据初始化完成', 'SystemOptimizerScreen');
    } catch (e) {
      log.LogManager.logError('初始化系统优化数据失败: $e', 'SystemOptimizerScreen');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('初始化失败: $e')),
        );
      }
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
      final optimizerProvider = Provider.of<SystemOptimizerProvider>(buildContext, listen: false);
      await optimizerProvider.performFullOptimization((progress, message) {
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
  if (_isOptimizing) return;

  setState(() {
    _isOptimizing = true;
    _progress = 0.0;
  });

  try {
    // 获取Provider实例
    final optimizerProvider = Provider.of<SystemOptimizerProvider>(context, listen: false);

    // 获取选中的垃圾文件
    final selectedFiles = optimizerProvider.state.junkFiles.where((file) => file.isSelected).toList();
    
    if (selectedFiles.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('请选择要清理的垃圾文件')),
        );
      }
      return;
    }

    // 计算总文件大小
    final totalSize = selectedFiles.fold<int>(0, (sum, file) => sum + file.sizeBytes);

    // 模拟清理过程
    for (int i = 0; i < selectedFiles.length; i++) {
      final file = selectedFiles[i];
      
      // 更新进度
      setState(() {
        _progress = (i + 1) / selectedFiles.length;
      });

      // 模拟清理延迟
      await Future.delayed(const Duration(milliseconds: 500));;

      // 记录清理日志
      log.LogManager.logInfo('清理垃圾文件: ${file.name} (${_formatBytes(file.sizeBytes)})', 'SystemOptimizerScreen');
    }

    // 清理完成
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已清理 ${selectedFiles.length} 个垃圾文件，释放 ${_formatBytes(totalSize)} 空间')),
      );
    }
  } catch (e) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('清理失败: $e')),
      );
    }
  } finally {
    if (mounted) {
      setState(() {
        _isOptimizing = false;
      });
    }
  }
}

  /// 构建优化项列表
  Widget _buildOptimizationItemsList() {
    final optimizerProvider = Provider.of<SystemOptimizerProvider>(context);
    final optimizationItems = optimizerProvider.state.optimizationItems;
    
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('优化项列表',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),

            // 优化项列表
            if (optimizationItems.isEmpty)
              const Center(child: Text('未检测到优化项'))
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: optimizationItems.length,
                itemBuilder: (context, index) {
                  final item = optimizationItems[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Checkbox(
                                value: item.isSelected,
                                onChanged: (value) {
                                  Provider.of<SystemOptimizerProvider>(context, listen: false)
                                      .updateOptimizationItemSelection(item.title, value!);
                                },
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.title,
                                        style: const TextStyle(fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 4),
                                    Text(item.description,
                                        style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: item.severity == OptimizationSeverity.high
                                      ? Colors.red
                                      : item.severity == OptimizationSeverity.medium
                                          ? Colors.orange
                                          : Colors.green,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  item.severity.name.toUpperCase(),
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 12),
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
          ],
        ),
      ),
    );
  }

  /// 构建启动项管理卡片
  Widget _buildStartupAppsCard() {
    final optimizerProvider = Provider.of<SystemOptimizerProvider>(context);
    final startupApps = optimizerProvider.state.startupApps;
    
    return Card(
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
            if (startupApps.isEmpty)
              const Center(child: Text('未检测到启动项'))
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: startupApps.length,
                itemBuilder: (context, index) {
                  final app = startupApps[index];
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
                              Expanded(
                                child: Text(app.name,
                                    style: const TextStyle(fontWeight: FontWeight.bold)),
                              ),
                              Switch(
                                value: app.isEnabled,
                                onChanged: (value) async {
                                  // 保存上下文以避免跨异步使用
                                  final localContext = context;

                                  try {
                                    // 获取Provider实例并更新启动项状态
                                    final provider = Provider.of<SystemOptimizerProvider>(localContext, listen: false);
                                    provider.updateStartupAppStatus(app.id, value);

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
                          const SizedBox(height: 4),
                          Text(app.path,
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey)),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Text('影响评分: ${app.impactScore}/10'),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: app.impactScore >= 7
                                      ? Colors.red
                                      : app.impactScore >= 4
                                          ? Colors.orange
                                          : Colors.green,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  app.impactScore >= 7
                                      ? '高'
                                      : app.impactScore >= 4
                                          ? '中'
                                          : '低',
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 12),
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
          ],
        ),
      ),
    );
  }

  /// 构建优化概览卡片
  Widget _buildOptimizationOverviewCard() {
    final optimizerProvider = Provider.of<SystemOptimizerProvider>(context);
    final state = optimizerProvider.state;
    
    // 计算统计数据
    final selectedOptimizationItems = state.optimizationItems.where((item) => item.isSelected).length;
    final enabledStartupApps = state.startupApps.where((app) => app.isEnabled).length;
    final autoStartServices = state.services.where((service) => service.startupType == ServiceStartupType.automatic).length;
    
    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '系统优化概览',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        '${state.optimizationScore}',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: state.optimizationScore >= 80 ? Colors.green : 
                                 state.optimizationScore >= 60 ? Colors.orange : Colors.red,
                        ),
                      ),
                      const Text('系统评分'),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        '$selectedOptimizationItems',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text('待优化项'),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        '$enabledStartupApps',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text('启动项'),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        '$autoStartServices',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text('自启服务'),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isOptimizing ? null : _startFullOptimization,
                    icon: _isOptimizing 
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.play_arrow),
                    label: Text(_isOptimizing ? '优化中...' : '开始优化'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isOptimizing ? null : _cleanJunkFiles,
                    icon: const Icon(Icons.cleaning_services),
                    label: const Text('清理垃圾'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            if (_isOptimizing) ...[
              const SizedBox(height: 16),
              LinearProgressIndicator(value: _progress),
              const SizedBox(height: 8),
              Text('优化进度: ${(_progress * 100).toInt()}%'),
              if (_statusMessage.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(_statusMessage),
              ],
            ],
          ],
        ),
      ),
    );
  }

  /// 构建垃圾文件清理卡片
  Widget _buildJunkFilesCard() {
    final optimizerProvider = Provider.of<SystemOptimizerProvider>(context);
    final state = optimizerProvider.state;
    
    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '垃圾文件清理',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            // 垃圾文件统计
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        _formatBytes(state.junkFiles.fold(
                            0, (sum, file) => sum + file.sizeBytes)),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text('垃圾文件大小'),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        '${state.junkFiles.length}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text('垃圾文件数量'),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // 垃圾文件列表
            if (state.junkFiles.isEmpty)
              const Center(child: Text('未检测到垃圾文件'))
            else
              Column(
                children: [
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: state.junkFiles.length,
                    itemBuilder: (context, index) {
                      final fileInfo = state.junkFiles[index];
                      return ListTile(
                        title: Text(fileInfo.name),
                        subtitle: Text(fileInfo.path),
                        trailing: Text(_formatBytes(fileInfo.sizeBytes)),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('清理垃圾文件'),
                    onPressed: state.junkFiles.isNotEmpty ? _cleanJunkFiles : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
  
  /// 格式化文件大小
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

  /// 构建系统服务管理卡片
  Widget _buildSystemServicesCard() {
    final services = Provider.of<SystemOptimizerProvider>(context).state.services;
    
    return Card(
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
            if (services.isEmpty)
              const Center(child: Text('未检测到系统服务'))
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: services.length,
                itemBuilder: (context, index) {
                  final service = services[index];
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
                              Expanded(
                                child: Text(service.name,
                                    style: const TextStyle(fontWeight: FontWeight.bold)),
                              ),
                              Switch(
                                value: service.startupType == ServiceStartupType.automatic,
                                onChanged: (value) async {
                                  // 保存上下文以避免跨异步使用
                                  final localContext = context;

                                  try {
                                    // 获取Provider实例并更新服务启动类型
                                    final provider = Provider.of<SystemOptimizerProvider>(localContext, listen: false);
                                    provider.updateServiceStartupType(
                                      service.id, 
                                      value ? ServiceStartupType.automatic : ServiceStartupType.disabled
                                    );

                                    log.LogManager.logInfo(
                                        '切换服务 ${service.name} 启动类型: ${value ? '自动' : '禁用'}',
                                        'SystemOptimizerScreen');

                                    // 使用WidgetsBinding确保在正确的时机显示SnackBar
                                    if (localContext.mounted) {
                                      WidgetsBinding.instance.addPostFrameCallback((_) {
                                        ScaffoldMessenger.of(localContext)
                                            .showSnackBar(
                                          SnackBar(
                                              content: Text(
                                                  '服务 ${service.name} ${value ? '已设为自动启动' : '已禁用'}')),
                                        );
                                      });
                                    }
                                  } catch (e) {
                                    log.LogManager.logError(
                                        '切换服务 ${service.name} 启动类型失败: $e',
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
                          const SizedBox(height: 4),
                          Text(service.description,
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey)),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Text('状态: ${service.status.name}'),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: service.status == ServiceStatus.running
                                      ? Colors.green
                                      : service.status == ServiceStatus.stopped
                                          ? Colors.red
                                          : Colors.orange,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  service.status.name.toUpperCase(),
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 12),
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
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
            _buildOptimizationOverviewCard(),

            const SizedBox(height: 24),

            // 优化项列表
            _buildOptimizationItemsList(),

            const SizedBox(height: 24),

            // 垃圾文件清理
            _buildJunkFilesCard(),

            const SizedBox(height: 24),

            // 启动项管理
            _buildStartupAppsCard(),

            const SizedBox(height: 24),

            // 系统服务管理
            _buildSystemServicesCard(),
          ],
        ),
      ),
    );
  }
}