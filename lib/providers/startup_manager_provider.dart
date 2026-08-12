// lib/providers/startup_manager_provider.dart v1.6.3
import 'package:flutter/foundation.dart';
import '../modules/startup_manager.dart';
import '../models/system_optimization.dart' as sys_opt;

// 启动项管理提供器：对接底层 StartupManager 真实采集注册表启动项
class StartupManagerProvider extends ChangeNotifier {
  final StartupManager _manager = StartupManager();

  List<sys_opt.StartupApp> startupApps = [];
  bool isLoading = false;
  String errorMessage = '';

  Future<void> loadStartupApps() async {
    isLoading = true;
    errorMessage = '';
    notifyListeners();
    try {
      startupApps = await _manager.getStartupItems();
    } catch (e) {
      errorMessage = e.toString();
      startupApps = [];
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> toggleStartupItem(String itemId, bool enabled) async {
    final success = enabled
        ? await _manager.enableStartupItem(itemId)
        : await _manager.disableStartupItem(itemId);
    if (success) {
      await loadStartupApps();
    }
    notifyListeners();
    return success;
  }
}
