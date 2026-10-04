// lib/models/network.dart v1.8.149
// 网络监控模型：活动连接与应用流量。NetworkScreen 消费。

/// 活动网络连接（TCP/UDP）。
class NetworkConnection {
  final String protocol; // TCP / UDP
  final String localAddress;
  final String remoteAddress;
  final String state; // ESTABLISHED / LISTENING / TIME_WAIT
  final String processName;
  final int pid;

  NetworkConnection({
    required this.protocol,
    required this.localAddress,
    required this.remoteAddress,
    required this.state,
    required this.processName,
    required this.pid,
  });
}

/// 单个应用的历史流量与当前速率。
class NetworkAppUsage {
  final String appName;
  final String icon;
  final double downloadMB;
  final double uploadMB;
  final double currentSpeedMBs;

  NetworkAppUsage({
    required this.appName,
    required this.icon,
    required this.downloadMB,
    required this.uploadMB,
    required this.currentSpeedMBs,
  });
}
