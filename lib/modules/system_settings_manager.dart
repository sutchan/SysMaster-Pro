import 'dart:async';
import 'dart:io';
import 'package:process_run/process_run.dart';
import '../modules/log_manager.dart';
import '../utils/config_manager.dart';

/// 代理设置类型枚举
enum ProxyType {
  none,
  http,
  https,
  socks5
}

/// 系统设置管理器类
class SystemSettingsManager {
  late ConfigManager _configManager;
  
  /// 构造函数
  SystemSettingsManager() {
    LogManager.logInfo('系统设置管理器初始化', 'SystemSettingsManager');
    _configManager = ConfigManager();
    _configManager.loadConfig();
  }
  
  /// 设置代理服务器
  /// [proxyType] 代理类型
  /// [address] 代理服务器地址
  /// [port] 代理服务器端口
  /// [username] 用户名（可选）
  /// [password] 密码（可选）
  /// [bypassList] 绕过代理的地址列表（可选）
  Future<bool> setProxySettings({
    required ProxyType proxyType,
    String address = '',
    int port = 0,
    String username = '',
    String password = '',
    List<String> bypassList = const []
  }) async {
    LogManager.logInfo('设置代理服务器: $proxyType, $address:$port', 'SystemSettingsManager');
    
    try {
      if (Platform.isWindows) {
        switch (proxyType) {
          case ProxyType.none:
            return await _disableProxy();
          case ProxyType.http:
          case ProxyType.https:
          case ProxyType.socks5:
            return await _enableProxy(
              proxyType: proxyType,
              address: address,
              port: port,
              username: username,
              password: password,
              bypassList: bypassList
            );
        }
      }
      return false;
    } catch (e) {
      LogManager.logError('设置代理服务器失败: $e', 'SystemSettingsManager');
      return false;
    }
  }
  
  /// 禁用系统代理
  Future<bool> _disableProxy() async {
    try {
      // 通过注册表禁用代理
      await runExecutableArguments(
        'reg',
        ['add', 'HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Internet Settings', '/v', 'ProxyEnable', '/t', 'REG_DWORD', '/d', '0', '/f']
      );
      
      // 清除代理服务器设置
      await runExecutableArguments(
        'reg',
        ['add', 'HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Internet Settings', '/v', 'ProxyServer', '/d', '', '/f']
      );
      
      // 清除代理覆盖设置
      await runExecutableArguments(
        'reg',
        ['add', 'HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Internet Settings', '/v', 'ProxyOverride', '/d', '', '/f']
      );
      
      LogManager.logInfo('代理已禁用', 'SystemSettingsManager');
      return true;
    } catch (e) {
      LogManager.logError('禁用代理失败: $e', 'SystemSettingsManager');
      return false;
    }
  }
  
  /// 启用系统代理
  Future<bool> _enableProxy({
    required ProxyType proxyType,
    required String address,
    required int port,
    String username = '',
    String password = '',
    List<String> bypassList = const []
  }) async {
    try {
      if (address.isEmpty || port <= 0) {
        throw Exception('代理地址或端口无效');
      }
      
      // 构建代理服务器字符串
      String proxyServer = '';
      if (proxyType == ProxyType.socks5) {
        proxyServer = 'socks=($address):$port';
      } else {
        proxyServer = '$address:$port';
      }
      
      // 设置代理服务器
      await runExecutableArguments(
        'reg',
        ['add', 'HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Internet Settings', '/v', 'ProxyServer', '/d', proxyServer, '/f']
      );
      
      // 构建绕过代理列表字符串
      String bypassOverride = '';
      if (bypassList.isNotEmpty) {
        bypassOverride = bypassList.join(';');
        if (!bypassOverride.endsWith(';')) {
          bypassOverride += ';';
        }
      }
      // 添加本地地址绕过
      bypassOverride += '<local>';
      
      // 设置绕过代理列表
      await runExecutableArguments(
        'reg',
        ['add', 'HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Internet Settings', '/v', 'ProxyOverride', '/d', bypassOverride, '/f']
      );
      
      // 启用代理
      await runExecutableArguments(
        'reg',
        ['add', 'HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Internet Settings', '/v', 'ProxyEnable', '/t', 'REG_DWORD', '/d', '1', '/f']
      );
      
      // 如果有用户名和密码，设置凭据
      if (username.isNotEmpty) {
        // 注意：在实际应用中，存储明文密码可能存在安全风险
        // 此处简化处理，实际应考虑更安全的存储方式
        LogManager.logInfo('设置代理凭据', 'SystemSettingsManager');
        // 凭据设置逻辑...
      }
      
      LogManager.logInfo('代理已启用: $proxyServer', 'SystemSettingsManager');
      return true;
    } catch (e) {
      LogManager.logError('启用代理失败: $e', 'SystemSettingsManager');
      return false;
    }
  }
  
