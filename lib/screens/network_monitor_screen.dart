import 'package:flutter/material.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import '../providers/network_monitor_provider.dart';

class NetworkMonitorScreen extends StatefulWidget {
  const NetworkMonitorScreen({super.key});

  @override
  State<NetworkMonitorScreen> createState() => _NetworkMonitorScreenState();
}

class _NetworkMonitorScreenState extends State<NetworkMonitorScreen> {
  // 网络流量历史数据（下载/上传）
  List<NetworkTrafficPoint> _downloadHistory = [];
  List<NetworkTrafficPoint> _uploadHistory = [];
  // 最大历史点数
  final int _maxHistoryPoints = 30;
  Timer? _refreshTimer;
  // 闂佹寧鐟ㄩ銈嗙┍閳╁啩绱?
   String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // 初始化历史数据
    _initializeHistoryData();
    // 启动数据刷新定时器
    _startDataRefresh();
  }

  @override
  void dispose() {
    // 清理定时器
    _refreshTimer?.cancel();
    super.dispose();
  }

  void _initializeHistoryData() {
    // 初始化历史数据时间基准
    final now = DateTime.now();
    _downloadHistory = List.generate(
        _maxHistoryPoints,
        (index) => NetworkTrafficPoint(
            now.subtract(Duration(seconds: _maxHistoryPoints - 1 - index)), 0));
    _uploadHistory = List.generate(
        _maxHistoryPoints,
        (index) => NetworkTrafficPoint(
            now.subtract(Duration(seconds: _maxHistoryPoints - 1 - index)), 0));
  }

  void _startDataRefresh() {
    // 每秒刷新一次
    _refreshTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateNetworkData();
    });
  }

  void _updateNetworkData() {
    if (!mounted) return;

    try {
      // 获取网络监控 Provider
      final networkProvider = Provider.of<NetworkMonitorProvider>(context, listen: false);

      setState(() {
        _errorMessage = null;

        // 维持历史数组长度不超过上限
        if (_downloadHistory.length >= _maxHistoryPoints) {
          _downloadHistory.removeAt(0);
          _uploadHistory.removeAt(0);
        }

        // 获取当前时间与速率值
        final now = DateTime.now();
        final downloadRate = networkProvider.getTotalDownloadRate();
        final uploadRate = networkProvider.getTotalUploadRate();

        _downloadHistory.add(NetworkTrafficPoint(now, downloadRate.toInt()));
        _uploadHistory.add(NetworkTrafficPoint(now, uploadRate.toInt()));
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = '获取网络数据错误: $e';
        });
      }
    }
  }

  // 速度显示部件辅助（标签+数值）

  @override
  Widget build(BuildContext context) {
    // 通过 Provider 构建 UI
    return Consumer<NetworkMonitorProvider>(
      builder: (context, networkProvider, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('网络监控'),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () {
                  networkProvider.reinitialize();
                  _updateNetworkData();
                },
                tooltip: '刷新数据',
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 错误提示卡片
                if (_errorMessage != null)
                  Card(
                    color: Colors.red.shade100,
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ),

                // 网络使用概览卡片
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
                            const Text('网络使用概览',
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                            ElevatedButton(
                              onPressed: () {
                                // 进行一次手动采样，立即更新
                                 },
                              child: const Text('立即采样'),
                            )
                          ],
                        ),

                        const SizedBox(height: 16),

                        // 网络状态指示与文本
                        Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: networkProvider.getActiveNetworkInterfaces().isNotEmpty ? Colors.green : Colors.red,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '网络状态：${networkProvider.getActiveNetworkInterfaces().isNotEmpty ? '已连接' : '未连接'}',
                              style: const TextStyle(fontSize: 16),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // 闂侇偆鍠庣€规娊骞愰崶銊у灱
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildSpeedMetric(
                                '下载速率',
                                networkProvider.formatNetworkRate(networkProvider.getTotalDownloadRate()),
                                Colors.blue),
                            _buildSpeedMetric(
                                '上传速率',
                                networkProvider.formatNetworkRate(networkProvider.getTotalUploadRate()),
                                Colors.green),
                            _buildSpeedMetric(
                                '累计下载',
                                networkProvider.formatNetworkTraffic(networkProvider.totalDownloadBytes),
                                Colors.purple),
                            _buildSpeedMetric(
                                '累计上传',
                                networkProvider.formatNetworkTraffic(networkProvider.totalUploadBytes),
                                Colors.orange),
                          ],
                        )
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24)
                        // 流量趋势
                        Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('流量趋势',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),

                    // 趋势图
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

                    // 图例与监控开关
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
                          value: networkProvider.isMonitoringTraffic,
                          onChanged: (value) {
                            networkProvider.toggleTrafficMonitoring(interval: const Duration(seconds: 1));
                          },
                        ),
                        const Text('监控开关', style: TextStyle(fontSize: 14)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // 流量趋势图（重复展示，使用相同数据集）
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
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
                          value: networkProvider.isMonitoringTraffic,
                          onChanged: (value) {
                            networkProvider.toggleTrafficMonitoring(interval: const Duration(seconds: 1));
                          },
                        ),
                        const Text('监控开关', style: TextStyle(fontSize: 14)),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 闂侇偄鍊块崢銈夊闯閵娿倓绻嗛柟?
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('网络适配器列表',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    networkProvider.networkInterfaces.isEmpty
                        ? const Center(child: Text('未检测到任何网络适配器'))
                        : Column(
                            children: networkProvider.networkInterfaces.map((dynamic adapterInfo) {
                              // 使用 try-catch 安全读取适配器信息
                              String getName() {
                                try { return adapterInfo.name?.toString() ?? '未知'; } catch (_) { return '未知'; }
                              }
                              bool isActive() {
                                try { return adapterInfo.isActive ?? false; } catch (_) { return false; }
                              }
                              String getMacAddress() {
                                try { return adapterInfo.macAddress?.toString() ?? '未知'; } catch (_) { return '未知'; }
                              }
                              String getIPv4Address() {
                                try {
                                  if (adapterInfo.ipv4Addresses != null && adapterInfo.ipv4Addresses.isNotEmpty) {
                                    return adapterInfo.ipv4Addresses.first?.toString() ?? '未知';
                                  }
                                  return '未知';
                                } catch (_) { return '未知'; }
                              }
                              String getIPv6Address() {
                                try {
                                  if (adapterInfo.ipv6Addresses != null && adapterInfo.ipv6Addresses.isNotEmpty) {
                                    return adapterInfo.ipv6Addresses.first?.toString() ?? '未知';
                                  }
                                  return '未知';
                                } catch (_) { return '未知'; }
                              }
                              String getMTU() {
                                try { return adapterInfo.mtu?.toString() ?? '未知'; } catch (_) { return '未知'; }
                              }
                              String getSpeed() {
                                try {
                                  if (adapterInfo.speedMbps != null && adapterInfo.speedMbps > 0) {
                                    return '${adapterInfo.speedMbps} Mbps';
                                  }
                                  return '未知';
                                } catch (_) { return '未知'; }
                              }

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
                                          Text(getName(),
                                              style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold)),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: isActive() ? Colors.green : Colors.grey, // 活跃状态标记颜色
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              isActive() ? '已连接' : '未连接',
                                              style: const TextStyle(
                                                  color: Colors.white, fontSize: 12),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('MAC地址: ${getMacAddress()}',
                                              style: const TextStyle(fontSize: 14)),
                                          Text('IPv4地址: ${getIPv4Address()}',
                                              style: const TextStyle(fontSize: 14)),
                                          Text('IPv6地址: ${getIPv6Address()}',
                                              style: const TextStyle(fontSize: 14)),
                                          Text('MTU: ${getMTU()}',
                                              style: const TextStyle(fontSize: 14)),
                                          Text('速率: ${getSpeed()}',
                                              style: const TextStyle(fontSize: 14)),
                                          // 缂傚啯鍨甸崣褎绌遍埄鍐х礀闁革腹鍨積tworkInterfaceInfo缂侇偉顔婇懙鎴﹀嫉椤忓懎绲瑰〒?
                                          Text('接口类型: 未知',
                                              style: const TextStyle(fontSize: 14)),
                                        ],
                                      )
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

            // 活动连接
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('活动连接',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    // 连接列表为空时的提示
                    networkProvider.networkConnections.isEmpty
                        ? const Center(child: Text('未检测到连接'))
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: networkProvider.networkConnections.length,
                            itemBuilder: (context, index) {
                              final connection = networkProvider.networkConnections[index];
                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Colors.blue.shade100,
                                  child: Text(
                                      connection.processName.isNotEmpty
                                        ? connection.processName.substring(0, 2).toUpperCase()
                                        : '??',
                                      style: const TextStyle(color: Colors.blue)),
                                ),
                                title: Text(connection.processName.isNotEmpty
                                    ? connection.processName
                                    : '未知进程'),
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

            const SizedBox(height: 24),

            // DNS闁哄牆绉存慨鐔煎闯閵娿倓绻嗛柟?
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('DNS 服务器',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    networkProvider.dnsServers.isEmpty
                        ? const Center(child: Text('未检测到 DNS 服务器'))
                        : Column(
                            children: networkProvider.dnsServers.map((dns) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8.0),
                                child: Row(
                                  children: [
                                    const Icon(Icons.dns, color: Colors.blue),
                                    const SizedBox(width: 12),
                                    Text(dns),
                                  ],
                                ),
                              );
                            }).toList(),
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

// 婵炲鍔嶉崜浼存晬濮濅骏tworkStatus缂侇偉顕у﹢鐙絜tworkMonitorProvider濞戞搩鍘奸崙锛勭磼韫囨挾鏆板☉鏂款檧缁辨繃娼诲▎鎾虫濞戞挸绉撮崯鈧梺鎻掔Т椤﹁尙鈧鐭粻鐒卬
class NetworkTrafficPoint {
  final DateTime timestamp;
  final int value;
  // 閻庢稒顨夋俊?缂佸濡皀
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
    // 绘制网格
    _drawGrid(canvas, size);

    // 检查是否有数据
    final hasData = downloadData.isNotEmpty && uploadData.isNotEmpty;
    if (!hasData) {
      // 无数据时显示提示文本
      final textPainter = TextPainter(
        text: const TextSpan(
          text: '暂无数据',
          style: TextStyle(color: Colors.grey, fontSize: 16),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      );
      textPainter.layout(minWidth: size.width);
      textPainter.paint(
        canvas,
        Offset(
          (size.width - textPainter.width) / 2,
          (size.height - textPainter.height) / 2,
        ),
      );
      return;
    }

    // 计算最大值
    final values = <int>[];
    if (downloadData.isNotEmpty) {
      values.addAll(downloadData.map((p) => p.value));
    }
    if (uploadData.isNotEmpty) {
      values.addAll(uploadData.map((p) => p.value));
    }
    final maxValue = values.reduce((a, b) => a > b ? a : b);

    // 绘制下载折线
    if (downloadData.isNotEmpty) {
      _drawLine(canvas, size, downloadData, maxValue,
          downloadColor.withAlpha((0.8 * 255).round()));
    }

    // 绘制上传折线
    if (uploadData.isNotEmpty) {
      _drawLine(canvas, size, uploadData, maxValue,
          uploadColor.withAlpha((0.8 * 255).round()));
    }
  }

  void _drawGrid(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 0.5;

    // 水平线
    for (int i = 0; i <= 4; i++) {
      final y = size.height * 0.1 + (size.height * 0.8 * i / 4);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // 垂直线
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
      // 设定有效最大值，避免低值导致图形过低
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
