// lib/screens/maintenance_result_screen.dart v1.6.7
import 'package:flutter/material.dart';
import '../modules/maintenance_result.dart';
import '../models/maintenance_result.dart';
import '../widgets/sysmaster_widgets.dart';
import 'maintenance_result/result_summary_card.dart';
import 'maintenance_result/task_results_card.dart';
import 'maintenance_result/result_history_tab.dart';

/// 维护结果页：展示最近一次维护的摘要、任务详情、性能指标，并提供历史记录与报告导出。
///
/// 对应 openspec `maintenance-tasks` 规范与原型屏幕 `screen-maintenance`。
/// 具体卡片与列表实现拆分至 `maintenance_result/` 子模块，本文件只负责状态编排。
class MaintenanceResultScreen extends StatefulWidget {
  final String? resultId;
  const MaintenanceResultScreen({super.key, this.resultId});

  @override
  State<MaintenanceResultScreen> createState() =>
      _MaintenanceResultScreenState();
}

class _MaintenanceResultScreenState extends State<MaintenanceResultScreen>
    with SingleTickerProviderStateMixin {
  final MaintenanceResultManager _resultManager = MaintenanceResultManager();

  late final TabController _tabController;
  MaintenanceResult? _result;
  List<MaintenanceResult> _historyResults = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadResults();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadResults() async {
    setState(() => _isLoading = true);
    try {
      await _resultManager.initialize();
      final history = await _resultManager.getHistoryResults(limit: 20);

      MaintenanceResult? currentResult;
      if (widget.resultId != null) {
        for (final result in history) {
          if (result.id == widget.resultId) {
            currentResult = result;
            break;
          }
        }
      }
      currentResult ??=
          history.isNotEmpty ? await _resultManager.getLatestResult() : null;

      if (!mounted) return;
      setState(() {
        _result = currentResult;
        _historyResults = history;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showError('加载结果失败: $e');
    }
  }

  void _showError(String message) {
    SysToast.show(context, message, type: SysToastType.error);
  }

  void _showSuccess(String message) {
    SysToast.show(context, message, type: SysToastType.success);
  }

  Future<void> _exportReport(ReportFormat format) async {
    final result = _result;
    if (result == null) return;

    try {
      final file = await _resultManager.exportReport(result, format);
      if (!mounted) return;
      _showSuccess('报告已导出至: ${file.path}');
    } catch (e) {
      if (!mounted) return;
      _showError('导出失败: $e');
    }
  }

  Future<void> _deleteResult(String resultId) async {
    final confirmed = await _showConfirmDialog('确认删除', '确定要删除该结果吗？');
    if (confirmed != true) return;

    try {
      await _resultManager.deleteResult(resultId);
      if (!mounted) return;
      _showSuccess('结果已删除');
      await _loadResults();
    } catch (e) {
      if (!mounted) return;
      _showError('删除失败: $e');
    }
  }

  Future<bool?> _showConfirmDialog(String title, String content) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const Key('dialog-confirm-delete-result'),
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  void _viewResult(MaintenanceResult result) {
    setState(() => _result = result);
    _tabController.animateTo(0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('screen-maintenance-result'),
      appBar: AppBar(
        title: const Text('维护结果'),
        actions: [
          IconButton(
            key: const Key('btn-refresh-results'),
            icon: const Icon(Icons.refresh),
            tooltip: '刷新',
            onPressed: _isLoading ? null : _loadResults,
          ),
          if (_result != null)
            PopupMenuButton<ReportFormat>(
              key: const Key('menu-export-report'),
              onSelected: _exportReport,
              itemBuilder: (context) => const [
                PopupMenuItem(
                    value: ReportFormat.json, child: Text('导出为 JSON')),
                PopupMenuItem(
                    value: ReportFormat.csv, child: Text('导出为 CSV')),
                PopupMenuItem(
                    value: ReportFormat.pdf, child: Text('导出为 PDF')),
              ],
              icon: const Icon(Icons.save_alt),
              tooltip: '导出报告',
            ),
        ],
        bottom: TabBar(
          key: const Key('tabs-maintenance-result'),
          controller: _tabController,
          tabs: const [
            Tab(text: '当前结果'),
            Tab(text: '历史记录'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: SysSkeleton())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildCurrentResultTab(),
                ResultHistoryTab(
                  historyResults: _historyResults,
                  onView: _viewResult,
                  onDelete: _deleteResult,
                ),
              ],
            ),
    );
  }

  Widget _buildCurrentResultTab() {
    final result = _result;
    if (result == null) {
      return const Center(
        key: Key('empty-maintenance-result'),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('暂无维护结果',
                style: TextStyle(color: Colors.grey, fontSize: 16)),
            Text('请先执行维护任务', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      key: const Key('scroll-current-result'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ResultSummaryCard(result: result),
          const SizedBox(height: 16),
          TaskResultsCard(taskResults: result.taskResults),
          if (result.performanceMetrics.isNotEmpty) ...[
            const SizedBox(height: 16),
            PerformanceMetricsCard(
                performanceMetrics: result.performanceMetrics),
          ],
        ],
      ),
    );
  }
}
