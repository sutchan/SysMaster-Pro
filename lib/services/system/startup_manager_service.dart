// lib/services/system/startup_manager_service.dart v1.4.2
import 'dart:async';
import 'dart:io';
import '../../models/startup_app.dart';
import '../../modules/log_manager.dart';
import '../../utils/command_executor.dart';

class StartupManagerService {
  static final StartupManagerService _instance = StartupManagerService._internal();
  factory StartupManagerService() => _instance;
  StartupManagerService._internal();
  final LogManager _logManager = LogManager();

  /// 命令执行超时时间
  static const Duration _commandTimeout = Duration(seconds: 10);

  /// 允许的注册表路径前缀
  static const List<String> _allowedRegistryPathPrefixes = [
    r'HKLM\Software\Microsoft\Windows\CurrentVersion\Run',
    r'HKCU\Software\Microsoft\Windows\CurrentVersion\Run',
    r'HKLM\Software\Wow6432Node\Microsoft\Windows\CurrentVersion\Run',
  ];

  /// 验证注册表路径是否安全
  bool _isRegistryPathSafe(String registryPath) {
    for (final prefix in _allowedRegistryPathPrefixes) {
      if (registryPath.startsWith(prefix)) {
        return true;
      }
    }
    return false;
  }

  // 从Windows注册表获取启动应用
  Future<List<StartupApp>> getRegistryStartupApps() async {
    final List<StartupApp> apps = [];
    try {
      // 启动项的注册表路径
      final registryPaths = [
        r'HKLM\Software\Microsoft\Windows\CurrentVersion\Run',
        r'HKLM\Software\Microsoft\Windows\CurrentVersion\RunOnce',
        r'HKCU\Software\Microsoft\Windows\CurrentVersion\Run',
        r'HKCU\Software\Microsoft\Windows\CurrentVersion\RunOnce',
        r'HKLM\Software\Wow6432Node\Microsoft\Windows\CurrentVersion\Run',
        r'HKLM\Software\Wow6432Node\Microsoft\Windows\CurrentVersion\RunOnce',
      ];
      for (final path in registryPaths) {
        final startupApps = await _getStartupAppsFromRegistryPath(path);
        apps.addAll(startupApps);
      }
    } catch (e, stackTrace) {
      await _logManager.logError(
          'Failed to get registry startup apps', 'StartupManagerService', stackTrace);
    }
    return apps;
  }

  // 从特定注册表路径获取启动应用
  Future<List<StartupApp>> _getStartupAppsFromRegistryPath(
      String registryPath) async {
    final List<StartupApp> apps = [];
    try {
      // 使用安全的命令参数形式
      final result = await CommandExecutor.run(
        'reg',
        ['query', registryPath, '/v', '*'],
        timeout: _commandTimeout,
        runInShell: false,
      );
      final output = result.stdout.toString();
      final lines = output.split('\n');
      // 解析注册表输出
      for (int i = 0; i < lines.length; i++) {
        final line = lines[i].trim();
        if (line.isEmpty ||
            line.startsWith('HKEY_') ||
            line.startsWith('---')) {
          continue;
        }
        // 将行拆分为部分：名称、类型、数据
        final parts = line.split(RegExp(r'\s+'));
        if (parts.length < 3) {
          continue;
        }
        final name = parts[0];
        final type = parts[1];
        final data = parts.sublist(2).join(' ');
        if (type == 'REG_SZ' || type == 'REG_EXPAND_SZ') {
          // 解析可执行文件路径和参数
          final executableAndArgs = _parseExecutableAndArgs(data);
          final executable = executableAndArgs[0];
          final arguments = executableAndArgs[1];
          // 创建StartupApp实例
          final app = StartupApp(
            id: 'registry_${registryPath}_$name',
            name: name,
            executable: executable,
            isEnabled: true,
            arguments: arguments,
            registryPath: registryPath,
            startupLocation: registryPath,
          );
          apps.add(app);
        }
      }
    } catch (e, stackTrace) {
      await _logManager.logError(
          'Failed to get startup apps from registry path',
          'StartupManagerService', stackTrace);
    }
    return apps;
  }

