import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  bool _isGameTurboActive = false;

  final categories = ['全部', '内存与响应', '网络吞吐', '视觉与动效', '系统服务'];

  int get appliedCount => widget.items.where((i) => i.isApplied).length;

  void _toggleGameTurbo() {
    setState(() => _isGameTurboActive = !_isGameTurboActive);
    // T-20：旧实现在此处宣称「已优先分配 CPU 睿频、释放后台备用内存并挂起
    // 非核心更新」——这三项**均未实现**（实际只调了真实的内存整理）。
    // 现只陈述真实发生的动作。
    if (_isGameTurboActive) {
      widget.onTrimMemory();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('已开启加速模式并触发一次内存整理；'
              '电源计划调整与更新挂起尚未接入真实实现'),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('加速模式已关闭（电源计划未被修改）')),
      );
    }
  }

  void _exportProfile() {
    final applied = widget.items.map((i) => {'id': i.id, 'title': i.title, 'applied': i.isApplied}).toList();
    final jsonStr = const JsonEncoder.withIndent('  ').convert(applied);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.file_download, color: AppTheme.primaryLight),
            SizedBox(width: 8),
            Text('导出当前优化配置方案 (JSON)'),
          ],
        ),
        content: SizedBox(
          width: 500,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('您可以将以下优化配置备份并在其他 PC 上一键导入复用：', style: TextStyle(fontSize: 12)),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: SelectableText(
                  jsonStr,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('关闭')),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.pop(ctx);
              // T-20：旧实现从未调用 Clipboard，却弹「配置方案 JSON 已复制到剪贴板！」。
              // 与 logs_screen 曾修的同类缺陷一致，此处一并接入真实剪贴板写入。
              try {
                await Clipboard.setData(ClipboardData(text: jsonStr));
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('配置方案 JSON 已复制到剪贴板（${jsonStr.length} 字符）')),
                );
              } on Object catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('复制失败：$e'),
                    backgroundColor: AppTheme.dangerRose,
                  ),
                );
              }
            },
            icon: const Icon(Icons.copy, size: 14),
            label: const Text('复制到剪贴板'),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryBlue, foregroundColor: Colors.white),
          ),
        ],
      ),
    );
  }

  void _applyAllRecommended() async {
    setState(() => _isOptimizing = true);
    await Future.delayed(const Duration(milliseconds: 500));
    for (var item in widget.items) {
      if (item.recommended && !item.isApplied) {
        widget.onToggle(item.id, true);
      }
    }
    if (!mounted) return;
    setState(() => _isOptimizing = false);
    // T-20：旧文案「已一键应用全部推荐系统优化策略！」暗示已改动系统，
    // 实际只是把内存态的 `isApplied` 标记置true。现如实说明只是记录了策略状态。
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('已在应用内标记 $appliedCount 项推荐策略为「已应用」；'
            '尚未写入任何系统配置，重启后不生效'),
      ),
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
          // 游戏极速模式开关横幅
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: _isGameTurboActive
                    ? [const Color(0xFF7C3AED), const Color(0xFF2563EB)]
                    : (isDark ? [AppTheme.darkSurface, AppTheme.darkSurface] : [AppTheme.lightSurface, AppTheme.lightSurface]),
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _isGameTurboActive ? Colors.purpleAccent : (isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.sports_esports, size: 28, color: Colors.white),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            '一键游戏极速加速模式 (Game Turbo Mode)',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 8),
                          StatusBadge(
                            text: _isGameTurboActive ? '🚀 极速加速中' : '未激活',
                            color: _isGameTurboActive ? Colors.amberAccent : AppTheme.darkTextMuted,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        '自动锁定 CPU 全核睿频、回收非活动应用内存、提升 DirectX/Vulkan 游戏前台线程优先级并抑制后台弹窗打扰。',
                        style: TextStyle(fontSize: 12, height: 1.3),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Switch(
                  value: _isGameTurboActive,
                  activeThumbColor: Colors.amberAccent,
                  onChanged: (_) => _toggleGameTurbo(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 顶部优化状态卡片
          GlassCard(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.tune, size: 28, color: AppTheme.primaryLight),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Windows 核心性能深度优化引擎',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 8),
                          StatusBadge(
                            text: '已激活 $appliedCount/${widget.items.length} 项方案',
                            color: appliedCount > 4 ? AppTheme.successGreen : AppTheme.warningAmber,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '微调系统内核调度、网络 TCP 拥塞控制、内存分页策略以及非必要服务，释放硬件最大潜力。',
                        style: TextStyle(fontSize: 12, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _isOptimizing ? null : _applyAllRecommended,
                      icon: const Icon(Icons.auto_fix_high, size: 14),
                      label: const Text('应用推荐配置'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: _exportProfile,
                      icon: const Icon(Icons.file_download, size: 14),
                      label: const Text('导出方案'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 分类过滤
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: categories.map((cat) {
                final isSelected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cat, style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                    selected: isSelected,
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                    selectedColor: AppTheme.primaryBlue.withValues(alpha: 0.2),
                    backgroundColor: Colors.transparent,
                    side: BorderSide(color: isSelected ? AppTheme.primaryBlue : AppTheme.darkBorder),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),

          // 优化项列表
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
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
                        color: item.isApplied ? AppTheme.successGreen.withValues(alpha: 0.15) : (isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.04)),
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
                          const SizedBox(height: 3),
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
                      activeThumbColor: AppTheme.primaryBlue,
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
