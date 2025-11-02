import 'package:flutter/material.dart';
import 'dart:async';
import '../utils/custom_provider.dart';
import '../providers/network_monitor_provider.dart';

class NetworkMonitorScreen extends StatefulWidget {
  const NetworkMonitorScreen({super.key});

  @override
  State<NetworkMonitorScreen> createState() => _NetworkMonitorScreenState();
}

class _NetworkMonitorScreenState extends State<NetworkMonitorScreen> {
  // 引用NetworkMonitorProvider
  late NetworkMonitorProvider _networkProvider;
  
  // 网络状态数据
  final List<NetworkTrafficPoint> _downloadHistory = List.generate(
      30,
      (index) => NetworkTrafficPoint(
          DateTime.now().subtract(Duration(seconds: 29 - index)), 0));
  final List<NetworkTrafficPoint> _uploadHistory = List.generate(
      30,
      (index) => NetworkTrafficPoint(
          DateTime.now().subtract(Duration(seconds: 29 - index)), 0));

  // 状态
  Timer? _monitoringTimer;

  @override
  void initState() {
    super.initState();
    // 获取NetworkMonitorProvider实例
    _networkProvider = context.get<NetworkMonitorProvider>();
    _startMonitoring();
  }



  // _initializeData方法已移除，因为它未被使用
  
  // _loadNetworkData方法已移除，因为它未被使用

