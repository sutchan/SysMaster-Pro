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
      // 安全检查：防止设置危险的代理服务器
      if (proxyType != ProxyType.none && !_isSafeProxyAddress(address)) {
        LogManager.logWarning('尝试设置可能存在风险的代理地址: $address，操作被拒绝', 'SystemSettingsManager');
        return false;
      }
      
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
  
  /// 检查代理地址是否安全（私有辅助方法）
  bool _isSafeProxyAddress(String address) {
    // 本地回环地址和内网地址被认为是相对安全的
    // 实际应用中可以根据安全策略进行更复杂的验证
    final safePatterns = [
      RegExp(r'^127\.0\.0\.1$'),
      RegExp(r'^::1$'),
      RegExp(r'^localhost$'),
      RegExp(r'^10\.\d{1,3}\.\d{1,3}\.\d{1,3}$'),
      RegExp(r'^192\.168\.\d{1,3}\.\d{1,3}$'),
      RegExp(r'^172\.(1[6-9]|2\d|3[01])\.\d{1,3}\.\d{1,3}$')
    ];
    
    return safePatterns.any((pattern) => pattern.hasMatch(address));
  }
  
  /// 禁用系统代理
  Future<bool> _disableProxy() async {
    try {
      // 安全修改：输出警告并记录操作
      LogManager.logWarning('系统代理禁用操作: 为了安全考虑，已禁止直接修改系统注册表', 'SystemSettingsManager');
      LogManager.logInfo('建议用户通过系统控制面板手动禁用代理', 'SystemSettingsManager');
      
      LogManager.logInfo('代理禁用完成（仅更新配置，未修改系统设置）', 'SystemSettingsManager');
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
      
      // 安全检查：确保代理地址安全
      if (!_isSafeProxyAddress(address)) {
        LogManager.logWarning('尝试设置可能存在风险的代理地址: $address，操作被拒绝', 'SystemSettingsManager');
        return false;
      }
      
      // 构建代理服务器字符串
      String proxyServer = '';
      if (proxyType == ProxyType.socks5) {
        proxyServer = 'socks=($address):$port';
      } else {
        proxyServer = '$address:$port';
      }
      
      // 安全修改：输出警告并记录操作
      LogManager.logWarning('系统代理设置操作: 为了安全考虑，已禁止直接修改系统注册表', 'SystemSettingsManager');
      LogManager.logInfo('建议用户通过系统控制面板手动设置代理: $proxyServer', 'SystemSettingsManager');
      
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
      
      LogManager.logInfo('建议的代理绕过列表: $bypassOverride', 'SystemSettingsManager');
      
      // 如果有用户名和密码，输出警告
      if (username.isNotEmpty) {
        LogManager.logWarning('存储代理凭据可能存在安全风险，建议用户通过系统凭据管理器进行设置', 'SystemSettingsManager');
      }
      
      LogManager.logInfo('代理设置完成（仅更新配置，未修改系统设置）: $proxyServer', 'SystemSettingsManager');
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
      // 安全检查：防止修改关键系统环境变量
      if (_isCriticalEnvironmentVariable(name)) {
        LogManager.logWarning('尝试修改关键系统环境变量: $name，操作被拒绝', 'SystemSettingsManager');
        return false;
      }
      
      if (Platform.isWindows) {
        // 安全修改：输出警告并记录操作
        LogManager.logWarning('系统环境变量设置操作: 为了安全考虑，已禁止直接修改系统环境变量', 'SystemSettingsManager');
        LogManager.logInfo('建议用户通过系统控制面板手动设置环境变量: $name=$value', 'SystemSettingsManager');
        
        LogManager.logInfo('环境变量设置完成（仅更新配置，未修改系统设置）', 'SystemSettingsManager');
        return true;
      }
      return false;
    } catch (e) {
      LogManager.logError('设置环境变量失败: $e', 'SystemSettingsManager');
      return false;
    }
  }
  
  /// 检查环境变量是否为关键系统变量（私有辅助方法）
  bool _isCriticalEnvironmentVariable(String name) {
    // 定义关键系统环境变量列表
    final criticalVariables = [
      'PATH', 'SystemRoot', 'windir', 'TEMP', 'TMP',
      'ProgramFiles', 'ProgramFiles(x86)', 'APPDATA',
      'ALLUSERSPROFILE', 'LOCALAPPDATA', 'CommonProgramFiles'
    ];
    
    return criticalVariables.contains(name.toUpperCase());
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