// lib/ui/main_shell_screens.dart v1.8.162
// 主壳内容屏构建（T-23）：从 _MainShellState.build 抽出的屏幕路由表。
// 仅依赖构造参数，不反向 import main.dart（避免循环依赖）。

import 'package:flutter/material.dart';

import '../controllers/app_controller.dart';
import '../models/app_prefs.dart';
import '../screens/about_screen.dart';
import '../screens/cleaner_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/logs_screen.dart';
import '../screens/network_screen.dart';
import '../screens/optimizer_screen.dart';
import '../screens/process_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/startup_screen.dart';
import '../screens/tasks_screen.dart';
import '../services/ping_service.dart';

/// 按导航索引构建右侧内容屏。
///
/// [settings*] 与对应回调由 MainShell 透传（设置页数据源仍是 widget 字段，
/// 未纳入控制器——它们只影响主题/刷新周期，由 _SysMasterAppState 持有）。
Widget buildMainContentScreen({
  required BuildContext context,
  required AppController controller,
  required AppThemeMode themeMode,
  required UiMode uiMode,
  required int refreshIntervalSec,
  required bool autoStartWithWindows,
  required bool minimizeToTray,
  required bool confirmBeforeClean,
  required ValueChanged<AppThemeMode> onThemeChanged,
  required ValueChanged<UiMode> onUiModeChanged,
  required ValueChanged<int> onRefreshIntervalChanged,
  required ValueChanged<bool> onAutoStartChanged,
  required ValueChanged<bool> onMinimizeToTrayChanged,
  required ValueChanged<bool> onConfirmBeforeCleanChanged,
}) {
  final isExpert = uiMode == UiMode.expert;
  switch (controller.selectedIndex) {
    case 0:
      return DashboardScreen(
        metric: controller.metric,
        cpuHistory: controller.cpuHistory,
        ramHistory: controller.ramHistory,
        gpuHistory: controller.gpuHistory,
        netHistory: controller.netHistory,
        cumulativeRamReclaimedGB: controller.cumulativeRamReclaimedGB,
        cumulativeDiskCleanedGB: controller.cumulativeDiskCleanedGB,
        bootTimeSavedSec: controller.bootTimeSavedSec,
        onQuickOptimize: () => controller.quickOptimizeComplete(),
        onNavigateCleaner: () => controller.selectIndex(1),
        onNavigateProcess: () => controller.selectIndex(2),
        onNavigateStartup: () => controller.selectIndex(3),
        onNavigateOptimizer: () => controller.selectIndex(5),
        isExpert: isExpert,
      );
    case 1:
      return CleanerScreen(
        categories: controller.cleanCategories,
        largeFiles: controller.largeFiles,
        onClean: controller.handleClean,
        onDeleteLargeFiles: controller.handleDeleteLargeFiles,
        largeFileListOk: controller.largeFileListOk,
        largeFileListMessage: controller.largeFileListMessage,
      );
    case 2:
      return ProcessScreen(
        processes: controller.processes,
        listOk: controller.processListOk,
        listMessage: controller.processListMessage,
        onKillProcess: controller.killProcess,
      );
    case 3:
      return StartupScreen(
        items: controller.startupItems,
        onToggle: controller.handleToggleStartup,
        listOk: controller.startupListOk,
        listMessage: controller.startupListMessage,
      );
    case 4:
      return NetworkScreen(
        metric: controller.metric,
        netHistory: controller.netHistory,
        appUsages: controller.networkApps,
        connections: controller.connections,
        listOk: controller.connectionListOk,
        listMessage: controller.connectionListMessage,
        // 注入而非在屏内直接调用静态方法：使 NetworkScreen 可在无
        // 平台通道的测试环境下渲染（T-17 的前置条件）。
        loadPingReport: PingService.probe,
      );
    case 5:
      return OptimizerScreen(
        items: controller.optimizations,
        onToggle: controller.handleToggleOptimization,
        onTrimMemory: () => controller.trimMemory(),
      );
    case 6:
      return LogsScreen(
        logs: controller.logs,
        onClearLogs: controller.clearLogs,
      );
    case 7:
      return TasksScreen(
        tasks: controller.tasks,
        idleTriggerEnabled: controller.idleTriggerEnabled,
        idleMinutes: AppControllerBase.idleMinutes,
        cpuLimitPercent: AppControllerBase.idleCpuLimitPercent,
        lastIdleTriggerText: controller.lastIdleTriggerText,
        onIdleTriggerChanged: controller.handleIdleTriggerChanged,
        onToggle: controller.toggleTask,
        onAddTask: controller.addTask,
      );
    case 8:
      return SettingsScreen(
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
      );
    case 9:
    default:
      return const AboutScreen();
  }
}
