// 鏂囦欢 system_optimization_screen.dart
// 鐗堟湰: 1.0.11
// 鏇存柊鏃ユ湡: 2025-12-27
// 浣滆€? Sut
// 鎻忚堪: 绯荤粺浼樺寲灞忓箷缁勪欢锛岀敤浜庢彁渚涚郴缁熶紭鍖栧姛鑳藉拰寤鸿

import 'package:flutter/material.dart';
import '../modules/system_optimizer.dart';
import '../models/system_optimization.dart';
import '../widgets/card_widget.dart';

/// 绯荤粺浼樺寲灞忓箷
class SystemOptimizationScreen extends StatefulWidget {
  const SystemOptimizationScreen({Key? key}) : super(key: key);

  @override
  SystemOptimizationScreenState createState() => SystemOptimizationScreenState();
}

class SystemOptimizationScreenState extends State<SystemOptimizationScreen> {
  /// 绯荤粺浼樺寲鏈嶅姟瀹炰緥
  final SystemOptimizer _systemOptimizer = SystemOptimizer();

  /// 浼樺寲寤鸿鍒楄〃
  List<OptimizationSuggestion>? _optimizationSuggestions;

  /// 瑙嗚鏁堟灉璁剧疆
  VisualEffectsSettings? _visualEffectsSettings;

  /// 绯荤粺淇濇姢璁剧疆
  SystemProtectionSettings? _systemProtectionSettings;

  /// 鍚姩椤瑰垪琛?  List<StartupApp>? _startupItems;

  /// 鏄惁姝ｅ湪鍔犺浇鏁版嵁
  bool _isLoading = false;

  /// 鏄惁姝ｅ湪浼樺寲
  bool _isOptimizing = false;

  /// 浼樺寲缁撴灉
  List<OptimizationResult>? _optimizationResults;

  @override
  void initState() {
    super.initState();
    _loadSystemOptimizationInfo();
  }

  /// 鍔犺浇绯荤粺浼樺寲淇℃伅
  Future<void> _loadSystemOptimizationInfo() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // 骞惰鍔犺浇鍚勭绯荤粺浼樺寲淇℃伅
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
      print('鍔犺浇绯荤粺浼樺寲淇℃伅澶辫触: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// 搴旂敤浼樺寲寤鸿
  Future<void> _applyOptimizationSuggestion(String suggestionId) async {
    setState(() {
      _isOptimizing = true;
    });

    try {
      final result = await _systemOptimizer.applyOptimizationSuggestion(suggestionId);
      setState(() {
        _optimizationResults = [result];
      });
      // 閲嶆柊鍔犺浇浼樺寲寤鸿锛屾洿鏂板簲鐢ㄧ姸鎬?      final suggestions = await _systemOptimizer.getOptimizationSuggestions();
      setState(() {
        _optimizationSuggestions = suggestions;
      });
    } catch (e) {
      print('搴旂敤浼樺寲寤鸿澶辫触: $e');
    } finally {
      setState(() {
        _isOptimizing = false;
      });
    }
  }

  /// 搴旂敤鎵€鏈変紭鍖栧缓璁?  Future<void> _applyAllOptimizationSuggestions() async {
    setState(() {
      _isOptimizing = true;
    });

    try {
      final results = await _systemOptimizer.applyAllOptimizationSuggestions();
      setState(() {
        _optimizationResults = results;
      });
      // 閲嶆柊鍔犺浇浼樺寲寤鸿锛屾洿鏂板簲鐢ㄧ姸鎬?      final suggestions = await _systemOptimizer.getOptimizationSuggestions();
      setState(() {
        _optimizationSuggestions = suggestions;
      });
      // 閲嶆柊鍔犺浇绯荤粺淇℃伅
      await _loadSystemOptimizationInfo();
    } catch (e) {
      print('搴旂敤鎵€鏈変紭鍖栧缓璁け璐? $e');
    } finally {
      setState(() {
        _isOptimizing = false;
      });
    }
  }

