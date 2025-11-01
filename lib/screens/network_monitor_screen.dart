import 'package:flutter/material.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import 'providers/network_monitor_provider.dart';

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
  bool _isMonitoring = true;
  Timer? _monitoringTimer;

  @override
  void initState() {
    super.initState();
    // 获取NetworkMonitorProvider实例
    _networkProvider = Provider.of<NetworkMonitorProvider>(context, listen: false);
    _initializeData();
    _startMonitoring();
  }

  @override
  void dispose() {
    _monitoringTimer?.cancel();
    super.dispose();
  }

  void _initializeData() {
    // 从NetworkMonitorProvider加载初始数据
    _loadNetworkData();
    
    // 初始流量历史数据已在构造函数中初始化
  }
  
  void _loadNetworkData() async {
    // 异步加载网络接口信息
    await _networkProvider.loadNetworkInterfaces();
    // 异步加载连接信息
    await _networkProvider.loadActiveConnections();
    // 异步加载DNS信息
    await _networkProvider.loadDnsInfo();
  }

  void _startMonitoring() {
    // 启动NetworkMonitorProvider的监控
    _networkProvider.startMonitoring();
    
    // 每秒更新一次UI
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
    _networkProvider.stopMonitoring();
    super.dispose();
  }

  void _updateNetworkStatus() {
    // 从NetworkMonitorProvider获取最新数据
    if (_networkProvider.isMonitoring) {
      final downloadSpeed = _networkProvider.currentDownloadSpeed;
      final uploadSpeed = _networkProvider.currentUploadSpeed;
      
      setState(() {
        // 更新流量历史数据
        _downloadHistory.removeAt(0);
        _uploadHistory.removeAt(0);
        _downloadHistory.add(NetworkTrafficPoint(DateTime.now(), downloadSpeed));
        _uploadHistory.add(NetworkTrafficPoint(DateTime.now(), uploadSpeed));
      });
    }
  }

  // _updateTrafficHistory方法已整合到_updateNetworkStatus中

  Future<void> _runSpeedTest() async {
    // 创建本地context引用
    final buildContext = context;

    showDialog(
      context: buildContext,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('网络测速'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            const Text('正在进行网络测速...'),
          ],
        ),
      ),
    );

    // 调用NetworkMonitorProvider的测速功能
    await _networkProvider.runSpeedTest();

    // 检查context是否仍然有效
    if (!buildContext.mounted) return;

    // 关闭对话框
    Navigator.pop(buildContext);

    // 检查context是否仍然有效
    if (!buildContext.mounted) return;

    // 显示测速结果
    showDialog(
      context: buildContext,
      builder: (context) => AlertDialog(
        title: const Text('测速结果'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('下载速度: ${_formatBytes(_networkProvider.currentDownloadSpeed)}/s'),
            Text('上传速度: ${_formatBytes(_networkProvider.currentUploadSpeed)}/s'),
            Text('延迟: ${_networkProvider.currentPing} ms'),
            Text('丢包率: ${_networkProvider.currentPacketLoss}%'),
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
                          onPressed: _runSpeedTest,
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
                    color: networkProvider.isOnline
                        ? Colors.green
                        : Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  networkProvider.isOnline ? '已连接到网络' : '未连接到网络',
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
                    '${_formatBytes(networkProvider.currentDownloadSpeed)}/s',
                    Colors.blue),
                _buildSpeedMetric(
                    '上传速度',
                    '${_formatBytes(networkProvider.currentUploadSpeed)}/s',
                    Colors.green),
                _buildSpeedMetric(
                    '延迟', '${networkProvider.currentPing} ms', Colors.purple),
                _buildSpeedMetric('丢包率',
                    '${networkProvider.currentPacketLoss}%', Colors.orange),
              ],
            ),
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
                          value: networkProvider.isMonitoring,
                          onChanged: (value) {
                            if (value) {
                              networkProvider.startMonitoring();
                            } else {
                              networkProvider.stopMonitoring();
                            }
                          },
                        ),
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
                    for (var adapterInfo in networkProvider.networkInterfaces) {
                      final adapter = NetworkAdapter(
                        name: adapterInfo.name,
                        macAddress: adapterInfo.macAddress,
                        ipv4Address: adapterInfo.ipv4Address,
                        ipv6Address: adapterInfo.ipv6Address,
                        subnetMask: adapterInfo.subnetMask,
                        gateway: adapterInfo.gateway,
                        dnsServers: adapterInfo.dnsServers,
                        isConnected: adapterInfo.isConnected,
                        speed: adapterInfo.speed,
                      );
                      Card(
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
                                  Text(adapter.name,
                                      style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold)),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: adapter.isConnected
                                          ? Colors.green
                                          : Colors.grey,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      adapter.isConnected ? '已连接' : '未连接',
                                      style: const TextStyle(
                                          color: Colors.white, fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                              if (adapter.isConnected)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('MAC地址: ${adapter.macAddress}',
                                        style: const TextStyle(fontSize: 14)),
                                    Text('IPv4地址: ${adapter.ipv4Address}',
                                        style: const TextStyle(fontSize: 14)),
                                    if (adapter.ipv6Address.isNotEmpty)
                                      Text('IPv6地址: ${adapter.ipv6Address}',
                                          style: const TextStyle(fontSize: 14)),
                                    Text('子网掩码: ${adapter.subnetMask}',
                                        style: const TextStyle(fontSize: 14)),
                                    Text('默认网关: ${adapter.gateway}',
                                        style: const TextStyle(fontSize: 14)),
                                    if (adapter.dnsServers.isNotEmpty)
                                      Text(
                                          'DNS服务器: ${adapter.dnsServers.join(', ')}',
                                          style: const TextStyle(fontSize: 14)),
                                    Text('连接速度: ${adapter.speed} Mbps',
                                        style: const TextStyle(fontSize: 14)),
                                  ],
                                ),
                            ],
                          ),
                        ),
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
                      itemCount: networkProvider.activeConnections.length,
                      itemBuilder: (context, index) {
                        final connection = networkProvider.activeConnections[index];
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
        Text(value,
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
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
