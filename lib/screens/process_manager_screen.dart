// 鏂囦欢 process_manager_screen.dart
// 鐗堟湰: 1.0.14
// 鏇存柊鏃ユ湡: 2025-12-20
// 浣滆€? Sut
// 鎻忚堪: 杩涚▼绠＄悊灞忓箷缁勪欢锛岀敤浜庢樉绀哄拰绠＄悊绯荤粺杩涚▼

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/modules/process_manager.dart';

/// 杩涚▼绠＄悊灞忓箷
class ProcessManagerScreen extends StatefulWidget {
  const ProcessManagerScreen({Key? key}) : super(key: key);

  @override
  ProcessManagerScreenState createState() => ProcessManagerScreenState();
}

class ProcessManagerScreenState extends State<ProcessManagerScreen> {
  /// 杩涚▼绠＄悊鏈嶅姟瀹炰緥
  final ProcessManagerService _processManager = ProcessManagerService();

  /// 杩涚▼鍒楄〃
  List<ProcessInfo> _processList = [];

  /// 杩囨护鍚庣殑杩涚▼鍒楄〃
  List<ProcessInfo> _filteredProcessList = [];

  /// 鍔犺浇鐘舵€?
  bool _isLoading = true;

  /// 鎺掑簭鏂瑰紡
  String _sortBy = 'name';

  /// 鎺掑簭椤哄簭
  bool _sortAscending = true;

  @override
  void initState() {
    super.initState();
    _loadProcessList();
  }

