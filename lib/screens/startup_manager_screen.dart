import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../modules/log_manager.dart' as log;
import '../providers/system_optimizer_provider.dart';
import '../utils/system_optimizer_util.dart';

class StartupManagerScreen extends StatefulWidget {
  const StartupManagerScreen({super.key});

  @override
  State<StartupManagerScreen> createState() => _StartupManagerScreenState();
}

class _StartupManagerScreenState extends State<StartupManagerScreen> {
  bool _isLoading = false;
  bool _isOptimizing = false;
  double _progress = 0.0;
  String _statusMessage = '';
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadStartupItems();
  }

  // 加载启动项数据
  Future<void> _loadStartupItems() async {
    // 在异步操作开始前获取Provider实例，避免跨异步间隙使用context
    final provider = Provider.of<SystemOptimizerProvider>(context, listen: false);
    
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      // 使用预先获取的provider实例
      if (provider.state.startupApps.isEmpty) {
        await provider.initialize();
      }

      // 获取原始启动项数据 - 使用单例方式
      await SystemOptimizerUtil.instance.getStartupItems();

    } catch (e) {
      log.LogManager.logError('加载启动项失败: $e', 'StartupManagerScreen');
      setState(() {
        _errorMessage = '加载启动项失败，请检查系统权限';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // 切换启动项状态
  Future<void> _toggleStartupApp(StartupApp app, bool isEnabled) async {
    try {
      // 通过provider修改状态
      final provider = Provider.of<SystemOptimizerProvider>(context, listen: false);
      await provider.toggleStartupApp(app.name, isEnabled);

      log.LogManager.logInfo('启动项${app.name}已${isEnabled ? '启用' : '禁用'}', 'StartupManagerScreen');

      // 显示成功消息
      if (mounted) {
        // 在mounted检查内安全地使用context
        final scaffoldMessenger = ScaffoldMessenger.of(context);
        scaffoldMessenger.showSnackBar(
          SnackBar(content: Text('启动项${app.name}已${isEnabled ? '启用' : '禁用'}')),
        );
      }
    } catch (e) {
      log.LogManager.logError('修改启动项${app.name}时出错: $e', 'StartupManagerScreen');

      if (mounted) {
        // 在mounted检查内安全地使用context
        final scaffoldMessenger = ScaffoldMessenger.of(context);
        scaffoldMessenger.showSnackBar(
          const SnackBar(content: Text('修改启动项失败，请以管理员身份运行')),
        );
      }
    }
  }

  // 一键优化启动项
  Future<void> _optimizeAllStartupApps() async {
    // 先获取Provider实例，避免在异步操作中使用context
    final provider = Provider.of<SystemOptimizerProvider>(context, listen: false);
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('优化启动项'),
            content: const Text('确定要优化所有启动项吗？这会禁用可能影响系统性能的不必要启动项。'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('取消'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('确定'),
              ),
            ],
          ),
        ) ??
        false;

    if (!confirmed) return;

    try {
      setState(() {
        _isOptimizing = true;
        _progress = 0.0;
        _statusMessage = '开始优化启动项...';
      });

      final startupApps = provider.state.startupApps;

      // 执行优化
      for (int i = 0; i < startupApps.length; i++) {
        final app = startupApps[i];
        
        // 识别可能不需要的启动项（通常是一些更新器、助手等）
        if (app.name.toLowerCase().contains('updater') ||
            app.name.toLowerCase().contains('helper') ||
            app.name.toLowerCase().contains('notification') ||
            app.name.toLowerCase().contains('scheduler')) {
          await _toggleStartupApp(app, false);
        }
        
        setState(() {
          _progress = (i + 1) / startupApps.length;
          _statusMessage = '已优化 ${i + 1}/${startupApps.length} 个启动项';
        });
        
        await Future.delayed(const Duration(milliseconds: 200));
        if (!mounted) return;
      }

      setState(() {
        _statusMessage = '启动项优化完成';
      });

      if (mounted) {
        // 在mounted检查内安全地使用context
        final scaffoldMessenger = ScaffoldMessenger.of(context);
        scaffoldMessenger.showSnackBar(
          const SnackBar(content: Text('启动项优化完成！')),
        );
      }

    } catch (e) {
      log.LogManager.logError('优化启动项时出错: $e', 'StartupManagerScreen');
      setState(() {
        _statusMessage = '优化失败';
        _errorMessage = '优化过程中出错: $e';
      });

      if (mounted) {
        // 在mounted检查内安全地使用context
        final scaffoldMessenger = ScaffoldMessenger.of(context);
        scaffoldMessenger.showSnackBar(
          SnackBar(content: Text('优化过程中出错: $e')),
        );
      }
    } finally {
      setState(() {
        _isOptimizing = false;
      });
    }
  }

  // 获取启动项风险评估
  String _getRiskLevel(StartupApp app) {
    if (app.name.toLowerCase().contains('microsoft') ||
        app.name.toLowerCase().contains('windows')) {
      return '低风险';
    } else if (app.name.toLowerCase().contains('updater') ||
               app.name.toLowerCase().contains('helper')) {
      return '中风险';
    } else if (app.priority == 'High') {
      return '中高风险';
    } else {
      return '低风险';
    }
  }

  // 获取风险评估对应的颜色
  Color _getRiskColor(String riskLevel) {
    switch (riskLevel) {
      case '低风险':
        return Colors.green;
      case '中风险':
        return Colors.yellow.shade600;
      case '中高风险':
        return Colors.orange;
      case '高风险':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // 启动项详情对话框
  void _showStartupAppDetails(StartupApp app) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(app.name),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('可执行文件:', app.executable),
              _buildDetailRow('状态:', app.isEnabled ? '已启用' : '已禁用'),
              _buildDetailRow('优先级:', app.priority),
              _buildDetailRow('来源:', app.source),
              _buildDetailRow('风险评估:', _getRiskLevel(app)),
              _buildDetailRow(
                '建议:', 
                app.isEnabled && (_getRiskLevel(app) != '低风险')
                    ? '建议禁用此启动项以提高系统性能'
                    : '此启动项目前设置合理'
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('关闭'),
          ),
          ElevatedButton(
            onPressed: () async {
              // 使用builder函数的dialogContext参数
              // 关闭对话框
              Navigator.pop(dialogContext);
              // 执行异步操作
              await _toggleStartupApp(app, !app.isEnabled);
            },
            child: Text(app.isEnabled ? '禁用' : '启用'),
          ),
        ],
      ),
    );
  }

  // 构建详情行
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<SystemOptimizerProvider>(context);
    final startupApps = provider.state.startupApps;
    final hasError = provider.state.error != null || _errorMessage != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('启动项管理器'),
        actions: [
          ElevatedButton.icon(
            icon: const Icon(Icons.refresh),
            label: const Text('刷新'),
            onPressed: _loadStartupItems,
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
            ),
          ),
          const SizedBox(width: 16),
          ElevatedButton.icon(
            icon: const Icon(Icons.auto_awesome),
            label: const Text('一键优化'),
            onPressed: _optimizeAllStartupApps,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 错误提示
            if (hasError)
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
                      Text(_errorMessage ?? provider.state.error ?? '未知错误'),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: _loadStartupItems,
                        child: const Text('重试'),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),

            // 加载提示
            if (_isLoading && !hasError)
              const Card(
                elevation: 4,
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(
                    child: Column(
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('正在加载启动项...'),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),

            // 启动项统计信息
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('启动项统计', 
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatCard(
                          '总启动项', 
                          startupApps.length.toString(),
                          Colors.blue,
                        ),
                        _buildStatCard(
                          '已启用', 
                          startupApps.where((app) => app.isEnabled).length.toString(),
                          Colors.green,
                        ),
                        _buildStatCard(
                          '已禁用', 
                          startupApps.where((app) => !app.isEnabled).length.toString(),
                          Colors.grey,
                        ),
                        _buildStatCard(
                          '高风险项', 
                          startupApps.where((app) => _getRiskLevel(app) == '高风险' || _getRiskLevel(app) == '中高风险').length.toString(),
                          Colors.orange,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 进度和状态
            if (_isOptimizing)
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      LinearProgressIndicator(value: _progress),
                      const SizedBox(height: 16),
                      Text(_statusMessage, style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 24),

            // 启动项列表
            const Text('启动项列表', 
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),

            if (startupApps.isEmpty && !_isLoading)
              const Card(
                elevation: 4,
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Center(
                    child: Text('未找到启动项'),
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: startupApps.length,
                itemBuilder: (context, index) {
                  final app = startupApps[index];
                  final riskLevel = _getRiskLevel(app);
                  
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    elevation: 2,
                    child: InkWell(
                      onTap: () => _showStartupAppDetails(app),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      app.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    Text(
                                      app.executable.length > 50
                                          ? '${app.executable.substring(0, 50)}...'
                                          : app.executable,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                                Switch(
                                  value: app.isEnabled,
                                  onChanged: (value) {
                                    // 直接调用异步函数，避免在onChanged回调中使用async/await
                                    _toggleStartupApp(app, value);
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Chip(
                                      label: Text(
                                        app.priority,
                                        style: const TextStyle(fontSize: 10),
                                      ),
                                      backgroundColor: app.priority == 'High'
                                          ? Colors.orange.shade200
                                          : Colors.blue.shade200,
                                      labelStyle: const TextStyle(fontSize: 10),
                                    ),
                                    const SizedBox(width: 8),
                                    Chip(
                                      label: Text(
                                        app.source,
                                        style: const TextStyle(fontSize: 10),
                                      ),
                                      backgroundColor: Colors.grey.shade200,
                                      labelStyle: const TextStyle(fontSize: 10),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getRiskColor(riskLevel),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    riskLevel,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),

            const SizedBox(height: 24),

            // 启动项优化建议
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('优化建议', 
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    const Text(
                      '启动项管理可以有效提高系统启动速度和运行性能。以下是一些建议：',
                      style: TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 12),
                    _buildTip('禁用不必要的第三方应用启动项，特别是更新器和助手类程序'),
                    _buildTip('保留系统必要服务和常用应用的启动项'),
                    _buildTip('定期检查新安装应用是否添加了启动项'),
                    _buildTip('高优先级的非系统启动项通常可以禁用'),
                    _buildTip('某些应用（如杀毒软件）可能需要保持自启动以提供完整保护'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 构建统计卡片
  Widget _buildStatCard(String title, String value, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 构建建议项
  Widget _buildTip(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_outline,
            color: Colors.green,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
