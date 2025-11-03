import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';

/// 内存优化页面 - 新UI设计
class MemoryOptimizerScreen extends StatefulWidget {
  const MemoryOptimizerScreen({super.key});

  @override
  State<MemoryOptimizerScreen> createState() => _MemoryOptimizerScreenState();
}

class _MemoryOptimizerScreenState extends State<MemoryOptimizerScreen> {
  // 内存使用数据 - 按照UI设计图设置
  late int _totalMemory; // 64GB
  late int _usedMemory; // 42.5GB
  late int _availableMemory; // 20.5GB
  late int _compressedMemory; // 1.8GB 压缩内存
  late int _committedMemory; // 58.7GB 已提交内存
  late int _peakCommittedMemory; // 73.2GB 峰值提交内存
  late int _cachedMemory; // 19.2GB 已缓存内存
  late int _pagedPool; // 1.0GB 分页缓冲池
  late int _nonPagedPool; // 1.6GB 非分页缓冲池
  late double _speed; // 速度
  late double _usedCompression; // 已使用的压缩
  late double _hardFaultsPerSec; // 为硬件保留的内存

  // 内存趋势数据 - 生成60个点的数据
  List<double> _memoryTrendData = [];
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

  /// 初始化内存数据
  void _initializeData() {
    // 初始化内存数据
    _totalMemory = 64 * 1024; // 64GB
    _usedMemory = 42500; // 42.5GB
    _availableMemory = 20500; // 20.5GB
    _compressedMemory = 1800; // 1.8GB 压缩内存
    _committedMemory = 58700; // 58.7GB 已提交内存
    _peakCommittedMemory = 73200; // 73.2GB 峰值提交内存
    _cachedMemory = 19200; // 19.2GB 已缓存内存
    _pagedPool = 1000; // 1.0GB 分页缓冲池
    _nonPagedPool = 1600; // 1.6GB 非分页缓冲池
    _speed = 2.0; // 速度
    _usedCompression = 2.0; // 已使用的压缩
    _hardFaultsPerSec = 3.0; // 为硬件保留的内存
    
    // 初始化内存趋势数据，生成60个点，保持在42GB左右小幅波动
    _memoryTrendData = List.generate(60, (_) => 
      42500 + (_random.nextDouble() * 1000 - 500)
    );
  }

  /// 启动内存监控，每秒更新一次
  void _startMonitoring() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        _updateMemoryData();
      } else {
        timer.cancel();
      }
    });
  }

  /// 更新内存数据（模拟）
  void _updateMemoryData() {
    setState(() {
      // 模拟内存使用变化，在42GB左右小幅波动
      _usedMemory = (42500 + (_random.nextDouble() * 1000 - 500)).round();
      _availableMemory = _totalMemory - _usedMemory;
      
      // 更新内存趋势数据
      _memoryTrendData.removeAt(0);
      _memoryTrendData.add(_usedMemory.toDouble());
    });
  }

  /// 格式化内存显示
  String _formatMemory(int mb) {
    return '${(mb / 1024).toStringAsFixed(1)} GB';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: const Text('内存', style: TextStyle(color: Colors.white, fontSize: 18)),
      ),
      body: SafeArea(
        child: Container(
          color: Colors.black,
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 顶部显示总内存和当前内存使用量
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('内存使用量', style: TextStyle(color: Colors.white, fontSize: 16)),
                  Text(_formatMemory(_totalMemory), style: TextStyle(color: Colors.white, fontSize: 16)),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // 内存趋势图表
              Container(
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
              
              // 时间标签
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('60 秒', style: TextStyle(color: Colors.white, fontSize: 12)),
                  const Text('0', style: TextStyle(color: Colors.white, fontSize: 12)),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // 内存组合进度条
              const Text('内存组合', style: TextStyle(color: Colors.white, fontSize: 16)),
              const SizedBox(height: 8),
              _buildMemoryCombinedBar(),
              
              const SizedBox(height: 24),
              
              // 内存详细信息表格
              _buildMemoryDetailsTable(),
            ],
          ),
        ),
      ),
    );
  }
  
  /// 构建内存组合进度条
  Widget _buildMemoryCombinedBar() {
    final usedPercentage = _usedMemory / _totalMemory;
    final availablePercentage = _availableMemory / _totalMemory;
    final screenWidth = MediaQuery.of(context).size.width - 32; // 减去padding
    
    return Container(
      height: 24,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.blue),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          // 已使用部分
          Container(
            width: usedPercentage * screenWidth,
            color: Colors.blue,
          ),
          // 可用部分
          Container(
            width: availablePercentage * screenWidth,
            color: Colors.transparent,
          ),
        ],
      ),
    );
  }
  
  /// 构建内存详细信息表格
  Widget _buildMemoryDetailsTable() {
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(3),
        1: FlexColumnWidth(2),
        2: FlexColumnWidth(1),
      },
      children: [
        // 第一行
        _buildTableRow([
          '使用中(已压缩)',
          '${_formatMemory(_usedMemory)} (${_formatMemory(_compressedMemory)})',
          ''
        ]),
        _buildTableRow([
          '可用',
          _formatMemory(_availableMemory),
          '速度:'
        ]),
        _buildTableRow([
          '已提交',
          '${_formatMemory(_committedMemory)}/${_formatMemory(_peakCommittedMemory)}',
          _speed.toString()
        ]),
        _buildTableRow([
          '已缓存',
          _formatMemory(_cachedMemory),
          '已使用的压缩:'
        ]),
        _buildTableRow([
            '分页缓冲池',
            _formatMemory(_pagedPool),
            _usedCompression.toString()
          ]),
          _buildTableRow([
            '非分页缓冲池',
            _formatMemory(_nonPagedPool),
            '为硬件保留的内存:'
          ]),
          _buildTableRow([
            '',
            '',
            _hardFaultsPerSec.toString()
        ]),
      ],
    );
  }
  
  /// 构建表格行
  TableRow _buildTableRow(List<String> texts) {
    return TableRow(
      children: texts.map((text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 4.0),
        child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 14)),
      )).toList(),
    );
  }
}

/// 内存趋势图表绘制器
class MemoryTrendChartPainter extends CustomPainter {
  final List<double> data;
  final double maxValue;
  
  MemoryTrendChartPainter({
    required this.data,
    required this.maxValue,
  });
  
  @override
  void paint(Canvas canvas, Size size) {
    // 绘制网格线
    _drawGridLines(canvas, size);
    
    // 绘制趋势线和填充区域
    _drawTrendLine(canvas, size);
  }
  
  /// 绘制网格线
  void _drawGridLines(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.blue.withOpacity(0.3)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    
    // 绘制垂直网格线 (6条)
    for (int i = 0; i <= 6; i++) {
      final x = size.width * i / 6;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    
    // 绘制水平网格线 (5条)
    for (int i = 0; i <= 5; i++) {
      final y = size.height - (size.height * i / 5);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }
  
  /// 绘制趋势线和填充区域
  void _drawTrendLine(Canvas canvas, Size size) {
    if (data.length < 2) return;
    
    // 绘制填充区域
    final path = Path();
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
        ..color = Colors.blue.withOpacity(0.5)
        ..style = PaintingStyle.fill
    );
    
    // 绘制趋势线
    final linePaint = Paint()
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
