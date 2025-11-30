/// 文件名: startup_manager_service.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-29
/// 作者: Sut
/// 描述: 启动项管理服务，用于获取和操作系统启动项

import 'dart:async';
import 'dart:io';
import '../models/startup_app.dart';
import '../modules/log_manager.dart';
import 'package:process_run/process_run.dart';

/// 启动项管理服务
class StartupManagerService {
  final LogManager _logManager = LogManager();

/// 鍚姩椤圭鐞嗘湇鍔＄被
class StartupManagerService {
  /// 获取注册表启动项
  Future<List<StartupApp>> getRegistryStartupApps() async {
    final List<StartupApp> apps = [];
    
    try {
      // 娉ㄥ唽琛ㄨ矾寰勫垪琛?      final registryPaths = [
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
      LogManager.logError('获取注册表启动项失败: $e', 'StartupManagerService');
    }
    
    return apps;
  }
  
  /// 从指定注册表路径获取启动项
  Future<List<StartupApp>> _getStartupAppsFromRegistryPath(String registryPath) async {
    final List<StartupApp> apps = [];
    
    try {
      // 浣跨敤reg query鍛戒护鑾峰彇娉ㄥ唽琛ㄩ」
      final result = await runExecutableArguments(
        'reg',
        ['query', registryPath, '/v', '*'],
        runInShell: true,
      );
      
      final output = result.stdout.toString();
      final lines = output.split('\n');
      
      // 瑙ｆ瀽杈撳嚭锛屾彁鍙栧惎鍔ㄩ」淇℃伅
      for (int i = 0; i < lines.length; i++) {
        final line = lines[i].trim();
        if (line.isEmpty || line.startsWith('HKEY_') || line.startsWith('命令成功完成')) {
          continue;
        }
        
        // 注册表项格式: 名称    类型    数据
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
        
        // 创建启动项对象
        final app = StartupApp(
          id: 'registry_${registryPath}_$name',
          name: name,
          executable: executable,
          isEnabled: true,
          arguments: arguments,
          registryPath: registryPath,
          startupLocation: '注册表',
          );
          
          apps.add(app);
        }
      }
    } catch (e) {
      LogManager.logError('从注册表路径 $registryPath 获取启动项失败: $e', 'StartupManagerService');
    }
    
    return apps;
  }
  
  /// 获取启动文件夹启动项
  Future<List<StartupApp>> getStartupFolderApps() async {
    final List<StartupApp> apps = [];
    
    try {
      // 鑾峰彇鍚姩鏂囦欢澶硅矾寰?      final startupFolders = await _getStartupFolders();
      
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
      LogManager.logError('获取启动文件夹启动项失败: $e', 'StartupManagerService');
    }
    
    return apps;
  }
  
