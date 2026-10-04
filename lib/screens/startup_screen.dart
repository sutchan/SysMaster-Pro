import 'package:flutter/material.dart';
import '../models/system_models.dart';
import '../theme/app_theme.dart';
import '../widgets/fluent_widgets.dart';

class StartupScreen extends StatefulWidget {
  final List<StartupItem> items;
  final Function(String id, bool enabled) onToggle;

  const StartupScreen({
    super.key,
    required this.items,
    required this.onToggle,
  });

  @override
  State<StartupScreen> createState() => _StartupScreenState();
}

class _StartupScreenState extends State<StartupScreen> {
  String _filter = 'all'; // 'all', 'enabled', 'disabled'

  double get estimatedBootTimeSavings {
    return widget.items
        .where((item) => !item.isEnabled)
        .fold(0.0, (sum, item) => sum + item.bootDelaySeconds);
  }

  int get enabledCount => widget.items.where((i) => i.isEnabled).length;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final filtered = widget.items.where((item) {
      if (_filter == 'enabled') return item.isEnabled;
      if (_filter == 'disabled') return !item.isEnabled;
      return true;
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 顶部汇总横幅
          GlassCard(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.accentIndigo.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.rocket_launch, size: 28, color: AppTheme.accentIndigo),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            '开机自启动应用程序管理',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 8),
                          StatusBadge(
                            text: '已优化开机延迟 ${estimatedBootTimeSavings.toStringAsFixed(1)} 秒',
                            color: AppTheme.successGreen,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '当前共有 ${widget.items.length} 个自启项，其中 $enabledCount 个随 Windows 启动运行。禁用非必要启动项可显著缩短开机时间并降低系统后台资源占用。',
                        style: TextStyle(fontSize: 12, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    for (var item in widget.items) {
                      if (item.impact == '高' && item.isEnabled) {
                        widget.onToggle(item.id, false);
                      }
                    }
                    setState(() {});
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('已一键禁用所有高负载自启动项！')),
                    );
                  },
                  icon: const Icon(Icons.speed, size: 16),
                  label: const Text('一键智能加速'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 筛选器
          Row(
            children: [
              _buildFilterChip('全部 (${widget.items.length})', 'all'),
              const SizedBox(width: 8),
              _buildFilterChip('已启用 ($enabledCount)', 'enabled'),
              const SizedBox(width: 8),
              _buildFilterChip('已禁用 (${widget.items.length - enabledCount})', 'disabled'),
            ],
          ),
          const SizedBox(height: 12),

          // 启动项列表
          Expanded(
            child: ListView.separated(
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = filtered[index];
                return GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.03),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.apps, size: 20, color: AppTheme.primaryLight),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  item.name,
                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(width: 8),
                                _buildImpactBadge(item.impact),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '发布者: ${item.publisher}  ·  路径: ${item.path}',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '+${item.bootDelaySeconds.toStringAsFixed(1)}s 启动耗时',
                            style: TextStyle(
                              fontSize: 12,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w600,
                              color: item.impact == '高' ? AppTheme.dangerRose : (item.impact == '中' ? AppTheme.warningAmber : AppTheme.successGreen),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Switch(
                            value: item.isEnabled,
                            activeColor: AppTheme.primaryBlue,
                            onChanged: (val) {
                              widget.onToggle(item.id, val);
                              setState(() {});
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _filter == value;
    return ChoiceChip(
      label: Text(label, style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      selected: isSelected,
      onSelected: (_) => setState(() => _filter = value),
      selectedColor: AppTheme.primaryBlue.withOpacity(0.2),
      backgroundColor: Colors.transparent,
      side: BorderSide(color: isSelected ? AppTheme.primaryBlue : AppTheme.darkBorder),
    );
  }

  Widget _buildImpactBadge(String impact) {
    Color color;
    if (impact == '高') {
      color = AppTheme.dangerRose;
    } else if (impact == '中') {
      color = AppTheme.warningAmber;
    } else {
      color = AppTheme.successGreen;
    }
    return StatusBadge(text: '$impact 影响', color: color);
  }
}
