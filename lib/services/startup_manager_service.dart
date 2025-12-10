/// 文件名: startup_manager_service.dart

/// 版本: 1.0.8

/// 更新日期: 2025-12-01

/// 作者: Sut

/// 描述: 启动项管理服务，用于管理Windows系统启动项

import 'dart:async';

import 'dart:io';

import '../models/startup_app.dart';

import '../modules/log_manager.dart';

import 'package:process_run/process_run.dart';

/// 启动项管理服务，用于管理Windows系统启动项

/// 实现了单例模式，提供启动项的获取、启用、禁用、添加、删除等功能

class StartupManagerService {

  static final StartupManagerService _instance =

      StartupManagerService._internal();

  /// 工厂构造函数，返回单例实例

  factory StartupManagerService() {

    return _instance;

  }

  /// 私有构造函数

  StartupManagerService._internal();

  final LogManager _logManager = LogManager();

  /// Get startup applications from Windows registry

  Future<List<StartupApp>> getRegistryStartupApps() async {

    final List<StartupApp> apps = [];

    try {

      // Registry paths for startup items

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

    } catch (e) {

      await _logManager.logError(

          'Failed to get registry startup apps: $e', 'StartupManagerService');

    }

    return apps;

  }

  /// Get startup applications from a specific registry path