  void _startMonitoring() {
    // 初始化网络状态
    _monitoringTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        _updateNetworkStatus();
      }
    });
  }

  @override
  void dispose() {
    _monitoringTimer?.cancel();
    // 停止NetworkMonitorProvider的监控
    // NetworkMonitorProvider没有stopMonitoring方法，使用现有API
    super.dispose();
  }

  void _updateNetworkStatus() {
    // 使用模拟数据更新网络状态
    setState(() {
      // 更新流量历史数据
      _downloadHistory.removeAt(0);
      _uploadHistory.removeAt(0);
      // 添加一些随机模拟数据
      final randomDownload = (DateTime.now().millisecond % 100) * 1024;
      final randomUpload = (DateTime.now().millisecond % 50) * 1024;
      _downloadHistory.add(NetworkTrafficPoint(DateTime.now(), randomDownload));
      _uploadHistory.add(NetworkTrafficPoint(DateTime.now(), randomUpload));
    });
  }

  // _updateTrafficHistory方法已整合到_updateNetworkStatus中

  // 网络速度测试方法已移除，因为它未被使用

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(2)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  @override
  Widget build(BuildContext context) {
    // 监听NetworkMonitorProvider的变化
    return Consumer<NetworkMonitorProvider>(
      builder: (context, networkProvider, child) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 网络状态概览
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('网络状态',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        ElevatedButton(
                          onPressed: () {
                            // 速度测试功能暂未实现
                          },
                          child: const Text('测速'),
                        ),
                    ],
                    ),

                    const SizedBox(height: 16),

                    // 网络连接状态
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '已连接到网络',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // 速度指标
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSpeedMetric(
                    '下载速度',
                    '${_formatBytes(0)}/s',
                    Colors.blue),
                _buildSpeedMetric(
                    '上传速度',
                    '${_formatBytes(0)}/s',
                    Colors.green),
                _buildSpeedMetric(
                    '延迟', '0 ms', Colors.purple),
                _buildSpeedMetric('丢包率',
                    '0%',
                    Colors.orange),
              ],
            )
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 流量监控图表
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('实时流量监控',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),

                    // 流量图表
                    SizedBox(
                      height: 200,
                      child: CustomPaint(
                        painter: TrafficChartPainter(
                          downloadData: _downloadHistory,
                          uploadData: _uploadHistory,
                          downloadColor: Colors.blue,
                          uploadColor: Colors.green,
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // 图例
                    Row(
                      children: [
                        Row(
                          children: [
                            Container(
                                width: 12,
                                height: 12,
                                color: Colors.blue,
                                margin: const EdgeInsets.only(right: 4)),
                            const Text('下载', style: TextStyle(fontSize: 14)),
                          ],
                        ),
                        const SizedBox(width: 24),
                        Row(
                          children: [
                            Container(
                                width: 12,
                                height: 12,
                                color: Colors.green,
                                margin: const EdgeInsets.only(right: 4)),
                            const Text('上传', style: TextStyle(fontSize: 14)),
                          ],
                        ),
                        const Spacer(),
                        Switch(
                          value: false,
                          onChanged: (value) {
                            // 网络监控功能暂未实现
                          },
                        )
                        const Text('监控', style: TextStyle(fontSize: 14)),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 适配器信息
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('网络适配器',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    networkProvider.networkInterfaces.isEmpty
                        ? const Center(child: Text('未找到网络适配器'))
                        : Column(
                            children: networkProvider.networkInterfaces.map((adapterInfo) {
                              // 直接使用adapterInfo中的属性，不创建额外的NetworkAdapter对象
                              return Card(
                                margin: const EdgeInsets.only(bottom: 16),
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(adapterInfo.name ?? '未知适配器',
                                              style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold)),
                                          // 简化连接状态显示
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: Colors.blue,
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: const Text(
                                              '已检测',
                                              style: TextStyle(
                                                  color: Colors.white, fontSize: 12),
                                            ),
                                          ),
                                        ],
                                      ),
                                      // 显示基本信息，避免访问不存在的属性
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('MAC地址: ${adapterInfo.macAddress ?? '未知'}',
                                              style: const TextStyle(fontSize: 14)),
                                          Text('IPv4地址: 未知',
                                              style: const TextStyle(fontSize: 14)),
                                          // 其他信息暂时省略，避免访问不存在的属性
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 进程网络使用
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('进程网络使用',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    // 从连接信息中提取进程网络使用情况
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: networkProvider.networkConnections.length,
                      itemBuilder: (context, index) {
                        final connection = networkProvider.networkConnections[index];
                        return ListTile(
                          leading: CircleAvatar(
                            child: Text(
                                connection.processName.isNotEmpty 
                                  ? connection.processName.substring(0, 2).toUpperCase()
                                  : '??'),
                          ),
                          title: Text(connection.processName.isNotEmpty ? connection.processName : '未知进程'),
                          subtitle: Text('${connection.localAddress}:${connection.localPort} → ${connection.remoteAddress}:${connection.remotePort}'),
                          trailing: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(connection.protocol),
                              Text(connection.state,
                                  style: const TextStyle(
                                      fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
      },
    );
  }

  Widget _buildSpeedMetric(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }
}

// 注意：NetworkStatus类在NetworkMonitorProvider中已经定义，这里不再重复定义

class NetworkTrafficPoint {
  final DateTime timestamp;
  final int value; // 字节/秒

  NetworkTrafficPoint(this.timestamp, this.value);
}

class ActiveConnection {
  final String localAddress;
  final int localPort;
  final String remoteAddress;
  final int remotePort;
  final String protocol;
  final String state;
  final String processName;

  ActiveConnection(
    this.localAddress,
    this.localPort,
    this.remoteAddress,
    this.remotePort,
    this.protocol,
    this.state,
    this.processName,
  );
}

class ProcessNetworkUsage {
  final String name;
  final String description;
  final double totalDownload; // MB
  final double totalUpload; // MB
  final int currentDownload; // B/s
  final int currentUpload; // B/s

  ProcessNetworkUsage(
    this.name,
    this.description,
    this.totalDownload,
    this.totalUpload,
    this.currentDownload,
    this.currentUpload,
  );
}

class NetworkAdapter {
  final String name;
  final String macAddress;
  final String ipv4Address;
  final String ipv6Address;
  final String subnetMask;
  final String gateway;
  final List<String> dnsServers;
  final bool isConnected;
  final int speed; // Mbps

  NetworkAdapter({
    required this.name,
    required this.macAddress,
    required this.ipv4Address,
    required this.ipv6Address,
    required this.subnetMask,
    required this.gateway,
    required this.dnsServers,
    required this.isConnected,
    required this.speed,
  });
}

class TrafficChartPainter extends CustomPainter {
  final List<NetworkTrafficPoint> downloadData;
  final List<NetworkTrafficPoint> uploadData;
  final Color downloadColor;
  final Color uploadColor;

  TrafficChartPainter({
    required this.downloadData,
    required this.uploadData,
    required this.downloadColor,
    required this.uploadColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 绘制背景网格
    _drawGrid(canvas, size);

    // 找到最大值
    final maxValue = [
      ...downloadData.map((p) => p.value),
      ...uploadData.map((p) => p.value)
    ].reduce((a, b) => a > b ? a : b);

    // 绘制下载曲线
    _drawLine(canvas, size, downloadData, maxValue,
        downloadColor.withAlpha((0.8 * 255).round()));

    // 绘制上传曲线
    _drawLine(canvas, size, uploadData, maxValue,
        uploadColor.withAlpha((0.8 * 255).round()));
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

  void _drawLine(Canvas canvas, Size size, List<NetworkTrafficPoint> data,
      int maxValue, Color color) {
    if (data.isEmpty) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path();
    for (int i = 0; i < data.length; i++) {
      final x = i * (size.width / (data.length - 1));
      // 添加最小值，避免所有点都在底部
      final minValue = maxValue * 0.1;
      final effectiveMax = maxValue > minValue ? maxValue : minValue;
      final y = size.height -
          (data[i].value / effectiveMax * size.height * 0.8 +
              size.height * 0.1);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