  /// 璁剧疆瑙嗚鏁堟灉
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
      print('璁剧疆瑙嗚鏁堟灉澶辫触: $e');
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
        title: const Text('绯荤粺浼樺寲'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadSystemOptimizationInfo,
            tooltip: '鍒锋柊绯荤粺浼樺寲淇℃伅',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 涓€閿紭鍖?            CardWidget(
              title: '涓€閿紭鍖?',
              child: Column(
                children: [
                  const Text(
                    '鐐瑰嚮涓嬫柟鎸夐挳鎵ц绯荤粺涓€閿紭鍖栵紝绯荤粺灏嗚嚜鍔ㄦ墽琛屽悇椤逛紭鍖栨搷浣滐紝鍖呮嫭鍚姩椤逛紭鍖栥€佸唴瀛樻竻鐞嗐€佺郴缁熸竻鐞嗗拰瑙嗚鏁堟灉璋冩暣銆?',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16.0),
                  ElevatedButton.icon(
                    onPressed: _isOptimizing ? null : _applyAllOptimizationSuggestions,
                    icon: const Icon(Icons.auto_fix_high),
                    label: const Text('鎵ц涓€閿紭鍖?'),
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

            // 浼樺寲寤鸿
            CardWidget(
              title: '浼樺寲寤鸿',
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _optimizationSuggestions != null && _optimizationSuggestions!.isNotEmpty
                      ? _buildOptimizationSuggestions()
                      : const Center(child: Text('鏆傛棤浼樺寲寤鸿')),
            ),
            const SizedBox(height: 16.0),

            // 绯荤粺璁剧疆浼樺寲
            CardWidget(
              title: '绯荤粺璁剧疆浼樺寲',
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _buildSystemSettings(),
            ),
          ],
        ),
      ),
    );
  }

  /// 鏋勫缓浼樺寲寤鸿鍒楄〃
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
                      label: Text('褰卞搷绛夌骇: ${suggestion.impactLevel}'),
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
                      '绫诲埆: ${suggestion.category}',
                      style: const TextStyle(fontSize: 14.0, color: Colors.grey),
                    ),
                    ElevatedButton.icon(
                      onPressed: _isOptimizing ? null : () => _applyOptimizationSuggestion(suggestion.id),
                      icon: const Icon(Icons.check),
                      label: const Text('搴旂敤'),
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

  /// 鏋勫缓绯荤粺璁剧疆浼樺寲
  Widget _buildSystemSettings() {
    return Column(
      children: [
        // 瑙嗚鏁堟灉璁剧疆
        ExpansionTile(
          title: const Text('瑙嗚鏁堟灉璁剧疆'),
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('褰撳墠璁剧疆: ${_visualEffectsSettings?.level.toString().split('.').last ?? '鏈煡'}'),
                  const SizedBox(height: 12.0),
                  Wrap(
                    spacing: 12.0,
                    runSpacing: 12.0,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _isOptimizing ? null : () => _setVisualEffects(VisualEffectsLevel.full),
                        icon: const Icon(Icons.palette),
                        label: const Text('瀹屾暣瑙嗚鏁堟灉'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: _isOptimizing ? null : () => _setVisualEffects(VisualEffectsLevel.minimal),
                        icon: const Icon(Icons.speed),
                        label: const Text('鏈€浣虫€ц兘'),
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
        // 鍚姩椤规暟閲?
        ListTile(
          title: const Text('鍚姩椤规暟閲?'),
          subtitle: Text('褰撳墠绯荤粺鍚姩椤? ${_startupItems?.length ?? 0} 涓?'),
          trailing: ElevatedButton.icon(
            onPressed: () {
              // 璺宠浆鍒板惎鍔ㄧ鐞嗛〉闈?
              print('璺宠浆鍒板惎鍔ㄧ鐞嗛〉闈?');
            },
            icon: const Icon(Icons.launch),
            label: const Text('绠＄悊鍚姩椤?'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              textStyle: const TextStyle(fontSize: 12),
            ),
          ),
        ),
        // 绯荤粺淇濇姢鐘舵€?
        ListTile(
          title: const Text('绯荤粺淇濇姢'),
          subtitle: Text('褰撳墠鐘舵€? ${(_systemProtectionSettings?.enabled ?? false) ? '宸插惎鐢? : '宸茬鐢?}'),
          trailing: Chip(
            label: Text((_systemProtectionSettings?.enabled ?? false) ? '宸插惎鐢? : '宸茬鐢?'),
            backgroundColor: (_systemProtectionSettings?.enabled ?? false) ? Colors.green : Colors.red,
            labelStyle: const TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }

  /// 鏋勫缓浼樺寲缁撴灉
  Widget _buildOptimizationResults() {
    return Container(
      margin: const EdgeInsets.only(top: 16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.green.withAlpha(25), // 0.1 alpha
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: Colors.green, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '浼樺寲缁撴灉',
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

