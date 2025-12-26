// 文件名: settings_provider.dart
// 版本: 1.0.10
// 更新日期: 2025-12-17
// 作者: Sut
// 描述: 简化的设置提供者
import 'package:flutter/foundation.dart';

// 设置数据模型
class Settings {
  String themeMode = 'system';
  Settings();
}

// 简化的设置提供者
class SettingsProvider extends ChangeNotifier {
  final Settings settings = Settings();
  Future<void> loadSettings() async {
    // 简化实现，不实际加载设置
    notifyListeners();
  }

  Future<void> saveSettings() async {
    // 简化实现，不实际保存设置
  }
}
