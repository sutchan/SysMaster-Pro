import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/startup_manager_provider.dart';
import '../models/startup_app.dart';

/// 启动项管理页面
class StartupManagerScreen extends StatefulWidget {
  const StartupManagerScreen({Key? key}) : super(key: key);

  @override
  State<StartupManagerScreen> createState() => _StartupManagerScreenState();
}

class _StartupManagerScreenState extends State<StartupManagerScreen> {
  bool _isLoading = true;
  bool _hasError = false;
  String? _errorMessage;
  bool _isOptimizing = false;
  double _progress = 0.0;
  String _statusMessage = '';

  @override
  void initState() {
    super.initState();
    _loadStartupItems();
  }

  /// 加载启动项列表
  Future<void> _loadStartupItems() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final provider = Provider.of<StartupManagerProvider>(context, listen: false);
      await provider.loadStartupApps();
    } catch (e) {
      setState(() {
        _hasError = true;
        _errorMessage = '加载启动项失败: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// 切换启动项状态
  Future<void> _toggleStartupApp(StartupApp app, bool isEnabled) async {
    try {
      final provider = Provider.of<StartupManagerProvider>(context, listen: false);
      await provider.toggleStartupApp(app, isEnabled);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isEnabled ? '已启用 ${app.name}' : '已禁用 ${app.name}')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('操作失败: $e'), backgroundColor: Colors.red),
      );
    }
  }

  /// 优化所有启动项
  Future<void> _optimizeAllStartupApps() async {
    final provider = Provider.of<StartupManagerProvider>(context, listen: false);
    final startupApps = provider.state.startupApps;
    final highRiskApps = startupApps.where((app) => _getRiskLevel(app) == '高风险').toList();

    if (highRiskApps.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('没有需要优化的高风险启动项')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('优化启动项'),
          content: Text('确定要禁用所有${highRiskApps.length}个高风险启动项吗？'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                await _performOptimization(highRiskApps);
              },
              child: const Text('确定'),
            ),
          ],
        );
      },
    );
  }

  /// 执行优化操作
  Future<void> _performOptimization(List<StartupApp> apps) async {
    setState(() {
      _isOptimizing = true;
      _progress = 0.0;
      _statusMessage = '开始优化...';
    });

    int successCount = 0;
    int failCount = 0;

    for (int i = 0; i < apps.length; i++) {
      final app = apps[i];
      setState(() {
        _statusMessage = '正在优化 ${i + 1}/${apps.length}: ${app.name}';
      });

      try {
        final provider = Provider.of<StartupManagerProvider>(context, listen: false);
        await provider.toggleStartupApp(app, false);
        successCount++;
      } catch (e) {
        failCount++;
      }

      setState(() {
        _progress = (i + 1) / apps.length;
      });

      // 模拟耗时操作
      await Future.delayed(const Duration(milliseconds: 200));
    }

    setState(() {
      _isOptimizing = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('优化完成！成功: $successCount, 失败: $failCount'),
        backgroundColor: Colors.green,
      ),
    );
  }

  /// 获取风险等级
  String _getRiskLevel(StartupApp app) {
    // 根据应用名称和路径判断风险等级
    final highRiskPatterns = ['virus', 'trojan', 'malware', 'adware', 'spyware'];
    final nameLower = app.name.toLowerCase();
    final pathLower = app.executable.toLowerCase();

    for (final pattern in highRiskPatterns) {
      if (nameLower.contains(pattern) || pathLower.contains(pattern)) {
        return '高风险';
      }
    }

    // 根据应用路径判断是否为系统应用
    if (pathLower.contains('windows\\system32') ||
        pathLower.contains('program files\\windowsapps') ||
        pathLower.contains('microsoft')) {
      return '系统应用';
    }

    return '正常';
  }

  /// 获取风险等级对应的颜色
  Color _getRiskColor(String riskLevel) {
    switch (riskLevel) {
      case '高风险':
        return Colors.red;
      case '系统应用':
        return Colors.blue;
      case '正常':
      default:
        return Colors.green;
    }
  }

  /// 显示启动项详情
  void _showStartupAppDetails(StartupApp app) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(app.name),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow('名称', app.name),
                _buildDetailRow('路径', app.executable),
                _buildDetailRow('状态', app.isEnabled ? '已启用' : '已禁用'),
                _buildDetailRow('风险等级', _getRiskLevel(app)),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                // 使用builder提供的dialogContext关闭对话框
                Navigator.pop(dialogContext);
              },
              child: const Text('关闭'),
            ),
            ElevatedButton(
              onPressed: () async {
                // 使用builder提供的dialogContext关闭对话框
                Navigator.pop(dialogContext);
                // 切换启动项状态
                await _toggleStartupApp(app, !app.isEnabled);
              },
              child: Text(app.isEnabled ? '禁用' : '启用'),
            ),
          ],
        );
      },
    );
  }

  /// 构建详情行
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 14),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<StartupManagerProvider>(context);
    final startupApps = provider.state.startupApps;

    return Scaffold(
      appBar: AppBar(
        title: const Text('启动项管理'),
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
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 错误提示
            if (_hasError)
              Card(
                elevation: 4,
                color: Colors.red.withValues(alpha: 0.1),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text('加载错误', style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold,
                          color: Colors.red)),
                      const SizedBox(height: 8),
                      Text(_errorMessage ?? provider.state.error ?? '加载失败，请重试'),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: _loadStartupItems,
                        child: const Text('重试'),
                      ),
                    ],
                  ),
                ),
              ),

            // 优化按钮
            if (!_isOptimizing && startupApps.isNotEmpty)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.optimize),
                  label: const Text('一键优化启动项'),
                  onPressed: _optimizeAllStartupApps,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),

            // 优化进度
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

            // 启动项统计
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
                          '高风险', 
                          startupApps.where((app) => _getRiskLevel(app) == '高风险').length.toString(),
                          Colors.red,
                        ),
                      ],
                    ),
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
                    child: Text('暂无启动项'),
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
                                    // 在Switch的onChanged回调中，使用异步方法需要注意处理方式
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
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _getRiskColor(riskLevel).withValues(alpha: 0.2),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        riskLevel,
                                        style: TextStyle(
                                          color: _getRiskColor(riskLevel),
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  app.isEnabled ? '已启用' : '已禁用',
                                  style: TextStyle(
                                    color: app.isEnabled ? Colors.green : Colors.grey,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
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

            // 优化建议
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
                    _buildTip('禁用不必要的启动项可以加快系统启动速度'),
                    _buildTip('定期检查启动项，移除可疑或不需要的程序'),
                    _buildTip('系统应用除非必要，否则不建议禁用'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 构建统计卡片组件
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
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  // 构建提示信息组件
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