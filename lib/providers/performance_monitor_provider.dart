// 文件名: performance_monitor_provider.dart
// 版本: 1.0.10
// 更新日期: 2025-12-17
// 作者: Sut
// 描述: 简化的性能监控提供者
import 'package:flutter/foundation.dart';

// 简化的性能监控提供者
class PerformanceMonitorProvider extends ChangeNotifier {
  // 简化实现，仅提供基本功能
  double cpuUsage = 0.0;
  double memoryUsage = 0.0;
  Future<void> startMonitoring() async {
    // 简化实现，不实际监控性能
  }
  Future<void> stopMonitoring() async {
    // 简化实现，不实际停止监控
  }
}
