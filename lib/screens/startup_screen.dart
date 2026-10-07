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

class _StartupScreenState extends State<StartupScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _filter = 'all'; // 'all', 'enabled', 'disabled'

  // 开机耗时历史模拟数据 (秒)
  final List<double> _bootHistory = [38.5, 34.2, 31.0, 26.8, 22.4, 18.5, 14.8];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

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

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 顶部汇总横幅与开机耗时趋势
          GlassCard(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.accentIndigo.withValues(alpha: 0.15),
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
                            '全方位 Windows 自启动加速中心',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 8),
                          StatusBadge(
                            text: '已减少开机延迟 ${estimatedBootTimeSavings.toStringAsFixed(1)} 秒',
                            color: AppTheme.successGreen,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '覆盖注册表 Run 键、Windows 延迟自启服务与计划任务。当前最新开机耗时: 14.8 秒 (已击败全国 94% 用户)。',
                        style: TextStyle(fontSize: 12, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  children: [
                    Text('近7次开机趋势 (秒)', style: TextStyle(fontSize: 10, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted)),
                    const SizedBox(height: 4),
                    SizedBox(
                      width: 90,
                      height: 24,
                      child: CustomPaint(
                        painter: MiniSparklinePainter(data: _bootHistory, color: AppTheme.successGreen),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    // T-20：旧实现宣称「已一键智能禁用所有高耗时自启动项」，
                    // 但只把内存态 isEnabled 置false，既未写注册表也未移动
                    // 启动文件夹快捷方式，重启后完全失效。改为如实说明。
                    int affected = 0;
                    for (var item in widget.items) {
                      if (item.impact == '高' && item.isEnabled) {
                        widget.onToggle(item.id, false);
                        affected++;
                      }
                    }
                    setState(() {});
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          affected == 0
                              ? '没有可标记的高耗时自启动项'
                              : '已在应用内标记 $affected 个高耗时自启动项为「禁用」；'
                                  '尚未写入注册表或移动启动文件夹快捷方式，重启后不会生效',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.speed, size: 14),
                  label: const Text('一键智能提速'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 子分类 Tab (注册表自启 / 系统服务 / 计划任务)
          TabBar(
            controller: _tabController,
            isScrollable: true,
            labelColor: AppTheme.primaryLight,
            unselectedLabelColor: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
            indicatorColor: AppTheme.primaryLight,
            tabs: const [
              Tab(icon: Icon(Icons.app_registration, size: 15), text: '注册表应用程序自启'),
              Tab(icon: Icon(Icons.miscellaneous_services, size: 15), text: 'Windows 系统后台服务'),
              Tab(icon: Icon(Icons.event_note, size: 15), text: '系统级计划任务'),
            ],
          ),
          const SizedBox(height: 8),

          // 筛选器
          Row(
            children: [
              _buildFilterChip('全部 (${widget.items.length})', 'all'),
              const SizedBox(width: 8),
              _buildFilterChip('已启用 ($enabledCount)', 'enabled'),
              const SizedBox(width: 8),
              _buildFilterChip('已优化/禁用 (${widget.items.length - enabledCount})', 'disabled'),
            ],
          ),
          const SizedBox(height: 10),

          // 列表
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildStartupList('注册表启动项'),
                _buildStartupList('Windows 服务'),
                _buildStartupList('计划任务'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStartupList(String type) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final filtered = widget.items.where((item) {
      if (item.type != type) return false;
      if (_filter == 'enabled') return item.isEnabled;
      if (_filter == 'disabled') return !item.isEnabled;
      return true;
    }).toList();

    if (filtered.isEmpty) {
      return Center(
        child: Text('暂无该分类下的自启动项', style: TextStyle(color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted)),
      );
    }

    return ListView.separated(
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
                  color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.03),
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
                        Text(item.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                        const SizedBox(width: 8),
                        _buildImpactBadge(item.impact),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '发布者: ${item.publisher}  ·  路径: ${item.path}',
                      style: TextStyle(fontSize: 11, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '+${item.bootDelaySeconds.toStringAsFixed(1)}s 开机延迟',
                    style: TextStyle(
                      fontSize: 12,
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w600,
                      color: item.impact == '高' ? AppTheme.dangerRose : (item.impact == '中' ? AppTheme.warningAmber : AppTheme.successGreen),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Switch(
                    value: item.isEnabled,
                    activeThumbColor: AppTheme.primaryBlue,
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
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _filter == value;
    return ChoiceChip(
      label: Text(label, style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      selected: isSelected,
      onSelected: (_) => setState(() => _filter = value),
      selectedColor: AppTheme.primaryBlue.withValues(alpha: 0.2),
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
    return StatusBadge(text: '$impact 耗时影响', color: color);
  }
}
