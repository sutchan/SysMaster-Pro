// 绯荤粺浼樺寲灞忓箷
// 鏂囦欢鐗堟湰: 1.0.0
// 鏇存柊鏃ユ湡: 2025-12-27 16:45
// 浣滆€? Sut
// 鍔熻兘: 鎻愪緵绯荤粺浼樺寲鍔熻兘锛屽寘鎷瑙夋晥鏋溿€佺數婧愯鍒掋€佸惎鍔ㄩ」鍜岀郴缁熶繚鎶よ缃?import 'package:flutter/material.dart';
import '../modules/system_optimizer.dart';
import '../models/system_optimization.dart';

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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(success ? '瑙嗚鏁堟灉璁剧疆宸叉洿鏂? : '瑙嗚鏁堟灉璁剧疆鏇存柊澶辫触')),
      );
      if (success) _loadAllData();
    }
  }

  Future<void> _setPowerPlan(String planId) async {
    final success = await _optimizer.setPowerPlan(planId);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(success ? '鐢垫簮璁″垝宸插垏鎹? : '鐢垫簮璁″垝鍒囨崲澶辫触')),
      );
      if (success) _loadAllData();
    }
  }

  Future<void> _toggleStartupItem(String itemId, bool enabled) async {
    final success = enabled
        ? await _optimizer.enableStartupItem(itemId)
        : await _optimizer.disableStartupItem(itemId);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(success
                ? (enabled ? '鍚姩椤瑰凡鍚敤' : '鍚姩椤瑰凡绂佺敤')
                : '鎿嶄綔澶辫触')),
      );
      if (success) _loadAllData();
    }
  }

  Future<void> _applyAllOptimizations() async {
    setState(() {
      _isApplyingOptimization = true;
      _optimizationStatus = '姝ｅ湪搴旂敤浼樺寲...';
    });

    try {
      final results = await _optimizer.applyAllOptimizationSuggestions();
      setState(() {
        _optimizationStatus = '浼樺寲瀹屾垚锛屽簲鐢ㄤ簡 ${results.length} 椤逛紭鍖?;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('绯荤粺浼樺寲瀹屾垚锛屽叡搴旂敤 ${results.length} 椤逛紭鍖?)),
        );
        _loadAllData();
      }
    } catch (e) {
      setState(() {
        _optimizationStatus = '浼樺寲澶辫触: $e';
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
      appBar: AppBar(
        title: const Text('绯荤粺浼樺寲'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: '瑙嗚鏁堟灉'),
            Tab(text: '鐢垫簮璁″垝'),
            Tab(text: '鍚姩椤?),
            Tab(text: '浼樺寲寤鸿'),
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
        label: const Text('涓€閿紭鍖?),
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
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('鍔犺浇澶辫触: ${snapshot.error}'));
        }
        final settings = snapshot.data!;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('瑙嗚鏁堟灉璁剧疆',
                        style:
                            TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    _buildEffectOption(
                        '鏈€浣冲瑙?, '鍔ㄧ敾銆侀槾褰辩瓑瑙嗚鏁堟灉鏈€澶у寲', settings.level),
                    _buildEffectOption(
                        '鏈€浣虫€ц兘', '鍏抽棴瑙嗚鏁堟灉浠ヨ幏寰楁渶浣虫€ц兘', settings.level),
                    _buildEffectOption(
                        '鍩烘湰澶栬', '淇濈暀鍩烘湰瑙嗚鏁堟灉', settings.level),
                    _buildEffectOption(
                        '鑷畾涔?, '鎵嬪姩閰嶇疆鍚勯」鏁堟灉', settings.level),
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
            // 鑷畾涔夊崟閫夋寜閽?            Container(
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
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('鍔犺浇澶辫触: ${snapshot.error}'));
        }
        final settings = snapshot.data!;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('鐢垫簮璁″垝',
                        style:
                            TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text('閫夋嫨閫傚悎鎮ㄤ娇鐢ㄥ満鏅殑鐢垫簮璁″垝',
                        style: TextStyle(color: Colors.grey)),
                    const SizedBox(height: 16),
                    ...settings.plans.map((plan) => Card(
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
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('鍔犺浇澶辫触: ${snapshot.error}'));
        }
        final items = snapshot.data!;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('鍚姩椤?(${items.length}涓?',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  TextButton(
                    onPressed: _loadAllData,
                    child: const Text('鍒锋柊'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? const Center(child: Text('鏈壘鍒板惎鍔ㄩ」'))
                  : ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              child: Text(item.name[0].toUpperCase()),
                            ),
                            title: Text(item.name),
                            subtitle: Text(item.path),
                            trailing: Switch(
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
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('鍔犺浇澶辫触: ${snapshot.error}'));
        }
        final suggestions = snapshot.data!;
        return Column(
          children: [
            if (_isApplyingOptimization)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const LinearProgressIndicator(),
                    const SizedBox(height: 8),
                    Text(_optimizationStatus),
                  ],
                ),
              ),
            Expanded(
              child: suggestions.isEmpty
                  ? const Center(child: Text('鏆傛棤浼樺寲寤鸿'))
                  : ListView.builder(
                      itemCount: suggestions.length,
                      itemBuilder: (context, index) {
                        final suggestion = suggestions[index];
                        return Card(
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
                                  child: ElevatedButton.icon(
                                    onPressed: () async {
                                      final result = await _optimizer
                                          .applyOptimizationSuggestion(
                                              suggestion.id);
                                      if (mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                              content: Text(result.message)),
                                        );
                                        _loadAllData();
                                      }
                                    },
                                    icon: const Icon(Icons.play_arrow),
                                    label: const Text('搴旂敤'),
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
    final labels = ['浣?, '涓?, '楂?, '鏋侀珮'];
    final color = colors[(level - 1).clamp(0, 3)];
    final label = labels[(level - 1).clamp(0, 3)];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(
        '褰卞搷: $label',
        style: TextStyle(color: color, fontSize: 12),
      ),
    );
  }
}

