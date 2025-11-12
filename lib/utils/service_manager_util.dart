import 'dart:io';
import 'dart:async';
import 'dart:convert';
import '../modules/log_manager.dart' as log;

/// 閺堝秴濮熸穱鈩冧紖缁紮绱濈€涙ê鍋嶉張宥呭閻ㄥ嫯顕涚紒鍡曚繆閹?class ServiceInfo {
  final String name;          // 閺堝秴濮熼崥宥囆?  final String displayName;   // 閺勫墽銇氶崥宥囆?  final String description;   // 閺堝秴濮熼幓蹇氬牚
  final String status;        // 鏉╂劘顢戦悩鑸碘偓?Running, Stopped, 缁?
  final String startupType;   // 閸氼垰濮╃猾璇茬€?(Automatic, Manual, Disabled)
  final int pid;              // 鏉╂稓鈻糏D閿涘苯顩ч弸婊勬箛閸斺剝婀潻鎰攽閸掓瑤璐?

  ServiceInfo({
    required this.name,
    required this.displayName,
    required this.description,
    required this.status,
    required this.startupType,
    required this.pid,
  });

  @override
  String toString() {
    return 'ServiceInfo{name: $name, displayName: $displayName, status: $status, startupType: $startupType}';
  }
}

/// 閺堝秴濮熺粻锛勬倞瀹搞儱鍙跨猾浼欑礉閹绘劒绶电捄銊ラ挬閸欐壆娈戦張宥呭缁狅紕鎮婂姛鑳?class ServiceManagerUtil {
  /// 閼惧嘲褰囩化鑽ょ埠娑擃厾娈戦幍鈧張澶嬫箛閸?  static Future<List<ServiceInfo>> getServices() async {
    try {
      if (Platform.isWindows) {
        return _getWindowsServices();
      } else if (Platform.isLinux) {
        return _getLinuxServices();
      } else if (Platform.isMacOS) {
        return _getMacOSServices();
      } else {
        throw UnsupportedError('瑜版挸澧犲钩鍙版稉宥嗘暜閹镐焦婀囬崝锛勵吀閻?);
      }
    } catch (e) {
      log.LogManager.logError('閼惧嘲褰囬張宥呭閸掓銆冮柨娆掝嚖: $e', 'ServiceManagerUtil');
      return [];
    }
  }

  /// 閼惧嘲褰嘩indows缁崵绮洪惃鍕箛閸斺€冲灙鐞?  static Future<List<ServiceInfo>> _getWindowsServices() async {
    try {
      // 浣跨敤PowerShell閼惧嘲褰囬張宥呭閸掓銆冮敍鍫㈢暆閸栨牜澧楅敍?      final process = await Process.start(
        'powershell',
        [
          '-Command',
          'Get-Service | Select-Object Name, DisplayName, Status, StartType, Description | ConvertTo-Json'
        ],
        runInShell: true,
      );

      final output = StringBuffer();
      await process.stdout.transform(SystemEncoding().decoder).forEach((data) {
        output.write(data);
      });

      final errorOutput = StringBuffer();
      await process.stderr.transform(SystemEncoding().decoder).forEach((data) {
        errorOutput.write(data);
      });

      await process.exitCode; // 閼惧嘲褰囬柅鈧崙铏圭垳娴ｅ棔绗変娇鐢ㄩ崣姗€鍣?      // 缁夊娅庨張顏冨▏閻劎娈?exitCode 閸欐﹢鍣洪敍灞肩稻娣囨繄鏆€闁挎瑨顕ゅΛ鈧ù?     if (errorOutput.toString().isNotEmpty) {
        throw Exception('PowerShell閸涙垝鎶ら幍褑顢戦柨娆掝嚖: ${errorOutput.toString()}');
      }

      // 鐟欙絾鐎絁SON鏉堟挸鍤?      final services = <ServiceInfo>[];
      final outputStr = output.toString();
      
      if (outputStr.isNotEmpty) {
          try {
            final dynamic result = json.decode(outputStr);
          
          if (result is List) {
            for (var item in result) {
              if (item is Map<String, dynamic>) {
                final service = ServiceInfo(
                  name: item['Name']?.toString() ?? 'Unknown',
                  displayName: item['DisplayName']?.toString() ?? item['Name']?.toString() ?? 'Unknown',
                  description: item['Description']?.toString() ?? '',
                  status: item['Status']?.toString() ?? 'Unknown',
                  startupType: _mapWindowsStartType(item['StartType']?.toString()),
                  pid: 0, // 缁犫偓閸栨牜澧楅張顑跨瑝閸栧懎鎯?PID 娣団剝浼?                );
                services.add(service);
              }
            }
          }
        } catch (e) {
          log.LogManager.logError('鐟欙絾鐎絁SON鏉堟挸鍤柨娆掝嚖: $e', 'ServiceManagerUtil');
        }
      }

      log.LogManager.logInfo('鎴愬姛閼惧嘲褰嘩indows閺堝秴濮熼崚妤勩€冮敍灞藉彙${services.length}娑擃亝婀囬崝?, 'ServiceManagerUtil');
      return services;
    } catch (e) {
      log.LogManager.logError('閼惧嘲褰嘩indows閺堝秴濮熼柨娆掝嚖: $e', 'ServiceManagerUtil');
      return [];
    }
  }

  /// 閼惧嘲褰嘗inux缁崵绮洪惃鍕箛閸斺€冲灙鐞?  static Future<List<ServiceInfo>> _getLinuxServices() async {
    try {
      // 浣跨敤systemctl閼惧嘲褰囬張宥呭閸掓銆?      final process = await Process.start(
        'systemctl',
        ['list-units', '--type=service', '--all', '--output=json'],
        runInShell: true,
      );

      final output = StringBuffer();
      await process.stdout.transform(SystemEncoding().decoder).forEach((data) {
        output.write(data);
      });

      final errorOutput = StringBuffer();
      await process.stderr.transform(SystemEncoding().decoder).forEach((data) {
        errorOutput.write(data);
      });

      final exitCode = await process.exitCode;
      if (exitCode != 0) {
        // 婵″倹鐏塻ystemctl閿欒閿涘苯鐨剧拠鏇氬▏閻⑩暞ervice閸涙垝鎶ゆ担婊€璐熸径鍥偓?       log.LogManager.logWarning('systemctl閸涙垝鎶ら幍褑顢戦敊璇敍灞界毦鐠囨洑濞囬悽鈺痚rvice閸涙垝鎶?, 'ServiceManagerUtil');
        return _getLinuxServicesFallback();
      }

      // 鐟欙絾鐎絁SON鏉堟挸鍤?      final services = <ServiceInfo>[];
      final dynamic result = _parseJson(output.toString());
      
      if (result is List) {
        for (var item in result) {
          if (item is Map<String, dynamic>) {
            final serviceName = item['unit']?.toString() ?? 'Unknown';
            final status = item['active_state']?.toString() ?? 'Unknown';
            
            // 閼惧嘲褰囬張宥呭閹诲繗鍫崪灞芥儙閸斻劎琚崹瀣剁礄闂団偓鐟曚線顤傛径鏍ф嚒娴犮倧绱?            final description = await _getLinuxServiceDescription(serviceName);
            final startupType = await _getLinuxServiceStartupType(serviceName);
            
            final service = ServiceInfo(
              name: serviceName,
              displayName: serviceName,
              description: description,
              status: status == 'active' ? 'Running' : 'Stopped',
              startupType: startupType,
              pid: 0, // Linux閺堝秴濮烶ID閼惧嘲褰囬棁鈧憰渚€顤傛径鏍ь槱閻?           );
            services.add(service);
          }
        }
      }

      log.LogManager.logInfo('鎴愬姛閼惧嘲褰嘗inux閺堝秴濮熼崚妤勩€冮敍灞藉彙${services.length}娑擃亝婀囬崝?, 'ServiceManagerUtil');
      return services;
    } catch (e) {
      log.LogManager.logError('閼惧嘲褰嘗inux閺堝秴濮熼柨娆掝嚖: $e', 'ServiceManagerUtil');
      return _getLinuxServicesFallback();
    }
  }

  /// Linux閺堝秴濮熼懢宄板絿閻ㄥ嫬顦柅澶嬫煙濞?  static Future<List<ServiceInfo>> _getLinuxServicesFallback() async {
    try {
      // 浣跨敤service閸涙垝鎶ら懢宄板絿閺堝秴濮熼崚妤勩€?      final process = await Process.start(
        'service',
        ['--status-all'],
        runInShell: true,
      );

      final output = StringBuffer();
      await process.stdout.transform(SystemEncoding().decoder).forEach((data) {
        output.write(data);
      });

      final services = <ServiceInfo>[];
      final lines = output.toString().split('\n');
      
      for (var line in lines) {
        if (line.trim().isNotEmpty) {
          final parts = line.trim().split(' ');
          if (parts.length >= 2) {
            final statusChar = parts[0].trim();
            final serviceName = parts[1].trim();
            
            // 閼惧嘲褰囬張宥呭閹诲繗鍫?            final description = await _getLinuxServiceDescription(serviceName);
            
            final service = ServiceInfo(
              name: serviceName,
              displayName: serviceName,
              description: description,
              status: statusChar == '+' ? 'Running' : statusChar == '-' ? 'Stopped' : 'Unknown',
              startupType: 'Unknown', // 閺冪姵纭堕柅姘崇箖缁犫偓閸楁洖鎳℃禒銈堝箯閸?             pid: 0,
            );
            services.add(service);
          }
        }
      }

      return services;
    } catch (e) {
      log.LogManager.logError('Linux閺堝秴濮熸径鍥偓澶嬫煙濞夋洑绡冮柨娆掝嚖: $e', 'ServiceManagerUtil');
      return [];
    }
  }

  /// 閼惧嘲褰噈acOS缁崵绮洪惃鍕箛閸斺€冲灙鐞?  static Future<List<ServiceInfo>> _getMacOSServices() async {
    try {
      // 浣跨敤launchctl閼惧嘲褰囬張宥呭閸掓銆?      final process = await Process.start(
        'launchctl',
        ['list'],
        runInShell: true,
      );

      final output = StringBuffer();
      await process.stdout.transform(SystemEncoding().decoder).forEach((data) {
        output.write(data);
      });

      final services = <ServiceInfo>[];
      final lines = output.toString().split('\n').skip(1); // 鐠哄疇绻冮弽鍥暯鐞?     
      for (var line in lines) {
        if (line.trim().isNotEmpty) {
          final parts = line.trim().split(RegExp('\\s+'));
          if (parts.length >= 3) {
            final pid = int.tryParse(parts[0]) ?? 0;
          // 缁夊娅庨張顏冨▏閻劎娈?status 閸欐﹢鍣?          final serviceName = parts[2];
            
            final service = ServiceInfo(
              name: serviceName,
              displayName: serviceName,
              description: '', // 缁犫偓閸栨牕顦╅悶?             status: pid > 0 ? 'Running' : 'Stopped',
              startupType: 'Automatic', // 缁犫偓閸栨牕顦╅悶?             pid: pid,
            );
            services.add(service);
          }
        }
      }

      log.LogManager.logInfo('鎴愬姛閼惧嘲褰噈acOS閺堝秴濮熼崚妤勩€冮敍灞藉彙${services.length}娑擃亝婀囬崝?, 'ServiceManagerUtil');
      return services;
    } catch (e) {
      log.LogManager.logError('閼惧嘲褰噈acOS閺堝秴濮熼柨娆掝嚖: $e', 'ServiceManagerUtil');
      return [];
    }
  }

  /// 閸氼垰濮╅幐鍥х暰閺堝秴濮?  static Future<bool> startService(String serviceName) async {
    try {
      if (Platform.isWindows) {
        return _startWindowsService(serviceName);
      } else if (Platform.isLinux) {
        return _startLinuxService(serviceName);
      } else if (Platform.isMacOS) {
        return _startMacOSService(serviceName);
      } else {
        throw UnsupportedError('瑜版挸澧犲钩鍙版稉宥嗘暜閹镐焦婀囬崝锛勵吀閻?);
      }
    } catch (e) {
      log.LogManager.logError('閸氼垰濮╅張宥呭闁挎瑨顕?$serviceName: $e', 'ServiceManagerUtil');
      return false;
    }
  }

  /// 閸嬫粍顒涢幐鍥х暰閺堝秴濮?  static Future<bool> stopService(String serviceName) async {
    try {
      if (Platform.isWindows) {
        return _stopWindowsService(serviceName);
      } else if (Platform.isLinux) {
        return _stopLinuxService(serviceName);
      } else if (Platform.isMacOS) {
        return _stopMacOSService(serviceName);
      } else {
        throw UnsupportedError('瑜版挸澧犲钩鍙版稉宥嗘暜閹镐焦婀囬崝锛勵吀閻?);
      }
    } catch (e) {
      log.LogManager.logError('閸嬫粍顒涢張宥呭闁挎瑨顕?$serviceName: $e', 'ServiceManagerUtil');
      return false;
    }
  }

  /// 娣囶喗鏁奸張宥呭閻ㄥ嫬鎯庨崝銊ц閸?  static Future<bool> changeServiceStartupType(String serviceName, String newType) async {
    try {
      if (Platform.isWindows) {
        return _changeWindowsServiceStartupType(serviceName, newType);
      } else if (Platform.isLinux) {
        return _changeLinuxServiceStartupType(serviceName, newType);
      } else if (Platform.isMacOS) {
        return _changeMacOSServiceStartupType(serviceName, newType);
      } else {
        throw UnsupportedError('鐟滅増鎸告晶鐘查挬閸欑増绋夊鍡樻殰闁归晲鐒﹀﹢鍥礉閿涘嫷鍚€闁?);
      }
    } catch (e) {
      log.LogManager.logError('闁哄洤鐡ㄩ弫濂稿嫉瀹ュ懎顫ら柛姘煎灠婵晝鐚剧拠鑼偓鐑芥晩鐠?$serviceName -> $newType: $e', 'ServiceManagerUtil');
      return false;
    }
  }

  /// Windows骞冲彴閸氼垰濮╅張宥呭
  static Future<bool> _startWindowsService(String serviceName) async {
    final process = await Process.start(
      'powershell',
      ['-Command', 'Start-Service -Name "$serviceName"'],
      runInShell: true,
    );
    
    final exitCode = await process.exitCode;
    return exitCode == 0;
  }

  /// Windows骞冲彴閸嬫粍顒涢張宥呭
  static Future<bool> _stopWindowsService(String serviceName) async {
    final process = await Process.start(
      'powershell',
      ['-Command', 'Stop-Service -Name "$serviceName" -Force'],
      runInShell: true,
    );
    
    final exitCode = await process.exitCode;
    return exitCode == 0;
  }

  /// Windows骞冲彴娣囶喗鏁奸張宥呭閸氼垰濮╃猾璇茬€?  static Future<bool> _changeWindowsServiceStartupType(String serviceName, String newType) async {
    // 閻忓繐妫濋埀顒佹皑閺併倗鐚剧拠鑼偓鐑藉及閻樿尙娈搁柛鎺旀珜indows闁绘鎳撻悾鍓х尵鐠囪尙鈧?    String windowsType;
    switch (newType) {
      case 'Automatic':
        windowsType = 'Automatic';
        break;
      case 'Manual':
        windowsType = 'Manual';
        break;
      case 'Disabled':
        windowsType = 'Disabled';
        break;
      default:
        throw ArgumentError('娑撳秵鏁幐浣烘畱閸氼垰濮╃猾璇茬€? $newType');
    }

    final process = await Process.start(
      'powershell',
      ['-Command', 'Set-Service -Name "$serviceName" -StartupType $windowsType'],
      runInShell: true,
    );
    
    final exitCode = await process.exitCode;
    return exitCode == 0;
  }

  /// Linux骞冲彴閸氼垰濮╅張宥呭
  static Future<bool> _startLinuxService(String serviceName) async {
    final process = await Process.start(
      'systemctl',
      ['start', serviceName],
      runInShell: true,
    );
    
    final exitCode = await process.exitCode;
    return exitCode == 0;
  }

  /// Linux骞冲彴閸嬫粍顒涢張宥呭
  static Future<bool> _stopLinuxService(String serviceName) async {
    final process = await Process.start(
      'systemctl',
      ['stop', serviceName],
      runInShell: true,
    );
    
    final exitCode = await process.exitCode;
    return exitCode == 0;
  }

  /// Linux骞冲彴娣囶喗鏁奸張宥呭閸氼垰濮╃猾璇茬€?  static Future<bool> _changeLinuxServiceStartupType(String serviceName, String newType) async {
    String command;
    switch (newType) {
      case 'Automatic':
        command = 'enable';
        break;
      case 'Disabled':
        command = 'disable';
        break;
      case 'Manual':
        // Linux娌℃湁閻╁瓨甯寸€电懓绨查惃鍑猘nual缁鐎烽敍宀冪箹闁插瞼鐣濋崠鏍ь槱閻炲棔璐焏isable
        command = 'disable';
        break;
      default:
        throw ArgumentError('娑撳秵鏁幐浣烘畱閸氼垰濮╃猾璇茬€? $newType');
    }

    final process = await Process.start(
      'systemctl',
      [command, serviceName],
      runInShell: true,
    );
    
    final exitCode = await process.exitCode;
    return exitCode == 0;
  }

  /// macOS骞冲彴閸氼垰濮╅張宥呭
  static Future<bool> _startMacOSService(String serviceName) async {
    final process = await Process.start(
      'launchctl',
      ['load', serviceName],
      runInShell: true,
    );
    
    final exitCode = await process.exitCode;
    return exitCode == 0;
  }

  /// macOS骞冲彴閸嬫粍顒涢張宥呭
  static Future<bool> _stopMacOSService(String serviceName) async {
    final process = await Process.start(
      'launchctl',
      ['unload', serviceName],
      runInShell: true,
    );
    
    final exitCode = await process.exitCode;
    return exitCode == 0;
  }

  /// macOS骞冲彴娣囶喗鏁奸張宥呭閸氼垰濮╃猾璇茬€?  static Future<bool> _changeMacOSServiceStartupType(String serviceName, String newType) async {
    // macOS閻ㄥ嫭婀囬崝锛勵吀閻炲棙鐦潏鍐槻閺夊偊绱濇潻娆撳櫡缁犫偓閸栨牕顦╅悶?    log.LogManager.logWarning('macOS骞冲彴閺堝秴濮熼崥顖氬З缁鐎锋穱顔芥暭鍔熻兘鐏忔碍婀€瑰苯鍙忕€圭偟骞?, 'ServiceManagerUtil');
    return false;
  }

  /// 閼惧嘲褰嘗inux閺堝秴濮熼幓蹇氬牚
  static Future<String> _getLinuxServiceDescription(String serviceName) async {
    try {
      final process = await Process.start(
        'systemctl',
        ['show', serviceName, '--property=Description'],
        runInShell: true,
      );

      final output = StringBuffer();
      await process.stdout.transform(SystemEncoding().decoder).forEach((data) {
        output.write(data);
      });

      final line = output.toString().trim();
      if (line.startsWith('Description=')) {
        return line.substring('Description='.length);
      }
      return '';
    } catch (e) {
      return '';
    }
  }

  /// 閼惧嘲褰嘗inux閺堝秴濮熼崥顖氬З缁鐎?  static Future<String> _getLinuxServiceStartupType(String serviceName) async {
    try {
      final process = await Process.start(
        'systemctl',
        ['is-enabled', serviceName],
        runInShell: true,
      );

      final output = StringBuffer();
      await process.stdout.transform(SystemEncoding().decoder).forEach((data) {
        output.write(data);
      });

      final result = output.toString().trim();
      if (result == 'enabled') return 'Automatic';
      if (result == 'disabled') return 'Disabled';
      return 'Manual';
    } catch (e) {
      return 'Unknown';
    }
  }

  /// 閺勭姴鐨燱indows閺堝秴濮熼崥顖氬З缁鐎?  static String _mapWindowsStartType(String? startType) {
    switch (startType) {
      case 'Automatic':
      case 'AutomaticDelayedStart':
        return 'Automatic';
      case 'Manual':
        return 'Manual';
      case 'Disabled':
        return 'Disabled';
      default:
        return 'Unknown';
    }
  }

  /// 鐟欙絾鐎絁SON鐎涙顑佹稉?  static dynamic _parseJson(String jsonString) {
      try {
        return json.decode(jsonString);
    } catch (e) {
      throw FormatException('鏃犳晥閻ㄥ嚙SON閺嶇厧绱?);
    }
  }
}\n\n

