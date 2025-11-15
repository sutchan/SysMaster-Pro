import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';

/// 閸愬懎鐡ㄦ导妯哄妞ょ敻娼?- 閺傜櫊I鐠佹崘顓?class MemoryOptimizerScreen extends StatefulWidget {
  const MemoryOptimizerScreen({super.key});

  @override
  State<MemoryOptimizerScreen> createState() => _MemoryOptimizerScreenState();
}

class _MemoryOptimizerScreenState extends State<MemoryOptimizerScreen> {
  // 閸愬懎鐡ㄤ娇鐢ㄦ暟鎹?- 閹稿鍙嶶I鐠佹崘顓搁崶鎹愵啎缂? late int _totalMemory; // 64GB
  late int _usedMemory; // 42.5GB
  late int _availableMemory; // 20.5GB
  late int _compressedMemory; // 1.8GB 閸樺缂夐崘鍛摠
  late int _committedMemory; // 58.7GB 鐎圭寮惰ぐ浣圭閵堝懎鏁堕悗?  late int _peakCommittedMemory; // 73.2GB 鐎瑰嫭婢橀埀顒€鍚嬭ぐ浣圭閵堝懎鏁堕悗?  late int _cachedMemory; // 19.2GB 鐎规瓕灏欑槐锔锯偓娑櫭崬瀵糕偓?  late int _pagedPool; // 1.0GB 闁告帒妫濋妴澶岀磽閹惧啿鏆辨慨?  late int _nonPagedPool; // 1.6GB 闂傚牏鍋涢崹搴亜閻㈢數澶勯柛鎰级閻?  late double _speed; // 闂侇偆鍠庣€?  late double _usedCompression; // 鐎规瓕寮撴繛鍥偨閵娧勭暠闁告ê顑囩紓?  late double _hardFaultsPerSec; // 閻椻晝鎮婇崘鍛摠閻ㄥ嫭鏅犻梾婊勬殶

  // 閸愬懎鐡ㄧ搾瀣◢鏁版嵁 - 鐢熸垚60娑擃亞鍋ｉ惃鍕殶閹? List<double> _memoryTrendData = [];
  Timer? _timer;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _initializeData();
    _startMonitoring();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// 闁告帗绻傞～鎰板礌閺嵮冩暥閻庢稒蓱閺嗙喖骞?  void _initializeData() {
    // 闁告帗绻傞～鎰板礌閺嵮冩暥閻庢稒蓱閺嗙喖骞?    _totalMemory = 64 * 1024; // 64GB
    _usedMemory = 42500; // 42.5GB
    _availableMemory = 20500; // 20.5GB
    _compressedMemory = 1800; // 1.8GB 閸樺缂夐崘鍛摠
    _committedMemory = 58700; // 58.7GB 鐎圭寮惰ぐ浣圭閵堝懎鏁堕悗?    _peakCommittedMemory = 73200; // 73.2GB 鐎瑰嫭婢橀埀顒€鍚嬭ぐ浣圭閵堝懎鏁堕悗?    _cachedMemory = 19200; // 19.2GB 鐎规瓕灏欑槐锔锯偓娑櫭崬瀵糕偓?    _pagedPool = 1000; // 1.0GB 闁告帒妫濋妴澶岀磽閹惧啿鏆辨慨?    _nonPagedPool = 1600; // 1.6GB 闂傚牏鍋涢崹搴亜閻㈢數澶勯柛鎰级閻?    _speed = 2.0; // 闂侇偆鍠庣€?    _usedCompression = 2.0; // 鐎规瓕寮撴繛鍥偨閵娧勭暠闁告ê顑囩紓?    _hardFaultsPerSec = 3.0; // 閻椻晝鎮婇崘鍛摠閻ㄥ嫭鏅犻梾婊勬殶
    
