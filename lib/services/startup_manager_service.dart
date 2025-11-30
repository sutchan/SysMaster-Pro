/// :? startup_manager_service.dart
/// : 1.0.6
/// : 2025-11-29
/// : Sut
/// : 

import 'dart:async';
import 'dart:io';
import '../models/startup_app.dart';
import '../modules/log_manager.dart';
import 'package:process_run/process_run.dart';

/// ?class StartupManagerService {
  final LogManager _logManager = LogManager();

  /// 
  Future<List<StartupApp>> getRegistryStartupApps() async {
    final List<StartupApp> apps = [];
    
    try {
      // ?      final registryPaths = [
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
      await _logManager.logError(': $e', 'StartupManagerService');
    }
    
    return apps;
  }
  
  /// ?  Future<List<StartupApp>> _getStartupAppsFromRegistryPath(String registryPath) async {
    final List<StartupApp> apps = [];
    
    try {
      // reg query
      final result = await runExecutableArguments(
        'reg',
        ['query', registryPath, '/v', '*'],
        runInShell: true,
      );
      
      final output = result.stdout.toString();
      final lines = output.split('\n');
      
      // 
      for (int i = 0; i < lines.length; i++) {
        final line = lines[i].trim();
        if (line.isEmpty || line.startsWith('HKEY_') || line.startsWith('')) {
          continue;
        }
        
        // :         
        final parts = line.split(RegExp(r'\s+'));
        if (parts.length < 3) {
          continue;
        }
        
        final name = parts[0];
        final type = parts[1];
        final data = parts.sublist(2).join(' ');
        
        if (type == 'REG_SZ' || type == 'REG_EXPAND_SZ') {
          // 
        final executableAndArgs = _parseExecutableAndArgs(data);
        final executable = executableAndArgs[0];
        final arguments = executableAndArgs[1];
        
        // ?        final app = StartupApp(
          id: 'registry_${registryPath}_$name',
          name: name,
          executable: executable,
          isEnabled: true,
          arguments: arguments,
          registryPath: registryPath,
          startupLocation: '?,
          );
          
          apps.add(app);
        }
      }
    } catch (e) {
      await _logManager.logError(' $registryPath ? $e', 'StartupManagerService');
    }
    
    return apps;
  }
  
  /// :
  Future<List<StartupApp>> getStartupFolderApps() async {
    final List<StartupApp> apps = [];
    
    try {
      // :?      final startupFolders = await _getStartupFolders();
      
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
      await _logManager.logError(':: $e', 'StartupManagerService');
    }
    
    return apps;
  }
  
  /// 
  Future<List<String>> _getStartupFolders() async {
    final List<String> folders = [];
    
    try {
      // :?      final userStartup = await runExecutableArguments(
        'echo',
        ['%APPDATA%\\Microsoft\\Windows\\Start Menu\\Programs\\Startup'],
        runInShell: true,
      );
      folders.add(userStartup.stdout.toString().trim());
      
      // :?      final publicStartup = await runExecutableArguments(
        'echo',
        ['%PUBLIC%\\Microsoft\\Windows\\Start Menu\\Programs\\Startup'],
        runInShell: true,
      );
      folders.add(publicStartup.stdout.toString().trim());
    } catch (e) {
      await _logManager.logError(':? $e', 'StartupManagerService');
    }
    
    return folders;
  }
  
  /// 
  Future<List<StartupApp>> getAllStartupApps() async {
    final List<StartupApp> allApps = [];
    
    try {
      // 
      final registryApps = await getRegistryStartupApps();
      allApps.addAll(registryApps);
      
      // :
      final folderApps = await getStartupFolderApps();
      allApps.addAll(folderApps);
    } catch (e) {
      await _logManager.logError(': $e', 'StartupManagerService');
    }
    
    return allApps;
  }
  
  /// ?  Future<bool> enableStartupApp(StartupApp app) async {
    try {
      if (app.registryPath != null) {
        // 
        // ?        final registryKey = app.registryPath!;
        final valueName = app.name;
        
        // 
        final fullCommand = app.arguments != null && app.arguments!.isNotEmpty
            ? '"${app.executable}" ${app.arguments!}'
            : '"${app.executable}"';
        
        // reg add?        final result = await runExecutableArguments(
          'reg',
          ['add', registryKey, '/v', valueName, '/t', 'REG_SZ', '/d', fullCommand, '/f'],
          runInShell: true,
        );
        
        return result.exitCode == 0;
      } else if (app.startupLocation != null) {
        // :
        // .disabled?        final originalPath = app.executable;
        final disabledPath = '$originalPath.disabled';
        
        final disabledFile = File(disabledPath);
        if (disabledFile.existsSync()) {
          // :
          await disabledFile.rename(originalPath);
          return true;
        }
        
        return false;
      }
      return false;
    } catch (e) {
      await _logManager.logError('?${app.name} : $e', 'StartupManagerService');
      return false;
    }
  }
  
  /// ?  Future<bool> disableStartupApp(StartupApp app) async {
    try {
      if (app.registryPath != null) {
        // 
        // ?        final registryKey = app.registryPath!;
        final valueName = app.name;
        
        // reg delete?        final result = await runExecutableArguments(
          'reg',
          ['delete', registryKey, '/v', valueName, '/f'],
          runInShell: true,
        );
        
        return result.exitCode == 0;
      } else if (app.startupLocation != null) {
        // :
        // ?disabled
        final originalPath = app.executable;
        final disabledPath = '$originalPath.disabled';
        
        final originalFile = File(originalPath);
        if (originalFile.existsSync()) {
          // ?          await originalFile.rename(disabledPath);
          return true;
        }
        
        return false;
      }
      return false;
    } catch (e) {
      await _logManager.logError('?${app.name} : $e', 'StartupManagerService');
      return false;
    }
  }
  
  /// ?  Future<bool> deleteStartupApp(StartupApp app) async {
    try {
      if (app.registryPath != null) {
        // 
        // ?        final registryKey = app.registryPath!;
        final valueName = app.name;
        
        // reg delete?        final result = await runExecutableArguments(
          'reg',
          ['delete', registryKey, '/v', valueName, '/f'],
          runInShell: true,
        );
        
        return result.exitCode == 0;
      } else if (app.startupLocation != null) {
        // :
        // :
        final originalPath = app.executable;
        final originalFile = File(originalPath);
        if (originalFile.existsSync()) {
          await originalFile.delete();
        }
        
        // ?disabled:
        final disabledPath = '$originalPath.disabled';
        final disabledFile = File(disabledPath);
        if (disabledFile.existsSync()) {
          await disabledFile.delete();
        }
        
        return true;
      }
      return false;
    } catch (e) {
      await _logManager.logError('?${app.name} : $e', 'StartupManagerService');
      return false;
    }
  }
  
  /// ?  Future<bool> addStartupApp(StartupApp app) async {
    try {
      if (app.registryPath != null) {
        // 
        final registryKey = app.registryPath!;
        final valueName = app.name;
        
        // 
        final fullCommand = app.arguments != null && app.arguments!.isNotEmpty
            ? '"${app.executable}" ${app.arguments!}'
            : '"${app.executable}"';
        
        // reg add?        final result = await runExecutableArguments(
          'reg',
          ['add', registryKey, '/v', valueName, '/t', 'REG_SZ', '/d', fullCommand, '/f'],
          runInShell: true,
        );
        
        return result.exitCode == 0;
      } else if (app.startupLocation != null) {
        // :
        // :
        // ? :?        final startupFolder = app.startupLocation!;
        final shortcutPath = '$startupFolder\\${app.name}.lnk';
        
        // PowerShell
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
      await _logManager.logError('?${app.name} : $e', 'StartupManagerService');
      return false;
    }
  }
  
  /// ?  Future<bool> editStartupApp(StartupApp app) async {
    try {
      // 
      await deleteStartupApp(app);
      return await addStartupApp(app);
    } catch (e) {
      await _logManager.logError('?${app.name} : $e', 'StartupManagerService');
      return false;
    }
  }
  
  /// ?  Future<Map<String, dynamic>> backupStartupItems(List<StartupApp> items) async {
    try {
      // SON
      final backupData = {
        'version': '1.0',
        'backupDate': DateTime.now().toIso8601String(),
        'startupItems': items.map((item) => item.toJson()).toList(),
      };
      
      return backupData;
    } catch (e) {
      await _logManager.logError('? $e', 'StartupManagerService');
      rethrow;
    }
  }
  
  /// ?  Future<bool> restoreStartupItems(Map<String, dynamic> backupData) async {
    try {
      final List<dynamic> itemsJson = backupData['startupItems'];
      
      for (final itemJson in itemsJson) {
        final app = StartupApp.fromJson(itemJson as Map<String, dynamic>);
        await addStartupApp(app);
      }
      
      return true;
    } catch (e) {
      await _logManager.logError('? $e', 'StartupManagerService');
      return false;
    }
  }
  
  /// 
  List<String> _parseExecutableAndArgs(String commandLine) {
    // :?    // 
    if (commandLine.startsWith('"')) {
      final endQuoteIndex = commandLine.indexOf('"', 1);
      if (endQuoteIndex != -1) {
        final executable = commandLine.substring(1, endQuoteIndex);
        final arguments = commandLine.substring(endQuoteIndex + 1).trim();
        return [executable, arguments];
      }
    }
    
    // ?    final spaceIndex = commandLine.indexOf(' ');
    if (spaceIndex != -1) {
      final executable = commandLine.substring(0, spaceIndex);
      final arguments = commandLine.substring(spaceIndex + 1).trim();
      return [executable, arguments];
    }
    
    // 
    return [commandLine, ''];
  }
}

