/// 文件名: networkModels.dart
/// 版本号: 1.0.4
/// 更新日期: 2025-06-17
/// 描述: 网络数据模型类，定义网络流量、连接、适配器等数据结构和图表绘制组件

import 'package:flutter/material.dart';

// 网络数据模型
class NetworkTrafficPoint {
  final DateTime timestamp;
  final int value; // 速率或流量值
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
  List<NetworkTrafficPoint> downloadData;
  List<NetworkTrafficPoint> uploadData;
  Color downloadColor;
  Color uploadColor;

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
    for (final point in downloadData) {
      values.add(point.value);
    }
    for (final point in uploadData) {
      values.add(point.value);
    }
    final maxValue = values.isNotEmpty ? values.reduce((a, b) => a > b ? a : b) : 1;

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