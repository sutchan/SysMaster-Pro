import 'package:flutter/material.dart';
import 'dart:async';

class MemoryOptimizerScreen extends StatefulWidget {
  const MemoryOptimizerScreen({super.key});

  @override
  State<MemoryOptimizerScreen> createState() => _MemoryOptimizerScreenState();
}

class _MemoryOptimizerScreenState extends State<MemoryOptimizerScreen> {
  // 内存使用情况数据
  int _totalMemory = 0; // 总内存 (MB)
  int _usedMemory = 0; // 已用内存 (MB)
  int _availableMemory = 0; // 可用内存 (MB)
  final List<int> _memoryUsageHistory =
      List.generate(30, (index) => 50 + (index % 50)); // 模拟历史数据
  List<ProcessMemoryInfo> _processes = [];

  // 状态
  bool _isLoading = true;
  bool _isOptimizing = false;
  String _optimizationStatus = '';

  // 设置
  bool _autoOptimize = false;
  int _autoOptimizeThreshold = 80; // 百分比
  OptimizationLevel _selectedLevel = OptimizationLevel.normal;

  @override
  void initState() {
    super.initState();
    _loadMemoryInfo();
    _startMonitoring();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadMemoryInfo() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // 模拟加载内存信息
      await Future.delayed(const Duration(seconds: 1));

      // 模拟数据
      setState(() {
        _totalMemory = 16384; // 16GB
        _usedMemory = 10240; // 10GB
        _availableMemory = _totalMemory - _usedMemory;

        // 生成模拟进程数据
        _processes = [
          ProcessMemoryInfo(
            pid: 1234,
            name: 'chrome.exe',
            description: 'Google Chrome',
            memoryUsage: 2500,
            cpuUsage: 15.3,
            priority: 'High',
          ),
          ProcessMemoryInfo(
            pid: 2345,
            name: 'firefox.exe',
            description: 'Mozilla Firefox',
            memoryUsage: 1800,
            cpuUsage: 8.7,
            priority: 'Normal',
          ),
          ProcessMemoryInfo(
            pid: 3456,
            name: 'explorer.exe',
            description: 'Windows Explorer',
            memoryUsage: 350,
            cpuUsage: 2.1,
            priority: 'High',
          ),
          ProcessMemoryInfo(
            pid: 4567,
            name: 'photoshop.exe',
            description: 'Adobe Photoshop',
            memoryUsage: 3200,
            cpuUsage: 25.5,
            priority: 'Normal',
          ),
          ProcessMemoryInfo(
            pid: 5678,
            name: 'vscode.exe',
            description: 'Visual Studio Code',
            memoryUsage: 650,
            cpuUsage: 12.8,
            priority: 'Normal',
          ),
        ];

        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载内存信息失败: $e')),
        );
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _startMonitoring() {
    // 模拟内存监控更新
    Timer.periodic(const Duration(seconds: 5), (timer) {
      if (mounted) {
        _updateMemoryHistory();
      } else {
        timer.cancel();
      }
    });
  }

  void _updateMemoryHistory() {
    setState(() {
      // 移除第一个元素，添加新的随机值
      _memoryUsageHistory.removeAt(0);
      final currentPercentage = ((_usedMemory / _totalMemory) * 100).round();
      // 添加一个在当前值附近波动的值
      _memoryUsageHistory
          .add(currentPercentage + (Random().nextInt(11) - 5).clamp(0, 100));
    });
  }

  Future<void> _optimizeMemory() async {
    if (_isOptimizing) return;

    setState(() {
      _isOptimizing = true;
      _optimizationStatus = '开始内存优化...';
    });

    try {
      // 模拟内存优化过程
      await Future.delayed(const Duration(seconds: 2));
      setState(() => _optimizationStatus = '清理系统缓存...');

      await Future.delayed(const Duration(seconds: 2));
      setState(() => _optimizationStatus = '释放未使用内存...');

      await Future.delayed(const Duration(seconds: 3));
      setState(() => _optimizationStatus = '优化完成');

      // 模拟优化结果
      final freedMemory = _selectedLevel == OptimizationLevel.heavy
          ? 3200
          : _selectedLevel == OptimizationLevel.normal
              ? 2000
              : 1200;

      setState(() {
        _usedMemory = (_usedMemory - freedMemory).clamp(0, _totalMemory);
        _availableMemory = _totalMemory - _usedMemory;

        // 更新进程内存占用
        for (var process in _processes) {
          process.memoryUsage = (process.memoryUsage *
                  (1 -
                      (_selectedLevel.value * 0.05 +
                          Random().nextDouble() * 0.1)))
              .round();
        }
      });

      await Future.delayed(const Duration(seconds: 1));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('内存优化完成，释放了 ${freedMemory}MB 内存')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('内存优化失败: $e')),
        );
      }
    } finally {
      setState(() {
        _isOptimizing = false;
        _optimizationStatus = '';
      });
    }
  }

  String _formatMemory(int mb) {
    if (mb < 1024) return '$mb MB';
    return '${(mb / 1024).toStringAsFixed(2)} GB';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 内存概览卡片
                  Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('内存概览',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 16),

                          // 内存使用进度条
                          _buildMemoryProgressBar(),

                          const SizedBox(height: 16),

                          // 内存统计信息
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildMemoryStat('已用内存', _usedMemory),
                              _buildMemoryStat('可用内存', _availableMemory),
                              _buildMemoryStat('总内存', _totalMemory),
                              ElevatedButton.icon(
                                icon: const Icon(Icons.cleaning_services),
                                label: const Text('优化内存'),
                                onPressed: _optimizeMemory,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      Theme.of(context).primaryColor,
                                ),
                              ),
                            ],
                          ),

                          // 优化进度
                          if (_isOptimizing)
                            Padding(
                              padding: const EdgeInsets.only(top: 16),
                              child: Column(
                                children: [
                                  const LinearProgressIndicator(),
                                  const SizedBox(height: 8),
                                  Text(_optimizationStatus),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // 内存使用趋势图
                  Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('内存使用趋势',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 16),
                          _buildMemoryTrendChart(),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // 占用内存最多的进程
                  Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('占用内存最多的进程',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 16),
                          _buildProcessList(),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // 优化设置
                  Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('内存优化设置',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 16),
                          SwitchListTile(
                            title: const Text('启用自动优化'),
                            value: _autoOptimize,
                            onChanged: (value) {
                              setState(() => _autoOptimize = value);
                            },
                          ),
                          if (_autoOptimize)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('优化阈值: $_autoOptimizeThreshold%'),
                                  Slider(
                                    value: _autoOptimizeThreshold.toDouble(),
                                    min: 50,
                                    max: 95,
                                    divisions: 9,
                                    onChanged: (value) {
                                      setState(() => _autoOptimizeThreshold =
                                          value.toInt());
                                    },
                                  ),
                                ],
                              ),
                            ),
                          const SizedBox(height: 8),
                          const Text('优化级别:'),
                          Column(
                            children: [
                              RadioListTile<OptimizationLevel>(
                                title: const Text('轻度'),
                                value: OptimizationLevel.light,
                                groupValue: _selectedLevel,
                                onChanged: (value) {
                                  setState(() => _selectedLevel = value!);
                                },
                              ),
                              RadioListTile<OptimizationLevel>(
                                title: const Text('正常'),
                                value: OptimizationLevel.normal,
                                groupValue: _selectedLevel,
                                onChanged: (value) {
                                  setState(() => _selectedLevel = value!);
                                },
                              ),
                              RadioListTile<OptimizationLevel>(
                                title: const Text('深度'),
                                value: OptimizationLevel.heavy,
                                groupValue: _selectedLevel,
                                onChanged: (value) {
                                  setState(() => _selectedLevel = value!);
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildMemoryProgressBar() {
    final usagePercentage = (_usedMemory / _totalMemory) * 100;
    Color progressColor;

    if (usagePercentage > 80) {
      progressColor = Colors.red;
    } else if (usagePercentage > 60) {
      progressColor = Colors.orange;
    } else {
      progressColor = Colors.green;
    }

    return Column(
      children: [
        LinearProgressIndicator(
          value: usagePercentage / 100,
          minHeight: 20,
          backgroundColor: Colors.grey.shade200,
          valueColor: AlwaysStoppedAnimation<Color>(progressColor),
        ),
        const SizedBox(height: 8),
        Text('内存使用率: ${usagePercentage.toStringAsFixed(1)}%'),
      ],
    );
  }

  Widget _buildMemoryStat(String label, int value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
        Text(_formatMemory(value),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildMemoryTrendChart() {
    final maxValue = _memoryUsageHistory.reduce((a, b) => a > b ? a : b);
    final chartHeight = 200.0;

    return SizedBox(
      height: chartHeight,
      child: CustomPaint(
        painter: TrendChartPainter(
          data: _memoryUsageHistory,
          maxValue: maxValue.toDouble(),
          lineColor: Theme.of(context).primaryColor,
        ),
      ),
    );
  }

  Widget _buildProcessList() {
    // 按内存使用量排序
    _processes.sort((a, b) => b.memoryUsage.compareTo(a.memoryUsage));

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _processes.length,
      itemBuilder: (context, index) {
        final process = _processes[index];
        final percentage =
            (process.memoryUsage / _totalMemory * 100).toStringAsFixed(1);

        return ListTile(
          leading: CircleAvatar(
            child: Text(process.name.substring(0, 2).toUpperCase()),
          ),
          title: Text(process.name),
          subtitle: Text(process.description ?? ''),
          trailing: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('${_formatMemory(process.memoryUsage)} ($percentage%)'),
              Text('CPU: ${process.cpuUsage.toStringAsFixed(1)}%',
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
          onTap: () {
            // 显示进程详情
            _showProcessDetails(process);
          },
        );
      },
    );
  }

  void _showProcessDetails(ProcessMemoryInfo process) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(process.name),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('PID: ${process.pid}'),
            Text('描述: ${process.description ?? '无'}'),
            Text('内存占用: ${_formatMemory(process.memoryUsage)}'),
            Text('CPU占用: ${process.cpuUsage.toStringAsFixed(1)}%'),
            Text('优先级: ${process.priority}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }
}

// 辅助类和枚举
enum OptimizationLevel {
  light(1),
  normal(2),
  heavy(3);

  final int value;
  const OptimizationLevel(this.value);
}

class ProcessMemoryInfo {
  final int pid;
  final String name;
  final String? description;
  late int memoryUsage; // MB
  final double cpuUsage;
  final String priority;

  ProcessMemoryInfo({
    required this.pid,
    required this.name,
    this.description,
    required this.memoryUsage,
    required this.cpuUsage,
    required this.priority,
  });
}

class TrendChartPainter extends CustomPainter {
  final List<int> data;
  final double maxValue;
  final Color lineColor;

  TrendChartPainter(
      {required this.data, required this.maxValue, required this.lineColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // 绘制背景网格
    _drawGrid(canvas, size);

    // 绘制数据线
    final path = Path();
    for (int i = 0; i < data.length; i++) {
      final x = i * (size.width / (data.length - 1));
      final y = size.height -
          (data[i] / maxValue * size.height * 0.8 + size.height * 0.1);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);

    // 绘制填充区域
    final fillPaint = Paint()
      ..color = lineColor.withOpacity(0.2) // 由于Flutter版本兼容性，继续使用withOpacity
      ..style = PaintingStyle.fill;

    final fillPath = Path.from(path);
    fillPath.lineTo(size.width, size.height);
    fillPath.lineTo(0, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
  }

  void _drawGrid(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 0.5;

    // 水平网格线
    for (int i = 0; i <= 4; i++) {
      final y = size.height * 0.1 + (size.height * 0.8 * i / 4);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // 垂直网格线
    for (int i = 0; i <= 5; i++) {
      final x = size.width * i / 5;
      canvas.drawLine(
          Offset(x, size.height * 0.1), Offset(x, size.height), gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}

// 为了生成随机数
class Random {
  final int _seed = DateTime.now().millisecondsSinceEpoch;
  int _state = 0;

  int nextInt(int max) {
    if (_state == 0) {
      _state = _seed;
    }
    _state = (_state * 1664525 + 1013904223) & 0xFFFFFFFF;
    return _state % max;
  }

  double nextDouble() {
    return nextInt(1000000) / 1000000.0;
  }
}
