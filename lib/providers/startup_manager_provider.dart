/// 文件名: startup_manager_provider.dart

/// 版本: 1.0.8

/// 更新日期: 2025-12-04

/// 作者: Sut

/// 描述: SysMaster-Pro 模块

import 'package:flutter/foundation.dart';

import '../models/startup_app.dart';

import '../modules/log_manager.dart';

///

class StartupManagerProvider extends ChangeNotifier {

  //

  List<StartupApp> _startupApps = [];

  //

  bool _isLoading = false;

  //

  List<StartupApp> get startupApps => _startupApps;

  //

  bool get isLoading => _isLoading;

  ///

  Future<void> loadStartupApps() async {

    _isLoading = true;

    notifyListeners();

    try {

      //

      await Future.delayed(const Duration(seconds: 1));

      _startupApps = [

        StartupApp(

          id: '1',

          name: '',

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

          executable:

              'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe',

          isEnabled: true,

        ),

      ];

    } catch (e) {

      final logManager = LogManager();

      await logManager.logError(': $e', 'StartupManagerProvider');

    } finally {

      _isLoading = false;

      notifyListeners();

    }

  }

  /// /

  Future<void> toggleStartupApp(String id, bool isEnabled) async {

    final index = _startupApps.indexWhere((app) => app.id == id);

    if (index != -1) {

      _startupApps[index] = StartupApp(

        id: _startupApps[index].id,

        name: _startupApps[index].name,

        executable: _startupApps[index].executable,

        isEnabled: isEnabled,

        arguments: _startupApps[index].arguments,

        registryPath: _startupApps[index].registryPath,

        startupLocation: _startupApps[index].startupLocation,

      );

      notifyListeners();

    }

  }

  ///

  Future<void> removeStartupApp(String id) async {

    _startupApps.removeWhere((app) => app.id == id);

    notifyListeners();

  }

}