  /// 获取当前代理设置
  Future<Map<String, dynamic>> getCurrentProxySettings() async {
    LogManager.logInfo('获取当前代理设置', 'SystemSettingsManager');
    
    try {
      if (Platform.isWindows) {
        // 获取代理启用状态
        final enableResult = await runExecutableArguments(
          'reg',
          ['query', 'HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Internet Settings', '/v', 'ProxyEnable']
        );
        
        bool isEnabled = false;
        if (enableResult.stdout.toString().contains('0x1')) {
          isEnabled = true;
        }
        
        // 获取代理服务器设置
        final serverResult = await runExecutableArguments(
          'reg',
          ['query', 'HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Internet Settings', '/v', 'ProxyServer']
        );
        
        String proxyServer = '';
        final serverMatch = RegExp(r'ProxyServer\s+REG_SZ\s+(.+)').firstMatch(serverResult.stdout.toString());
        if (serverMatch != null) {
          proxyServer = serverMatch.group(1) ?? '';
        }
        
        // 获取代理绕过列表
        final overrideResult = await runExecutableArguments(
          'reg',
          ['query', 'HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Internet Settings', '/v', 'ProxyOverride']
        );
        
        List<String> bypassList = [];
        final overrideMatch = RegExp(r'ProxyOverride\s+REG_SZ\s+(.+)').firstMatch(overrideResult.stdout.toString());
        if (overrideMatch != null) {
          final overrideString = overrideMatch.group(1) ?? '';
          if (overrideString.isNotEmpty) {
            bypassList = overrideString.split(';').where((item) => item.isNotEmpty && item != '<local>').toList();
          }
        }
        
        // 解析代理类型和地址端口
        ProxyType proxyType = ProxyType.none;
        String address = '';
        int port = 0;
        
        if (isEnabled && proxyServer.isNotEmpty) {
          // 检查是否为SOCKS代理
          if (proxyServer.toLowerCase().startsWith('socks=')) {
            proxyType = ProxyType.socks5;
            final socksMatch = RegExp(r'socks=\((.+)\):(\d+)').firstMatch(proxyServer);
            if (socksMatch != null) {
              address = socksMatch.group(1) ?? '';
              port = int.tryParse(socksMatch.group(2) ?? '') ?? 0;
            }
          } else {
            // 默认使用HTTP代理
            proxyType = ProxyType.http;
            final parts = proxyServer.split(':');
            if (parts.length >= 2) {
              address = parts[0];
              port = int.tryParse(parts[1]) ?? 0;
            }
          }
        }
        
        return {
          'enabled': isEnabled,
          'type': proxyType,
          'address': address,
          'port': port,
          'bypassList': bypassList
        };
      }
      return {'enabled': false, 'type': ProxyType.none, 'address': '', 'port': 0, 'bypassList': []};
    } catch (e) {
      LogManager.logError('获取代理设置失败: $e', 'SystemSettingsManager');
      return {'enabled': false, 'type': ProxyType.none, 'address': '', 'port': 0, 'bypassList': []};
    }
  }
  
  /// 测试代理连接
  /// [url] 要测试的URL，默认为Google
  Future<bool> testProxyConnection({String url = 'https://www.google.com'}) async {
    LogManager.logInfo('测试代理连接: $url', 'SystemSettingsManager');
    
    try {
      if (Platform.isWindows) {
        // 使用PowerShell测试连接
        final result = await runExecutableArguments(
          'powershell',
          [
            '-Command',
            "(Invoke-WebRequest -Uri '$url' -UseBasicParsing -TimeoutSec 10).StatusCode -eq 200"
          ]
        );
        
        final output = result.stdout.toString().trim().toLowerCase();
        final success = output == 'true';
        
        LogManager.logInfo('代理连接测试${success ? '成功' : '失败'}', 'SystemSettingsManager');
        return success;
      }
      return false;
    } catch (e) {
      LogManager.logError('代理连接测试失败: $e', 'SystemSettingsManager');
      return false;
    }
  }
  