  Future<List<StartupApp>> _getStartupAppsFromRegistryPath(

      String registryPath) async {

    final List<StartupApp> apps = [];

    try {

      // Query registry for startup items

      final result = await runExecutableArguments(

        'reg',

        ['query', registryPath, '/v', '*'],

        runInShell: true,

      );

      final output = result.stdout.toString();

      final lines = output.split('\n');

      // Parse registry output

      for (int i = 0; i < lines.length; i++) {

        final line = lines[i].trim();

        if (line.isEmpty ||

            line.startsWith('HKEY_') ||

            line.startsWith('---')) {

          continue;

        }

        // Split line into parts: name, type, data

        final parts = line.split(RegExp(r'\s+'));

        if (parts.length < 3) {

          continue;

        }

        final name = parts[0];

        final type = parts[1];

        final data = parts.sublist(2).join(' ');

        if (type == 'REG_SZ' || type == 'REG_EXPAND_SZ') {

          // Parse executable path and arguments

          final executableAndArgs = _parseExecutableAndArgs(data);

          final executable = executableAndArgs[0];

          final arguments = executableAndArgs[1];

          // Create StartupApp instance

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

    } catch (e) {

      await _logManager.logError(

          'Failed to get startup apps from $registryPath: $e',

          'StartupManagerService');

    }

    return apps;

  }

  /// Get startup applications from Windows startup folders

  Future<List<StartupApp>> getStartupFolderApps() async {

    final List<StartupApp> apps = [];

    try {

      // Get all startup folder paths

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

    } catch (e) {

      await _logManager.logError(

          'Failed to get startup folder apps: $e', 'StartupManagerService');

    }

    return apps;

  }

  /// Get all Windows startup folder paths

  Future<List<String>> _getStartupFolders() async {

    final List<String> folders = [];

    try {

      // Get user startup folder

      final userStartup = await runExecutableArguments(

        'echo',

        ['%APPDATA%\\Microsoft\\Windows\\Start Menu\\Programs\\Startup'],

        runInShell: true,

      );

      folders.add(userStartup.stdout.toString().trim());

      // Get public startup folder

      final publicStartup = await runExecutableArguments(

        'echo',

        ['%PUBLIC%\\Microsoft\\Windows\\Start Menu\\Programs\\Startup'],

        runInShell: true,

      );

      folders.add(publicStartup.stdout.toString().trim());

    } catch (e) {

      await _logManager.logError(

          'Failed to get startup folders: $e', 'StartupManagerService');

    }

    return folders;

  }

  /// Get all startup applications from registry and startup folders

  Future<List<StartupApp>> getAllStartupApps() async {

    final List<StartupApp> allApps = [];

    try {

      // Get registry startup apps

      final registryApps = await getRegistryStartupApps();

      allApps.addAll(registryApps);

      // Get startup folder apps

      final folderApps = await getStartupFolderApps();

      allApps.addAll(folderApps);

    } catch (e) {

      await _logManager.logError(

          'Failed to get all startup apps: $e', 'StartupManagerService');

    }

    return allApps;

  }

  /// Enable a startup application

  Future<bool> enableStartupApp(StartupApp app) async {

    try {

      if (app.registryPath != null) {

        // Enable registry startup item

        final registryKey = app.registryPath!;

        final valueName = app.name;

        // Build full command string

        final fullCommand = app.arguments != null && app.arguments!.isNotEmpty

            ? '"${app.executable}" ${app.arguments!}'

            : '"${app.executable}"';

        // Add registry entry

        final result = await runExecutableArguments(

          'reg',

          [

            'add',

            registryKey,

            '/v',

            valueName,

            '/t',

            'REG_SZ',

            '/d',

            fullCommand,

            '/f'

          ],

          runInShell: true,

        );

        return result.exitCode == 0;

      } else if (app.startupLocation != null) {

        // Enable startup folder item by removing .disabled extension

        final originalPath = app.executable;

        final disabledPath = '$originalPath.disabled';

        final disabledFile = File(disabledPath);

        if (disabledFile.existsSync()) {

          // Rename to original name to enable

          await disabledFile.rename(originalPath);

          return true;

        }

        return false;

      }

      return false;

    } catch (e) {

      await _logManager.logError('Failed to enable startup app ${app.name}: $e',

          'StartupManagerService');

      return false;

    }

  }

  /// Disable a startup application

  Future<bool> disableStartupApp(StartupApp app) async {

    try {

      if (app.registryPath != null) {

        // Disable registry startup item by deleting registry entry

        final registryKey = app.registryPath!;

        final valueName = app.name;

        // Delete registry entry

        final result = await runExecutableArguments(

          'reg',

          ['delete', registryKey, '/v', valueName, '/f'],

          runInShell: true,

        );

        return result.exitCode == 0;

      } else if (app.startupLocation != null) {

        // Disable startup folder item by adding .disabled extension

        final originalPath = app.executable;

        final disabledPath = '$originalPath.disabled';

        final originalFile = File(originalPath);

        if (originalFile.existsSync()) {

          // Rename to add .disabled extension

          await originalFile.rename(disabledPath);

          return true;

        }

        return false;

      }

      return false;

    } catch (e) {

      await _logManager.logError(

          'Failed to disable startup app ${app.name}: $e',

          'StartupManagerService');

      return false;

    }

  }

  /// Delete a startup application

  Future<bool> deleteStartupApp(StartupApp app) async {

    try {

      if (app.registryPath != null) {

        // Delete registry startup item

        final registryKey = app.registryPath!;

        final valueName = app.name;

        // Delete registry entry

        final result = await runExecutableArguments(

          'reg',

          ['delete', registryKey, '/v', valueName, '/f'],

          runInShell: true,

        );

        return result.exitCode == 0;

      } else if (app.startupLocation != null) {

        // Delete startup folder item and its disabled version if exists

        final originalPath = app.executable;

        final originalFile = File(originalPath);

        if (originalFile.existsSync()) {

          await originalFile.delete();

        }

        // Delete disabled version if it exists

        final disabledPath = '$originalPath.disabled';

        final disabledFile = File(disabledPath);

        if (disabledFile.existsSync()) {

          await disabledFile.delete();

        }

        return true;

      }

      return false;

    } catch (e) {

      await _logManager.logError('Failed to delete startup app ${app.name}: $e',

          'StartupManagerService');

      return false;

    }

  }

  /// Add a new startup application

  Future<bool> addStartupApp(StartupApp app) async {

    try {

      if (app.registryPath != null) {

        // Add registry startup item

        final registryKey = app.registryPath!;

        final valueName = app.name;

        // Build full command string

        final fullCommand = app.arguments != null && app.arguments!.isNotEmpty

            ? '"${app.executable}" ${app.arguments!}'

            : '"${app.executable}"';

        // Add registry entry

        final result = await runExecutableArguments(

          'reg',

          [

            'add',

            registryKey,

            '/v',

            valueName,

            '/t',

            'REG_SZ',

            '/d',

            fullCommand,

            '/f'

          ],

          runInShell: true,

        );

        return result.exitCode == 0;

      } else if (app.startupLocation != null) {

        // Add startup folder shortcut

        final startupFolder = app.startupLocation!;

        final shortcutPath = '$startupFolder\\${app.name}.lnk';

        // Create shortcut using PowerShell

        final psCommand = '''

        \$WScriptShell = New-Object -ComObject WScript.Shell

        \$Shortcut = \$WScriptShell.CreateShortcut('$shortcutPath')

        \$Shortcut.TargetPath = '${app.executable}'

        \$Shortcut.WorkingDirectory = Split-Path '${app.executable}'

        \$Shortcut.Save()

        ''';

        final result = await runExecutableArguments(

          'powershell',

          ['-Command', psCommand],

          runInShell: true,

        );

        return result.exitCode == 0;

      }

      return false;

    } catch (e) {

      await _logManager.logError(

          'Failed to add startup app ${app.name}: $e', 'StartupManagerService');

      return false;

    }

  }

  /// Edit an existing startup application

  Future<bool> editStartupApp(StartupApp app) async {

    try {

      // Edit by deleting and re-adding the app

      await deleteStartupApp(app);

      return await addStartupApp(app);

    } catch (e) {

      await _logManager.logError('Failed to edit startup app ${app.name}: $e',

          'StartupManagerService');

      return false;

    }

  }

  /// Backup startup items to JSON format

  Future<Map<String, dynamic>> backupStartupItems(

      List<StartupApp> items) async {

    try {

      // Create backup data structure

      final backupData = {

        'version': '1.0',

        'backupDate': DateTime.now().toIso8601String(),

        'startupItems': items.map((item) => item.toJson()).toList(),

      };

      return backupData;

    } catch (e) {

      await _logManager.logError(

          'Failed to backup startup items: $e', 'StartupManagerService');

      rethrow;

    }

  }

  /// Restore startup items from JSON backup data

  Future<bool> restoreStartupItems(Map<String, dynamic> backupData) async {

    try {

      final List<dynamic> itemsJson = backupData['startupItems'];

      for (final itemJson in itemsJson) {

        final app = StartupApp.fromJson(itemJson as Map<String, dynamic>);

        await addStartupApp(app);

      }

      return true;

    } catch (e) {

      await _logManager.logError(

          'Failed to restore startup items: $e', 'StartupManagerService');

      return false;

    }

  }

  /// Parse command line into executable path and arguments

  List<String> _parseExecutableAndArgs(String commandLine) {

    // Handle quoted executable paths

    if (commandLine.startsWith('"')) {

      final endQuoteIndex = commandLine.indexOf('"', 1);

      if (endQuoteIndex != -1) {

        final executable = commandLine.substring(1, endQuoteIndex);

        final arguments = commandLine.substring(endQuoteIndex + 1).trim();

        return [executable, arguments];

      }

    }

    // Handle unquoted executable paths

    final spaceIndex = commandLine.indexOf(' ');

    if (spaceIndex != -1) {

      final executable = commandLine.substring(0, spaceIndex);

      final arguments = commandLine.substring(spaceIndex + 1).trim();

      return [executable, arguments];

    }

    // No arguments case

    return [commandLine, ''];

  }

}
