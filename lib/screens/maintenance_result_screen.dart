// 维护结果屏幕
// 文件版本: 1.0.0
// 更新日期: 2025-12-27 17:45
// 作者: Sut
// 功能: 展示维护任务执行结果，支持结果查看和报告导出
import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../models/maintenance_result.dart';
import '../modules/log_manager.dart';

class MaintenanceResultScreen extends StatefulWidget {
  final String? resultId;
  const MaintenanceResultScreen({super.key, this.resultId});

  @override
  State<MaintenanceResultScreen> createState() => _MaintenanceResultScreenState();
}

class _MaintenanceResultScreenState extends State<MaintenanceResultScreen>
    with SingleTickerProviderStateMixin {
  final MaintenanceResultManager _resultManager = MaintenanceResultManager();
  final LogManager _logManager = LogManager();

  TabController? _tabController;
  MaintenanceResult? _result;
  List<MaintenanceResult> _historyResults = [];
  bool _isLoading = false;
  bool _isExporting = false;
  String _exportStatus = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadResults();
  }

  @override
  void dispose() {
    _tabController?.dispose();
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

      if (currentResult == null && history.isNotEmpty) {
        currentResult = await _resultManager.getLatestResult();
      }

      if (mounted) {
        setState(() {
          _result = currentResult;
          _historyResults = history;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showError('加载结果失败: $e');
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.green));
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m ${seconds}s';
    } else if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    } else {
      return '${seconds}s';
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    final units = ['B', 'KB', 'MB', 'GB'];
    final digitGroups = (math.log(bytes.toDouble()) / math.log(1024)).floor();
    return '${(bytes / math.pow(1024, digitGroups)).toStringAsFixed(2)} ${units[digitGroups]}';
  }

  Color _getStatusColor(MaintenanceStatus status) {
    switch (status) {
      case MaintenanceStatus.success:
        return Colors.green;
      case MaintenanceStatus.partialSuccess:
        return Colors.orange;
      case MaintenanceStatus.failed:
        return Colors.red;
    }
  }

  Color _getTaskStatusColor(TaskStatus status) {
    switch (status) {
      case TaskStatus.success:
        return Colors.green;
      case TaskStatus.warning:
        return Colors.orange;
      case TaskStatus.skipped:
        return Colors.grey;
      case TaskStatus.failed:
        return Colors.red;
    }
  }

  String _getStatusName(MaintenanceStatus status) {
    switch (status) {
      case MaintenanceStatus.success:
        return '成功';
      case MaintenanceStatus.partialSuccess:
        return '部分成功';
      case MaintenanceStatus.failed:
        return '失败';
    }
  }

  String _getTaskStatusName(TaskStatus status) {
    switch (status) {
      case TaskStatus.success:
        return '成功';
      case TaskStatus.warning:
        return '警告';
      case TaskStatus.skipped:
        return '跳过';
      case TaskStatus.failed:
        return '失败';
    }
  }

  Future<void> _exportReport(ReportFormat format) async {
    if (_result == null) return;

    setState(() {
      _isExporting = true;
      _exportStatus = '正在导出${_getFormatName(format)}格式报告...';
    });

    try {
      final file = await _resultManager.exportReport(_result!, format);
      setState(() {
        _isExporting = false;
        _exportStatus = '';
      });
      _showSuccess('报告已导出至: ${file.path}');
    } catch (e) {
      setState(() {
        _isExporting = false;
        _exportStatus = '';
      });
      _showError('导出失败: $e');
    }
  }

  String _getFormatName(ReportFormat format) {
    switch (format) {
      case ReportFormat.json:
        return 'JSON';
      case ReportFormat.csv:
        return 'CSV';
      case ReportFormat.pdf:
        return 'PDF';
    }
  }

  Future<void> _deleteResult(String resultId) async {
    final confirmed = await _showConfirmDialog('确认删除', '确定要删除此结果吗？');
    if (confirmed != true) return;

    try {
      await _resultManager.deleteResult(resultId);
      _showSuccess('结果已删除');
      _loadResults();
    } catch (e) {
      _showError('删除失败: $e');
    }
  }

  Future<bool?> _showConfirmDialog(String title, String content) async {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('确认'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('维护结果'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: '刷新',
            onPressed: _isLoading ? null : _loadResults,
          ),
          if (_result != null)
            PopupMenuButton<ReportFormat>(
              onSelected: _exportReport,
              itemBuilder: (context) => [
                const PopupMenuItem(
                    value: ReportFormat.json, child: Text('导出为 JSON')),
                const PopupMenuItem(
                    value: ReportFormat.csv, child: Text('导出为 CSV')),
                const PopupMenuItem(
                    value: ReportFormat.pdf, child: Text('导出为 PDF')),
              ],
              icon: const Icon(Icons.save_alt),
              tooltip: '导出报告',
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '当前结果'),
            Tab(text: '历史记录'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildCurrentResultTab(),
                _buildHistoryTab(),
              ],
            ),
    );
  }

  Widget _buildCurrentResultTab() {
    if (_result == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.assignment, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('暂无维护结果', style: TextStyle(color: Colors.grey, fontSize: 16)),
            Text('请先执行维护任务', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildResultSummaryCard(),
          const SizedBox(height: 16),
          _buildTaskResultsCard(),
          if (_result!.performanceMetrics.isNotEmpty) ...[
            const SizedBox(height: 16),
            _buildPerformanceMetricsCard(),
          ],
        ],
      ),
    );
  }

  Widget _buildResultSummaryCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.assignment_turned_in,
                  color: _getStatusColor(_result!.status),
                  size: 32,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('维护结果摘要',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('执行时间: ${_formatDateTime(_result!.timestamp)}'),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor(_result!.status).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _getStatusColor(_result!.status)),
                  ),
                  child: Text(
                    _getStatusName(_result!.status),
                    style: TextStyle(
                        color: _getStatusColor(_result!.status),
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryItem(
                    Icons.task_alt, '总任务', '${_result!.taskResults.length}'),
                _buildSummaryItem(Icons.check_circle, '成功',
                    '${_result!.taskResults.where((t) => t.status == TaskStatus.success).length}'),
                _buildSummaryItem(Icons.warning, '警告',
                    '${_result!.taskResults.where((t) => t.status == TaskStatus.warning).length}'),
                _buildSummaryItem(Icons.error, '失败',
                    '${_result!.taskResults.where((t) => t.status == TaskStatus.failed).length}'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue),
        const SizedBox(height: 4),
        Text(value,
            style:
                const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildTaskResultsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.list_alt, color: Colors.blue),
                SizedBox(width: 12),
                Text('任务执行详情',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            ..._result!.taskResults.map((taskResult) {
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            taskResult.status == TaskStatus.success
                                ? Icons.check_circle
                                : taskResult.status == TaskStatus.warning
                                    ? Icons.warning
                                    : Icons.error,
                            color: _getTaskStatusColor(taskResult.status),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              taskResult.taskName,
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: _getTaskStatusColor(taskResult.status)
                                  .withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              _getTaskStatusName(taskResult.status),
                              style: TextStyle(
                                  color: _getTaskStatusColor(taskResult.status),
                                  fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.timer, size: 14, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text('执行时长: ${_formatDuration(taskResult.duration)}',
                              style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                      if (taskResult.errorMessage.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.error, size: 14, color: Colors.red),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(taskResult.errorMessage,
                                  style: const TextStyle(
                                      fontSize: 12, color: Colors.red)),
                            ),
                          ],
                        ),
                      ],
                      if (taskResult.resultData.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        _buildResultDetails(taskResult.resultData),
                      ],
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildResultDetails(Map<String, dynamic> resultData) {
    final widgets = <Widget>[];
    resultData.forEach((key, value) {
      widgets.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              SizedBox(
                width: 100,
                child: Text('$key:',
                    style: const TextStyle(
                        fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
              ),
              Expanded(
                child: Text(
                  value.toString(),
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      );
    });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }

  Widget _buildPerformanceMetricsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.analytics, color: Colors.blue),
                SizedBox(width: 12),
                Text('性能指标对比',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            ..._result!.performanceMetrics.entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: Text(entry.key,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(entry.value.toString()),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryTab() {
    return _historyResults.isEmpty
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.history, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text('暂无历史记录', style: TextStyle(color: Colors.grey, fontSize: 16)),
              ],
            ),
          )
        : ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: _historyResults.length,
            itemBuilder: (context, index) {
              final result = _historyResults[index];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _getStatusColor(result.status),
                    child: Icon(
                      result.status == MaintenanceStatus.success
                          ? Icons.check
                          : result.status == MaintenanceStatus.partialSuccess
                              ? Icons.warning
                              : Icons.close,
                      color: Colors.white,
                    ),
                  ),
                  title: Text('维护结果 - ${_formatDateTime(result.timestamp)}'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          '状态: ${_getStatusName(result.status)} | 任务数: ${result.taskResults.length}'),
                      if (result.performanceMetrics.isNotEmpty)
                        Text(
                            '性能评分: ${result.performanceMetrics['performanceScore'] ?? 'N/A'}'),
                    ],
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) async {
                      switch (value) {
                        case 'view':
                          setState(() => _result = result);
                          _tabController?.animateTo(0);
                          break;
                        case 'delete':
                          _deleteResult(result.id);
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'view', child: Text('查看详情')),
                      const PopupMenuItem(value: 'delete', child: Text('删除')),
                    ],
                  ),
                  onTap: () {
                    setState(() => _result = result);
                    _tabController?.animateTo(0);
                  },
                ),
              );
            },
          );
  }
}