  /// 获取系统环境变量
  /// [name] 环境变量名称，如果为空则获取所有环境变量
  Future<Map<String, String>> getEnvironmentVariables([String name = '']) async {
    LogManager.logInfo('获取系统环境变量${name.isNotEmpty ? ': $name' : ''}', 'SystemSettingsManager');
    
    try {
      if (Platform.isWindows) {
        final result = await runExecutableArguments(
          'powershell',
          [
            '-Command',
            name.isEmpty
              ? r'''Get-ChildItem Env: | ForEach-Object {"$$($_.Name)=$$($_.Value)"}'''
              : '(Get-Item Env:\'$name\').Value'
          ]
        );
        
        final output = result.stdout.toString();
        final variables = <String, String>{};
        
        if (name.isEmpty) {
          for (final line in output.split('\n')) {
            // 在Dart中，split方法只接受一个参数
            final parts = line.split('=');
            if (parts.length >= 2) {
              // 取第一部分作为键，其余部分重新组合为值
              final key = parts[0].trim();
              final value = parts.sublist(1).join('=').trim();
              variables[key] = value;
            }
          }
        } else if (output.isNotEmpty) {
          variables[name] = output.trim();
        }
        
        return variables;
      }
      return {};
    } catch (e) {
      LogManager.logError('获取环境变量失败: $e', 'SystemSettingsManager');
      return {};
    }
  }

  /// 设置系统环境变量
  /// [name] 环境变量名称
  /// [value] 环境变量值
  /// [isUserVariable] 是否为用户变量，默认为true
  Future<bool> setEnvironmentVariable(String name, String value, {bool isUserVariable = true}) async {
    LogManager.logInfo('设置环境变量: $name=$value${isUserVariable ? ' (用户)' : ' (系统)'}', 'SystemSettingsManager');

    try {
      if (Platform.isWindows) {
        final scope = isUserVariable ? 'User' : 'Machine';
        
        // 对value进行转义，避免PowerShell解释错误
        final escapedValue = value.replaceAll("'", "''");

        final result = await runExecutableArguments(
          'powershell',
          [
            '-Command',
            "[Environment]::SetEnvironmentVariable('$name', '$escapedValue', '$scope')"
          ]
        );

        LogManager.logInfo('环境变量设置成功', 'SystemSettingsManager');
        return result.exitCode == 0;
      }
      return false;
    } catch (e) {
      LogManager.logError('设置环境变量失败: $e', 'SystemSettingsManager');
      return false;
    }
  }

  /// 刷新系统环境变量
  Future<void> refreshEnvironmentVariables() async {
    LogManager.logInfo('刷新系统环境变量', 'SystemSettingsManager');

    try {
      if (Platform.isWindows) {
        // 发送WM_SETTINGCHANGE消息通知系统环境变量已更改
        await runExecutableArguments(
          'powershell',
          [
            '-Command',
            'Add-Type -TypeDefinition "using System;using System.Runtime.InteropServices;public class PInvoke{[DllImport(''user32.dll'', SetLastError=true, CharSet=CharSet.Auto)]public static extern IntPtr SendMessageTimeout(IntPtr hWnd, uint Msg, UIntPtr wParam, string lParam, uint fuFlags, uint uTimeout, out UIntPtr lpdwResult);}"; \$refreshTempVar = [UIntPtr]::Zero; [PInvoke]::SendMessageTimeout([IntPtr]::Zero, 0x001A, [UIntPtr]::Zero, "Environment", 2, 5000, [ref]\$refreshTempVar)'
          ]
        );

        LogManager.logInfo('环境变量刷新成功', 'SystemSettingsManager');
      }
    } catch (e) {
      LogManager.logError('刷新环境变量失败: $e', 'SystemSettingsManager');
    }
  }
}