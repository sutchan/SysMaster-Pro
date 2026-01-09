// 鏂囦欢 dashboard_screen.dart
// 鐗堟湰: 1.0.13
// 鏇存柊鏃ユ湡: 2026-01-04
// 浣滆€? Sut
// 鎻忚堪: 浠〃鐩樺睆骞曠粍浠讹紝鐢ㄤ簬鏄剧ず绯荤粺姒傝淇℃伅锛屽寘鍚疄鏃舵€ц兘鏇茬嚎鍥撅紝鏀寔鍙抽敭鑿滃崟璁剧疆

import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import '../modules/system_info_monitor.dart';
import '../modules/performance_monitor.dart';
import '../modules/disk_space_analyzer.dart';
import '../modules/log_manager.dart';

import 'package:fl_chart/fl_chart.dart';

/// 浠〃鐩樺睆骞?class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  DashboardScreenState createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  /// 绯荤粺淇℃伅鐩戞帶鍣ㄥ疄渚?  final SystemInfoMonitor _systemInfoMonitor = SystemInfoMonitor();

  /// 鎬ц兘鐩戞帶鍣ㄥ疄渚?  final PerformanceMonitor _performanceMonitor = PerformanceMonitor();

  /// 纾佺洏绌洪棿鍒嗘瀽鍣ㄥ疄渚?  final DiskSpaceAnalyzer _diskSpaceAnalyzer = DiskSpaceAnalyzer();

  /// 鏃ュ織绠＄悊鍣ㄥ疄渚?  final LogManager _logManager = LogManager();

  /// 绯荤粺淇℃伅
  /// CPU 浣跨敤鐜?  double _cpuUsage = 0.0;

  /// 鍐呭瓨浣跨敤鐜?  double _memoryUsage = 0.0;

  /// 纾佺洏浣跨敤鐜?  double _diskUsage = 0.0;

  /// 缃戠粶浣跨敤鐜?  double _networkUsage = 0.0;

  /// GPU 浣跨敤鐜?  double _gpuUsage = 0.0;

  /// 鍘嗗彶鏁版嵁鍒楄〃锛岀敤浜庣粯鍒跺浘琛?  List<double> _cpuHistory = [];
  List<double> _memoryHistory = [];
  List<double> _diskHistory = [];
  List<double> _networkHistory = [];
  List<double> _gpuHistory = [];

  /// 鏈€澶у巻鍙叉暟鎹偣鏁伴噺
  int _maxDataPoints = 120;

  /// 鏄惁鏄剧ず缃戞牸绾?  bool _showGridLines = true;

  /// 鏄惁鏄剧ず鏁版嵁鐐?  bool _showDataPoints = false;

  /// 鍥捐〃鏇茬嚎骞虫粦搴?  bool _isCurved = true;

  /// 鍥捐〃棰滆壊閰嶇疆
  Map<String, Color> _chartColors = {
    'cpu': Colors.lightBlue,
    'memory': Colors.lightGreen,
    'disk': Colors.orange,
    'network': Colors.purple,
    'gpu': Colors.pink,
  };

  /// 鏇存柊闂撮殧锛堟绉掞級
  int _updateInterval = 1000;

  /// 鏃堕棿鑼冨洿閫夐」锛堢锛?  List<int> _timeRangeOptions = [30, 60, 120, 300, 600];

  /// 閫変腑鐨勬椂闂磋寖鍥?  int _selectedTimeRange = 120;

  /// 鍙抽敭鑿滃崟鏄剧ず浣嶇疆
  Offset? _contextMenuPosition;

  /// 鏄剧ず鍙抽敭鑿滃崟
  bool _showContextMenu = false;

  /// 褰撳墠閫変腑鐨勬€ц兘鎸囨爣绫诲瀷
  String _selectedMetric = 'cpu';

  /// 鏄剧ず鍙抽敭鑿滃崟
  void _openContextMenu(dynamic event, String chartType) {
    Offset position;
    if (event is TapDownDetails) {
      position = event.globalPosition;
    } else if (event is PointerDownEvent) {
      position = Offset(event.position.dx, event.position.dy);
    } else {
      return;
    }
    setState(() {
      _contextMenuPosition = position;
      _showContextMenu = true;
    });
  }

  @override
  void initState() {
    super.initState();
    _loadDashboardInfo();
    _startMonitoring();
  }

  @override
  void dispose() {
    _stopMonitoring();
    // 娓呯┖缂撳瓨锛岄伩鍏嶅唴瀛樻硠婕?    _chartDataCache.clear();
    super.dispose();
  }

  /// 鍔犺浇浠〃鐩樹俊鎭?  Future<void> _loadDashboardInfo() async {
    try {
      // 骞惰鍔犺浇鍚勭绯荤粺淇℃伅
      final systemOverviewFuture = _systemInfoMonitor.getSystemOverview();
      final diskInfoFuture = _diskSpaceAnalyzer.getDiskInfo();

      final results = await Future.wait([systemOverviewFuture, diskInfoFuture]);

      setState(() {
        final List<dynamic> disks = results[1] as List;
        if (disks.isNotEmpty) {
          // 浣跨敤姝ｇ‘鐨勭被鍨嬭浆鎹紝diskInfo杩斿洖鐨勬槸DiskInfo绫诲瀷
          final disk = disks[0];
          // 妫€鏌isk鏄惁鏈塼otalSize鍜寀sedSize灞炴€?          if (disk is Map &&
              disk.containsKey('totalSize') &&
              disk.containsKey('usedSize')) {
            final totalSize = disk['totalSize'] as double;
            final usedSize = disk['usedSize'] as double;
            if (totalSize > 0) {
              _diskUsage = (usedSize / totalSize) * 100;
            }
          } else {
            // 鐩存帴璁块棶灞炴€э紝閫傜敤浜嶥iskInfo绫?            final totalSize = double.tryParse(disk.totalSize.toString()) ?? 0.0;
            final usedSize = double.tryParse(disk.usedSize.toString()) ?? 0.0;
            if (totalSize > 0) {
              _diskUsage = (usedSize / totalSize) * 100;
            }
          }
        }
      });
    } catch (e) {
      await _logManager.logError('鍔犺浇浠〃鐩樹俊鎭け璐? $e', 'DashboardScreen');
    }
  }

  /// 寮€濮嬬洃鎺х郴缁熸€ц兘
  void _startMonitoring() {
    // 鍒濆鍖栨€ц兘鐩戞帶鍣?    _performanceMonitor.initialize().then((_) {
      // 鍚堝苟澶氫釜Stream鐨勬洿鏂帮紝鍑忓皯setState璋冪敤娆℃暟
      _periodicSubscription =
          Stream<void>.periodic(Duration(milliseconds: 100)).listen((_) {
        setState(() {
          // 杩欓噷涓嶉渶瑕佸仛浠讳綍浜嬫儏锛屽彧鏄负浜嗗畾鏈熷埛鏂癠I
        });
      });

      // 鐩戝惉 CPU 浣跨敤鐜囧彉鍖?      _performanceMonitor.cpuDataStream.listen((data) {
        _cpuUsage = data.usage;
        _addDataPoint(_cpuHistory, _cpuUsage);
      });

      // 鐩戝惉鍐呭瓨浣跨敤鐜囧彉鍖?      _performanceMonitor.memoryDataStream.listen((data) {
        _memoryUsage = data.usage;
        _addDataPoint(_memoryHistory, _memoryUsage);
      });

      // 鐩戝惉纾佺洏浣跨敤鐜囧彉鍖?      _performanceMonitor.diskDataStream.listen((data) {
        _diskUsage = data.utilization;
        _addDataPoint(_diskHistory, _diskUsage);
      });

      // 鐩戝惉缃戠粶浣跨敤鐜囧彉鍖?      _performanceMonitor.networkDataStream.listen((data) {
        // 绠€鍖栧鐞嗭紝浣跨敤涓嬭浇閫熷害鍜屼笂浼犻€熷害鐨勬€诲拰浣滀负缃戠粶浣跨敤鐜?        _networkUsage =
            (data.downloadSpeed + data.uploadSpeed) / 100000; // 杞崲涓虹櫨鍒嗘瘮
        _networkUsage = _networkUsage.clamp(0.0, 100.0);
        _addDataPoint(_networkHistory, _networkUsage);
      });

      // 鐩戝惉GPU浣跨敤鐜囧彉鍖?      _performanceMonitor.gpuDataStream.listen((data) {
        _gpuUsage = data.usage;
        _addDataPoint(_gpuHistory, _gpuUsage);
      });
    });
  }

  /// 瀛樺偍Stream璁㈤槄
  StreamSubscription? _periodicSubscription;

  /// 鍋滄鐩戞帶绯荤粺鎬ц兘
  void _stopMonitoring() {
    _periodicSubscription?.cancel();
    _performanceMonitor.close();
  }

  /// 娣诲姞鏁版嵁鐐瑰埌鍘嗗彶鏁版嵁鍒楄〃锛屽苟闄愬埗鍒楄〃澶у皬
  void _addDataPoint(List<double> dataList, double value) {
    dataList.add(value);
    if (dataList.length > _maxDataPoints) {
      dataList.removeAt(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      body: GestureDetector(
        onTap: () {
          // 鐐瑰嚮澶栭儴鍖哄煙锛屽叧闂彸閿彍鍗?          _hideContextMenu();
        },
        child: Stack(
          children: [
            Row(
              children: [
                // 宸︿晶绯荤粺姒傝闈㈡澘
                Container(
                  width: 280,
                  padding: const EdgeInsets.all(16.0),
                  color: const Color(0xFF1E1E1E),
                  child: _buildLeftPanel(),
                ),
                // 鍙充晶璇︾粏鍥捐〃闈㈡澘
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16.0),
                    color: const Color(0xFF121212),
                    child: _buildRightPanel(),
                  ),
                ),
              ],
            ),
            // 鍙抽敭鑿滃崟
            if (_showContextMenu && _contextMenuPosition != null)
              Positioned(
                left: _contextMenuPosition!.dx,
                top: _contextMenuPosition!.dy,
                child: _buildContextMenu(),
              ),
          ],
        ),
      ),
    );
  }

  /// 鏋勫缓鍙抽敭鑿滃崟
  Widget _buildContextMenu() {
    return Container(
      width: 200,
      decoration: BoxDecoration(
        color: const Color(0xFF333333),
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: const Color(0xFF555555)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 棰滆壊璁剧疆
          _buildContextMenuItem(
            title: '棰滆壊璁剧疆',
            onTap: () {
              // 鎵撳紑棰滆壊閫夋嫨瀵硅瘽妗?              _showColorSelectionDialog();
            },
            icon: Icons.color_lens,
          ),
          // 閫熷害璁剧疆
          _buildContextMenuItem(
            title: '鏇存柊閫熷害',
            onTap: () {
              // 鎵撳紑閫熷害閫夋嫨瀵硅瘽妗?              _showSpeedSelectionDialog();
            },
            icon: Icons.speed,
          ),
          // 鏃堕棿鑼冨洿
          _buildContextMenuItem(
            title: '鏃堕棿鑼冨洿',
            onTap: () {
              // 鎵撳紑鏃堕棿鑼冨洿閫夋嫨瀵硅瘽妗?              _showTimeRangeSelectionDialog();
            },
            icon: Icons.timer,
          ),
          // 鏄剧ず缃戞牸绾?          _buildContextMenuItem(
            title: _showGridLines ? '闅愯棌缃戞牸绾? : '鏄剧ず缃戞牸绾?,
            onTap: () {
              setState(() {
                _showGridLines = !_showGridLines;
              });
              _hideContextMenu();
            },
            icon: _showGridLines ? Icons.grid_on : Icons.grid_off,
          ),
          // 鏄剧ず鏁版嵁鐐?          _buildContextMenuItem(
            title: _showDataPoints ? '闅愯棌鏁版嵁鐐? : '鏄剧ず鏁版嵁鐐?,
            onTap: () {
              setState(() {
                _showDataPoints = !_showDataPoints;
              });
              _hideContextMenu();
            },
            icon: _showDataPoints
                ? Icons.remove_red_eye
                : Icons.remove_red_eye_outlined,
          ),
          // 鏇茬嚎骞虫粦搴?          _buildContextMenuItem(
            title: _isCurved ? '绾挎€ф洸绾? : '骞虫粦鏇茬嚎',
            onTap: () {
              setState(() {
                _isCurved = !_isCurved;
              });
              _hideContextMenu();
            },
            icon: Icons.show_chart,
          ),
        ],
      ),
    );
  }

  /// 鏋勫缓鍙抽敭鑿滃崟椤?  Widget _buildContextMenuItem({
    required String title,
    required VoidCallback onTap,
    required IconData icon,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Row(
          children: [
            Icon(icon, size: 16, color: Colors.white),
            const SizedBox(width: 8.0),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(color: Colors.white, fontSize: 14.0),
              ),
            ),
          ],
        ),
      ),
      onHover: (hovered) {
        setState(() {
          // 鍙互娣诲姞鎮仠鏁堟灉
        });
      },
    );
  }

  /// 鏄剧ず棰滆壊閫夋嫨瀵硅瘽妗?  void _showColorSelectionDialog() {
    _hideContextMenu();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('閫夋嫨鍥捐〃棰滆壊', style: TextStyle(color: Colors.white)),
          backgroundColor: const Color(0xFF333333),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 棰滆壊閫夋嫨閫夐」
              _buildColorOption('CPU', _chartColors['cpu'] ?? Colors.lightBlue),
              _buildColorOption(
                '鍐呭瓨',
                _chartColors['memory'] ?? Colors.lightGreen,
              ),
              _buildColorOption('纾佺洏', _chartColors['disk'] ?? Colors.orange),
              _buildColorOption('缃戠粶', _chartColors['network'] ?? Colors.purple),
              _buildColorOption('GPU', _chartColors['gpu'] ?? Colors.pink),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('鍏抽棴', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  /// 鏋勫缓棰滆壊閫夋嫨閫夐」
  Widget _buildColorOption(String title, Color currentColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Colors.white)),
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                color: currentColor,
                margin: const EdgeInsets.only(right: 12.0),
              ),
              DropdownButton<Color>(
                value: currentColor,
                onChanged: (Color? newValue) {
                  if (newValue != null) {
                    setState(() {
                      _chartColors[title.toLowerCase()] = newValue;
                    });
                  }
                },
                dropdownColor: const Color(0xFF444444),
                style: const TextStyle(color: Colors.white),
                items: [
                  DropdownMenuItem(
                    value: Colors.lightBlue,
                    child: Text(
                      '娴呰摑鑹?,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  DropdownMenuItem(
                    value: Colors.lightGreen,
                    child: Text(
                      '娴呯豢鑹?,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  DropdownMenuItem(
                    value: Colors.orange,
                    child: Text(
                      '姗欒壊',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  DropdownMenuItem(
                    value: Colors.purple,
                    child: Text(
                      '绱壊',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  DropdownMenuItem(
                    value: Colors.pink,
                    child: Text(
                      '绮夎壊',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  DropdownMenuItem(
                    value: Colors.red,
                    child: Text(
                      '绾㈣壊',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  DropdownMenuItem(
                    value: Colors.yellow,
                    child: Text(
                      '榛勮壊',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  DropdownMenuItem(
                    value: Colors.cyan,
                    child: Text(
                      '闈掕壊',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 鏄剧ず閫熷害閫夋嫨瀵硅瘽妗?  void _showSpeedSelectionDialog() {
    _hideContextMenu();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('閫夋嫨鏇存柊閫熷害', style: TextStyle(color: Colors.white)),
          backgroundColor: const Color(0xFF333333),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 閫熷害閫夋嫨閫夐」
              _buildSpeedOption('1绉?, 1000),
              _buildSpeedOption('500姣', 500),
              _buildSpeedOption('200姣', 200),
              _buildSpeedOption('100姣', 100),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('鍏抽棴', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  /// 鏋勫缓閫熷害閫夋嫨閫夐」
  Widget _buildSpeedOption(String title, int speed) {
    final bool isSelected = _updateInterval == speed;
    return InkWell(
      onTap: () {
        setState(() {
          _updateInterval = speed;
        });
        // 閲嶅惎鐩戞帶浠ュ簲鐢ㄦ柊鐨勬洿鏂伴棿闅?        _stopMonitoring();
        _startMonitoring();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        decoration: BoxDecoration(color: const Color(0xFF333333)),
        child: Row(
          children: [
            // 鑷畾涔夊崟閫夋寜閽?            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Colors.white : Colors.grey,
                  width: isSelected ? 6 : 2,
                ),
              ),
            ),
            const SizedBox(width: 8.0),
            Text(title, style: const TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );
  }

  /// 鏄剧ず鏃堕棿鑼冨洿閫夋嫨瀵硅瘽妗?  void _showTimeRangeSelectionDialog() {
    _hideContextMenu();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('閫夋嫨鏃堕棿鑼冨洿', style: TextStyle(color: Colors.white)),
          backgroundColor: const Color(0xFF333333),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 鏃堕棿鑼冨洿閫夋嫨閫夐」
              for (final timeRange in _timeRangeOptions)
                _buildTimeRangeOption(timeRange),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('鍏抽棴', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  /// 鏋勫缓鏃堕棿鑼冨洿閫夋嫨閫夐」
  Widget _buildTimeRangeOption(int timeRange) {
    final bool isSelected = _selectedTimeRange == timeRange;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedTimeRange = timeRange;
          // 鏇存柊鏈€澶ф暟鎹偣鏁伴噺
          _maxDataPoints = timeRange;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: const Color(0xFF333333),
        ),
        child: Row(
          children: [
            // 鑷畾涔夊崟閫夋寜閽?            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Colors.white : Colors.grey,
                  width: isSelected ? 6 : 2,
                ),
              ),
            ),
            const SizedBox(width: 8.0),
            Text('${timeRange}绉?, style: const TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );
  }

  /// 闅愯棌鍙抽敭鑿滃崟
  void _hideContextMenu() {
    setState(() {
      _showContextMenu = false;
      _contextMenuPosition = null;
    });
  }

  /// 鏋勫缓宸︿晶闈㈡澘锛堢郴缁熸瑙堬級
  Widget _buildLeftPanel() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '鎬ц兘',
            style: TextStyle(
              fontSize: 18.0,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16.0),

          // CPU 浣跨敤鐜囧崱鐗?          _buildPerformanceTile(
            title: 'CPU',
            usage: _cpuUsage,
            value: '${_cpuUsage.toStringAsFixed(1)}%',
            color: Colors.lightBlue,
          ),
          const SizedBox(height: 16.0),

          // 鍐呭瓨浣跨敤鐜囧崱鐗?          _buildPerformanceTile(
            title: '鍐呭瓨',
            usage: _memoryUsage,
            value: '${_memoryUsage.toStringAsFixed(1)}%',
            color: Colors.lightGreen,
          ),
          const SizedBox(height: 16.0),

          // 纾佺洏浣跨敤鐜囧崱鐗?          _buildPerformanceTile(
            title: '纾佺洏',
            usage: _diskUsage,
            value: '${_diskUsage.toStringAsFixed(1)}%',
            color: Colors.orange,
          ),
          const SizedBox(height: 16.0),

          // 缃戠粶浣跨敤鐜囧崱鐗?          _buildPerformanceTile(
            title: '缃戠粶',
            usage: _networkUsage,
            value: '${_networkUsage.toStringAsFixed(1)}%',
            color: Colors.purple,
          ),
          const SizedBox(height: 16.0),

          // GPU 浣跨敤鐜囧崱鐗?          _buildPerformanceTile(
            title: 'GPU',
            usage: _gpuUsage,
            value: '${_gpuUsage.toStringAsFixed(1)}%',
            color: Colors.pink,
          ),
        ],
      ),
    );
  }

  /// 鏋勫缓鍙充晶闈㈡澘锛堣缁嗗浘琛級
  Widget _buildRightPanel() {
    // 鏍规嵁閫変腑鐨勬寚鏍囪幏鍙栨爣棰?    String getMetricTitle(String metric) {
      switch (metric) {
        case 'cpu':
          return 'CPU';
        case 'memory':
          return '鍐呭瓨';
        case 'disk':
          return '纾佺洏';
        case 'network':
          return '缃戠粶';
        case 'gpu':
          return 'GPU';
        default:
          return 'CPU';
      }
    }

    // 鑾峰彇褰撳墠浣跨敤鐜?    double getCurrentUsage(String metric) {
      switch (metric) {
        case 'cpu':
          return _cpuUsage;
        case 'memory':
          return _memoryUsage;
        case 'disk':
          return _diskUsage;
        case 'network':
          return _networkUsage;
        case 'gpu':
          return _gpuUsage;
        default:
          return 0.0;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              getMetricTitle(_selectedMetric),
              style: const TextStyle(
                fontSize: 18.0,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const Text(
              '100%',
              style: TextStyle(fontSize: 16.0, color: Colors.white),
            ),
          ],
        ),
        const SizedBox(height: 8.0),
        Expanded(
          child: Card(
            color: const Color(0xFF1A1A1A),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: _buildMetricGraph(_selectedMetric),
            ),
          ),
        ),
        const SizedBox(height: 16.0),

        // 褰撳墠鎸囨爣璇︾粏淇℃伅
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${getCurrentUsage(_selectedMetric).toStringAsFixed(1)}% 浣跨敤鐜?,
              style: const TextStyle(fontSize: 14.0, color: Colors.white),
            ),
            Text(
              '${DateTime.now().hour}:${DateTime.now().minute}:${DateTime.now().second}',
              style: const TextStyle(fontSize: 14.0, color: Colors.grey),
            ),
          ],
        ),
      ],
    );
  }

  /// 鏋勫缓鎬ц兘鎸囨爣鍗＄墖
  Widget _buildPerformanceTile({
    required String title,
    required double usage,
    required String value,
    required Color color,
  }) {
    // 鏍规嵁鏍囬閫夋嫨瀵瑰簲鐨勫巻鍙叉暟鎹垪琛?    List<double> dataList;
    switch (title) {
      case 'CPU':
        dataList = _cpuHistory;
        break;
      case '鍐呭瓨':
        dataList = _memoryHistory;
        break;
      case '纾佺洏':
        dataList = _diskHistory;
        break;
      case '缃戠粶':
        dataList = _networkHistory;
        break;
      case 'GPU':
        dataList = _gpuHistory;
        break;
      default:
        dataList = [];
    }

    // 灏嗗巻鍙叉暟鎹浆鎹负FlSpot鍒楄〃锛岀敤浜庣粯鍒跺浘琛?    List<FlSpot> chartData;
    if (dataList.isNotEmpty) {
      chartData = _convertToFlSpots(dataList, title.toLowerCase());
    } else {
      // 濡傛灉杩樻病鏈夌湡瀹炴暟鎹紝浣跨敤妯℃嫙鏁版嵁
      chartData = _generateMockChartData(30, maxValue: 100);
    }

    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D2D),
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(
          color: _selectedMetric == title.toLowerCase()
              ? Colors.white
              : const Color(0xFF444444),
          width: _selectedMetric == title.toLowerCase() ? 2.0 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14.0,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14.0,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8.0),
          SizedBox(
            height: 40,
            child: GestureDetector(
              onTap: () {
                // 鐐瑰嚮灏忓浘琛紝鍒囨崲鍙充晶澶у浘琛?                setState(() {
                  _selectedMetric = title.toLowerCase();
                });
              },
              onSecondaryTapDown: (details) {
                // 鍙抽敭鐐瑰嚮锛屾樉绀鸿彍鍗?                _openContextMenu(details, title.toLowerCase());
              },
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  minX: 0,
                  maxX: chartData.length.toDouble() - 1,
                  minY: 0,
                  maxY: 100,
                  lineBarsData: [
                    LineChartBarData(
                      spots: chartData,
                      isCurved: _isCurved,
                      barWidth: 2,
                      color: color,
                      dotData: FlDotData(show: _showDataPoints),
                      belowBarData: BarAreaData(
                        show: true,
                        color: color.withValues(alpha: 0.2),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 鏋勫缓鎸囧畾鎸囨爣鐨勮缁嗗浘琛?  Widget _buildMetricGraph(String metric) {
    // 鏍规嵁鎸囨爣绫诲瀷鑾峰彇瀵瑰簲鐨勫巻鍙叉暟鎹?    List<double> historyData;
    switch (metric) {
      case 'cpu':
        historyData = _cpuHistory;
        break;
      case 'memory':
        historyData = _memoryHistory;
        break;
      case 'disk':
        historyData = _diskHistory;
        break;
      case 'network':
        historyData = _networkHistory;
        break;
      case 'gpu':
        historyData = _gpuHistory;
        break;
      default:
        historyData = _cpuHistory;
    }

    // 浣跨敤鐪熷疄鏁版嵁锛屽鏋滄病鏈夊垯浣跨敤妯℃嫙鏁版嵁
    List<FlSpot> chartData;
    if (historyData.isNotEmpty) {
      chartData = _convertToFlSpots(historyData, metric);
    } else {
      chartData = _generateMockChartData(120);
    }

    return Listener(
      onPointerDown: (event) {
        if (event.kind == PointerDeviceKind.mouse &&
            event.buttons == kSecondaryMouseButton) {
          // 鍙抽敭鐐瑰嚮锛屾樉绀鸿彍鍗?          _openContextMenu(event, metric);
        }
      },
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: _showGridLines,
            drawHorizontalLine: true,
            drawVerticalLine: true,
            horizontalInterval: 20,
            verticalInterval: 20,
            getDrawingHorizontalLine: (value) {
              return FlLine(color: Color(0xFF333333), strokeWidth: 1);
            },
            getDrawingVerticalLine: (value) {
              return FlLine(color: Color(0xFF333333), strokeWidth: 1);
            },
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              axisNameWidget: Text(
                '${_selectedTimeRange}绉?,
                style: TextStyle(color: Colors.grey),
              ),
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              axisNameWidget: Text(
                '浣跨敤鐜?(%)',
                style: TextStyle(color: Colors.grey),
              ),
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                interval: 20,
                getTitlesWidget: (value, meta) {
                  return Text(
                    '${value.toInt()}%',
                    style: TextStyle(color: Colors.grey),
                  );
                },
              ),
            ),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(
            show: true,
            border: Border.all(color: Color(0xFF444444)),
          ),
          minX: 0,
          maxX: chartData.length > 119 ? 119 : chartData.length.toDouble() - 1,
          minY: 0,
          maxY: 100,
          lineBarsData: [
            LineChartBarData(
              spots: chartData,
              isCurved: _isCurved,
              barWidth: 2,
              color: _chartColors[metric] ?? Color(0xFF4A90E2),
              dotData: FlDotData(show: _showDataPoints),
              belowBarData: BarAreaData(
                show: true,
                color: (_chartColors[metric] ?? Color(0xFF4A90E2))
                    .withValues(alpha: 0.2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 缂撳瓨杞崲鍚庣殑FlSpot鍒楄〃锛岄伩鍏嶉噸澶嶈绠?  Map<String, List<FlSpot>> _chartDataCache = {};

  /// 灏嗘暟鍊煎垪琛ㄨ浆鎹负FlSpot鍒楄〃锛岀敤浜庣粯鍒跺浘琛?  List<FlSpot> _convertToFlSpots(List<double> dataList, String key) {
    // 妫€鏌ョ紦瀛樹腑鏄惁宸叉湁缁撴灉
    if (_chartDataCache.containsKey(key) &&
        _chartDataCache[key]!.length == dataList.length) {
      return _chartDataCache[key]!;
    }

    final List<FlSpot> spots = [];
    for (int i = 0; i < dataList.length; i++) {
      spots.add(FlSpot(i.toDouble(), dataList[i]));
    }

    // 缂撳瓨缁撴灉
    _chartDataCache[key] = spots;
    return spots;
  }

  /// 鐢熸垚妯℃嫙鍥捐〃鏁版嵁锛堢敤浜庡垵濮嬫樉绀猴紝鐩村埌鏈夌湡瀹炴暟鎹級
  List<FlSpot> _generateMockChartData(
    int count, {
    double minValue = 0,
    double maxValue = 100,
  }) {
    final List<FlSpot> spots = [];
    final Random random = Random();
    double currentValue = (minValue + maxValue) / 2;

    for (int i = 0; i < count; i++) {
      currentValue += (random.nextDouble() - 0.5) * 10;
      currentValue = currentValue.clamp(minValue, maxValue);
      spots.add(FlSpot(i.toDouble(), currentValue));
    }

    return spots;
  }
}

