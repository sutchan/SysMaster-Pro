// lib/main.dart v1.8.162
// 应用入口与主壳（T-23 重构后）：状态与动作逻辑已全部下沉至
// lib/controllers/app_controller.dart（ChangeNotifier），本文件只保留
// 编排职责：应用装配、导航壳、弹窗/消息通道、键盘快捷键。

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'controllers/app_controller.dart';
import 'models/app_prefs.dart';
import 'theme/app_theme.dart';
import 'ui/app_sidebar.dart';
import 'ui/app_top_bar.dart';
import 'ui/command_palette.dart';
import 'ui/main_shell_keys.dart';
import 'ui/main_shell_screens.dart';
import 'ui/nav_items.dart';
import 'ui/quick_optimize_dialog.dart';

void main() {
  runApp(const SysMasterApp());
}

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

class MainShell extends StatefulWidget {
  final AppThemeMode themeMode;
  final UiMode uiMode;
  final int refreshIntervalSec;
  final bool autoStartWithWindows;
  final bool minimizeToTray;
  final bool confirmBeforeClean;
  final ValueChanged<AppThemeMode> onThemeChanged;
  final ValueChanged<UiMode> onUiModeChanged;
  final ValueChanged<int> onRefreshIntervalChanged;
  final ValueChanged<bool> onAutoStartChanged;
  final ValueChanged<bool> onMinimizeToTrayChanged;
  final ValueChanged<bool> onConfirmBeforeCleanChanged;

  const MainShell({
    super.key,
    required this.themeMode,
    required this.uiMode,
    required this.refreshIntervalSec,
    required this.autoStartWithWindows,
    required this.minimizeToTray,
    required this.confirmBeforeClean,
    required this.onThemeChanged,
    required this.onUiModeChanged,
    required this.onRefreshIntervalChanged,
    required this.onAutoStartChanged,
    required this.onMinimizeToTrayChanged,
    required this.onConfirmBeforeCleanChanged,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late final AppController _controller;
  final FocusNode _keyboardFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = AppController();
    _controller.onMessage = _showMessage;
    _controller.startIdleTrigger();
    _controller.startMetricsSampling();
  }

  @override
  void didUpdateWidget(covariant MainShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshIntervalSec != widget.refreshIntervalSec) {
      _controller.syncRefreshInterval(widget.refreshIntervalSec);
    }
    // 专家项在「简单版」下不可见；若当前正停留在专家项上，切换模式后必须回落
    // 到第一个可见项。此处直接赋值而不用 setState——didUpdateWidget 本身已在
    // 重建流程中，父级必然会再次 build，无需（也不宜）再 markNeedsBuild。
    if (oldWidget.uiMode != widget.uiMode) {
      final items = buildNavItems();
      final idx = _controller.selectedIndex.clamp(0, items.length - 1);
      if (widget.uiMode != UiMode.expert && items[idx].mode == UiMode.expert) {
        _controller.selectIndex(0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _keyboardFocusNode.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _openCommandPalette() {
    openCommandPalette(
      context,
      onQuickOptimize: _quickOptimize,
      onNavigateCleaner: () => _controller.selectIndex(1),
      onNavigateProcess: () => _controller.selectIndex(2),
      onNavigateStartup: () => _controller.selectIndex(3),
      onNavigateNetwork: () => _controller.selectIndex(4),
      onTrimMemory: () => _controller.trimMemory(),
    );
  }

  void _quickOptimize() {
    showQuickOptimizeDialog(context, onComplete: _controller.quickOptimizeComplete);
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    return handleShellKeyEvent(
      node: node,
      event: event,
      controller: _controller,
      openCommandPalette: _openCommandPalette,
      quickOptimize: _quickOptimize,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isExpert = widget.uiMode == UiMode.expert;
    final navItems = buildNavItems();

    return ListenableBuilder(
      listenable: _controller,
      builder: (BuildContext context, _) {
        // 索引兜底：selectedIndex 越界时按 0 处理（不再在 build 期间写 State）。
        final safeIndex = _controller.selectedIndex.clamp(0, navItems.length - 1);
        if (safeIndex != _controller.selectedIndex) {
          // 延迟到本帧之后再修正状态，避免 build 期间副作用。
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _controller.selectedIndex != safeIndex) {
              _controller.selectIndex(safeIndex);
            }
          });
        }

        return Listener(
          // 鼠标/触摸活动同样刷新空闲基准（T-13）。
          onPointerDown: (_) => _controller.notifyUserActivity(),
          onPointerMove: (_) => _controller.notifyUserActivity(),
          onPointerSignal: (_) => _controller.notifyUserActivity(),
          child: Focus(
            focusNode: _keyboardFocusNode,
            autofocus: true,
            onKeyEvent: _handleKeyEvent,
            child: Scaffold(
              body: Column(
                children: [
                  // Windows 11 Fluent 顶栏
                  AppTopBar(
                    isDark: isDark,
                    uiMode: widget.uiMode,
                    themeMode: widget.themeMode,
                    appVersion: 'v1.8.162',
                    onOpenCommandPalette: _openCommandPalette,
                    onQuickOptimize: _quickOptimize,
                    onUiModeChanged: widget.onUiModeChanged,
                    onThemeChanged: widget.onThemeChanged,
                  ),

                  // 主体区域：左侧导航栏 + 右侧功能页面
                  Expanded(
                    child: Row(
                      children: [
                        // 侧边栏
                        AppSidebar(
                          isDark: isDark,
                          navItems: navItems,
                          selectedIndex: safeIndex,
                          isExpert: isExpert,
                          onSelect: _controller.selectIndex,
                        ),

                        // 右侧功能屏幕内容
                        Expanded(
                          child: Container(
                            color: isDark ? AppTheme.darkBg : AppTheme.lightBg,
                            child: buildMainContentScreen(
                              context: context,
                              controller: _controller,
                              themeMode: widget.themeMode,
                              uiMode: widget.uiMode,
                              refreshIntervalSec: widget.refreshIntervalSec,
                              autoStartWithWindows: widget.autoStartWithWindows,
                              minimizeToTray: widget.minimizeToTray,
                              confirmBeforeClean: widget.confirmBeforeClean,
                              onThemeChanged: widget.onThemeChanged,
                              onUiModeChanged: widget.onUiModeChanged,
                              onRefreshIntervalChanged: (i) =>
                                  widget.onRefreshIntervalChanged(i),
                              onAutoStartChanged: widget.onAutoStartChanged,
                              onMinimizeToTrayChanged: widget.onMinimizeToTrayChanged,
                              onConfirmBeforeCleanChanged:
                                  widget.onConfirmBeforeCleanChanged,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