  /// 获取所有启动文件夹路径
  Future<List<String>> _getStartupFolders() async {
    final List<String> folders = [];
    
    try {
      // 鑾峰彇鐢ㄦ埛鍚姩鏂囦欢澶?      final userStartup = await runExecutableArguments(
        'echo',
        ['%APPDATA%\\Microsoft\\Windows\\Start Menu\\Programs\\Startup'],
        runInShell: true,
      );
      folders.add(userStartup.stdout.toString().trim());
      
      // 鑾峰彇鍏叡鍚姩鏂囦欢澶?      final publicStartup = await runExecutableArguments(
        'echo',
        ['%PUBLIC%\\Microsoft\\Windows\\Start Menu\\Programs\\Startup'],
        runInShell: true,
      );
      folders.add(publicStartup.stdout.toString().trim());
    } catch (e) {
      LogManager.logError('获取启动文件夹路径失败: $e', 'StartupManagerService');
    }
    
    return folders;
  }
  
  /// 获取所有启动项
  Future<List<StartupApp>> getAllStartupApps() async {
    final List<StartupApp> allApps = [];
    
    try {
      // 鑾峰彇娉ㄥ唽琛ㄥ惎鍔ㄩ」
      final registryApps = await getRegistryStartupApps();
      allApps.addAll(registryApps);
      
      // 鑾峰彇鍚姩鏂囦欢澶瑰惎鍔ㄩ」
      final folderApps = await getStartupFolderApps();
      allApps.addAll(folderApps);
    } catch (e) {
      LogManager.logError('获取所有启动项失败: $e', 'StartupManagerService');
    }
    
    return allApps;
  }
  
  /// 启用启动项
  Future<bool> enableStartupApp(StartupApp app) async {
    try {
      if (app.registryPath != null) {
        // 注册表启动项启用逻辑
        // 对于注册表启动项，我们需要恢复或创建注册表值        final registryKey = app.registryPath!;
        final valueName = app.name;
        
        // 鏋勫缓瀹屾暣鐨勫懡浠よ
        final fullCommand = app.arguments != null && app.arguments!.isNotEmpty
            ? '"${app.executable}" ${app.arguments}'
            : '"${app.executable}"';
        
        // 浣跨敤reg add鍛戒护鍒涘缓鎴栦慨鏀规敞鍐岃〃鍊?        final result = await runExecutableArguments(
          'reg',
          ['add', registryKey, '/v', valueName, '/t', 'REG_SZ', '/d', fullCommand, '/f'],
          runInShell: true,
        );
        
        return result.exitCode == 0;
      } else if (app.startupLocation != null) {
        // 启动文件夹启动项启用逻辑
        // 检查是否有.disabled后缀的备份文件        final originalPath = app.executable;
        final disabledPath = '$originalPath.disabled';
        
        final disabledFile = File(disabledPath);
        if (disabledFile.existsSync()) {
          // 鎭㈠鏂囦欢
          await disabledFile.rename(originalPath);
          return true;
        }
        
        return false;
      }
      return false;
    } catch (e) {
      LogManager.logError('启用启动项 ${app.name} 失败: $e', 'StartupManagerService');
      return false;
    }
  }
  
  /// 禁用启动项
  Future<bool> disableStartupApp(StartupApp app) async {
    try {
      if (app.registryPath != null) {
        // 注册表启动项禁用逻辑
        // 对于注册表启动项，我们需要删除注册表值        final registryKey = app.registryPath!;
        final valueName = app.name;
        
        // 浣跨敤reg delete鍛戒护鍒犻櫎娉ㄥ唽琛ㄥ€?        final result = await runExecutableArguments(
          'reg',
          ['delete', registryKey, '/v', valueName, '/f'],
          runInShell: true,
        );
        
        return result.exitCode == 0;
      } else if (app.startupLocation != null) {
        // 启动文件夹启动项禁用逻辑
        // 将文件重命名为.disabled后缀
        final originalPath = app.executable;
        final disabledPath = '$originalPath.disabled';
        
        final originalFile = File(originalPath);
        if (originalFile.existsSync()) {
          // 閲嶅懡鍚嶆枃浠?          await originalFile.rename(disabledPath);
          return true;
        }
        
        return false;
      }
      return false;
    } catch (e) {
      LogManager.logError('禁用启动项 ${app.name} 失败: $e', 'StartupManagerService');
      return false;
    }
  }
  
  /// 删除启动项
  Future<bool> deleteStartupApp(StartupApp app) async {
    try {
      if (app.registryPath != null) {
        // 注册表启动项删除逻辑
        // 对于注册表启动项，我们需要删除注册表值        final registryKey = app.registryPath!;
        final valueName = app.name;
        
        // 浣跨敤reg delete鍛戒护鍒犻櫎娉ㄥ唽琛ㄥ€?        final result = await runExecutableArguments(
          'reg',
          ['delete', registryKey, '/v', valueName, '/f'],
          runInShell: true,
        );
        
        return result.exitCode == 0;
      } else if (app.startupLocation != null) {
        // 启动文件夹启动项删除逻辑
        // 删除原始文件
        final originalPath = app.executable;
        final originalFile = File(originalPath);
        if (originalFile.existsSync()) {
          await originalFile.delete();
        }
        
        // 同时删除可能存在的.disabled后缀备份文件
        final disabledPath = '$originalPath.disabled';
        final disabledFile = File(disabledPath);
        if (disabledFile.existsSync()) {
          await disabledFile.delete();
        }
        
        return true;
      }
      return false;
    } catch (e) {
      LogManager.logError('删除启动项 ${app.name} 失败: $e', 'StartupManagerService');
      return false;
    }
  }
  
  /// 添加启动项
  Future<bool> addStartupApp(StartupApp app) async {
    try {
      if (app.registryPath != null) {
        // 注册表启动项添加逻辑
        final registryKey = app.registryPath!;
        final valueName = app.name;
        
        // 鏋勫缓瀹屾暣鐨勫懡浠よ
        final fullCommand = app.arguments != null && app.arguments!.isNotEmpty
            ? '"${app.executable}" ${app.arguments}'
            : '"${app.executable}"';
        
        // 浣跨敤reg add鍛戒护鍒涘缓娉ㄥ唽琛ㄥ€?        final result = await runExecutableArguments(
          'reg',
          ['add', registryKey, '/v', valueName, '/t', 'REG_SZ', '/d', fullCommand, '/f'],
          runInShell: true,
        );
        
        return result.exitCode == 0;
      } else if (app.startupLocation != null) {
        // 启动文件夹启动项添加逻辑
        // 这里需要创建快捷方式或复制文件到启动文件夹
        // 简化实现: 创建一个指向可执行文件的快捷方式        final startupFolder = app.startupLocation!;
        final shortcutPath = '$startupFolder\\${app.name}.lnk';
        
        // 浣跨敤PowerShell鍛戒护鍒涘缓蹇嵎鏂瑰紡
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
      LogManager.logError('添加启动项 ${app.name} 失败: $e', 'StartupManagerService');
      return false;
    }
  }
  
  /// 编辑启动项
  Future<bool> editStartupApp(StartupApp app) async {
    try {
      // 编辑启动项实际上是先删除旧的，再添加新的
      await deleteStartupApp(app);
      return await addStartupApp(app);
    } catch (e) {
      LogManager.logError('编辑启动项 ${app.name} 失败: $e', 'StartupManagerService');
      return false;
    }
  }
  
  /// 备份启动项
  Future<Map<String, dynamic>> backupStartupItems(List<StartupApp> items) async {
    try {
      // 灏嗗惎鍔ㄩ」杞崲涓篔SON鏍煎紡杩涜澶囦唤
      final backupData = {
        'version': '1.0',
        'backupDate': DateTime.now().toIso8601String(),
        'startupItems': items.map((item) => item.toJson()).toList(),
      };
      
      return backupData;
    } catch (e) {
      LogManager.logError('备份启动项失败: $e', 'StartupManagerService');
      rethrow;
    }
  }
  
  /// 恢复启动项
  Future<bool> restoreStartupItems(Map<String, dynamic> backupData) async {
    try {
      final List<dynamic> itemsJson = backupData['startupItems'];
      
      for (final itemJson in itemsJson) {
        final app = StartupApp.fromJson(itemJson as Map<String, dynamic>);
        await addStartupApp(app);
      }
      
      return true;
    } catch (e) {
      LogManager.logError('恢复启动项失败: $e', 'StartupManagerService');
      return false;
    }
  }
  
  /// 解析可执行文件路径和参数
  List<String> _parseExecutableAndArgs(String commandLine) {
    // 简单解析命令行，提取可执行文件路径和参数
    // 处理带引号的路径
    if (commandLine.startsWith('"')) {
      final endQuoteIndex = commandLine.indexOf('"', 1);
      if (endQuoteIndex != -1) {
        final executable = commandLine.substring(1, endQuoteIndex);
        final arguments = commandLine.substring(endQuoteIndex + 1).trim();
        return [executable, arguments];
      }
    }
    
    // 澶勭悊涓嶅甫寮曞彿鐨勮矾寰?    final spaceIndex = commandLine.indexOf(' ');
    if (spaceIndex != -1) {
      final executable = commandLine.substring(0, spaceIndex);
      final arguments = commandLine.substring(spaceIndex + 1).trim();
      return [executable, arguments];
    }
    
    // 鍙湁鍙墽琛屾枃浠讹紝娌℃湁鍙傛暟
    return [commandLine, ''];
  }
}
