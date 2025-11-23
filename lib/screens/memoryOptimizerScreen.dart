/// 文件名: memoryOptimizerScreen.dart
/// 版本号: 1.0.4
/// 更新日期: 2025-06-17
/// 描述: 内存优化界面，显示内存使用情况、趋势图和内存详情，支持内存清理操作
import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';

/// 内存优化屏幕 - 界面入口
class MemoryOptimizerScreen extends StatefulWidget {
  const MemoryOptimizerScreen({super.key});

  @override
  State<MemoryOptimizerScreen> createState() => _MemoryOptimizerScreenState();
}

class _MemoryOptimizerScreenState extends State<MemoryOptimizerScreen> {
  // 内存使用数据 - UI状态字段
  late int _totalMemory; // 总内存（MB）
  late int _usedMemory; // 已用内存（MB）
  late int _availableMemory; // 可用内存（MB）
  late int _compressedMemory; // 压缩内存（MB）
  late int _committedMemory; // 已提交内存（MB）
  late int _peakCommittedMemory; // 峰值提交（MB）
  late int _cachedMemory; // 缓存（MB）
  late int _pagedPool; // 分页池（MB）
  late int _nonPagedPool; // 非分页池（MB）
  late double _speed; // 内存速度
  late double _usedCompression; // 压缩占用
  late double _hardFaultsPerSec; // 硬缺页/秒

  // 内存趋势数据 - 生成 60 秒模拟数据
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

  /// 初始化模拟数据
  void _initializeData() {
    // 初始化默认值（MB）
    _totalMemory = 64 * 1024; // 64GB
    _usedMemory = 42500; // 42.5GB
    _availableMemory = 20500; // 20.5GB
    _compressedMemory = 1800; // 1.8GB
    _committedMemory = 58700; // 58.7GB
    _peakCommittedMemory = 73200; // 73.2GB
    _cachedMemory = 19200; // 19.2GB
    _pagedPool = 1000; // 1.0GB
    _nonPagedPool = 1600; // 1.6GB
    _speed = 2.0; // 2.0
    _usedCompression = 2.0; // 2.0
    _hardFaultsPerSec = 3.0; // 3.0
    
    // 内存趋势数据：围绕 42GB 轻微波动（±500MB）
    _memoryTrendData = List.generate(60, (_) => 
      42500 + (_random.nextDouble() * 1000 - 500)
    );
  }

  /// 开始监控定时器
  void _startMonitoring() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        _updateMemoryData();
      } else {
        timer.cancel();
      }
    });
  }

  /// 更新内存模拟数据
  void _updateMemoryData() {
    setState(() {
      // 模拟已用内存围绕 42GB 波动（±500MB）
      _usedMemory = (42500 + (_random.nextDouble() * 1000 - 500)).round();
      _availableMemory = _totalMemory - _usedMemory;
      
      // 更新趋势数据
      _memoryTrendData.removeAt(0);
      _memoryTrendData.add(_usedMemory.toDouble());
    });
  }

  /// 格式化内存为 GB 字符串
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
        title: const Text('内存优化', style: TextStyle(color: Colors.white, fontSize: 18)),
      ),
      body: SafeArea(
        child: Container(
          color: Colors.black,
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 总内存标题行
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('总内存', style: TextStyle(color: Colors.white, fontSize: 16)),
                  Text(_formatMemory(_totalMemory), style: TextStyle(color: Colors.white, fontSize: 16)),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // 内存趋势图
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
              
              // 横轴刻度
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('60 秒', style: TextStyle(color: Colors.white, fontSize: 12)),
                  const Text('0', style: TextStyle(color: Colors.white, fontSize: 12)),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // 内存速度
              const Text('内存速度', style: TextStyle(color: Colors.white, fontSize: 16)),
              const SizedBox(height: 8),
              _buildMemoryCombinedBar(),
              
              const SizedBox(height: 24),
              
              // 内存详情表格
              _buildMemoryDetailsTable(),
            ],
          ),
        ),
      ),
    );
  }
  
  /// 构建内存速度组合条
  Widget _buildMemoryCombinedBar() {
    final usedPercentage = _usedMemory / _totalMemory;
    final availablePercentage = _availableMemory / _totalMemory;
    final screenWidth = MediaQuery.of(context).size.width - 32; // 减去左右 padding
    
    return Container(
      height: 24,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.blue),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          // 已用占比
          Container(
            width: usedPercentage * screenWidth,
            color: Colors.blue,
          ),
          // 可用占比（透明占位）
          Container(
            width: availablePercentage * screenWidth,
            color: Colors.transparent,
          ),
        ],
      ),
    );
  }
  
  /// 构建内存详情表格
  Widget _buildMemoryDetailsTable() {
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(3),
        1: FlexColumnWidth(2),
        2: FlexColumnWidth(1),
      },
      children: [
        // 表格行：已用内存（含压缩）
        _buildTableRow([
          '已用内存（含压缩）',
          '${_formatMemory(_usedMemory)} (${_formatMemory(_compressedMemory)})',
          ''
        ]),
        _buildTableRow([
          '可用内存',
          _formatMemory(_availableMemory),
          '速度'
        ]),
        _buildTableRow([
          '已提交/峰值提交',
          '${_formatMemory(_committedMemory)}/${_formatMemory(_peakCommittedMemory)}',
          _speed.toString()
        ]),
        _buildTableRow([
          '缓存',
          _formatMemory(_cachedMemory),
          '压缩占用'
        ]),
        _buildTableRow([
            '分页池',
            _formatMemory(_pagedPool),
            _usedCompression.toString()
          ]),
          _buildTableRow([
            '非分页池',
            _formatMemory(_nonPagedPool),
            '硬缺页/秒'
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
    // 绘制网格线
    _drawGridLines(canvas, size);
    
    // 绘制趋势填充与折线
    _drawTrendLine(canvas, size);
  }
  
  /// 绘制网格线
  void _drawGridLines(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.blue.withValues(alpha: 0.3)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    
    // 垂直网格线（6 等分）
    for (int i = 0; i <= 6; i++) {
      final x = size.width * i / 6;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    
    // 水平网格线（5 等分）
    for (int i = 0; i <= 5; i++) {
      final y = size.height - (size.height * i / 5);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }
  
  /// 绘制趋势填充与折线
  void _drawTrendLine(Canvas canvas, Size size) {
    if (data.length < 2) return;
    
    // 初始化路径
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
        ..color = Colors.blue.withValues(alpha: 0.5)
        ..style = PaintingStyle.fill
    );
    
    // 折线画笔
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
\n\n

