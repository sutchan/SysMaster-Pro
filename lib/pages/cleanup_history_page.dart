/// 文件名: cleanup_history_page.dart
/// 版本: 1.0.8
/// 更新日期: 2025-12-10
/// 作者: Sut
/// 描述: 清理历史页面，用于显示系统清理操作的历史记录
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/system_cleanup.dart'; // 使用 system_cleanup.dart 中的 CleanupHistory 类
/// 清理历史页面
class CleanupHistoryPage extends StatefulWidget {
  const CleanupHistoryPage({Key? key}) : super(key: key);
  @override
  _CleanupHistoryPageState createState() => _CleanupHistoryPageState();
}
class _CleanupHistoryPageState extends State<CleanupHistoryPage> {
  List<CleanupHistory> _cleanupHistory = [];
  bool _isLoading = false;
  final NumberFormat _sizeFormat = NumberFormat.compact();
  @override
  void initState() {
    super.initState();
    _loadCleanupHistory();
  }
  /// 加载清理历史
  Future<void> _loadCleanupHistory() async {
    setState(() {
      _isLoading = true;
    });
    try {
      // 这里应该调用实际的加载方法
      // final history = await _systemCleanup.getCleanupHistory();
      setState(() {
        _cleanupHistory = [];
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('加载清理历史失败: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  /// 格式化字节大小显示
  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    return '${_sizeFormat.format(bytes)}B';
  }
  /// 删除历史记录
  Future<void> _deleteHistory(CleanupHistory history) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('确认删除'),
          content: Text('确定要删除这条历史记录吗？'),
          actions: <Widget>[
            TextButton(
              child: Text('取消'),
              onPressed: () => Navigator.of(context).pop(false),
            ),
            TextButton(
              child: Text('确定'),
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        );
      },
    );
    if (confirm == true) {
      try {
        // 这里应该调用实际的删除方法
        // await _systemCleanup.deleteCleanupHistory(history.id);
        setState(() {
          _cleanupHistory.remove(history);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('历史记录已删除')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('删除历史记录失败: $e')),
        );
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('清理历史'),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _isLoading ? null : _loadCleanupHistory,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _cleanupHistory.isEmpty
              ? const Center(
                  child: Text('暂无清理历史记录'),
                )
              : ListView.builder(
                  itemCount: _cleanupHistory.length,
                  itemBuilder: (context, index) {
                    final history = _cleanupHistory[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 8.0),
                      child: ListTile(
                        title: Text(
                          '清理记录 - ${DateFormat('MM-dd HH:mm').format(history.timestamp)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4.0),
                            Text(
                              '释放空间: ${_formatBytes(history.result.freedSpace)}',
                              style: const TextStyle(
                                fontSize: 14.0,
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            Text(
                              '耗时: ${history.result.duration.inSeconds}秒',
                              style: const TextStyle(
                                fontSize: 14.0,
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            Text(
                              '时间: ${DateFormat('yyyy-MM-dd HH:mm:ss').format(history.timestamp)}',
                              style: const TextStyle(
                                fontSize: 12.0,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                        trailing: IconButton(
                          icon: Icon(Icons.delete),
                          onPressed: () => _deleteHistory(history),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
