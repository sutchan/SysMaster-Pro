/// 鏂囦欢鍚? startup_manager_service.dart
/// 鐗堟湰: 1.0.6
/// 鏇存柊鏃ユ湡: 2025-11-29
/// 浣滆€? Sut
/// 鎻忚堪: 鍚姩椤圭鐞嗘湇鍔★紝鐢ㄤ簬鑾峰彇鍜屾搷浣滅郴缁熷惎鍔ㄩ」

import 'dart:async';
import 'dart:io';
import '../models/startup_app.dart';
import '../modules/log_manager.dart';
import 'package:process_run/process_run.dart';

/// 鍚姩椤圭鐞嗘湇鍔＄被
class StartupManagerService {
  /// 鑾峰彇娉ㄥ唽琛ㄥ惎鍔ㄩ」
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
      LogManager.logError('鑾峰彇娉ㄥ唽琛ㄥ惎鍔ㄩ」澶辫触: $e', 'StartupManagerService');
    }
    
    return apps;
  }
  
  /// 浠庢寚瀹氭敞鍐岃〃璺緞鑾峰彇鍚姩椤?  Future<List<StartupApp>> _getStartupAppsFromRegistryPath(String registryPath) async {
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
        if (line.isEmpty || line.startsWith('HKEY_') || line.startsWith('鍛戒护鎴愬姛瀹屾垚')) {
          continue;
        }
        
        // 娉ㄥ唽琛ㄩ」鏍煎紡: 鍚嶇О    绫诲瀷    鏁版嵁
        final parts = line.split(RegExp(r'\s+'));
        if (parts.length < 3) {
          continue;
        }
        
        final name = parts[0];
        final type = parts[1];
        final data = parts.sublist(2).join(' ');
        
        if (type == 'REG_SZ' || type == 'REG_EXPAND_SZ') {
          // 瑙ｆ瀽鍙墽琛屾枃浠惰矾寰勫拰鍙傛暟
          final executableAndArgs = _parseExecutableAndArgs(data);
          final executable = executableAndArgs[0];
          final arguments = executableAndArgs[1];
          
          // 鍒涘缓鍚姩椤瑰璞?          final app = StartupApp(
            id: 'registry_${registryPath}_$name',
            name: name,
            executable: executable,
            isEnabled: true,
            arguments: arguments,
            registryPath: registryPath,
            startupLocation: '娉ㄥ唽琛?,
          );
          
          apps.add(app);
        }
      }
    } catch (e) {
      LogManager.logError('浠庢敞鍐岃〃璺緞 $registryPath 鑾峰彇鍚姩椤瑰け璐? $e', 'StartupManagerService');
    }
    
    return apps;
  }
  
  /// 鑾峰彇鍚姩鏂囦欢澶瑰惎鍔ㄩ」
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
      LogManager.logError('鑾峰彇鍚姩鏂囦欢澶瑰惎鍔ㄩ」澶辫触: $e', 'StartupManagerService');
    }
    
    return apps;
  }
  
  /// 鑾峰彇鎵€鏈夊惎鍔ㄦ枃浠跺す璺緞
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
      LogManager.logError('鑾峰彇鍚姩鏂囦欢澶硅矾寰勫け璐? $e', 'StartupManagerService');
    }
    
    return folders;
  }
  
  /// 鑾峰彇鎵€鏈夊惎鍔ㄩ」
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
      LogManager.logError('鑾峰彇鎵€鏈夊惎鍔ㄩ」澶辫触: $e', 'StartupManagerService');
    }
    
    return allApps;
  }
  
  /// 鍚敤鍚姩椤?  Future<bool> enableStartupApp(StartupApp app) async {
    try {
      if (app.registryPath != null) {
        // 娉ㄥ唽琛ㄥ惎鍔ㄩ」鍚敤閫昏緫
        // 瀵逛簬娉ㄥ唽琛ㄥ惎鍔ㄩ」锛屾垜浠渶瑕佹仮澶嶆垨鍒涘缓娉ㄥ唽琛ㄥ€?        final registryKey = app.registryPath!;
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
        // 鍚姩鏂囦欢澶瑰惎鍔ㄩ」鍚敤閫昏緫
        // 妫€鏌ユ槸鍚︽湁.disabled鍚庣紑鐨勫浠芥枃浠?        final originalPath = app.executable;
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
      LogManager.logError('鍚敤鍚姩椤?${app.name} 澶辫触: $e', 'StartupManagerService');
      return false;
    }
  }
  
  /// 绂佺敤鍚姩椤?  Future<bool> disableStartupApp(StartupApp app) async {
    try {
      if (app.registryPath != null) {
        // 娉ㄥ唽琛ㄥ惎鍔ㄩ」绂佺敤閫昏緫
        // 瀵逛簬娉ㄥ唽琛ㄥ惎鍔ㄩ」锛屾垜浠渶瑕佸垹闄ゆ敞鍐岃〃鍊?        final registryKey = app.registryPath!;
        final valueName = app.name;
        
        // 浣跨敤reg delete鍛戒护鍒犻櫎娉ㄥ唽琛ㄥ€?        final result = await runExecutableArguments(
          'reg',
          ['delete', registryKey, '/v', valueName, '/f'],
          runInShell: true,
        );
        
        return result.exitCode == 0;
      } else if (app.startupLocation != null) {
        // 鍚姩鏂囦欢澶瑰惎鍔ㄩ」绂佺敤閫昏緫
        // 灏嗘枃浠堕噸鍛藉悕涓?disabled鍚庣紑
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
      LogManager.logError('绂佺敤鍚姩椤?${app.name} 澶辫触: $e', 'StartupManagerService');
      return false;
    }
  }
  
  /// 鍒犻櫎鍚姩椤?  Future<bool> deleteStartupApp(StartupApp app) async {
    try {
      if (app.registryPath != null) {
        // 娉ㄥ唽琛ㄥ惎鍔ㄩ」鍒犻櫎閫昏緫
        // 瀵逛簬娉ㄥ唽琛ㄥ惎鍔ㄩ」锛屾垜浠渶瑕佸垹闄ゆ敞鍐岃〃鍊?        final registryKey = app.registryPath!;
        final valueName = app.name;
        
        // 浣跨敤reg delete鍛戒护鍒犻櫎娉ㄥ唽琛ㄥ€?        final result = await runExecutableArguments(
          'reg',
          ['delete', registryKey, '/v', valueName, '/f'],
          runInShell: true,
        );
        
        return result.exitCode == 0;
      } else if (app.startupLocation != null) {
        // 鍚姩鏂囦欢澶瑰惎鍔ㄩ」鍒犻櫎閫昏緫
        // 鍒犻櫎鍘熷鏂囦欢
        final originalPath = app.executable;
        final originalFile = File(originalPath);
        if (originalFile.existsSync()) {
          await originalFile.delete();
        }
        
        // 鍚屾椂鍒犻櫎鍙兘瀛樺湪鐨?disabled鍚庣紑澶囦唤鏂囦欢
        final disabledPath = '$originalPath.disabled';
        final disabledFile = File(disabledPath);
        if (disabledFile.existsSync()) {
          await disabledFile.delete();
        }
        
        return true;
      }
      return false;
    } catch (e) {
      LogManager.logError('鍒犻櫎鍚姩椤?${app.name} 澶辫触: $e', 'StartupManagerService');
      return false;
    }
  }
  
  /// 娣诲姞鍚姩椤?  Future<bool> addStartupApp(StartupApp app) async {
    try {
      if (app.registryPath != null) {
        // 娉ㄥ唽琛ㄥ惎鍔ㄩ」娣诲姞閫昏緫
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
        // 鍚姩鏂囦欢澶瑰惎鍔ㄩ」娣诲姞閫昏緫
        // 杩欓噷闇€瑕佸垱寤哄揩鎹锋柟寮忔垨澶嶅埗鏂囦欢鍒板惎鍔ㄦ枃浠跺す
        // 绠€鍖栧疄鐜帮細鍒涘缓涓€涓寚鍚戝彲鎵ц鏂囦欢鐨勫揩鎹锋柟寮?        final startupFolder = app.startupLocation!;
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
      LogManager.logError('娣诲姞鍚姩椤?${app.name} 澶辫触: $e', 'StartupManagerService');
      return false;
    }
  }
  
  /// 缂栬緫鍚姩椤?  Future<bool> editStartupApp(StartupApp app) async {
    try {
      // 缂栬緫鍚姩椤瑰疄闄呬笂鏄厛鍒犻櫎鏃х殑锛屽啀娣诲姞鏂扮殑
      await deleteStartupApp(app);
      return await addStartupApp(app);
    } catch (e) {
      LogManager.logError('缂栬緫鍚姩椤?${app.name} 澶辫触: $e', 'StartupManagerService');
      return false;
    }
  }
  
  /// 澶囦唤鍚姩椤?  Future<Map<String, dynamic>> backupStartupItems(List<StartupApp> items) async {
    try {
      // 灏嗗惎鍔ㄩ」杞崲涓篔SON鏍煎紡杩涜澶囦唤
      final backupData = {
        'version': '1.0',
        'backupDate': DateTime.now().toIso8601String(),
        'startupItems': items.map((item) => item.toJson()).toList(),
      };
      
      return backupData;
    } catch (e) {
      LogManager.logError('澶囦唤鍚姩椤瑰け璐? $e', 'StartupManagerService');
      rethrow;
    }
  }
  
  /// 鎭㈠鍚姩椤?  Future<bool> restoreStartupItems(Map<String, dynamic> backupData) async {
    try {
      final List<dynamic> itemsJson = backupData['startupItems'];
      
      for (final itemJson in itemsJson) {
        final app = StartupApp.fromJson(itemJson as Map<String, dynamic>);
        await addStartupApp(app);
      }
      
      return true;
    } catch (e) {
      LogManager.logError('鎭㈠鍚姩椤瑰け璐? $e', 'StartupManagerService');
      return false;
    }
  }
  
  /// 瑙ｆ瀽鍙墽琛屾枃浠惰矾寰勫拰鍙傛暟
  List<String> _parseExecutableAndArgs(String commandLine) {
    // 绠€鍗曡В鏋愬懡浠よ锛屾彁鍙栧彲鎵ц鏂囦欢璺緞鍜屽弬鏁?    // 澶勭悊甯﹀紩鍙风殑璺緞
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
