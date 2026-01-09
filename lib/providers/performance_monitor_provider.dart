// 鏂囦欢鍚? performance_monitor_provider.dart
// 鐗堟湰: 1.0.10
// 鏇存柊鏃ユ湡: 2025-12-17
// 浣滆€? Sut
// 鎻忚堪: 绠€鍖栫殑鎬ц兘鐩戞帶鎻愪緵鑰?
import 'package:flutter/foundation.dart';

// 绠€鍖栫殑鎬ц兘鐩戞帶鎻愪緵鑰?
class PerformanceMonitorProvider extends ChangeNotifier {
  // 绠€鍖栧疄鐜帮紝浠呮彁渚涘熀鏈姛鑳?
  double cpuUsage = 0.0;
  double memoryUsage = 0.0;
  Future<void> startMonitoring() async {
    // 绠€鍖栧疄鐜帮紝涓嶅疄闄呯洃鎺ф€ц兘
  }
  Future<void> stopMonitoring() async {
    // 绠€鍖栧疄鐜帮紝涓嶅疄闄呭仠姝㈢洃鎺?
  }
}

