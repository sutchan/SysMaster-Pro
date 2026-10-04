import 'package:flutter/material.dart';
import '../models/system_models.dart';
import '../theme/app_theme.dart';
import '../widgets/fluent_widgets.dart';

class CleanerScreen extends StatefulWidget {
  final List<CleanCategory> categories;
  final Function(List<String> selectedIds) onClean;

  const CleanerScreen({
    super.key,
    required this.categories,
    required this.onClean,
  });

  @override
  State<CleanerScreen> createState() => _CleanerScreenState();
}

class _CleanerScreenState extends State<CleanerScreen> {
  bool _isScanning = false;
  bool _isCleaning = false;
  double _progress = 0.0;
  String _statusMessage = '就绪，点击扫描分析系统可清理文件';

  double get totalSelectedMB {
    return widget.categories
        .where((c) => c.isSelected && !c.isCleaned)
        .fold(0.0, (sum, c) => sum + c.sizeMB);
  }

  void _startScan() async {
    setState(() {
      _isScanning = true;
      _progress = 0.0;
      _statusMessage = '正在深度扫描 C 盘系统临时文件与缓存...';
    });

    for (int i = 1; i <= 10; i++) {
      await Future.delayed(const Duration(milliseconds: 100));
      if (!mounted) return;
      setState(() {
        _progress = i / 10.0;
        if (i == 3) _statusMessage = '扫描用户应用缓存 (AppData/Local/Temp)...';
        if (i == 6) _statusMessage = '扫描浏览器下载与渲染缓存...';
        if (i == 8) _statusMessage = '扫描 Windows Update 备份残留...';
        if (i == 10) _statusMessage = '扫描完成，发现可清理垃圾文件。';
      });
    }

    setState(() {
      _isScanning = false;
    });
  }

  void _startClean() async {
    final selected = widget.categories.where((c) => c.isSelected && !c.isCleaned).toList();
    if (selected.isEmpty) return;

    setState(() {
      _isCleaning = true;
      _progress = 0.0;
      _statusMessage = '正在安全清理选中项目...';
    });

    for (int i = 1; i <= 10; i++) {
      await Future.delayed(const Duration(milliseconds: 120));
      if (!mounted) return;
      setState(() {
        _progress = i / 10.0;
        _statusMessage = '正在清理：${selected[(i % selected.length)].title}...';
      });
    }

    final ids = selected.map((c) => c.id).toList();
    widget.onClean(ids);

    setState(() {
      _isCleaning = false;
      _statusMessage = '清理完成！已成功释放空间。';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 顶部清理概览横幅
          GlassCard(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.accentCyan.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.cleaning_services, size: 32, color: AppTheme.accentCyan),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'C 盘空间瘦身 & 深度垃圾清理',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 8),
                          StatusBadge(
                            text: totalSelectedMB > 0 ? '待清理 ${(totalSelectedMB / 1024).toStringAsFixed(2)} GB' : '全部已清理',
                            color: totalSelectedMB > 0 ? AppTheme.accentCyan : AppTheme.successGreen,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _statusMessage,
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
                        ),
                      ),
                      if (_isScanning || _isCleaning) ...[
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: _progress,
                            backgroundColor: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.06),
                            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accentCyan),
                            minHeight: 6,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  children: [
                    ElevatedButton.icon(
                      onPressed: (_isScanning || _isCleaning) ? null : _startScan,
                      icon: const Icon(Icons.search, size: 16),
                      label: const Text('重新扫描'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                        foregroundColor: isDark ? Colors.white : Colors.black87,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      onPressed: (_isScanning || _isCleaning || totalSelectedMB <= 0) ? null : _startClean,
                      icon: const Icon(Icons.delete_sweep, size: 16),
                      label: const Text('一键立即清理'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryBlue,
                        foregroundColor: Colors.white,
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

          // 清理分类列表
          const Text(
            '扫描清理项目列表',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.categories.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final cat = widget.categories[index];
              return GlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Checkbox(
                      value: cat.isSelected,
                      activeColor: AppTheme.primaryBlue,
                      onChanged: cat.isCleaned
                          ? null
                          : (val) {
                              setState(() {
                                cat.isSelected = val ?? false;
                              });
                            },
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryBlue.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(cat.icon, size: 18, color: AppTheme.primaryLight),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                cat.title,
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(width: 8),
                              if (cat.isCleaned)
                                const StatusBadge(text: '已清理', color: AppTheme.successGreen)
                              else
                                Text(
                                  '${cat.fileCount} 个文件',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            cat.description,
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      cat.isCleaned
                          ? '0.0 MB'
                          : (cat.sizeMB >= 1024
                              ? '${(cat.sizeMB / 1024).toStringAsFixed(2)} GB'
                              : '${cat.sizeMB.toStringAsFixed(0)} MB'),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace',
                        color: cat.isCleaned ? AppTheme.successGreen : null,
                      ),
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
