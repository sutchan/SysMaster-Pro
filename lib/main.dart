// 导入必要的包
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart'; // 确保widgets.dart已导入
import 'package:window_manager/window_manager.dart' as wm; // 使用别名避免冲突

import 'modules/log_manager.dart';
import 'app_core.dart' as app_core;
import 'utils/error_handler.dart';

// 自定义窗口监听器，用于处理窗口关闭事件
class CustomWindowListener extends wm.WindowListener {
  @override
  void onWindowClose() async {
    try {
      LogManager.logInfo('窗口关闭中', 'CustomWindowListener');
      // 应用核心会处理配置保存
    } catch (e) {
      LogManager.logError('关闭窗口时发生错误: $e', 'CustomWindowListener');
    } finally {
      await wm.windowManager.destroy();
    }
  }
}

void main() async {
  try {
    // 确保Flutter绑定已初始化
    WidgetsFlutterBinding.ensureInitialized();
    
    // 初始化日志管理器（这是首要的，确保日志系统可用）
    LogManager.init();
    LogManager.logInfo('应用启动', 'main');
    
    // 初始化窗口管理器
    await wm.windowManager.ensureInitialized();
    
    // 设置窗口参数
    await wm.windowManager.setMinimumSize(const Size(800, 600));
    await wm.windowManager.setSize(const Size(1024, 768));
    await wm.windowManager.center();
    await wm.windowManager.setSkipTaskbar(false);
    
    // 添加窗口标题
    await wm.windowManager.setTitle('SysMaster Pro');
    
    // 设置背景颜色和标题栏样式
    // 注意：某些设置可能需要特定的平台支持
    wm.windowManager.addListener(CustomWindowListener());
    
    // 启用窗口显示
    await wm.windowManager.show();
  } catch (e) {
    LogManager.logError('初始化失败: $e', 'main');
  }
  
  // 添加全局错误捕获
  FlutterError.onError = (details) {
    // 处理Flutter框架错误
    ErrorHandler().handleError(
      message: 'Flutter框架错误',
      error: details.exception,
      stackTrace: details.stack,
      module: 'main',
    );
  };

  // 添加Dart全局异常捕获
  runZonedGuarded(() {
    // 获取应用核心实例
    final appCore = app_core.AppCore.instance;
    
    // 先启动基本UI
    runApp(SysMasterApp(appCore: appCore));
    
    // 延迟初始化系统交互模块（给Flutter引擎足够的时间完成初始化）
    Future.delayed(const Duration(seconds: 1), () {
      try {
        appCore.initialize();
      } catch (e, stackTrace) {
        ErrorHandler().handleError(
          message: '应用核心初始化失败',
          error: e,
          stackTrace: stackTrace,
          module: 'main',
        );
      }
    });
  }, (error, stackTrace) {
    // 处理Dart未捕获异常
    ErrorHandler().handleError(
      message: '未捕获的Dart异常',
      error: error,
      stackTrace: stackTrace,
      module: 'main',
    );
  });
}

// 确保正确扩展StatelessWidget类
class SysMasterApp extends StatelessWidget {
  final app_core.AppCore appCore;
  
  // 正确的构造函数定义
  const SysMasterApp({Key? key, required this.appCore}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SysMaster Pro',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      darkTheme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      themeMode: ThemeMode.system,
      home: const Scaffold(
        body: Center(
          child: Text('SysMaster Pro 正在启动...'),
        ),
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}