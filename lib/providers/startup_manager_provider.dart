// lib/providers/startup_manager_provider.dart v1.4.1
import 'package:flutter/foundation.dart';

// 简化的启动管理提供器
class StartupManagerProvider extends ChangeNotifier {
  // 简化实现，仅提供基本功能
  List<String> startupApps = [];
  Future<void> loadStartupApps() async {
    // 简化实现，不实际加载启动项
    startupApps = [];
    notifyListeners();
  }
}