  /// 鍔犺浇杩涚▼鍒楄〃
  Future<void> _loadProcessList() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final processes = await _processManager.getProcessList();
      setState(() {
        _processList = processes;
        _filteredProcessList = processes;
        _isLoading = false;
      });
    } catch (e) {
      print('鍔犺浇杩涚▼鍒楄〃澶辫触: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// 鎼滅储杩涚▼
  void _searchProcesses(String keyword) {
    setState(() {
      _filteredProcessList = _processList.where((process) {
        return process.name.toLowerCase().contains(keyword.toLowerCase()) ||
            process.path.toLowerCase().contains(keyword.toLowerCase()) ||
            process.pid.toString().contains(keyword);
      }).toList();
      _sortProcesses();
    });
  }

  /// 鎺掑簭杩涚▼
  void _sortProcesses() {
    setState(() {
      _filteredProcessList.sort((a, b) {
        int result = 0;

        switch (_sortBy) {
          case 'name':
            result = a.name.compareTo(b.name);
            break;
          case 'pid':
            result = a.pid.compareTo(b.pid);
            break;
          case 'memory':
            result = a.memoryUsage.compareTo(b.memoryUsage);
            break;
          case 'thread':
            result = a.threadCount.compareTo(b.threadCount);
            break;
        }

        return _sortAscending ? result : -result;
      });
    });
  }

  /// 鍒囨崲鎺掑簭鏂瑰紡
  void _toggleSort(String sortBy) {
    setState(() {
      if (_sortBy == sortBy) {
        _sortAscending = !_sortAscending;
      } else {
        _sortBy = sortBy;
        _sortAscending = true;
      }
      _sortProcesses();
    });
  }

  /// 缁撴潫杩涚▼
  Future<void> _terminateProcess(int pid, String processName) async {
    // 鏄剧ず纭瀵硅瘽妗?
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('纭缁撴潫杩涚▼'),
        content: Text('纭畾瑕佺粨鏉熻繘绋?$processName (PID: $pid) 鍚楋紵'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('鍙栨秷'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('纭畾'),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final success = await _processManager.terminateProcess(pid, true);
        if (success) {
          // 閲嶆柊鍔犺浇杩涚▼鍒楄〃
          await _loadProcessList();
          // 鏄剧ず鎴愬姛娑堟伅
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('杩涚▼ $processName 宸叉垚鍔熺粨鏉?),
              duration: const Duration(seconds: 2),
            ),
          );
        } else {
          // 鏄剧ず澶辫触娑堟伅
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('缁撴潫杩涚▼ $processName 澶辫触'),
              duration: const Duration(seconds: 2),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        print('缁撴潫杩涚▼澶辫触: $e');
        // 鏄剧ず閿欒娑堟伅
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('缁撴潫杩涚▼ $processName 鏃跺彂鐢熼敊璇?),
            duration: const Duration(seconds: 2),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// 鏍煎紡鍖栧唴瀛樺ぇ灏?
  String _formatMemory(int bytes) {
    if (bytes == 0) return '0 B';

    const k = 1024;
    const sizes = ['B', 'KB', 'MB', 'GB'];

    final i = (log(bytes.abs().toDouble()) / log(k)).floor();

    return '${(bytes.abs() / pow(k, i).toDouble()).toStringAsFixed(2)} ${sizes[i]}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('杩涚▼绠＄悊'),
        actions: [
          IconButton(
            onPressed: _loadProcessList,
            icon: const Icon(Icons.refresh),
            tooltip: '鍒锋柊杩涚▼鍒楄〃',
          ),
          PopupMenuButton<String>(
            onSelected: _toggleSort,
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'name',
                child: Row(
                  children: [
                    const Text('鎸夊悕绉版帓搴?),
                    if (_sortBy == 'name')
                      Icon(
                        _sortAscending
                            ? Icons.arrow_upward
                            : Icons.arrow_downward,
                        size: 16,
                      ),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'pid',
                child: Row(
                  children: [
                    const Text('鎸塒ID鎺掑簭'),
                    if (_sortBy == 'pid')
                      Icon(
                        _sortAscending
                            ? Icons.arrow_upward
                            : Icons.arrow_downward,
                        size: 16,
                      ),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'memory',
                child: Row(
                  children: [
                    const Text('鎸夊唴瀛樹娇鐢ㄦ帓搴?),
                    if (_sortBy == 'memory')
                      Icon(
                        _sortAscending
                            ? Icons.arrow_upward
                            : Icons.arrow_downward,
                        size: 16,
                      ),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'thread',
                child: Row(
                  children: [
                    const Text('鎸夌嚎绋嬫暟鎺掑簭'),
                    if (_sortBy == 'thread')
                      Icon(
                        _sortAscending
                            ? Icons.arrow_upward
                            : Icons.arrow_downward,
                        size: 16,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // 鎼滅储鏍?
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                labelText: '鎼滅储杩涚▼',
                hintText: '杈撳叆杩涚▼鍚嶇О銆佽矾寰勬垨PID',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
              onChanged: _searchProcesses,
            ),
          ),

          // 杩涚▼缁熻
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Text(
              '鍏?${_filteredProcessList.length} 涓繘绋?,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14.0,
              ),
            ),
          ),

          // 杩涚▼鍒楄〃
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _loadProcessList,
                    child: ListView.builder(
                      itemCount: _filteredProcessList.length,
                      itemBuilder: (context, index) {
                        final process = _filteredProcessList[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 4),
                          elevation: 1.0,
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // 杩涚▼鍩烘湰淇℃伅
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Row(
                                        children: [
                                          const Icon(Icons.circle,
                                              size: 8, color: Colors.green),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              process.name,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      'PID: ${process.pid}',
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 8),

                                // 杩涚▼璺緞
                                if (process.path.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(left: 16.0),
                                    child: Text(
                                      process.path,
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 12,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),

                                const SizedBox(height: 12),

                                // 杩涚▼璧勬簮浣跨敤
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    // 鍐呭瓨浣跨敤
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '鍐呭瓨',
                                            style: TextStyle(
                                              color: Colors.grey[600],
                                              fontSize: 12,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            _formatMemory(process.memoryUsage),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // 绾跨▼鏁?
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '绾跨▼',
                                            style: TextStyle(
                                              color: Colors.grey[600],
                                              fontSize: 12,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            process.threadCount.toString(),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // 浼樺厛绾?
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '浼樺厛绾?,
                                            style: TextStyle(
                                              color: Colors.grey[600],
                                              fontSize: 12,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            process.priority.name,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // 缁撴潫杩涚▼鎸夐挳
                                    IconButton(
                                      onPressed: () => _terminateProcess(
                                          process.pid, process.name),
                                      icon: const Icon(Icons.close,
                                          color: Colors.red),
                                      tooltip: '缁撴潫杩涚▼',
                                      padding: EdgeInsets.zero,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

