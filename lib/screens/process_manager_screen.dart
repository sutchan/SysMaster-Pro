import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;

// Process state and priority constants
// 鏉╂稓鈻奸悩鑸碘偓浣哥埗闁?const String processStateRunning = 'running';
const String processStateStopped = 'stopped';
const String processStateZombie = 'zombie';

// 鏉╂稓鈻兼导妯哄帥缁狙冪埗闁?const String processPriorityLow = 'low';
const String processPriorityNormal = 'normal';
const String processPriorityHigh = 'high';
const String processPriorityRealtime = 'realtime';
const String processPriorityBelowNormal = 'below_normal';
const String processPriorityAboveNormal = 'above_normal';
const String processPriorityIdle = 'idle';

class ProcessManagerScreen extends StatefulWidget {
  const ProcessManagerScreen({super.key});

  @override
  State<ProcessManagerScreen> createState() => _ProcessManagerScreenState();
}

class _ProcessManagerScreenState extends State<ProcessManagerScreen> {
  List<dynamic> _processes = [];
  List<dynamic> _filteredProcesses = [];
  String _searchQuery = '';
  bool _isLoading = true;
  bool _showSystemProcesses = false;
  String _sortBy = 'cpu'; // 'cpu', 'memory', 'pid', 'name'
  bool _sortAscending = false;
  dynamic _processManager;
  int? _unresponsiveProcessCount;

  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _initialize() async {
    setState(() {
      _isLoading = true;
    });

    if (kIsWeb) {
      // Web骞冲彴娑撳秵鏁幐浣界箻缁嬪顓搁悶?      setState(() {
        _isLoading = false;
        _processes = [];
        _filteredProcesses = [];
      });
      _showWebUnsupportedMessage();
      return;
    }

    _processManager = null; // 閸忓牆鍨垫慨瀣娑撶皠ull閿涘矂浼╅崗宥囪閺堫亜鐣炬稊澶屾畱闁挎瑨顕?      await _loadProcesses();
      // 璁剧疆鐎规碍婀￠弴瀛樻煀閿涘本鐦?缁夋帗娲块弬棰佺濞?      _refreshTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted) {
        _loadProcesses();
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> _loadProcesses() async {
    if (_processManager == null) {
        // 鐎圭偤妾娇鐢ㄩ弮璺虹安鐠囥儱鐤勬笟瀣ProcessManager
        // _processManager = ProcessManager();
        // 鏉╂瑩鍣蜂娇鐢ㄥΟ鈩冨珯鏁版嵁
        _processes = _generateMockProcesses();
      } else {
        try {
          // 鐎圭偤妾娇鐢ㄩ弮璺虹安鐠囥儴鐨熼悽鈺沺rocessManager.getProcesses()
          // _processes = await _processManager.getProcesses();
          // 鏉╂瑩鍣蜂娇鐢ㄥΟ鈩冨珯鏁版嵁
          _processes = _generateMockProcesses();
        } catch (e) {
          // 婢跺嫮鎮婇柨娆掝嚖
          debugPrint('閸旂姾娴囨潻娑氣柤闁挎瑨顕? $e');
        }
      }

    setState(() {
      _isLoading = false;
      _applySearchAndSort();
    });
  }

  void _applySearchAndSort() {
    // 閹兼粎鍌ㄦ潻鍥ㄦ姢
    List<dynamic> filtered = _processes;
    if (_searchQuery.isNotEmpty) {
      String query = _searchQuery.toLowerCase();
      filtered = _processes.where((process) {
        final processMap = process as Map<String, dynamic>;
        return (processMap['processName']?.toString().toLowerCase().contains(query) ?? false) ||
               (processMap['description']?.toString().toLowerCase().contains(query) ?? false) ||
               (processMap['userName']?.toString().toLowerCase().contains(query) ?? false) ||
               (processMap['processId']?.toString().contains(query) ?? false) ||
               (processMap['processState'] == processStateZombie && query.contains('閺冪姴鎼锋惔?));
      }).toList();
    }

    // 閹烘帒绨?    switch (_sortBy) {
      case 'cpu':
        filtered.sort((a, b) {
          final aCpu = (a['cpuUsage'] as num?) ?? 0;
          final bCpu = (b['cpuUsage'] as num?) ?? 0;
          return _sortAscending ? aCpu.compareTo(bCpu) : bCpu.compareTo(aCpu);
        });
        break;
      case 'memory':
        filtered.sort((a, b) {
          final aMemory = (a['memoryUsageMB'] as num?) ?? 0;
          final bMemory = (b['memoryUsageMB'] as num?) ?? 0;
          return _sortAscending ? aMemory.compareTo(bMemory) : bMemory.compareTo(aMemory);
        });
        break;
      case 'pid':
        filtered.sort((a, b) {
          final aPid = int.tryParse(a['processId'].toString()) ?? 0;
          final bPid = int.tryParse(b['processId'].toString()) ?? 0;
          return _sortAscending ? aPid.compareTo(bPid) : bPid.compareTo(aPid);
        });
        break;
      case 'name':
        filtered.sort((a, b) {
          final aName = (a['processName'] as String?) ?? '';
          final bName = (b['processName'] as String?) ?? '';
          return _sortAscending ? aName.compareTo(bName) : bName.compareTo(aName);
        });
        break;
      case 'state':
        // 閹稿鍙庢潻娑氣柤閻樿埖鈧焦甯撴惔蹇ョ礉閸忓牊妯夌粈鐑樻￥閸濆秴绨查惃鍕箻缁?        filtered.sort((a, b) {
          bool aIsNotResponding = a['processState'] == processStateZombie;
          bool bIsNotResponding = b['processState'] == processStateZombie;
          if (aIsNotResponding && !bIsNotResponding) return -1;
          if (!aIsNotResponding && bIsNotResponding) return 1;
          return 0;
        });
        break;
      default:
        // 姒涙顓婚幐濉丳U浣跨敤閻滃洭妾锋惔蹇斿笓鎼?        filtered.sort((a, b) {
          final aCpu = (a['cpuUsage'] as num?) ?? 0;
          final bCpu = (b['cpuUsage'] as num?) ?? 0;
          return bCpu.compareTo(aCpu);
        });
    }

    setState(() {
      _filteredProcesses = filtered;
    });
  }

  void _viewProcessDetails(dynamic process) {
    // 閻庡湱鍋熼獮鍥蓟閵壯勭畽閺夆晜绋撻埢鑲╂嫚閿旇棄鍓伴柣銊ュ閳ь剚妲掔欢?    // 閺夆晜鐟╅崳鐑藉矗椤忓懏笑濞戞挴鍋撳☉鎿冧簻瀹曠増鎷呭鍥跺剨
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(process['processName'] ?? '鏉╂稓鈻肩拠锔藉剰'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDetailRow('PID', process['processId']?.toString() ?? '閺堫亞鐓?),
                _buildDetailRow('CPU浣跨敤閻?, '${process['cpuUsage'] ?? 0}%'),
                _buildDetailRow('閸愬懎鐡ㄤ娇鐢?, '${process['memoryUsageMB'] ?? 0} MB'),
                _buildDetailRow('閻劍鍩?, process['userName'] ?? '閺堫亞鐓?),
                _buildDetailRow('鐠侯垰绶?, process['path'] ?? '閺堫亞鐓?),
                _buildDetailRow('閹诲繗鍫?, process['description'] ?? '閺嗗倹妫?),
                _buildDetailRow('娴兼ê鍘涚痪?, _getPriorityText(process['priority'])),
                _buildDetailRow('閻樿埖鈧?, process['processState'] == processStateZombie ? '閺冪姴鎼锋惔? : '鏉╂劘顢戞稉?,
                    process['processState'] == processStateZombie ? TextStyle(color: Colors.red) : null),
                _buildDetailRow('閸氼垰濮╅弮鍫曟？', process['startTime'] ?? '閺堫亞鐓?),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('鍏抽棴'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value, [TextStyle? valueStyle]) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(
              value,
              style: valueStyle,
            ),
          ),
        ],
      ),
    );
  }

  String _getPriorityText(String? priority) {
    switch (priority) {
      case processPriorityLow:
        return '娴?;
      case processPriorityBelowNormal:
        return '娴ｅ簼绨锝呯埗';
      case processPriorityNormal:
        return '濮濓絽鐖?;
      case processPriorityAboveNormal:
        return '妤傛ü绨锝呯埗';
      case processPriorityHigh:
        return '妤?;
      case processPriorityRealtime:
        return '鐎圭偞妞?;
      case processPriorityIdle:
        return '缁屾椽妫?;
      default:
        return '閺堫亞鐓?;
    }
  }

  Future<void> _terminateProcess(String processId, String processName, bool force) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(force ? '瀵搫鍩楃紒鍫燁剾鏉╂稓鈻? : '缂佸牊顒涙潻娑氣柤'),
          content: Text('绾喖鐣剧憰?{force ? '瀵搫鍩? : ''}缂佹挻娼潻娑氣柤 "$processName" (PID: $processId)閸氭绱?),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('鍙栨秷'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: const Text('绾喖鐣?),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      try {
        setState(() {
          _isLoading = true;
        });
        // 鐎圭偤妾娇鐢ㄩ弮璺虹安鐠囥儴鐨熼悽鈺沺rocessManager.terminateProcess()
        // await _processManager.terminateProcess(processId, force);
        // 濡剝瀚欐潻娑氣柤缂佸牊顒?        await Future.delayed(const Duration(milliseconds: 500));
        // 闁插秵鏌婇崝鐘烘祰鏉╂稓鈻奸崚妤勩€?        await _loadProcesses();
        // 閺勫墽銇氭垚鍔熷☉鍫熶紖
        _showSuccessMessage('鏉╂稓鈻煎?{force ? '瀵搫鍩? : ''}缂佸牊顒?);
      } catch (e) {
        // 閺勫墽銇氶柨娆掝嚖濞戝牊浼?        _showErrorMessage('缂佸牊顒涙潻娑氣柤闁挎瑨顕? $e');
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  Future<void> _checkForUnresponsiveProcesses() async {
    try {
      setState(() {
        _isLoading = true;
      });
      // 鐎圭偤妾娇鐢ㄩ弮璺虹安鐠囥儴鐨熼悽鈺沺rocessManager.checkForUnresponsiveProcesses()
        // final unresponsiveCount = await _processManager.checkForUnresponsiveProcesses();
        // 濡剝瀚欏Λ鈧ù瀣￥閸濆秴绨叉潻娑氣柤
        await Future.delayed(const Duration(seconds: 2));
        final unresponsiveCount = _processes.where((p) => p['processState'] == processStateZombie).length;
        setState(() {
          _unresponsiveProcessCount = unresponsiveCount;
          _isLoading = false;
        });
        // 閺勫墽銇氬Λ鈧ù瀣波閺?      if (unresponsiveCount > 0) {
          _showInfoMessage('濡偓濞村鍩?$unresponsiveCount 娑擃亝妫ら崫宥呯安鏉╂稓鈻?);
        } else {
          _showInfoMessage('娌℃湁濡偓濞村鍩岄弮鐘叉惙鎼存棁绻樼粙?);
        }
      } catch (e) {
        _showErrorMessage('濡偓濞村妫ら崫宥呯安鏉╂稓鈻奸柨娆掝嚖: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showWebUnsupportedMessage() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('鍔熻兘娑撳秴褰查悽?),
            content: const Text('Web骞冲彴娑撳秵鏁幐浣界箻缁嬪顓搁悶鍡楀閼冲鈧倽顕崷銊︻攽闂堛垺鍨ㄧ粔璇插З鐠佹儳顦稉濠呯箥鐞涘本顒濇惔鏃傛暏閵?),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('绾喖鐣?),
              ),
            ],
          );
        },
      );
    });
  }

  void _showSuccessMessage(String message) {
    _showMessage(message, Colors.green);
  }

  void _showErrorMessage(String message) {
    _showMessage(message, Colors.red);
  }

  void _showInfoMessage(String message) {
    _showMessage(message, Colors.blue);
  }

  void _showMessage(String message, Color color) {
    final snackBar = SnackBar(
      content: Text(message),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  List<Map<String, dynamic>> _generateMockProcesses() {
    // 鐢熸垚濡剝瀚欐潻娑氣柤鏁版嵁
    return [
      {
        'processId': '1234',
        'processName': 'System',
        'description': '缁崵绮烘潻娑氣柤',
        'cpuUsage': 2.5,
        'memoryUsageMB': 128.4,
        'userName': 'SYSTEM',
        'path': 'C:\\Windows\\System32\\System.exe',
        'priority': processPriorityHigh,
        'processState': processStateRunning,
        'startTime': '2023-01-01 00:00:00',
      },
      {
        'processId': '2345',
        'processName': 'Chrome',
        'description': 'Web濞村繗顫嶉崳?,
        'cpuUsage': 15.2,
        'memoryUsageMB': 1245.7,
        'userName': 'User',
        'path': 'C:\\Program Files\\Google\\Chrome\\chrome.exe',
        'priority': processPriorityNormal,
        'processState': processStateRunning,
        'startTime': '2023-01-01 12:34:56',
      },
      {
        'processId': '3456',
        'processName': 'Explorer',
        'description': 'Windows鐠у嫭绨粻锛勬倞閸?,
        'cpuUsage': 3.1,
        'memoryUsageMB': 345.2,
        'userName': 'User',
        'path': 'C:\\Windows\\explorer.exe',
        'priority': processPriorityNormal,
        'processState': processStateRunning,
        'startTime': '2023-01-01 00:00:01',
      },
      {
        'processId': '4567',
        'processName': 'Notepad',
        'description': '鐠侀绨ㄩ張?,
        'cpuUsage': 0.1,
        'memoryUsageMB': 15.8,
        'userName': 'User',
        'path': 'C:\\Windows\\System32\\notepad.exe',
        'priority': processPriorityBelowNormal,
        'processState': processStateRunning,
        'startTime': '2023-01-01 13:45:21',
      },
      {
        'processId': '5678',
        'processName': 'HangingApp',
        'description': '閺冪姴鎼锋惔鏂跨安閻?,
        'cpuUsage': 0.0,
        'memoryUsageMB': 120.5,
        'userName': 'User',
        'path': 'C:\\Program Files\\HangingApp\\HangingApp.exe',
        'priority': processPriorityNormal,
        'processState': processStateZombie,
        'startTime': '2023-01-01 10:23:45',
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('鏉╂稓鈻肩粻锛勬倞閸?),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 闁瑰吋绮庨崒銊ヮ浖?            TextField(
              decoration: const InputDecoration(
                labelText: '閹兼粎鍌ㄦ潻娑氣柤',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                  _applySearchAndSort();
                });
              },
            ),
            const SizedBox(height: 16),

            // 缁崵绮烘潻娑氣柤閺勫墽銇氬鈧崗?            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('閺勫墽銇氱化鑽ょ埠鏉╂稓鈻?),
                Switch(
                  value: _showSystemProcesses,
                  onChanged: (value) {
                    setState(() {
                      _showSystemProcesses = value;
                      _applySearchAndSort();
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 鏉╂稓鈻肩紒鐔活吀娣団剝浼?            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem('閹槒绻樼粙瀣殶', '${_filteredProcesses.length}'),
                    _buildStatItem('CPU閸楃姷鏁?, '${_calculateTotalCpuUsage()}%'),
                    _buildStatItem('閸愬懎鐡ㄩ崡鐘垫暏', '${_calculateTotalMemoryUsage()} MB'),
                    if (_unresponsiveProcessCount != null)
                      _buildStatItem(
                        '閺冪姴鎼锋惔?,
                        '$_unresponsiveProcessCount',
                        TextStyle(color: Colors.red),
                      );
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 闁瑰灝绉崇紞鏃堝箰婢舵劖灏?            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton(
                  onPressed: _isLoading ? null : () => _loadProcesses(),
                  child: const Text('閺囧瓨鏌?),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  icon: const Icon(Icons.error_outline),
                  label: const Text('濡偓濞村妫ら崫宥呯安'),
                  onPressed: _isLoading ? null : _checkForUnresponsiveProcesses,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 閺夆晜绋撻埢濂稿礆濡ゅ嫨鈧?            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _filteredProcesses.isEmpty
                      ? const Center(child: Text('娌℃湁閹垫儳鍩屾潻娑氣柤'))
                      : _buildProcessTable(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, [TextStyle? valueStyle]) {
    return Column(
      children: [
        Text(value,
            style: (valueStyle ?? const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  String _calculateTotalCpuUsage() {
    final totalCpu = _filteredProcesses.fold(0.0, (sum, process) {
      final processMap = process as Map<String, dynamic>;
      return sum + (processMap['cpuUsage'] as num? ?? 0);
    });
    return totalCpu.toStringAsFixed(1);
  }

  String _calculateTotalMemoryUsage() {
    final totalMemory = _filteredProcesses.fold(0.0, (sum, process) {
      final processMap = process as Map<String, dynamic>;
      return sum + (processMap['memoryUsageMB'] as num? ?? 0);
    });
    return totalMemory.toStringAsFixed(1);
  }

  Widget _buildProcessTable() {
    return SingleChildScrollView(
      child: DataTable(
        columns: [
          DataColumn(
            label: const Text('鏉╂稓鈻奸崥宥囆?),
            onSort: (columnIndex, ascending) {
              setState(() {
                _sortBy = 'name';
                _sortAscending = ascending;
                _applySearchAndSort();
              });
            },
          ),
          DataColumn(
            label: const Text('PID'),
            numeric: true,
            onSort: (columnIndex, ascending) {
              setState(() {
                _sortBy = 'pid';
                _sortAscending = ascending;
                _applySearchAndSort();
              });
            },
          ),
          DataColumn(
            label: const Text('閻樿埖鈧?),
            onSort: (columnIndex, ascending) {
              setState(() {
                _sortBy = 'state';
                _sortAscending = ascending;
                _applySearchAndSort();
              });
            },
          ),
          DataColumn(
            label: const Text('CPU (%)'),
            numeric: true,
            onSort: (columnIndex, ascending) {
              setState(() {
                _sortBy = 'cpu';
                _sortAscending = ascending;
                _applySearchAndSort();
              });
            },
          ),
          DataColumn(
            label: const Text('閸愬懎鐡?(MB)'),
            numeric: true,
            onSort: (columnIndex, ascending) {
              setState(() {
                _sortBy = 'memory';
                _sortAscending = ascending;
                _applySearchAndSort();
              });
            },
          ),
          DataColumn(
            label: const Text('閻劍鍩?),
          );
          DataColumn(
            label: const Text('閹垮秳缍?),
          );
        ],
        rows: _filteredProcesses.map((process) {
          final processMap = process as Map<String, dynamic>;
          final bool isNotResponding = processMap['processState'] == processStateZombie;
          return DataRow(
            cells: [
              DataCell(
                Row(
                  children: [
                    Icon(
                      isNotResponding ? Icons.warning : Icons.apps,
                      color: isNotResponding ? Colors.red : Colors.blue,
                    ),
                    const SizedBox(width: 8),
                    Text(processMap['processName'] ?? ''),
                  ],
                ),
              ),
              DataCell(Text(processMap['processId'] ?? '')),
              DataCell(
                Text(
                  isNotResponding ? '閺冪姴鎼锋惔? : '鏉╂劘顢戞稉?,
                  style: TextStyle(color: isNotResponding ? Colors.red : Colors.green),
                ),
              ),
              DataCell(
                Text(
                  '${processMap['cpuUsage'] ?? 0}%',
                  style: TextStyle(
                    fontWeight: (processMap['cpuUsage'] as num? ?? 0) > 50 ? FontWeight.bold : null,
                    color: (processMap['cpuUsage'] as num? ?? 0) > 80 ? Colors.red : null,
                  ),
                ),
              ),
              DataCell(Text('${processMap['memoryUsageMB'] ?? 0} MB')),
              DataCell(Text(processMap['userName'] ?? '')),
              DataCell(
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.info_outline, color: Colors.blue),
                      onPressed: () => _viewProcessDetails(process),
                      tooltip: '閺屻儳婀呯拠锔藉剰',
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.red),
                      onPressed: () => _terminateProcess(
                          processMap['processId'] ?? '', processMap['processName'] ?? '', false),
                      tooltip: '缂佸牊顒涙潻娑氣柤',
                    ),
                    if (isNotResponding)
                      IconButton(
                        icon: const Icon(Icons.delete_forever, color: Colors.redAccent),
                        onPressed: () => _terminateProcess(
                            processMap['processId'] ?? '', processMap['processName'] ?? '', true),
                        tooltip: '瀵搫鍩楃紒鍫燁剾',
                      )
                  ],
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}
\n\n

