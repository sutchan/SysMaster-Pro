// 文件 system_optimization_screen.dart
// 版本: 1.0.12
// 更新日期: 2026-01-10
// 作者: Sut
// 描述: 系统优化屏幕组件，用于提供系统优化功能和建议

import 'package:flutter/material.dart';
import '../modules/system_optimizer.dart';
import '../models/system_optimization.dart';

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
      final systemProtectionFuture = _systemOptimizer.getSystemProtectionSettings();
      final startupItemsFuture = _systemOptimizer.getStartupItems();

      final results = await Future.wait([
        suggestionsFuture,
        visualEffectsFuture,
        systemProtectionFuture,
        startupItemsFuture
      ]);

      setState(() {
        _optimizationSuggestions = results[0] as List<OptimizationSuggestion>;
        _visualEffectsSettings = results[1] as VisualEffectsSettings;
        _systemProtectionSettings = results[2] as SystemProtectionSettings;
        _startupItems = results[3] as List<StartupApp>;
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
      // 重新加载优化建议，反映应用状态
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('系统优化'),
        backgroundColor: const Color(0xFF1E1E1E),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildContent(),
    );
  }

  /// 构建内容
  Widget _buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 优化建议卡片
          _buildOptimizationSuggestionsCard(),
          const SizedBox(height: 16.0),

          // 视觉效果设置卡片
          _buildVisualEffectsCard(),
          const SizedBox(height: 16.0),

          // 系统保护设置卡片
          _buildSystemProtectionCard(),
          const SizedBox(height: 16.0),

          // 启动项管理卡片
          _buildStartupItemsCard(),
          const SizedBox(height: 16.0),

          // 优化结果卡片
          if (_optimizationResults != null && _optimizationResults!.isNotEmpty)
            _buildOptimizationResults(),
        ],
      ),
    );
  }

  /// 构建优化建议卡片
  Widget _buildOptimizationSuggestionsCard() {
    if (_optimizationSuggestions == null || _optimizationSuggestions!.isEmpty) {
      return Container();
    }

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '优化建议',
              style: TextStyle(
                fontSize: 18.0,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16.0),
            ..._optimizationSuggestions!.map((suggestion) {
              return _buildSuggestionItem(suggestion);
            }).toList(),
          ],
        ),
      ),
    );
  }

  /// 构建建议项
  Widget _buildSuggestionItem(OptimizationSuggestion suggestion) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  suggestion.title,
                  style: const TextStyle(
                    fontSize: 16.0,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  suggestion.description,
                  style: const TextStyle(
                    fontSize: 14.0,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: _isOptimizing
                ? null
                : () => _applyOptimizationSuggestion(suggestion.id),
            child: const Text('应用'),
          ),
        ],
      ),
    );
  }

  /// 构建视觉效果卡片
  Widget _buildVisualEffectsCard() {
    if (_visualEffectsSettings == null) {
      return Container();
    }

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '视觉效果设置',
              style: TextStyle(
                fontSize: 18.0,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16.0),
            Row(
              children: [
                const Text('视觉效果级别: '),
                Text(
                  _visualEffectsSettings!.level.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 构建系统保护卡片
  Widget _buildSystemProtectionCard() {
    if (_systemProtectionSettings == null) {
      return Container();
    }

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '系统保护设置',
              style: TextStyle(
                fontSize: 18.0,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16.0),
            Row(
              children: [
                const Text('系统还原: '),
                Text(
                  _systemProtectionSettings!.isSystemRestoreEnabled ? '开启' : '关闭',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 构建启动项管理卡片
  Widget _buildStartupItemsCard() {
    if (_startupItems == null || _startupItems!.isEmpty) {
      return Container();
    }

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '启动项管理',
              style: TextStyle(
                fontSize: 18.0,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16.0),
            ..._startupItems!.take(5).map((item) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(item.name),
                    ),
                    Text(
                      item.enabled ? '启用' : '禁用',
                      style: TextStyle(
                        color: item.enabled ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
            if (_startupItems!.length > 5)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  '共 ${_startupItems!.length} 个启动项',
                  style: const TextStyle(
                    fontSize: 14.0,
                    color: Colors.grey,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// 构建优化结果
  Widget _buildOptimizationResults() {
    if (_optimizationResults == null || _optimizationResults!.isEmpty) {
      return Container();
    }

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '优化结果',
              style: TextStyle(
                fontSize: 18.0,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16.0),
            ..._optimizationResults!.map((result) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result.success ? '优化成功' : '优化失败',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: result.success ? Colors.green : Colors.red,
                      ),
                    ),
                    if (result.message.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Text(result.message),
                      ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}
