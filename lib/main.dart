import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:sysmaster_pro/l10n/app_localizations.dart';
import 'package:sysmaster_pro/models/app_settings.dart';
import 'package:sysmaster_pro/models/navigation_item.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/providers/performance_monitor_provider.dart';
import 'package:sysmaster_pro/providers/performance_optimizer_provider.dart';
import 'package:sysmaster_pro/providers/c_drive_cleaner_provider.dart';
import 'package:sysmaster_pro/providers/process_manager_provider.dart';
import 'package:sysmaster_pro/providers/settings_provider.dart';
import 'package:sysmaster_pro/providers/startup_manager_provider.dart';
import 'package:sysmaster_pro/screens/about_screen.dart';
import 'package:sysmaster_pro/screens/cleanup_history_screen.dart';
import 'package:sysmaster_pro/screens/c_drive_cleaner_screen.dart';
import 'package:sysmaster_pro/screens/component_showcase_screen.dart';
import 'package:sysmaster_pro/screens/dashboard/dashboard_screen.dart';
import 'package:sysmaster_pro/screens/disk_management_screen.dart';
import 'package:sysmaster_pro/screens/log_viewer_screen.dart';
import 'package:sysmaster_pro/screens/maintenance_task_screen.dart';
import 'package:sysmaster_pro/screens/memory_optimizer_screen.dart';
import 'package:sysmaster_pro/screens/network_monitor_screen.dart';
import 'package:sysmaster_pro/screens/performance_monitor_screen.dart';
import 'package:sysmaster_pro/screens/performance_optimizer_screen.dart';
import 'package:sysmaster_pro/screens/process_manager_screen.dart';
import 'package:sysmaster_pro/screens/scheduled_task_screen.dart';
import 'package:sysmaster_pro/screens/settings_screen.dart';
import 'package:sysmaster_pro/screens/startup_manager_screen.dart';
import 'package:sysmaster_pro/screens/system_info_screen.dart';
import 'package:sysmaster_pro/screens/system_optimization_screen.dart';
import 'package:sysmaster_pro/services/system/performance_optimization_service.dart';
import 'package:sysmaster_pro/services/system/window_state_service.dart';
import 'package:sysmaster_pro/utils/error_message_sanitizer.dart';
import 'package:sysmaster_pro/utils/theme_utils.dart';
import 'package:sysmaster_pro/widgets/main_layout.dart';
import 'package:window_manager/window_manager.dart';

part 'main_screen.dart';
part 'main_bootstrap.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _installErrorHandlers();
  final logManager = LogManager();
  await logManager.initialize();
  await logManager.logInfo('SysMaster-Pro application started', 'MainApp');

  // 初始化窗口管理器（恢复窗口位置/尺寸），优先于耗时预热以保证窗口尽快显示
  await _initWindow();

  // 预热性能优化服务单例（无需持有引用，单例自身管理生命周期）。
  // 启动期的系统命令执行可能因权限/环境异常失败，必须隔离异常，
  // 否则未捕获的异常会直接终止进程导致应用闪退（无法进入 UI）。
  try {
    await PerformanceOptimizationService().initialize();
  } on Object catch (e) {
    await logManager.logError('性能优化服务预热失败（不影响应用启动）: $e', 'MainApp');
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    // release 模式用友好错误界面替换默认红屏（§12），详细错误已脱敏入日志
    ErrorWidget.builder = (details) {
      if (kDebugMode) return Center(child: Text(details.exceptionAsString()));
      return const Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text('发生未知错误，应用已记录该问题。请重启后重试。', textAlign: TextAlign.center),
          ),
        ),
      );
    };
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => StartupManagerProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => PerformanceMonitorProvider()),
        ChangeNotifierProvider(create: (_) => PerformanceOptimizerProvider()),
        ChangeNotifierProvider(create: (_) => ProcessManagerProvider()),
        ChangeNotifierProvider(create: (_) => CDriveCleanerProvider()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, child) {
          final themeMode = settingsProvider.settings.themeMode;
          ThemeMode appThemeMode;
          switch (themeMode) {
            case 'light':
              appThemeMode = ThemeMode.light;
              break;
            case 'dark':
              appThemeMode = ThemeMode.dark;
              break;
            case 'system':
            default:
              appThemeMode = ThemeMode.system;
              break;
          }
          final language = settingsProvider.settings.language;
          final locale = language.isEmpty
              ? const Locale('zh')
              : Locale(language);
          return MaterialApp(
            title: 'SysMaster-Pro',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.getThemeData(AppThemeMode.light),
            darkTheme: AppTheme.getThemeData(AppThemeMode.dark),
            themeMode: appThemeMode,
            locale: locale,
            // gen-l10n：使用生成的 AppLocalizations.delegate（手写版同样暴露该静态成员，故本改写在运行 flutter gen-l10n 前后均可编译）
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: const MainScreen(),
          );
        },
      ),
    );
  }
}
