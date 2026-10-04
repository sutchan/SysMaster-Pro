import 'package:flutter/material.dart';
import '../models/system_models.dart';
import '../theme/app_theme.dart';
import '../widgets/fluent_widgets.dart';

class OptimizerScreen extends StatefulWidget {
  final List<OptimizationItem> items;
  final Function(String id, bool applied) onToggle;
  final VoidCallback onTrimMemory;

  const OptimizerScreen({
    super.key,
    required this.items,
    required this.onToggle,
    required this.onTrimMemory,
  });

  @override
  State<OptimizerScreen> createState() => _OptimizerScreenState();
}

class _OptimizerScreenState extends State<OptimizerScreen> {
  String _selectedCategory = '全部';
  bool _isOptimizing = false;

  final categories = ['全部', '内存与响应', '网络吞吐', '视觉与动效', '系统服务'];

  int get appliedCount => widget.items.where((i) => i.isApplied).length;

  void _applyAllRecommended() async {
    setState(() => _isOptimizing = true);
    await Future.delayed(const Duration(milliseconds: 600));
    for (var item in widget.items) {
      if (item.recommended && !item.isApplied) {
        widget.onToggle(item.id, true);
      }
    }
    if (!mounted) return;
    setState(() => _isOptimizing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('已一键应用所有推荐系统优化方案！')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final filtered = widget.items.where((item) {
      if (_selectedCategory == '全部') return true;
      return item.category == _selectedCategory;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 顶部优化状态卡片
          GlassCard(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.tune, size: 32, color: AppTheme.primaryLight),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Windows 核心性能深度优化引擎',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 8),
                          StatusBadge(
                            text: '已激活 $appliedCount/${widget.items.length} 项优化',
                            color: appliedCount > 5 ? AppTheme.successGreen : AppTheme.warningAmber,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '微调系统内核调度、网络 TCP 拥塞控制、内存分页策略以及非必要服务，释放硬件最大潜力。',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  children: [
                    ElevatedButton.icon(
                      onPressed: _isOptimizing ? null : _applyAllRecommended,
                      icon: const Icon(Icons.auto_fix_high, size: 16),
                      label: const Text('一键应用推荐'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: widget.onTrimMemory,
                      icon: const Icon(Icons.cleaning_services, size: 16),
                      label: const Text('立即整理内存'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // 分类过滤
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: categories.map((cat) {
                final isSelected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cat, style: TextStyle(fontSize: 13, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                    selected: isSelected,
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                    selectedColor: AppTheme.primaryBlue.withOpacity(0.2),
                    backgroundColor: Colors.transparent,
                    side: BorderSide(color: isSelected ? AppTheme.primaryBlue : AppTheme.darkBorder),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),

          // 优化项列表
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filtered.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = filtered[index];
              return GlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: item.isApplied ? AppTheme.successGreen.withOpacity(0.15) : (isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.04)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        item.isApplied ? Icons.check_circle : Icons.radio_button_unchecked,
                        size: 20,
                        color: item.isApplied ? AppTheme.successGreen : (isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(item.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                              const SizedBox(width: 8),
                              StatusBadge(text: item.category, color: AppTheme.primaryLight),
                              if (item.recommended) ...[
                                const SizedBox(width: 6),
                                const StatusBadge(text: '推荐', color: AppTheme.warningAmber),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.description,
                            style: TextStyle(fontSize: 12, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '预期收益: ${item.gain}',
                            style: const TextStyle(fontSize: 11, color: AppTheme.successGreen, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: item.isApplied,
                      activeColor: AppTheme.primaryBlue,
                      onChanged: (val) {
                        widget.onToggle(item.id, val);
                        setState(() {});
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
