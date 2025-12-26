// 文件名: startup_manager_provider.dart
// 版本: 1.0.10
// 更新日期: 2025-12-17
// 作者: Sut
// 描述: 简化的启动管理提供者
import 'package:flutter/foundation.dart';

// 简化的启动管理提供者
class StartupManagerProvider extends ChangeNotifier {
  // 简化实现，仅提供基本功能
  List<String> startupApps = [];
  Future<void> loadStartupApps() async {
    // 简化实现，不实际加载启动项
    startupApps = [];
    notifyListeners();
  }
}
