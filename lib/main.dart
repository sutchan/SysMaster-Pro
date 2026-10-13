// lib/main.dart v1.8.162
// 应用入口与主应用装配（T-23 重构后）：状态与动作逻辑全部下沉至
// lib/controllers/app_controller.dart；导航壳 MainShell 见 lib/ui/main_shell.dart。
// 本文件只负责 main() 与顶层 MaterialApp / 主题装配。

import 'package:flutter/material.dart';

import 'models/app_prefs.dart';
import 'theme/app_theme.dart';
import 'ui/main_shell.dart';

void main() {
  runApp(const SysMasterApp());
}

/// 顶层应用：持有主题 / UI 模式 / 刷新周期等全局偏好，并在其变化时重建主壳。
class SysMasterApp extends StatefulWidget {
  const SysMasterApp({super.key});

  @override
  State<SysMasterApp> createState() => _SysMasterAppState();
}

class _SysMasterAppState extends State<SysMasterApp> {
  AppThemeMode _themeMode = AppThemeMode.dark;
  UiMode _uiMode = UiMode.expert;
  int _refreshIntervalSec = 2;
  bool _autoStartWithWindows = true;
  bool _minimizeToTray = true;
  bool _confirmBeforeClean = true;

  @override
  Widget build(BuildContext context) {
    ThemeData theme;
    if (_themeMode == AppThemeMode.light) {
      theme = AppTheme.getLightTheme();
    } else if (_themeMode == AppThemeMode.highContrast) {
      theme = AppTheme.getHighContrastTheme();
    } else {
      theme = AppTheme.getDarkTheme();
    }

    return MaterialApp(
      title: 'SysMaster-Pro · Windows 系统优化工具',
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: MainShell(
        themeMode: _themeMode,
        uiMode: _uiMode,
        refreshIntervalSec: _refreshIntervalSec,
        autoStartWithWindows: _autoStartWithWindows,
        minimizeToTray: _minimizeToTray,
        confirmBeforeClean: _confirmBeforeClean,
        onThemeChanged: (m) => setState(() => _themeMode = m),
        onUiModeChanged: (m) => setState(() => _uiMode = m),
        onRefreshIntervalChanged: (i) => setState(() => _refreshIntervalSec = i),
        onAutoStartChanged: (v) => setState(() => _autoStartWithWindows = v),
        onMinimizeToTrayChanged: (v) => setState(() => _minimizeToTray = v),
        onConfirmBeforeCleanChanged: (v) => setState(() => _confirmBeforeClean = v),
      ),
    );
  }
}
