// 鏂囦欢鍚? startup_manager_provider.dart
// 鐗堟湰: 1.0.10
// 鏇存柊鏃ユ湡: 2025-12-17
// 浣滆€? Sut
// 鎻忚堪: 绠€鍖栫殑鍚姩绠＄悊鎻愪緵鑰?
import 'package:flutter/foundation.dart';

// 绠€鍖栫殑鍚姩绠＄悊鎻愪緵鑰?
class StartupManagerProvider extends ChangeNotifier {
  // 绠€鍖栧疄鐜帮紝浠呮彁渚涘熀鏈姛鑳?
  List<String> startupApps = [];
  Future<void> loadStartupApps() async {
    // 绠€鍖栧疄鐜帮紝涓嶅疄闄呭姞杞藉惎鍔ㄩ」
    startupApps = [];
    notifyListeners();
  }
}

