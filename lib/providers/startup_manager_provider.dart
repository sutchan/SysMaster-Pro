// 文件名: startup_manager_provider.dart
// 版本: 1.0.7
// 更新日期: 2025-11-30
// 作者: Sut
// 描述: 启动管理提供者，用于管理启动项数据

import 'package:flutter/foundation.dart';
import '../models/startup_app.dart';

/// 启动管理提供者
class StartupManagerProvider extends ChangeNotifier {
  // 启动项列表
  List<StartupApp> _startupApps = [];
  
  // 是否正在加载
  bool _isLoading = false;
  
  // 获取启动项列表
  List<StartupApp> get startupApps => _startupApps;
  
  // 获取加载状态
  bool get isLoading => _isLoading;
  
  /// 加载启动项
  Future<void> loadStartupApps() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      // 模拟加载启动项数据
      await Future.delayed(const Duration(seconds: 1));
      
      _startupApps = [
        StartupApp(
          id: '1',
          name: '微信',
          executable: 'C:\\Program Files\\WeChat\\WeChat.exe',
          isEnabled: true,
        ),
        StartupApp(
          id: '2',
          name: 'QQ',
          executable: 'C:\\Program Files\\Tencent\\QQ\\Bin\\QQ.exe',
          isEnabled: false,
        ),
        StartupApp(
          id: '3',
          name: 'Chrome',
          executable: 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe',
          isEnabled: true,
        ),
      ];
    } catch (e) {
      print('加载启动项失败: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  /// 启用/禁用启动项
  Future<void> toggleStartupApp(String id, bool enabled) async {
    final index = _startupApps.indexWhere((app) => app.id == id);
    if (index != -1) {
      _startupApps[index] = StartupApp(
        id: _startupApps[index].id,
        name: _startupApps[index].name,
        path: _startupApps[index].path,
        enabled: enabled,
        delay: _startupApps[index].delay,
      );
      notifyListeners();
    }
  }
  
  /// 设置启动延迟
  Future<void> setStartupDelay(String id, int delay) async {
    final index = _startupApps.indexWhere((app) => app.id == id);
    if (index != -1) {
      _startupApps[index] = StartupApp(
        id: _startupApps[index].id,
        name: _startupApps[index].name,
        path: _startupApps[index].path,
        enabled: _startupApps[index].enabled,
        delay: delay,
      );
      notifyListeners();
    }
  }
  
  /// 删除启动项
  Future<void> removeStartupApp(String id) async {
    _startupApps.removeWhere((app) => app.id == id);
    notifyListeners();
  }
}