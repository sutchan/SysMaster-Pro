// lib/screens/system_optimizer_screen.dart v1.6.3
import 'package:flutter/material.dart';
import '../modules/system_optimizer.dart';
import '../models/system_optimization.dart';
import '../widgets/sysmaster_widgets.dart';

class SystemOptimizerScreen extends StatefulWidget {
  const SystemOptimizerScreen({super.key});

  @override
  State<SystemOptimizerScreen> createState() => _SystemOptimizerScreenState();
}

class _SystemOptimizerScreenState extends State<SystemOptimizerScreen>
    with SingleTickerProviderStateMixin {
  final SystemOptimizer _optimizer = SystemOptimizer();

  TabController? _tabController;
  Future<VisualEffectsSettings>? _visualEffectsSettings;
  Future<PowerSettings>? _powerSettings;
  Future<List<StartupApp>>? _startupItems;
  Future<List<OptimizationSuggestion>>? _suggestions;

  final Map<String, bool> _startupItemStates = {};
  bool _isApplyingOptimization = false;
  String _optimizationStatus = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadAllData();
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  void _loadAllData() {
    setState(() {
      _visualEffectsSettings = _optimizer.getVisualEffectsSettings();
      _powerSettings = _optimizer.getPowerSettings();
      _startupItems = _optimizer.getStartupItems();
      _suggestions = _optimizer.getOptimizationSuggestions();
    });
  }

  Future<void> _applyVisualEffects(VisualEffectsLevel level) async {
    final settings = VisualEffectsSettings(
      enabled: true,
      level: level,
      windowAnimations: level != VisualEffectsLevel.off,
      desktopComposition: level != VisualEffectsLevel.off,
      taskbarAnimations: level != VisualEffectsLevel.off,
      smoothScrolling: level != VisualEffectsLevel.off,
    );
    final success = await _optimizer.setVisualEffectsSettings(settings);
    if (mounted) {
      SysToast.show(
        context,
        success ? '视觉效果设置已更新' : '视觉效果设置更新失败',
        type: success ? SysToastType.success : SysToastType.error,
      );
      if (success) _loadAllData();
    }
  }

  Future<void> _setPowerPlan(String planId) async {
    final success = await _optimizer.setPowerPlan(planId);
    if (mounted) {
      SysToast.show(
        context,
        success ? '电源计划已切换' : '电源计划切换失败',
        type: success ? SysToastType.success : SysToastType.error,
      );
      if (success) _loadAllData();
    }
  }

  Future<void> _toggleStartupItem(String itemId, bool enabled) async {
    final success = enabled
        ? await _optimizer.enableStartupItem(itemId)
        : await _optimizer.disableStartupItem(itemId);
    if (mounted) {
      SysToast.show(
        context,
        success ? (enabled ? '启动项已启用' : '启动项已禁用') : '操作失败',
        type: success ? SysToastType.success : SysToastType.error,
      );
      if (success) _loadAllData();
    }
  }

  Future<void> _applyAllOptimizations() async {
    setState(() {
      _isApplyingOptimization = true;
      _optimizationStatus = '正在应用优化...';
    });

    try {
      final results = await _optimizer.applyAllOptimizationSuggestions();
      setState(() {
        _optimizationStatus = '优化完成，应用了 ${results.length} 项建议';
      });
      if (mounted) {
        SysToast.show(
          context,
          '系统优化完成，共应用 ${results.length} 项建议',
          type: SysToastType.success,
        );
        _loadAllData();
      }
    } catch (e, stackTrace) {
      setState(() {
        _optimizationStatus = '优化失败: $e';
      });
    } finally {
      setState(() {
        _isApplyingOptimization = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('screen-system-optimizer'),
      appBar: AppBar(
        title: const Text('系统优化'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: '视觉效果'),
            Tab(text: '电源计划'),
            Tab(text: '启动项'),
            Tab(text: '优化建议'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildVisualEffectsTab(),
          _buildPowerPlanTab(),
          _buildStartupItemsTab(),
          _buildOptimizationSuggestionsTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isApplyingOptimization ? null : _applyAllOptimizations,
        label: const Text('一键优化'),
        icon: const Icon(Icons.auto_fix_high),
        backgroundColor: _isApplyingOptimization ? Colors.grey : Colors.blue,
      ),
    );
  }

  Widget _buildVisualEffectsTab() {
    return FutureBuilder<VisualEffectsSettings>(
      future: _visualEffectsSettings,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: SysSkeleton());
        }
        if (snapshot.hasError) {
          return Center(child: SysCard(child: Text('加载失败: ${snapshot.error}')));
        }
        final settings = snapshot.data!;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SysCard(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('视觉效果设置',
                        style:
                            TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    _buildEffectOption(
                        '最佳外观', '动画、透明等视觉效果最大化', settings.level),
                    _buildEffectOption(
                        '最佳性能', '关闭视觉效果以获得最佳性能', settings.level),
                    _buildEffectOption(
                        '基本外观', '保留基本视觉效果', settings.level),
                    _buildEffectOption(
                        '自定义', '手动设置各项效果', settings.level),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEffectOption(String title, String subtitle, VisualEffectsLevel current) {
    final level = VisualEffectsLevel.values.firstWhere(
        (e) => e.toString().split('.').last == title.replaceAll(' ', '').toLowerCase(),
        orElse: () => VisualEffectsLevel.full);
    final isSelected = current == level;
    return InkWell(
      onTap: () {
        _applyVisualEffects(level);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Row(
          children: [
            // 自定义单选按钮
            Semantics(
              identifier: 'effect_option_radio',
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? Colors.blue : Colors.grey,
                    width: isSelected ? 6 : 2,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title),
                  Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPowerPlanTab() {
    return FutureBuilder<PowerSettings>(
      future: _powerSettings,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: SysSkeleton());
        }
        if (snapshot.hasError) {
          return Center(child: SysCard(child: Text('加载失败: ${snapshot.error}')));
        }
        final settings = snapshot.data!;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SysCard(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('电源计划',
                        style:
                            TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text('选择适合您使用场景的电源计划',
                        style: TextStyle(color: Colors.grey)),
                    const SizedBox(height: 16),
                    ...settings.plans.map((plan) => SysCard(
                          child: ListTile(
                            leading: const Icon(Icons.power_settings_new,
                                color: Colors.blue),
                            title: Text(plan.name),
                            subtitle: Text('GUID: ${plan.id}'),
                            trailing: settings.currentPlan == plan.id
                                ? const Icon(Icons.check, color: Colors.green)
                                : null,
                            onTap: () => _setPowerPlan(plan.id),
                          ),
                        )),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStartupItemsTab() {
    return FutureBuilder<List<StartupApp>>(
      future: _startupItems,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: SysSkeleton());
        }
        if (snapshot.hasError) {
          return Center(child: SysCard(child: Text('加载失败: ${snapshot.error}')));
        }
        final items = snapshot.data!;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('启动项(${items.length}个)',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  TextButton(
                    onPressed: _loadAllData,
                    child: const Text('刷新'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? const Center(child: SysCard(child: Text('未找到启动项')))
                  : ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return SysCard(
                          child: ListTile(
                            leading: CircleAvatar(
                              child: Text(item.name[0].toUpperCase()),
                            ),
                            title: Text(item.name),
                            subtitle: Text(item.path),
                            trailing: SysSwitch(
                              value: _startupItemStates[item.id] ?? item.enabled,
                              onChanged: (value) {
                                setState(() {
                                  _startupItemStates[item.id] = value;
                                });
                                _toggleStartupItem(item.id, value);
                              },
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildOptimizationSuggestionsTab() {
    return FutureBuilder<List<OptimizationSuggestion>>(
      future: _suggestions,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: SysSkeleton());
        }
        if (snapshot.hasError) {
          return Center(child: SysCard(child: Text('加载失败: ${snapshot.error}')));
        }
        final suggestions = snapshot.data!;
        return Column(
          children: [
            if (_isApplyingOptimization)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const SysProgress(value: null),
                    const SizedBox(height: 8),
                    Text(_optimizationStatus),
                  ],
                ),
              ),
            Expanded(
              child: suggestions.isEmpty
                  ? const Center(child: SysCard(child: Text('无优化建议')))
                  : ListView.builder(
                      itemCount: suggestions.length,
                      itemBuilder: (context, index) {
                        final suggestion = suggestions[index];
                        return SysCard(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        suggestion.title,
                                        style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    _buildImpactIndicator(suggestion.impactLevel),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(suggestion.description),
                                const SizedBox(height: 8),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: SysButton(
                                    onPressed: () async {
                                      final result = await _optimizer
                                          .applyOptimizationSuggestion(
                                              suggestion.id);
                                      if (mounted) {
                                        SysToast.show(
                                          context,
                                          result.message,
                                          type: SysToastType.success,
                                        );
                                        _loadAllData();
                                      }
                                    },
                                    leadingIcon: const Icon(Icons.play_arrow),
                                    label: '应用',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildImpactIndicator(int level) {
    final colors = [Colors.green, Colors.yellow, Colors.orange, Colors.red];
    final labels = ['低', '中', '高', '极高'];
    final color = colors[(level - 1).clamp(0, 3)];
    final label = labels[(level - 1).clamp(0, 3)];
    return Semantics(
      identifier: 'impact_indicator',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color.withAlpha(51), // 0.2 alpha
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color),
        ),
        child: Text(
          '影响: $label',
          style: TextStyle(color: color, fontSize: 12),
        ),
      ),
    );
  }
}
