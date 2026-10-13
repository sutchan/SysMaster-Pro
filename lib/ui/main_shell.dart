// lib/ui/main_shell.dart v1.8.162
// 导航壳（T-23 重构后）：只保留**编排**职责——装配控制器、消息通道（SnackBar）、
// 弹窗入口、键盘快捷键与生命周期；所有真实状态/动作下沉至 AppController。
// 可视结构由 lib/ui/main_shell_layout.dart 的 buildShellScaffold 组装。

import 'package:flutter/material.dart';

import '../controllers/app_controller.dart';
import '../models/app_prefs.dart';
import 'command_palette.dart';
import 'main_shell_layout.dart';
import 'nav_items.dart';
import 'quick_optimize_dialog.dart';

/// 主壳组件：把全局偏好透传给主壳布局，并把 Shell 自身的事件通道接到控制器。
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
    // 到第一个可见项。
    //
    // ⚠️ v1.8.163 审查修复：此处原本调用 `_controller.selectIndex(0)`，
    // 而它内部会 `notifyListeners()`。`didUpdateWidget` 是在**父级重建流程
    // 中**被调用的，此时同步通知监听器 → ListenableBuilder 在 build 期间
    // `setState` → Flutter 抛
    //「setState() or markNeedsBuild() called during build」。
    // 即从专家模式切到简单版、且当前停在专家页时会**直接崩 UI**。
    // 原实现（重构前）刻意只做字段赋值、不触发重建——本函数上方注释
    // 至今仍写着「无需（也不宜）再 markNeedsBuild」，重构时把这个约束丢了。
    // 现恢复：只赋值不通知（本次重建本就会读取新值）。
    if (oldWidget.uiMode != widget.uiMode) {
      final items = buildNavItems();
      final idx = _controller.selectedIndex.clamp(0, items.length - 1);
      if (widget.uiMode != UiMode.expert && items[idx].mode == UiMode.expert) {
        _controller.selectedIndex = 0;
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final navItems = buildNavItems();

    // 索引兜底：selectedIndex 越界时按 0 处理（不在 build 期间写 State）。
    final safeIndex = _controller.selectedIndex.clamp(0, navItems.length - 1);
    if (safeIndex != _controller.selectedIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _controller.selectedIndex != safeIndex) {
          _controller.selectIndex(safeIndex);
        }
      });
    }

    return buildShellScaffold(
      context: context,
      controller: _controller,
      isDark: isDark,
      safeIndex: safeIndex,
      navItems: navItems,
      uiMode: widget.uiMode,
      themeMode: widget.themeMode,
      refreshIntervalSec: widget.refreshIntervalSec,
      autoStartWithWindows: widget.autoStartWithWindows,
      minimizeToTray: widget.minimizeToTray,
      confirmBeforeClean: widget.confirmBeforeClean,
      openCommandPalette: _openCommandPalette,
      quickOptimize: _quickOptimize,
      // v1.8.163：恢复重构时丢失的 `Ctrl+Shift+C` → C 盘清理页。
      navigateCleaner: () => _controller.selectIndex(1),
      onThemeChanged: widget.onThemeChanged,
      onUiModeChanged: widget.onUiModeChanged,
      onRefreshIntervalChanged: widget.onRefreshIntervalChanged,
      onAutoStartChanged: widget.onAutoStartChanged,
      onMinimizeToTrayChanged: widget.onMinimizeToTrayChanged,
      onConfirmBeforeCleanChanged: widget.onConfirmBeforeCleanChanged,
    );
  }
}