  // 从Windows启动文件夹获取启动应用
  Future<List<StartupApp>> getStartupFolderApps() async {
    final List<StartupApp> apps = [];
    try {
      // 获取所有启动文件夹路径
      final startupFolders = await _getStartupFolders();
      for (final folderPath in startupFolders) {
        final directory = Directory(folderPath);
        if (directory.existsSync()) {
          final files = directory.listSync(recursive: false);
          for (final file in files) {
            if (file is File) {
              final app = StartupApp(
                id: 'folder_${file.path}',
                name: file.path.split(Platform.pathSeparator).last,
                executable: file.path,
                isEnabled: true,
                startupLocation: folderPath,
              );
              apps.add(app);
            }
          }
        }
      }
    } catch (e, stackTrace) {
      await _logManager.logError(
          'Failed to get startup folder apps', 'StartupManagerService', stackTrace);
    }
    return apps;
  }

  // 获取所有Windows启动文件夹路径（安全版本：避免通过 cmd 间接解析环境变量）
  Future<List<String>> _getStartupFolders() async {
    final List<String> folders = [];
    try {
      final appData = Platform.environment['APPDATA'];
      final public = Platform.environment['PUBLIC'];
      if (appData != null) {
        folders.add('$appData\\Microsoft\\Windows\\Start Menu\\Programs\\Startup');
      }
      if (public != null) {
        folders.add('$public\\Microsoft\\Windows\\Start Menu\\Programs\\Startup');
      }
    } catch (e, stackTrace) {
      await _logManager.logError(
          'Failed to get startup folders', 'StartupManagerService', stackTrace);
    }
    return folders;
  }

  // 从注册表和启动文件夹获取所有启动应用
  Future<List<StartupApp>> getAllStartupApps() async {
    final List<StartupApp> allApps = [];
    try {
      // 获取注册表启动应用
      final registryApps = await getRegistryStartupApps();
      allApps.addAll(registryApps);
      // 获取启动文件夹应用
      final folderApps = await getStartupFolderApps();
      allApps.addAll(folderApps);
    } catch (e, stackTrace) {
      await _logManager.logError(
          'Failed to get all startup apps', 'StartupManagerService', stackTrace);
    }
    return allApps;
  }

  // 启用启动应用
  Future<bool> enableStartupApp(StartupApp app) async {
    try {
      // 验证注册表路径安全性（SEC-004）
      if (!_isRegistryPathSafe(app.registryPath)) {
        await _logManager.logError('Invalid registry path for startup app',
            'StartupManagerService');
        return false;
      }

      final registryKey = app.registryPath;
      final valueName = app.name;
      final valueData = app.arguments.isNotEmpty
          ? '"${app.executable}" ${app.arguments}'
          : '"${app.executable}"';

      // 使用安全的命令参数形式（SEC-004）
      final result = await CommandExecutor.run(
        'reg',
        [
          'add',
          registryKey,
          '/v',
          valueName,
          '/t',
          'REG_SZ',
          '/d',
          valueData,
          '/f'
        ],
        timeout: _commandTimeout,
        runInShell: false,
      );
      return result.exitCode == 0;
    } catch (e, stackTrace) {
      await _logManager.logError('Failed to enable startup app',
          'StartupManagerService', stackTrace);
      return false;
    }
  }

  // 禁用启动应用
  Future<bool> disableStartupApp(StartupApp app) async {
    try {
      // 验证注册表路径安全性（SEC-004）
      if (!_isRegistryPathSafe(app.registryPath)) {
        await _logManager.logError('Invalid registry path for startup app',
            'StartupManagerService');
        return false;
      }

      final registryKey = app.registryPath;
      final valueName = app.name;

      // 使用安全的命令参数形式（SEC-004）
      final result = await CommandExecutor.run(
        'reg',
        ['delete', registryKey, '/v', valueName, '/f'],
        timeout: _commandTimeout,
        runInShell: false,
      );
      return result.exitCode == 0;
    } catch (e, stackTrace) {
      await _logManager.logError(
          'Failed to disable startup app',
          'StartupManagerService', stackTrace);
      return false;
    }
  }

