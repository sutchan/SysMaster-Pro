import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/cleanup_history.dart';
import '../utils/log_manager.dart';
import '../widgets/glassmorphism_card.dart';
import '../widgets/app_bar.dart';
import '../widgets/drawer.dart';
import '../widgets/chart_widget.dart';
import 'dart:math';

class CleanupHistoryScreen extends StatefulWidget {
  @override
  _CleanupHistoryScreenState createState() => _CleanupHistoryScreenState();
}

class _CleanupHistoryScreenState extends State<CleanupHistoryScreen> {
  List<CleanupHistoryItem> _historyItems = [];
  Map<String, dynamic> _statistics = {};
  bool _isLoading = true;
  bool _isRefreshing = false;
  String _selectedFilter = 'all'; // all, quick, deep, custom
  List<CleanupHistoryItem> _filteredItems = [];
  DateTimeRange? _dateRange;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  /// 闁告梻濮惧ù鍥ㄧ閻炲棝宕㈤崱妤€钑夐悹浣规緲缂?  Future<void> _loadHistory() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final historyManager = CleanupHistoryManager();
      final items = await historyManager.getHistory();
      final stats = await historyManager.getStatistics();

      setState(() {
        _historyItems = items;
        _statistics = stats;
        _filteredItems = items;
        _isLoading = false;
      });

