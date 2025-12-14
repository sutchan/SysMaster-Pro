/ 文件鍚? cleanup_history_page.dart
// 版本: 1.0.8
// 更新日期: 2025-12-10
// 作者? Sut
// 描述: 清理历史页面锛岀敤浜庢樉绀虹郴缁熸竻鐞嗘搷浣滅殑历史璁板綍
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/cleanup_history.dart'; // 浣跨敤 cleanup_history.dart 涓殑 CleanupHistory 类
import '../services/cleanup_history_service.dart';
// 清理历史页面
class CleanupHistoryPage extends StatefulWidget {
  const CleanupHistoryPage({Key? key}) : super(key: key);
  @override
  CleanupHistoryPageState createState() => CleanupHistoryPageState();
}
class CleanupHistoryPageState extends State<CleanupHistoryPage> {
  List<CleanupHistory> _cleanupHistory = [];
  bool _isLoading = false;
  final NumberFormat _sizeFormat = NumberFormat.compact();
  final CleanupHistoryService _historyService = CleanupHistoryService();
  @override
  void initState() {
    super.initState();
    _loadCleanupHistory();
  }
  // 加载清理历史
  Future<void> _loadCleanupHistory() async {
    setState(() {
      _isLoading = true;
    });
    try {
      // 璋冪敤瀹為檯鐨勫姞杞芥柟娉?
      final history = await _historyService.getAllHistory();
      setState(() {
        _cleanupHistory = history;
      });
    } catch (e) {
      if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('加载清理历史错误: $e')),
          );
        }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  // 鏍煎紡鍖栧瓧鑺傚ぇ灏忔樉绀?
  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    return '${_sizeFormat.format(bytes)}B';
  }
  // 删除历史璁板綍
  Future<void> _deleteHistory(CleanupHistory history) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('纭删除'),
          content: const Text('确认瑕佸垹闄よ繖鏉″巻鍙茶褰曞悧锛?),
          actions: <Widget>[
            TextButton(
              child: const Text('取消'),
              onPressed: () => Navigator.of(context).pop(false),
            ),
            TextButton(
              child: const Text('确认'),
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        );
      },
    );
    if (confirm == true) {
      try {
        // 璋冪敤瀹為檯鐨勫垹闄ゆ柟娉?
        await _historyService.deleteHistory(history.id);
        setState(() {
          _cleanupHistory.remove(history);
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('历史璁板綍宸插垹闄?)),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('删除历史璁板綍错误: $e')),
          );
        }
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
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _loadCleanupHistory,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _cleanupHistory.isEmpty
              ? const Center(
                  child: Text('鏆傛棤清理历史璁板綍'),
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
                          '清理璁板綍 - ${DateFormat('MM-dd HH:mm').format(history.timestamp)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4.0),
                            Text(
                              '释放绌洪棿: ${_formatBytes(history.freedSpace)}',
                              style: const TextStyle(
                                fontSize: 14.0,
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            Text(
                              '绫诲瀷: ${history.type.toString().split('.').last}',
                              style: const TextStyle(
                                fontSize: 14.0,
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            Text(
                              '绾у埆: ${history.level.toString().split('.').last}',
                              style: const TextStyle(
                                fontSize: 14.0,
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            Text(
                              '鑰楁椂: ${history.duration.inSeconds}绉?,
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
                            const SizedBox(height: 4.0),
                            Text(
                              '状态 ${history.success ? '鎴愬姛' : '错误'}',
                              style: TextStyle(
                                fontSize: 12.0,
                                color: history.success ? Colors.green : Colors.red,
                              ),
                            ),
                            if (history.details.isNotEmpty) ...[
                              const SizedBox(height: 4.0),
                              Text(
                                '璇︽儏: ${history.details}',
                                style: const TextStyle(
                                  fontSize: 12.0,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ],
                        ),
                        trailing: IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => _deleteHistory(history),
            ),
                      ),
                    );
                  },
                ),
    );
  }
}