    // 闁告帗绻傞～鎰板礌閺嵮冩暥閻庢稒顭堢粔濂稿礉閹稿孩娈堕柟璇″櫙缁辨繄鏁撻幋?0濞戞搩浜為崑锝夋晬鐏炶偐绠介柟闀愮濠€?2GB鐎归潻绠戣ぐ鍝ヤ焊韫囨挾鐣芥繛澶堝灩婵?    _memoryTrendData = List.generate(60, (_) => 
      42500 + (_random.nextDouble() * 1000 - 500)
    );
  }

  /// 閸氼垰濮╅崘鍛摠閻╂垶甯堕敍灞剧槨缁夋帗娲块弬棰佺濞? void _startMonitoring() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        _updateMemoryData();
      } else {
        timer.cancel();
      }
    });
  }

  /// 閺囧瓨鏌婇崘鍛摠鏁版嵁閿涘牊膩閹风噦绱?  void _updateMemoryData() {
    setState(() {
      // 濡剝瀚欓崘鍛摠浣跨敤閸欐ê瀵查敍灞芥躬42GB瀹革箑褰哥亸蹇撶畽閹藉棗濮?      _usedMemory = (42500 + (_random.nextDouble() * 1000 - 500)).round();
      _availableMemory = _totalMemory - _usedMemory;
      
      // 閺囧瓨鏌婇崘鍛摠鐡掑濞嶆暟鎹?      _memoryTrendData.removeAt(0);
      _memoryTrendData.add(_usedMemory.toDouble());
    });
  }

  /// 闁哄秶鍘х槐锟犲礌閺嵮冩暥閻庢稒蓱濡绮?  String _formatMemory(int mb) {
    return '${(mb / 1024).toStringAsFixed(1)} GB';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: const Text('閸愬懎鐡?, style: TextStyle(color: Colors.white, fontSize: 18)),
      ),
      body: SafeArea(
        child: Container(
          color: Colors.black,
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 妞ゅ爼鍎撮弰鍓с仛閹鍞寸€涙ê鎷拌ぐ鎾冲閸愬懎鐡ㄤ娇鐢ㄩ柌?             Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('閸愬懎鐡ㄤ娇鐢ㄩ柌?, style: TextStyle(color: Colors.white, fontSize: 16)),
                  Text(_formatMemory(_totalMemory), style: TextStyle(color: Colors.white, fontSize: 16)),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // 閸愬懎鐡ㄧ搾瀣◢閸ユ崘銆?              Container(
                height: 200,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.blue),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: CustomPaint(
                  painter: MemoryTrendChartPainter(
                    data: _memoryTrendData,
                    maxValue: _totalMemory.toDouble(),
                  ),
                ),
              ),
              
              // 閺冨爼妫块弽鍥唶
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('60 缂?, style: TextStyle(color: Colors.white, fontSize: 12)),
                  const Text('0', style: TextStyle(color: Colors.white, fontSize: 12)),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // 閸愬懎鐡ㄧ紒鍕値杩涘害閺?             const Text('閸愬懎鐡ㄧ紒鍕値', style: TextStyle(color: Colors.white, fontSize: 16)),
              const SizedBox(height: 8),
              _buildMemoryCombinedBar(),
              
              const SizedBox(height: 24),
              
              // 閸愬懎鐡ㄧ拠锔剧矎娣団剝浼呯悰銊︾壐
              _buildMemoryDetailsTable(),
            ],
          ),
        ),
      ),
    );
  }
  
  /// 閺嬪嫬缂撻崘鍛摠缂佸嫬鎮庤繘搴﹂弶? Widget _buildMemoryCombinedBar() {
    final usedPercentage = _usedMemory / _totalMemory;
    final availablePercentage = _availableMemory / _totalMemory;
    final screenWidth = MediaQuery.of(context).size.width - 32; // 闁告垵绻愰獮鎼峚dding
    
    return Container(
      height: 24,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.blue),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          // 鐎规瓕寮撴繛鍥偨閵娾晛鍔ラ柛?          Container(
            width: usedPercentage * screenWidth,
            color: Colors.blue,
          ),
          // 闁告瑯鍨抽弫銈夋焾閵娿儱鐎?          Container(
            width: availablePercentage * screenWidth,
            color: Colors.transparent,
          ),
        ],
      ),
    );
  }
  
  /// 閺嬪嫬缂撻崘鍛摠鐠囷妇绮忔穱鈩冧紖鐞涖劍鐗?  Widget _buildMemoryDetailsTable() {
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(3),
        1: FlexColumnWidth(2),
        2: FlexColumnWidth(1),
      },
      children: [
        // 缂佹鍏涚粩瀵告偘?        _buildTableRow([
          '浣跨敤濞?鐎瑰憡褰冪敮鍥╃磽?',
          '${_formatMemory(_usedMemory)} (${_formatMemory(_compressedMemory)})',
          ''
        ]),
        _buildTableRow([
          '闁告瑯鍨抽弫?,
          _formatMemory(_availableMemory),
          '闂侇偆鍠庣€?'
        ]),
        _buildTableRow([
          '鐎圭寮惰ぐ浣圭?,
          '${_formatMemory(_committedMemory)}/${_formatMemory(_peakCommittedMemory)}',
          _speed.toString()
        ]),
        _buildTableRow([
          '鐎规瓕灏欑槐锔锯偓?,
          _formatMemory(_cachedMemory),
          '鐎规瓕寮撴繛鍥偨閵娧勭暠闁告ê顑囩紓?'
        ]),
        _buildTableRow([
            '闁告帒妫濋妴澶岀磽閹惧啿鏆辨慨?,
            _formatMemory(_pagedPool),
            _usedCompression.toString()
          ]),
          _buildTableRow([
            '闂傚牏鍋涢崹搴亜閻㈢數澶勯柛鎰级閻?,
            _formatMemory(_nonPagedPool),
            '閻椻晝鎮婇崘鍛摠閻ㄥ嫭鏅犻梾?'
          ]),
          _buildTableRow([
            '',
            '',
            _hardFaultsPerSec.toString()
        ]),
      ],
    );
  }
  
  /// 闁哄瀚紓鎾舵偘閵婏妇澹愰悶?  TableRow _buildTableRow(List<String> texts) {
    return TableRow(
      children: texts.map((text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 4.0),
        child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 14)),
      )).toList(),
    );
  }
}

