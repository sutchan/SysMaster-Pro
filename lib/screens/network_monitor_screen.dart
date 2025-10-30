import 'package:flutter/material.dart';
import 'dart:async';

class NetworkMonitorScreen extends StatefulWidget {
  const NetworkMonitorScreen({super.key});

  @override
  State<NetworkMonitorScreen> createState() => _NetworkMonitorScreenState();
}

class _NetworkMonitorScreenState extends State<NetworkMonitorScreen> {
  // 网络状态数据
  NetworkStatus _networkStatus = NetworkStatus();
  final List<NetworkTrafficPoint> _downloadHistory = List.generate(
      30,
      (index) => NetworkTrafficPoint(
          DateTime.now().subtract(Duration(seconds: 29 - index)), 0));
  final List<NetworkTrafficPoint> _uploadHistory = List.generate(
      30,
      (index) => NetworkTrafficPoint(
          DateTime.now().subtract(Duration(seconds: 29 - index)), 0));

  List<ProcessNetworkUsage> _processNetworkUsage = [];
  List<NetworkAdapter> _networkAdapters = [];

  // 状态
  bool _isMonitoring = true;
  Timer? _monitoringTimer;

  @override
  void initState() {
    super.initState();
    _initializeData();
    _startMonitoring();
  }

  @override
  void dispose() {
    _monitoringTimer?.cancel();
    super.dispose();
  }

  void _initializeData() {
    // 初始化网络适配器数据
    _networkAdapters = [
      NetworkAdapter(
        name: '以太网',
        macAddress: '00-1A-2B-3C-4D-5E',
        ipv4Address: '192.168.1.100',
        ipv6Address: 'fe80::1234:5678:9abc:def0',
        subnetMask: '255.255.255.0',
        gateway: '192.168.1.1',
        dnsServers: ['8.8.8.8', '1.1.1.1'],
        isConnected: true,
        speed: 1000,
      ),
      NetworkAdapter(
        name: 'Wi-Fi',
        macAddress: 'AA-BB-CC-DD-EE-FF',
        ipv4Address: '',
        ipv6Address: '',
        subnetMask: '',
        gateway: '',
        dnsServers: [],
        isConnected: false,
        speed: 0,
      ),
    ];

    // 初始化进程网络使用数据
    _processNetworkUsage = [
      ProcessNetworkUsage(
          'chrome.exe', 'Google Chrome', 15.2, 2.5, 250 * 1024, 45 * 1024),
      ProcessNetworkUsage(
          'firefox.exe', 'Mozilla Firefox', 8.7, 1.2, 120 * 1024, 25 * 1024),
      ProcessNetworkUsage('wechat.exe', '微信', 3.5, 0.8, 50 * 1024, 15 * 1024),
      ProcessNetworkUsage('steam.exe', 'Steam', 1.2, 0.3, 20 * 1024, 8 * 1024),
      ProcessNetworkUsage('system', '系统进程', 0.8, 0.5, 15 * 1024, 12 * 1024),
    ];

    // 初始化网络状态
    _networkStatus = NetworkStatus(
      downloadSpeed: (25.3 * 1024 * 1024).toInt(), // 25.3 MB/s
      uploadSpeed: (3.2 * 1024 * 1024).toInt(), // 3.2 MB/s
      totalDownload: 125 * 1024 * 1024 * 1024, // 125 GB
      totalUpload: 25 * 1024 * 1024 * 1024, // 25 GB
      ping: 15,
      packetLoss: 0.5,
      isOnline: true,
    );

    // 初始化流量历史数据
    _updateTrafficHistory();
  }

  void _startMonitoring() {
    // 每秒更新一次网络状态
    _monitoringTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted && _isMonitoring) {
        _updateNetworkStatus();
        _updateTrafficHistory();
      }
    });
  }

  void _updateNetworkStatus() {
    setState(() {
      // 模拟网络速度波动
      final random = (DateTime.now().millisecond % 100) / 100.0;
      _networkStatus.downloadSpeed =
          (_networkStatus.downloadSpeed * (0.9 + random * 0.2)).round();
      _networkStatus.uploadSpeed =
          (_networkStatus.uploadSpeed * (0.9 + random * 0.2)).round();

      // 模拟ping值变化
      _networkStatus.ping = (15 + (random - 0.5) * 10).round().clamp(5, 50);

      // 更新总流量
      _networkStatus.totalDownload +=
          _networkStatus.downloadSpeed / 1024; // 加上1秒的下载量
      _networkStatus.totalUpload +=
          _networkStatus.uploadSpeed / 1024; // 加上1秒的上传量
    });
  }

  void _updateTrafficHistory() {
    final now = DateTime.now();

    setState(() {
      // 移除最旧的数据点
      _downloadHistory.removeAt(0);
      _uploadHistory.removeAt(0);

      // 添加新的数据点
      _downloadHistory
          .add(NetworkTrafficPoint(now, _networkStatus.downloadSpeed));
      _uploadHistory.add(NetworkTrafficPoint(now, _networkStatus.uploadSpeed));
    });
  }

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

    // 模拟测速过程
    await Future.delayed(const Duration(seconds: 5));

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
            Text('下载速度: ${_formatBytes(_networkStatus.downloadSpeed)}/s'),
            Text('上传速度: ${_formatBytes(_networkStatus.uploadSpeed)}/s'),
            Text('延迟: ${_networkStatus.ping} ms'),
            Text('丢包率: ${_networkStatus.packetLoss}%'),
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
                            color: _networkStatus.isOnline
                                ? Colors.green
                                : Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _networkStatus.isOnline ? '已连接到网络' : '未连接到网络',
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
                            '${_formatBytes(_networkStatus.downloadSpeed)}/s',
                            Colors.blue),
                        _buildSpeedMetric(
                            '上传速度',
                            '${_formatBytes(_networkStatus.uploadSpeed)}/s',
                            Colors.green),
                        _buildSpeedMetric(
                            '延迟', '${_networkStatus.ping} ms', Colors.purple),
                        _buildSpeedMetric('丢包率',
                            '${_networkStatus.packetLoss}%', Colors.orange),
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
                          value: _isMonitoring,
                          onChanged: (value) {
                            setState(() {
                              _isMonitoring = value;
                            });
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
                    for (var adapter in _networkAdapters)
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
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _processNetworkUsage.length,
                      itemBuilder: (context, index) {
                        final process = _processNetworkUsage[index];
                        return ListTile(
                          leading: CircleAvatar(
                            child: Text(
                                process.name.substring(0, 2).toUpperCase()),
                          ),
                          title: Text(process.name),
                          subtitle: Text(process.description),
                          trailing: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                  '下载: ${_formatBytes(process.currentDownload)}B/s'),
                              Text(
                                  '上传: ${_formatBytes(process.currentUpload)}B/s',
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

// 辅助类
class NetworkStatus {
  int downloadSpeed; // 字节/秒
  int uploadSpeed; // 字节/秒
  double totalDownload; // 字节
  double totalUpload; // 字节
  int ping; // 毫秒
  double packetLoss; // 百分比
  bool isOnline;

  NetworkStatus({
    this.downloadSpeed = 0,
    this.uploadSpeed = 0,
    this.totalDownload = 0,
    this.totalUpload = 0,
    this.ping = 0,
    this.packetLoss = 0,
    this.isOnline = false,
  });
}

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
