// lib/ui/main_shell_layout.dart v1.8.166
// 主壳脚手架构建（T-23）：从 _MainShellState.build 抽出，让 main_shell.dart
// 的状态类保持在 200 行内。仅负责 ListenableBuilder → Listener → Scaffold 的
// 组装；索引兜底与挂载判断仍留在状态类（需要 BuildContext/WidgetsBinding）。

import 'package:flutter/material.dart';

import '../controllers/app_controller.dart';
import '../models/app_prefs.dart';
import '../theme/app_theme.dart';
import 'app_sidebar.dart';
import 'app_top_bar.dart';
import 'main_shell_keys.dart';
import 'main_shell_screens.dart';
import 'nav_items.dart';

/// 构建主壳的可视结构：顶栏 + 侧边栏 + 右侧功能屏。
///
/// [safeIndex] 由状态类先行 clamp 得到，避免在本函数内写 State。
Widget buildShellScaffold({
  required BuildContext context,
  required AppController controller,
  required bool isDark,
  required int safeIndex,
  required List<NavItem> navItems,
  required UiMode uiMode,
  required AppThemeMode themeMode,
  required int refreshIntervalSec,
  required bool autoStartWithWindows,
  required bool minimizeToTray,
  required bool confirmBeforeClean,
  required VoidCallback openCommandPalette,
  required VoidCallback quickOptimize,
  required VoidCallback navigateCleaner,
  required ValueChanged<UiMode> onUiModeChanged,
  required ValueChanged<AppThemeMode> onThemeChanged,
  required ValueChanged<int> onRefreshIntervalChanged,
  required ValueChanged<bool> onAutoStartChanged,
  required ValueChanged<bool> onMinimizeToTrayChanged,
  required ValueChanged<bool> onConfirmBeforeCleanChanged,
}) {
  final isExpert = uiMode == UiMode.expert;

  return ListenableBuilder(
    listenable: controller,
    builder: (BuildContext context, _) {
      return Listener(
        // 鼠标/触摸活动同样刷新空闲基准（T-13）。
        onPointerDown: (_) => controller.notifyUserActivity(),
        onPointerMove: (_) => controller.notifyUserActivity(),
        onPointerSignal: (_) => controller.notifyUserActivity(),
        child: Focus(
          autofocus: true,
          onKeyEvent: (FocusNode node, KeyEvent event) => handleShellKeyEvent(
            node: node,
            event: event,
            controller: controller,
            openCommandPalette: openCommandPalette,
            quickOptimize: quickOptimize,
            // v1.8.165：恢复重构时丢失的 `Ctrl+Shift+C` → C 盘清理页。
            navigateCleaner: navigateCleaner,
          ),
          child: Scaffold(
            body: Column(
              children: [
                // Windows 11 Fluent 顶栏
                AppTopBar(
                  isDark: isDark,
                  uiMode: uiMode,
                  themeMode: themeMode,
                  appVersion: 'v1.8.169',
                  onOpenCommandPalette: openCommandPalette,
                  onQuickOptimize: quickOptimize,
                  onUiModeChanged: onUiModeChanged,
                  onThemeChanged: onThemeChanged,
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
                        onSelect: controller.selectIndex,
                      ),

                      // 右侧功能屏幕内容
                      Expanded(
                        child: Container(
                          color: isDark ? AppTheme.darkBg : AppTheme.lightBg,
                          child: buildMainContentScreen(
                            context: context,
                            controller: controller,
                            themeMode: themeMode,
                            uiMode: uiMode,
                            refreshIntervalSec: refreshIntervalSec,
                            autoStartWithWindows: autoStartWithWindows,
                            minimizeToTray: minimizeToTray,
                            confirmBeforeClean: confirmBeforeClean,
                            onThemeChanged: onThemeChanged,
                            onUiModeChanged: onUiModeChanged,
                            onRefreshIntervalChanged: onRefreshIntervalChanged,
                            onAutoStartChanged: onAutoStartChanged,
                            onMinimizeToTrayChanged: onMinimizeToTrayChanged,
                            onConfirmBeforeCleanChanged: onConfirmBeforeCleanChanged,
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