/// Memory trend chart painter class
class MemoryTrendChartPainter extends CustomPainter {
  final List<double> data;
  final double maxValue;
  
  MemoryTrendChartPainter({
    required this.data,
    required this.maxValue,
  });
  
  @override
  void paint(Canvas canvas, Size size) {
    // 缂備焦锚閸╂绱旈幋鐐靛缂?    _drawGridLines(canvas, size);
    
    // 缂備焦锚閸╂鎼剧€ｎ亜鈼㈢紒鎯х仢閹风増绻呴銏犲笭闁告牕鎼悡?    _drawTrendLine(canvas, size);
  }
  
  /// 缂備焦锚閸╂绱旈幋鐐靛缂?  void _drawGridLines(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.blue.withValues(alpha: 0.3)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    
    // 缂備焦锚閸╂宕归崒婊勭函缂傚啯鍨堕悧鍝ョ棯?(6闁?
    for (int i = 0; i <= 6; i++) {
      final x = size.width * i / 6;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    
    // 缂備焦锚閸╂顫濋弶鎴︽尙缂傚啯鍨堕悧鍝ョ棯?(5闁?
    for (int i = 0; i <= 5; i++) {
      final y = size.height - (size.height * i / 5);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }
  
  /// 缂備焦锚閸╂鎼剧€ｎ亜鈼㈢紒鎯х仢閹风増绻呴銏犲笭闁告牕鎼悡?  void _drawTrendLine(Canvas canvas, Size size) {
    if (data.length < 2) return;
    
    // 缂備焦锚閸╂绻呴銏犲笭闁告牕鎼悡?    final path = Path();
    path.moveTo(0, size.height);
    
    for (int i = 0; i < data.length; i++) {
      final x = i * size.width / (data.length - 1);
      final y = size.height - 
        ((data[i] / maxValue) * size.height);
      path.lineTo(x, y);
    }
    
    path.lineTo(size.width, size.height);
    path.close();
    
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.blue.withValues(alpha: 0.5)
        ..style = PaintingStyle.fill
    );
    
    // 缂備焦锚閸╂鎼剧€ｎ亜鈼㈢紒?    final linePaint = Paint()
      ..color = Colors.blue
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    
    for (int i = 1; i < data.length; i++) {
      final x1 = (i - 1) * size.width / (data.length - 1);
      final y1 = size.height - (data[i - 1] / maxValue * size.height);
      final x2 = i * size.width / (data.length - 1);
      final y2 = size.height - (data[i] / maxValue * size.height);
      
      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), linePaint);
    }
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
\n\n

