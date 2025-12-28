// 文件 system_optimization_screen.dart
// 版本: 1.0.11
// 更新日期: 2025-12-27
// 作者: Sut
// 描述: 系统优化屏幕组件，用于提供系统优化功能和建议

import 'package:flutter/material.dart';
import '../modules/system_optimizer.dart';
import '../models/system_optimization.dart';
import '../widgets/card_widget.dart';

/// 系统优化屏幕
class SystemOptimizationScreen extends StatefulWidget {
  const SystemOptimizationScreen({Key? key}) : super(key: key);

  @override
  SystemOptimizationScreenState createState() => SystemOptimizationScreenState();
}

class SystemOptimizationScreenState extends State<SystemOptimizationScreen> {
  /// 系统优化服务实例
  final SystemOptimizer _systemOptimizer = SystemOptimizer();

  /// 优化建议列表
  List<OptimizationSuggestion>? _optimizationSuggestions;

  /// 视觉效果设置
  VisualEffectsSettings? _visualEffectsSettings;

  /// 电源设置
  PowerSettings? _powerSettings;

  /// 系统保护设置
  SystemProtectionSettings? _systemProtectionSettings;

  /// 启动项列表
  List<StartupApp>? _startupItems;

  /// 是否正在加载数据
  bool _isLoading = false;

  /// 是否正在优化
  bool _isOptimizing = false;

  /// 优化结果
  List<OptimizationResult>? _optimizationResults;

  @override
  void initState() {
    super.initState();
    _loadSystemOptimizationInfo();
  }

  /// 加载系统优化信息
  Future<void> _loadSystemOptimizationInfo() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // 并行加载各种系统优化信息
      final suggestionsFuture = _systemOptimizer.getOptimizationSuggestions();
      final visualEffectsFuture = _systemOptimizer.getVisualEffectsSettings();
      final powerSettingsFuture = _systemOptimizer.getPowerSettings();
      final systemProtectionFuture = _systemOptimizer.getSystemProtectionSettings();
      final startupItemsFuture = _systemOptimizer.getStartupItems();

      final results = await Future.wait([
        suggestionsFuture,
        visualEffectsFuture,
        powerSettingsFuture,
        systemProtectionFuture,
        startupItemsFuture
      ]);

