// lib/screens/maintenance_result_screen.dart v1.6.3
import 'package:flutter/material.dart';
import '../modules/maintenance_result.dart';
import '../models/maintenance_result.dart';
import '../widgets/sysmaster_widgets.dart';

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

  TabController? _tabController;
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
    } catch (e, stackTrace) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showError('鍔犺浇缁撴灉澶辫触: $e');
      }
    }
  }

  void _showError(String message) {
    SysToast.show(context, message, type: SysToastType.error);
  }

  void _showSuccess(String message) {
    SysToast.show(context, message, type: SysToastType.success);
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
        return '鎴愬姛';
      case MaintenanceStatus.partialSuccess:
        return '閮ㄥ垎鎴愬姛';
      case MaintenanceStatus.failed:
        return '澶辫触';
    }
  }

  String _getTaskStatusName(TaskStatus status) {
    switch (status) {
      case TaskStatus.success:
        return '鎴愬姛';
      case TaskStatus.warning:
        return '璀﹀憡';
      case TaskStatus.skipped:
        return '璺宠繃';
      case TaskStatus.failed:
        return '澶辫触';
    }
  }

  Future<void> _exportReport(ReportFormat format) async {
    if (_result == null) return;

    try {
      final file = await _resultManager.exportReport(_result!, format);
      _showSuccess('鎶ュ憡宸插鍑鸿嚦: ${file.path}');
    } catch (e, stackTrace) {
      _showError('瀵煎嚭澶辫触: $e');
    }
  }

  Future<void> _deleteResult(String resultId) async {
    final confirmed = await _showConfirmDialog('纭鍒犻櫎', '纭畾瑕佸垹闄ゆ缁撴灉鍚楋紵');
    if (confirmed != true) return;

    try {
      await _resultManager.deleteResult(resultId);
      _showSuccess('缁撴灉宸插垹闄?');

      _loadResults();
    } catch (e, stackTrace) {
      _showError('鍒犻櫎澶辫触: $e');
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
            child: const Text('鍙栨秷'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('纭'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('screen-maintenance-result'),
      appBar: AppBar(
        title: const Text('缁存姢缁撴灉'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: '鍒锋柊',
            onPressed: _isLoading ? null : _loadResults,
          ),
          if (_result != null)
            PopupMenuButton<ReportFormat>(
              onSelected: _exportReport,
              itemBuilder: (context) => [
                const PopupMenuItem(
                    value: ReportFormat.json, child: Text('瀵煎嚭涓?JSON')),
                const PopupMenuItem(
                    value: ReportFormat.csv, child: Text('瀵煎嚭涓?CSV')),
                const PopupMenuItem(
                    value: ReportFormat.pdf, child: Text('瀵煎嚭涓?PDF')),
              ],
              icon: const Icon(Icons.save_alt),
              tooltip: '瀵煎嚭鎶ュ憡',
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '褰撳墠缁撴灉'),
            Tab(text: '鍘嗗彶璁板綍'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: SysSkeleton())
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
            Text('鏆傛棤缁存姢缁撴灉', style: TextStyle(color: Colors.grey, fontSize: 16)),
            Text('璇峰厛鎵ц缁存姢浠诲姟', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildResultSummarySysCard(),
          const SizedBox(height: 16),
          _buildTaskResultsSysCard(),
          if (_result!.performanceMetrics.isNotEmpty) ...[
            const SizedBox(height: 16),
            _buildPerformanceMetricsSysCard(),
          ],
        ],
      ),
    );
  }

  Widget _buildResultSummarySysCard() {
    return SysCard(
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
                      const Text('缁存姢缁撴灉鎽樿',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('鎵ц鏃堕棿: ${_formatDateTime(_result!.timestamp)}'),
                    ],
                  ),
                ),
                Semantics(
                  identifier: 'result_status_badge',
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color:
                          _getStatusColor(_result!.status).withValues(alpha: 0.2),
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
                    Icons.task_alt, '鎬讳换鍔?', '${_result!.taskResults.length}'),
                _buildSummaryItem(Icons.check_circle, '鎴愬姛',
                    '${_result!.taskResults.where((t) => t.status == TaskStatus.success).length}'),
                _buildSummaryItem(Icons.warning, '璀﹀憡',
                    '${_result!.taskResults.where((t) => t.status == TaskStatus.warning).length}'),
                _buildSummaryItem(Icons.error, '澶辫触',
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
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildTaskResultsSysCard() {
    return SysCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.list_alt, color: Colors.blue),
                SizedBox(width: 12),
                Text('浠诲姟鎵ц璇︽儏',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            ..._result!.taskResults.map((taskResult) {
              return SysCard(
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
                          Semantics(
                            identifier: 'task_result_status_badge',
                            child: Container(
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
                          Text('鎵ц鏃堕暱: ${_formatDuration(taskResult.duration)}',
                              style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                      if (taskResult.errorMessage.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.error,
                                size: 14, color: Colors.red),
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
                        fontSize: 12,
                        color: Colors.grey,
                        fontWeight: FontWeight.bold)),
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

  Widget _buildPerformanceMetricsSysCard() {
    return SysCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.analytics, color: Colors.blue),
                SizedBox(width: 12),
                Text('鎬ц兘鎸囨爣瀵规瘮',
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
                Text('鏆傛棤鍘嗗彶璁板綍',
                    style: TextStyle(color: Colors.grey, fontSize: 16)),
              ],
            ),
          )
        : ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: _historyResults.length,
            itemBuilder: (context, index) {
              final result = _historyResults[index];
              return SysCard(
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
                  title: Text('缁存姢缁撴灉 - ${_formatDateTime(result.timestamp)}'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          '鐘舵€? ${_getStatusName(result.status)} | 浠诲姟鏁? ${result.taskResults.length}'),
                      if (result.performanceMetrics.isNotEmpty)
                        Text(
                            '鎬ц兘璇勫垎: ${result.performanceMetrics['performanceScore'] ?? 'N/A'}'),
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
                      const PopupMenuItem(value: 'view', child: Text('鏌ョ湅璇︽儏')),
                      const PopupMenuItem(value: 'delete', child: Text('鍒犻櫎')),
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