  // 删除启动应用
  Future<bool> deleteStartupApp(StartupApp app) async {
    try {
      // 验证注册表路径安全性（SEC-004）
      if (!_isRegistryPathSafe(app.registryPath)) {
        await _logManager.logError('Invalid registry path for startup app',
            'StartupManagerService');
        return false;
      }

      final registryKey = app.registryPath;
      final valueName = app.name;

      // 使用安全的命令参数形式（SEC-004）
      final result = await CommandExecutor.run(
        'reg',
        ['delete', registryKey, '/v', valueName, '/f'],
        timeout: _commandTimeout,
        runInShell: false,
      );
      return result.exitCode == 0;
    } catch (e, stackTrace) {
      await _logManager.logError('Failed to delete startup app',
          'StartupManagerService', stackTrace);
      return false;
    }
  }

  // 添加新的启动应用
  Future<bool> addStartupApp(StartupApp app) async {
    try {
      // 验证注册表路径安全性（SEC-004）
      if (!_isRegistryPathSafe(app.registryPath)) {
        await _logManager.logError('Invalid registry path for startup app',
            'StartupManagerService');
        return false;
      }

      final registryKey = app.registryPath;
      final valueName = app.name;
      final valueData = app.arguments.isNotEmpty
          ? '"${app.executable}" ${app.arguments}'
          : '"${app.executable}"';

      // 使用安全的命令参数形式（SEC-004）
      final result = await CommandExecutor.run(
        'reg',
        [
          'add',
          registryKey,
          '/v',
          valueName,
          '/t',
          'REG_SZ',
          '/d',
          valueData,
          '/f'
        ],
        timeout: _commandTimeout,
        runInShell: false,
      );
      return result.exitCode == 0;
    } catch (e, stackTrace) {
      await _logManager.logError(
          'Failed to add startup app', 'StartupManagerService', stackTrace);
      return false;
    }
  }

  // 编辑现有的启动应用
  Future<bool> editStartupApp(StartupApp app) async {
    try {
      // 通过删除并重新添加应用来编辑
      await deleteStartupApp(app);
      return await addStartupApp(app);
    } catch (e, stackTrace) {
      await _logManager.logError('Failed to edit startup app',
          'StartupManagerService', stackTrace);
      return false;
    }
  }

  // 将启动项备份为JSON格式
  Future<Map<String, dynamic>> backupStartupItems(
      List<StartupApp> items) async {
    try {
      // 创建备份数据结构
    final backupData = {
      'backupDate': DateTime.now().toIso8601String(),
      'startupItems': items.map((item) => item.toJson()).toList(),
    };
      return backupData;
    } catch (e, stackTrace) {
      await _logManager.logError(
          'Failed to backup startup items', 'StartupManagerService', stackTrace);
      rethrow;
    }
  }

  // 从JSON备份数据恢复启动项
  Future<bool> restoreStartupItems(Map<String, dynamic> backupData) async {
    try {
      final List<dynamic> itemsJson = backupData['startupItems'];
      for (final itemJson in itemsJson) {
        final app = StartupApp.fromJson(itemJson as Map<String, dynamic>);
        await addStartupApp(app);
      }
      return true;
    } catch (e, stackTrace) {
      await _logManager.logError(
          'Failed to restore startup items', 'StartupManagerService', stackTrace);
      return false;
    }
  }

  // 解析命令行成可执行文件路径和参数
  List<String> _parseExecutableAndArgs(String commandLine) {
    // 处理带引号的可执行文件路径
    if (commandLine.startsWith('"')) {
      final endQuoteIndex = commandLine.indexOf('"', 1);
      if (endQuoteIndex != -1) {
        final executable = commandLine.substring(1, endQuoteIndex);
        final arguments = commandLine.substring(endQuoteIndex + 1).trim();
        return [executable, arguments];
      }
    }
    // 处理不带引号的可执行文件路径
    final spaceIndex = commandLine.indexOf(' ');
    if (spaceIndex != -1) {
      final executable = commandLine.substring(0, spaceIndex);
      final arguments = commandLine.substring(spaceIndex + 1).trim();
      return [executable, arguments];
    }
    // 无参数情况
    return [commandLine, ''];
  }
}