      setState(() {
        _optimizationSuggestions = results[0] as List<OptimizationSuggestion>;
        _visualEffectsSettings = results[1] as VisualEffectsSettings;
        _powerSettings = results[2] as PowerSettings;
        _systemProtectionSettings = results[3] as SystemProtectionSettings;
        _startupItems = results[4] as List<StartupApp>;
      });
    } catch (e) {
      print('加载系统优化信息失败: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// 应用优化建议
  Future<void> _applyOptimizationSuggestion(String suggestionId) async {
    setState(() {
      _isOptimizing = true;
    });

    try {
      final result = await _systemOptimizer.applyOptimizationSuggestion(suggestionId);
      setState(() {
        _optimizationResults = [result];
      });
      // 重新加载优化建议，更新应用状态
      final suggestions = await _systemOptimizer.getOptimizationSuggestions();
      setState(() {
        _optimizationSuggestions = suggestions;
      });
    } catch (e) {
      print('应用优化建议失败: $e');
    } finally {
      setState(() {
        _isOptimizing = false;
      });
    }
  }

  /// 应用所有优化建议
  Future<void> _applyAllOptimizationSuggestions() async {
    setState(() {
      _isOptimizing = true;
    });

    try {
      final results = await _systemOptimizer.applyAllOptimizationSuggestions();
      setState(() {
        _optimizationResults = results;
      });
      // 重新加载优化建议，更新应用状态
      final suggestions = await _systemOptimizer.getOptimizationSuggestions();
      setState(() {
        _optimizationSuggestions = suggestions;
      });
      // 重新加载系统信息
      await _loadSystemOptimizationInfo();
    } catch (e) {
      print('应用所有优化建议失败: $e');
    } finally {
      setState(() {
        _isOptimizing = false;
      });
    }
  }

  /// 设置视觉效果
  Future<void> _setVisualEffects(VisualEffectsLevel level) async {
    setState(() {
      _isOptimizing = true;
    });

    try {
      final settings = VisualEffectsSettings(
        enabled: true,
        level: level,
        windowAnimations: level == VisualEffectsLevel.full,
        desktopComposition: level == VisualEffectsLevel.full,
        taskbarAnimations: level == VisualEffectsLevel.full,
        smoothScrolling: level == VisualEffectsLevel.full,
      );
      await _systemOptimizer.setVisualEffectsSettings(settings);
      setState(() {
        _visualEffectsSettings = settings;
      });
    } catch (e) {
      print('设置视觉效果失败: $e');
    } finally {
      setState(() {
        _isOptimizing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('系统优化'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadSystemOptimizationInfo,
            tooltip: '刷新系统优化信息',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 一键优化
            CardWidget(
              title: '一键优化',
              child: Column(
                children: [
                  const Text(
                    '点击下方按钮执行系统一键优化，系统将自动执行各项优化操作，包括启动项优化、内存清理、系统清理和视觉效果调整。',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16.0),
                  ElevatedButton.icon(
                    onPressed: _isOptimizing ? null : _applyAllOptimizationSuggestions,
                    icon: const Icon(Icons.auto_fix_high),
                    label: const Text('执行一键优化'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                      textStyle: const TextStyle(fontSize: 16),
                    ),
                  ),
                  if (_isOptimizing)
                    const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(),
                    ),
                  if (_optimizationResults != null)
                    _buildOptimizationResults(),
                ],
              ),
            ),
            const SizedBox(height: 16.0),

            // 优化建议
            CardWidget(
              title: '优化建议',
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _optimizationSuggestions != null && _optimizationSuggestions!.isNotEmpty
                      ? _buildOptimizationSuggestions()
                      : const Center(child: Text('暂无优化建议')),
            ),
            const SizedBox(height: 16.0),

            // 系统设置优化
            CardWidget(
              title: '系统设置优化',
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _buildSystemSettings(),
            ),
          ],
        ),
      ),
    );
  }

  /// 构建优化建议列表
  Widget _buildOptimizationSuggestions() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _optimizationSuggestions!.length,
      itemBuilder: (context, index) {
        final suggestion = _optimizationSuggestions![index];
        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
          margin: const EdgeInsets.only(bottom: 12.0),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      suggestion.title,
                      style: const TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Chip(
                      label: Text('影响等级: ${suggestion.impactLevel}'),
                      backgroundColor: suggestion.impactLevel > 2 ? Colors.red : Colors.orange,
                      labelStyle: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 8.0),
                Text(suggestion.description),
                const SizedBox(height: 12.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '类别: ${suggestion.category}',
                      style: const TextStyle(fontSize: 14.0, color: Colors.grey),
                    ),
                    ElevatedButton.icon(
                      onPressed: _isOptimizing ? null : () => _applyOptimizationSuggestion(suggestion.id),
                      icon: const Icon(Icons.check),
                      label: const Text('应用'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        textStyle: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// 构建系统设置优化
  Widget _buildSystemSettings() {
    return Column(
      children: [
        // 视觉效果设置
        ExpansionTile(
          title: const Text('视觉效果设置'),
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('当前设置: ${_visualEffectsSettings?.level.toString().split('.').last ?? '未知'}'),
                  const SizedBox(height: 12.0),
                  Wrap(
                    spacing: 12.0,
                    runSpacing: 12.0,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _isOptimizing ? null : () => _setVisualEffects(VisualEffectsLevel.full),
                        icon: const Icon(Icons.palette),
                        label: const Text('完整视觉效果'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: _isOptimizing ? null : () => _setVisualEffects(VisualEffectsLevel.minimal),
                        icon: const Icon(Icons.speed),
                        label: const Text('最佳性能'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        // 启动项数量
        ListTile(
          title: const Text('启动项数量'),
          subtitle: Text('当前系统启动项: ${_startupItems?.length ?? 0} 个'),
          trailing: ElevatedButton.icon(
            onPressed: () {
              // 跳转到启动管理页面
              print('跳转到启动管理页面');
            },
            icon: const Icon(Icons.launch),
            label: const Text('管理启动项'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              textStyle: const TextStyle(fontSize: 12),
            ),
          ),
        ),
        // 系统保护状态
        ListTile(
          title: const Text('系统保护'),
          subtitle: Text('当前状态: ${(_systemProtectionSettings?.enabled ?? false) ? '已启用' : '已禁用'}'),
          trailing: Chip(
            label: Text((_systemProtectionSettings?.enabled ?? false) ? '已启用' : '已禁用'),
            backgroundColor: (_systemProtectionSettings?.enabled ?? false) ? Colors.green : Colors.red,
            labelStyle: const TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }

  /// 构建优化结果
  Widget _buildOptimizationResults() {
    return Container(
      margin: const EdgeInsets.only(top: 16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.green.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: Colors.green, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '优化结果',
            style: TextStyle(
              fontSize: 16.0,
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
          const SizedBox(height: 8.0),
          for (final result in _optimizationResults!)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green),
                  const SizedBox(width: 8.0),
                  Expanded(child: Text(result.message)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