      LogManager.log('闁告梻濮惧ù鍥ㄧ閻炲棝宕㈤崱妤€钑夐悹浣规緲缂嶅秵鍨氶崝鐔兼晬鐏炶棄褰?{items.length}闁哄銈庡敹鐟?, level: LogLevel.info);
    } catch (e) {
      LogManager.log('闁告梻濮惧ù鍥ㄧ閻炲棝宕㈤崱妤€钑夐悹浣规緲缂嶅秹鏁婄拠? $e', level: LogLevel.error);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('闁告梻濮惧ù鍥储閸℃钑夐悹浣规緲缂嶅秹鏁婄拠? $e')),
      );
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// 閺囧瓨鏌婇柛妯烘瑜板墎鎷嬮弶璺ㄧЭ
  Future<void> _refreshHistory() async {
    if (_isRefreshing) return;

    setState(() {
      _isRefreshing = true;
    });

    await _loadHistory();

    setState(() {
      _isRefreshing = false;
    });
  }

  /// 閹煎瓨姊婚弫銈囩驳濞戔懇鍋撴径濠冪彜
  void _applyFilters() {
    setState(() {
      _filteredItems = _historyItems.where((item) {
        // 缂侇偉顕ч悗椋庣驳濞戔懇鍋?        bool typeMatch = _selectedFilter == 'all' || item.cleanupType == _selectedFilter;

        // 闁哄啨鍎插﹢锟犳嚑閸愩劍绾紒娑欑洴閳?        bool dateMatch = _dateRange == null ||
            (item.timestamp.isAfter(_dateRange!.start.subtract(Duration(days: 1))) &&
                item.timestamp.isBefore(_dateRange!.end.add(Duration(days: 1))));

        return typeMatch && dateMatch;
      }).toList();
    });
  }

  /// 濠㈣泛瀚幃濠勭尵鐠囪尙鈧绮靛☉鈶╁亾婢跺﹤缍侀柛?  void _onTypeFilterChanged(String filter) {
    _selectedFilter = filter;
    _applyFilters();
  }

  /// 濠㈣泛瀚幃濠囧籍閵夛附鍩傞柤鐓庡暙濞插潡鏌呮径瀣仴
  Future<void> _selectDateRange() async {
    final DateTime now = DateTime.now();
    final DateTime initialStart = DateTime(now.year, now.month, 1);
    final DateTime initialEnd = now;

    final result = await showDateRangePicker(
      context: context,
      initialDateRange: _dateRange ?? DateTimeRange(start: initialStart, end: initialEnd),
      firstDate: DateTime(2020),
      lastDate: now,
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            primaryColor: Colors.blue,
            accentColor: Colors.blueAccent,
            colorScheme: ColorScheme.dark(primary: Colors.blue),
            buttonTheme: ButtonThemeData(textTheme: ButtonTextTheme.primary),
          ),
          child: child ?? Container(),
        );
      },
    );

    if (result != null) {
      setState(() {
        _dateRange = result;
      });
      _applyFilters();
    }
  }

  /// 婵炴挸鎳樺▍搴ㄥ籍閵夛附鍩傜紒娑欑洴閳?  void _clearDateFilter() {
    setState(() {
      _dateRange = null;
    });
    _applyFilters();
  }

  /// 闁告帞濞€濞呭酣宕￠弴姘跺殝闁告ê妫楄ぐ鍓佹媼閺夎法绉?  Future<void> _deleteHistoryItem(String id) async {
    final confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('缁绢収鍠涢濠氬礆閻樼粯鐝?),
        content: Text('缁绢収鍠栭悾鍓ф啺娴ｇ鐏╅梻鍕╁€涚换鏍级閳╁啰顏搁柣鐐叉椤斿洩銇愰弴鐐村亱闁?),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('鍙栨秷'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('闁告帞濞€濞?),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final historyManager = CleanupHistoryManager();
        await historyManager.deleteHistoryItem(id);
        await _loadHistory(); // 闂佹彃绉甸弻濠囧礉閻樼儤绁伴柛妯烘瑜板墎鎷嬮弶璺ㄧЭ
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('闁告帞濞€濞呭孩鍨氶崝?)),
        );
      } catch (e) {
        LogManager.log('闁告帞濞€濞呭酣宕㈤崱妤€钑夐悹浣规緲缂嶅秹鏁婄拠? $e', level: LogLevel.error);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('闁告帞濞€濞呭酣鏁婄拠? $e')),
        );
      }
    }
  }

  /// 婵炴挸鎳愰埞鏍箥閳ь剟寮垫径濠傚潑闁告瑨灏鍥亹?  Future<void> _clearAllHistory() async {
    final confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('缁绢収鍠涢璇层€掗崨顖楁晞'),
        content: Text('缁绢収鍠栭悾鍓ф啺娴ｅ湱顏哥紒宀€鍎ゆ晶宥夊嫉婢跺顏搁柣鐐叉椤斿洩銇愰弴鐐村亱闁挎稓鍠愰婵嬪箼瀹ュ嫮绋婂☉鎾崇Т瑜版煡骞侀姀鐙€妲婚柕?),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('鍙栨秷'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('婵炴挸鎳愰埞?),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final historyManager = CleanupHistoryManager();
        await historyManager.clearAllHistory();
        await _loadHistory(); // 闂佹彃绉甸弻濠囧礉閻樼儤绁伴柛妯烘瑜板墎鎷嬮弶璺ㄧЭ
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('闁圭鍋撻柡鍫濐槸瀹稿宕ｉ懠棰濆敹鐟滅増娲栭崙鈥炽€掗崨顖楁晞')),
        );
      } catch (e) {
        LogManager.log('婵炴挸鎳愰埞鏍储閸℃钑夐悹浣规緲缂嶅秹鏁婄拠? $e', level: LogLevel.error);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('婵炴挸鎳愰埞鏍晩鐠? $e')),
        );
      }
    }
  }

  /// 闁哄秶鍘х槐锟犲礌閺嵮呮憻闁煎搫鍊归弳?  String _formatBytes(int bytes) {
    if (bytes == 0) return '0 B';
    final k = 1024;
    final sizes = ['B', 'KB', 'MB', 'GB', 'TB'];
    final i = min((log(bytes) / log(k)).floor(), sizes.length - 1);
    return '${(bytes / pow(k, i)).toStringAsFixed(2)} ${sizes[i]}';
  }

  /// 闁兼儳鍢茶ぐ鍥ㄧ閻炲棛鐚剧拠鑼偓鐑芥儍閸曨垼鏉归柤?  Color _getCleanupTypeColor(String type) {
    switch (type) {
      case 'quick':
        return Colors.blue;
      case 'deep':
        return Colors.purple;
      case 'custom':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: '娓呯悊闁告ê妫楄ぐ鍓佹媼閺夎法绉?,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _isRefreshing ? null : _refreshHistory,
            tooltip: '閺囧瓨鏌婇柛妯烘瑜板墎鎷嬮弶璺ㄧЭ',
          ),
          IconButton(
            icon: Icon(Icons.delete_sweep),
            onPressed: _historyItems.isEmpty ? null : _clearAllHistory,
            tooltip: '婵炴挸鎳愰埞鏍箥閳ь剟寮垫径濠傚潑闁告瑨灏鍥亹?,
            color: _historyItems.isEmpty ? Colors.grey : Colors.red,
          ),
        ],
      ),
      drawer: CustomDrawer(),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1a2a3a),
              Color(0xFF111b27),
            ],
          ),
        ),
        child: _isLoading
            ? Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  // 缂備胶鍠曢鍛婄┍閳╁啩绱栭柛妤嬬磿婢?                  if (_statistics.isNotEmpty)
                    GlassmorphismCard(
                      margin: EdgeInsets.all(16.0),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('娓呯悊缂備胶鍠曢?, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _StatisticItem(
                                  label: '闁诡剛绮粩濠氭偠閸℃﹩鍋ч柡?,
                                  value: _statistics['totalCleanups']?.toString() ?? '0',
                                ),
                                _StatisticItem(
                                  label: '闂佹彃锕ラ弬浣虹矚濞差亝锛?,
                                  value: _formatBytes(_statistics['totalDiskSpaceFreed'] ?? 0),
                                ),
                                _StatisticItem(
                                  label: '娓呯悊鏂囦欢闁?,
                                  value: _statistics['totalJunkFiles']?.toString() ?? '0',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                  // 鏁版嵁闁搞儲宕橀妴?                  if (_historyItems.length >= 5)
                    GlassmorphismCard(
                      margin: EdgeInsets.symmetric(horizontal: 16.0),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('娓呯悊閻℃帒顑呮繛宥夋晬閸絿绠?婵炲棌妲勭槐?, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            SizedBox(height: 12),
                            Container(
                              height: 200,
                              child: ChartWidget(
                                data: _historyItems.take(5).toList().reversed,
                                onDataPointTap: (index) {
                                  // 闁绘劗鎳撻崵顕€宕堕幑鎰┾偓鍐╂殶閹诡噣鎮欓悷鏉胯濞寸姰鍎插Ο澶岀矆妤︽鍤婄紓浣告娣囧﹪骞?                                  LogManager.log('闁绘劗鎳撻崵顔界閸℃绂堥悶娑栧妽閺嗙喖骞戦鎯т化: $index', level: LogLevel.info);
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  SizedBox(height: 16),

                  // 缂佹稒鐩埀顒€顦▍?                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      children: [
                        // 缂侇偉顕ч悗椋庣驳濞戔懇鍋?                        Expanded(
                          child: GlassmorphismCard(
                            child: DropdownButtonFormField<String>(
                              value: _selectedFilter,
                              onChanged: _onTypeFilterChanged,
                              decoration: InputDecoration(
                                labelText: '娓呯悊缂侇偉顕ч悗?,
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                              ),
                              items: [
                                DropdownMenuItem(value: 'all', child: Text('闁稿繈鍔戦崕瀵哥尵鐠囪尙鈧?)),
                                DropdownMenuItem(value: 'quick', child: Text('闊浂鍋婇埀顒傚枑缁斿鎮?)),
                                DropdownMenuItem(value: 'deep', child: Text('婵烇絽宕€硅櫕绔婚悶?)),
                                DropdownMenuItem(value: 'custom', child: Text('闁煎浜滈悾鐐▕婢跺顏搁柣?)),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(width: 8.0),
                        // 闁哄啨鍎插﹢锟犳嚑閸愩劍绾梺顐㈩槹鐎?                        Expanded(
                          child: GlassmorphismCard(
                            child: TextButton.icon(
                              onPressed: _selectDateRange,
                              icon: Icon(Icons.calendar_today),
                              label: Text(_dateRange == null
                                  ? '闂侇偄顦扮€氥劑寮妷锔藉焸闁肩厧鍟ú?
                                  : '${DateFormat('MM/dd').format(_dateRange!.start)} - ${DateFormat('MM/dd').format(_dateRange!.end)}'),
                              style: TextButton.styleFrom(
                                alignment: Alignment.centerLeft,
                                padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
                                minimumSize: Size.fromHeight(48),
                              ),
                            ),
                          ),
                        ),
                        if (_dateRange != null)
                          IconButton(
                            icon: Icon(Icons.clear),
                            onPressed: _clearDateFilter,
                            tooltip: '婵炴挸鎳樺▍搴ㄥ籍閵夛附鍩傜紒娑欑洴閳?,
                            color: Colors.red,
                          ),
                      ],
                    ),
                  ),

                  SizedBox(height: 16),

                  // 闁告ê妫楄ぐ鍓佹媼閺夎法绉块柛鎺擃殙閵?                  Expanded(
                    child: _filteredItems.isEmpty
                        ? Center(child: Text('娌℃湁闁瑰灚鍎抽崺宀勫礌瑜版帒甯抽柣銊ュ缁斿鎮堕崱姘煎敹鐟?))
                        : ListView.builder(
                            itemCount: _filteredItems.length,
                            itemBuilder: (context, index) {
                              final item = _filteredItems[index];
                              return GlassmorphismCard(
                                margin: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                                child: ExpansionTile(
                                  title: Text(
                                    item.getCleanupTypeDisplayName(),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: _getCleanupTypeColor(item.cleanupType),
                                    ),
                                  ),
                                  subtitle: Text('${item.formatDateTime()} - 闂佹彃锕ラ弬?${_formatBytes(item.diskSpaceFreed)}'),
                                  trailing: IconButton(
                                    icon: Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _deleteHistoryItem(item.id),
                                    tooltip: '闁告帞濞€濞呭骸顫㈤妶鍫敹鐟?,
                                  ),
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.all(16.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          _DetailItem(label: '娓呯悊闁哄啫鐖煎Λ?, value: item.timestamp.toString()),
                                          _DetailItem(label: '娓呯悊缂侇偉顕ч悗?, value: item.getCleanupTypeDisplayName()),
                                          _DetailItem(label: '闁搞劌鍟┃鍥ㄦ瀮娴犲爼寮导鏉戞', value: '${item.junkFileCount} 濞?),
                                          _DetailItem(label: '婵炲鍔岄崬鐣屾偘閵娾斂鈧秹寮导鏉戞', value: '${item.registryKeyCount} 濞?),
                                          _DetailItem(label: '闁告凹鍨版慨鈺傘亜闁稓鍠橀柛?, value: '${item.startupItemCount} 濞?),
                                          _DetailItem(label: '闁哄牆绉存慨鐔稿濡搫顕?, value: '${item.serviceOptimizationCount} 濞?),
                                          _DetailItem(label: '闂佹彃锕ラ弬渚€宕橀崨顓犳憼', value: _formatBytes(item.memoryFreed)),
                                          _DetailItem(label: '闂佹彃锕ラ弬浣哄娴ｇ儤纾哥紒灞炬そ濡?, value: _formatBytes(item.diskSpaceFreed)),
                                          if (item.details.isNotEmpty)
                                            _DetailItem(label: '閻犲浄濡囩划蹇旂┍閳╁啩绱?, value: '闁绘劗鎳撻崵顕€寮婚妷褎绠?),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// 缂備胶鍠曢鍛婄┍閳╁啩绱栧銈呮贡缁秵绂?class _StatisticItem extends StatelessWidget {
  final String label;
  final String value;

  const _StatisticItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          value,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }
}

/// 閻犲浄闄勯崕蹇斻亜閸︻厾鐭嬪ù?class _DetailItem extends StatelessWidget {
  final String label;
  final String value;

  const _DetailItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.grey),
          ),
          Text(value),
        ],
      ),
    );
  }
}\n\n

