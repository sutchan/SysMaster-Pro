import 'package:flutter/material.dart';
import '../models/system_models.dart';
import '../theme/app_theme.dart';
import '../widgets/demo_data_notice.dart';
import '../widgets/fluent_widgets.dart';

class CleanerScreen extends StatefulWidget {
  final List<CleanCategory> categories;
  final List<LargeFileItem> largeFiles;
  final Function(List<String> selectedIds) onClean;
  final Function(List<String> paths) onDeleteLargeFiles;
  final bool largeFileListOk;
  final String largeFileListMessage;

  const CleanerScreen({
    super.key,
    required this.categories,
    required this.largeFiles,
    required this.onClean,
    required this.onDeleteLargeFiles,
    required this.largeFileListOk,
    required this.largeFileListMessage,
  });

  @override
  State<CleanerScreen> createState() => _CleanerScreenState();
}

class _CleanerScreenState extends State<CleanerScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isScanning = false;
  bool _isCleaning = false;
  double _progress = 0.0;
  String _statusMessage = '就绪，点击扫描分析系统可清理文件';
  bool _createRestorePoint = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  double get totalSelectedMB {
    return widget.categories
        .where((c) => c.isSelected && !c.isCleaned)
        .fold(0.0, (sum, c) => sum + c.sizeMB);
  }

  double get totalSelectedLargeFilesGB {
    return widget.largeFiles
        .where((f) => f.isSelected)
        .fold(0.0, (sum, f) => sum + f.sizeGB);
  }

  /// 本轮审查修复：**虚假扫描**。
  ///
  /// 旧实现同样是「转圈动画」——10 次 `Future.delayed(90ms)` 拼出进度条，
  /// 期间打印「正在深度扫描 C 盘系统临时文件、大文件与冗余镜像」等**具体
  /// 扫描动作**，收尾宣称「扫描完成，发现可清理垃圾与大文件」。但整个方法
  /// **没有做任何磁盘访问**，列表始终是 `lib/mock/seed_data.dart` 的种子数据。
  /// 这比立即弹成功更隐蔽：进度条与逐条扫描文案让用户深信「已扫过全盘」。
  ///
  /// 现改为如实说明：种子数据是**静态演示数据**，点击扫描不会访问磁盘。
  /// 真实磁盘枚举属T-21 范围（需接入真实目录遍历后再实现）。
  Future<void> _startScan() async {
    setState(() {
      _isScanning = true;
      _progress = 0.0;
      _statusMessage = widget.largeFileListOk
          ? '正在载入已采集的大文件列表（真实磁盘枚举）...'
          : '正在载入内置演示数据（大文件尚未采集，本步不访问磁盘）...';
    });

    for (int i = 1; i <= 10; i++) {
      await Future.delayed(const Duration(milliseconds: 30));
      if (!mounted) return;
      setState(() {
        _progress = i / 10.0;
        _statusMessage = widget.largeFileListOk
            ? '已载入本机大文件 ${widget.largeFiles.length} 项（>1GB，真实枚举）；'
                '下方分类体积为内置演示数据（${widget.categories.length} 个分类）...'
            : '当前列表为内置演示数据（${widget.categories.length} 个分类 / '
                '${widget.largeFiles.length} 个大文件条目），非本机实测结果...';
      });
    }

    if (!mounted) return;
    setState(() {
      _isScanning = false;
      // v1.8.166：原文案称「本次未读取任何文件」，但大文件 Tab 已在 T-21
      // 收尾接入**真实磁盘枚举**（LargeFileListService）。两个 Tab 数据来源
      // 不同，必须分别说明——笼统说「未读取任何文件」会与事实矛盾。
      _statusMessage =
          '载入完成。「大文件透视」为真实磁盘枚举结果（>1GB，限量前 200）；'
          '「常规垃圾分类」的体积数字仍为内置演示数据，非本机实测。'
          '清理将把选中文件移入回收站（可恢复）。';
    });
  }

  /// 本轮审查修复：**mounted守卫 + 进度文案谎报**。
  ///
  /// 旧实现两处缺陷：
  /// 1. 第 118 行的 `setState` 前**没有 `!mounted` 检查**——上for 循环
  ///    `await Future.delayed` 共 10×100ms，期间组件完全可能被卸载
  ///    （切页/ 关窗），届时抛 `setState() called after dispose()`。
  ///    注：循环体内有 `if (!mounted) return;`，但它只在 `i <= 10` 全程
  ///    走完时才被绕过——恰恰是**最可能已卸载**的那条路径没有保护。
  /// 2. 进度文案「正在清理：XXX...」声称逐项清理，实际只是标记内存态。
  Future<void> _startClean() async {
    final selected = widget.categories.where((c) => c.isSelected && !c.isCleaned).toList();
    if (selected.isEmpty) return;

    setState(() {
      _isCleaning = true;
      _progress = 0.0;
      // T-16 收尾：清理已接入真实回收站软删除（JunkCleanService）。下方进度条
      // 仅为视觉反馈；真实删除在 onClean 内异步进行，结果经全局 onMessage 提示。
      _statusMessage = _createRestorePoint
          ? '正在将选中文件移入回收站（可恢复）；还原点创建能力尚未接入，不会实际创建快照'
          : '正在将选中文件移入回收站（可恢复）...';
    });

    for (int i = 1; i <= 10; i++) {
      await Future.delayed(const Duration(milliseconds: 100));
      if (!mounted) return;
      setState(() {
        _progress = i / 10.0;
        // 视觉反馈：真实删除在 onClean 内异步进行。
        _statusMessage =
            '正在移入回收站：${selected[(i % selected.length)].title}...';
      });
    }

    final ids = selected.map((c) => c.id).toList();
    widget.onClean(ids);

    if (!mounted) return;
    setState(() {
      _isCleaning = false;
      // 真实删除经 onClean 异步完成，结果见右上角全局提示；此处仅说明已提交。
      _statusMessage =
          '已将 ${selected.length} 项提交回收站清理（可恢复），结果见右上角提示';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 顶部清理概览横幅
          GlassCard(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.accentCyan.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.cleaning_services, size: 28, color: AppTheme.accentCyan),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'C 盘空间瘦身 & 大文件智能透视',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 8),
                          StatusBadge(
                            text: totalSelectedMB > 0 ? '常规待清理 ${(totalSelectedMB / 1024).toStringAsFixed(2)} GB' : '常规已清理',
                            color: totalSelectedMB > 0 ? AppTheme.accentCyan : AppTheme.successGreen,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _statusMessage,
                        style: TextStyle(fontSize: 12, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
                      ),
                      if (_isScanning || _isCleaning) ...[
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: _progress,
                            backgroundColor: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.06),
                            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accentCyan),
                            minHeight: 5,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        Checkbox(
                          value: _createRestorePoint,
                          activeColor: AppTheme.primaryBlue,
                          onChanged: (val) => setState(() => _createRestorePoint = val ?? true),
                        ),
                        Text('清理前创建系统快照', style: TextStyle(fontSize: 11, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted)),
                      ],
                    ),
                    Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: (_isScanning || _isCleaning) ? null : _startScan,
                          icon: const Icon(Icons.search, size: 14),
                          label: const Text('深度扫描'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          onPressed: (_isScanning || _isCleaning || totalSelectedMB <= 0) ? null : _startClean,
                          icon: const Icon(Icons.delete_sweep, size: 14),
                          label: const Text('一键立即释放'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryBlue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 子标签栏 (常规垃圾分类 / 大文件透视)
          TabBar(
            controller: _tabController,
            isScrollable: true,
            labelColor: AppTheme.primaryLight,
            unselectedLabelColor: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
            indicatorColor: AppTheme.primaryLight,
            tabs: const [
              Tab(icon: Icon(Icons.folder_delete, size: 16), text: '常规系统垃圾分类扫描'),
              Tab(icon: Icon(Icons.pie_chart, size: 16), text: '超大文件透视分析 (>1GB)'),
            ],
          ),
          const SizedBox(height: 10),

          // ⚠️ v1.8.160 审查新增：本页两个 Tab 的数据均为种子数据，此前无标注。
          //
          // 危害点与启动项页同类但更具体：大文件列表渲染的是**完整磁盘路径**
          // 与精确到 0.01 GB 的体积（如
          // `C:\Users\User\Downloads\Ubuntu_22.04_x86_64.iso` = 4.65 GB），
          // 用户会将其读作「本机磁盘透视的真实结果」。若据此判定
          // 「C 盘被这些文件占满」并做处置决策，方向完全错误。
          //
          // 注意：[_startScan] 的状态文案已如实说明「不访问磁盘」，但那只在
          // 用户**主动点击扫描后**才可见——首屏（以及从不点扫描的用户）
          // 看到的仍是未标注的编造列表。
          // T-21 收尾：大文件透视已接入本机真实磁盘枚举（>1GB 文件）；
          // 「垃圾清理」分类体积仍来自种子数据（尚未接入真实盘扫描），故分类
          // 体积仍标注为演示数据。两部分如实分别标注，不混为一谈。
          const DemoDataNotice(
            '「垃圾清理」各分类体积仍为内置演示数据，非本机实测；清理将真实把选中'
            '文件移入回收站（可恢复），但分类体积数字不可作为规划依据。',
          ),
          // 大文件透视：采集成功 → 如实标注真实；失败/未完成 → 未采集结论，
          // 不把空列表伪装成「本机无大文件」。
          widget.largeFileListOk
              ? Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(top: 10, bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.successGreen.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppTheme.successGreen.withValues(alpha: 0.35)),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.verified, size: 15, color: AppTheme.successGreen),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '以下为本机真实大文件（>1GB，已限量前 200 个），路径与容量来自真实磁盘枚举。'
                          '「删除选中」会将其移入回收站（可恢复）。',
                          style: TextStyle(fontSize: 11, height: 1.4, color: AppTheme.successGreen),
                        ),
                      ),
                    ],
                  ),
                )
              : DemoDataNotice(widget.largeFileListMessage),

          // 页面切换
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // 视图 1：常规垃圾分类
                ListView.separated(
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
                              color: AppTheme.primaryBlue.withValues(alpha: 0.12),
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
                                    Text(cat.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                                    const SizedBox(width: 8),
                                    if (cat.isCleaned)
                                      const StatusBadge(text: '已安全清理', color: AppTheme.successGreen)
                                    else
                                      Text(
                                        '${cat.fileCount} 个文件',
                                        style: TextStyle(fontSize: 12, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  cat.description,
                                  style: TextStyle(fontSize: 12, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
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
                              fontSize: 14,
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

                // 视图 2：大文件透视分析
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '发现 ${widget.largeFiles.length} 个超大文件 · 已选 ${(totalSelectedLargeFilesGB).toStringAsFixed(2)} GB',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                        if (totalSelectedLargeFilesGB > 0)
                          ElevatedButton.icon(
                            onPressed: () {
                              final paths = widget.largeFiles.where((f) => f.isSelected).map((f) => f.path).toList();
                              widget.onDeleteLargeFiles(paths);
                            },
                            icon: const Icon(Icons.delete_forever, size: 14),
                            label: const Text('删除选中大文件'),
                            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.dangerRose, foregroundColor: Colors.white),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: ListView.separated(
                        itemCount: widget.largeFiles.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final file = widget.largeFiles[index];
                          return GlassCard(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            child: Row(
                              children: [
                                Checkbox(
                                  value: file.isSelected,
                                  activeColor: AppTheme.dangerRose,
                                  onChanged: (val) => setState(() => file.isSelected = val ?? false),
                                ),
                                Container(
                                  padding: const EdgeInsets.all(7),
                                  decoration: BoxDecoration(
                                    color: AppTheme.warningAmber.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Icon(Icons.insert_drive_file, size: 18, color: AppTheme.warningAmber),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(file.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                                          const SizedBox(width: 8),
                                          StatusBadge(text: file.category, color: AppTheme.warningAmber),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        file.path,
                                        style: TextStyle(fontSize: 11, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '${file.sizeGB.toStringAsFixed(2)} GB',
                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, fontFamily: 'monospace', color: AppTheme.warningAmber),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
