import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../modules/log_manager.dart' as log;

// 浣跨敤dart:io閸涜棄鎮曠粚娲？
import 'dart:io' as io;
import 'dart:math' as math;
// 閺勬儳绱＄€电厧鍙嗛棁鈧憰浣烘畱缁?import 'dart:io' show NetworkInterface, InternetAddressType;

/// 鐠佹儳顦銉ュ徔缁紮绱濋幓鎰返缁崵绮烘穱鈩冧紖閼惧嘲褰囬崪宀冾啎缂冾喚娴夐崗鍐插閼?class DeviceUtils {
  /// 閼惧嘲褰囩拋锛勭暬閺堝搫鎮曠粔?  static Future<String?> getComputerName() async {
    try {
      if (!kIsWeb && io.Platform.isWindows) {
        final result = await io.Process.run('hostname', []);
        if (result.exitCode == 0) {
          return result.stdout.toString().trim();
        }
      } else if (!kIsWeb && (io.Platform.isLinux || io.Platform.isMacOS)) {
        final result = await io.Process.run('hostname', []);
        if (result.exitCode == 0) {
          return result.stdout.toString().trim();
        }
      }
    } catch (e) {
      log.LogManager.logError('閼惧嘲褰囩拋锛勭暬閺堝搫鎮曠粔鏉裤亼鐠? $e', 'DeviceUtils');
    }
    return null;
  }

  /// 閼惧嘲褰囬幙宥勭稊缁崵绮虹増鏈?  static Future<String?> getOsVersion() async {
    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 浣跨敤PowerShell閼惧嘲褰嘩indows鐗堟湰娣団剝浼?        final result = await io.Process.run(
          'powershell',
          ['(Get-CimInstance Win32_OperatingSystem).Caption + " " + (Get-CimInstance Win32_OperatingSystem).Version'],
        );
        if (result.exitCode == 0) {
          return result.stdout.toString().trim();
        }
      } else if (!kIsWeb && io.Platform.isLinux) {
        final result = await io.Process.run('cat', ['/etc/os-release']);
        if (result.exitCode == 0) {
          final lines = result.stdout.toString().split('\n');
          String? name, version;
          for (var line in lines) {
            if (line.startsWith('PRETTY_NAME=')) {
              name = line.split('=')[1].replaceAll('"', '');
            } else if (line.startsWith('VERSION_ID=')) {
              version = line.split('=')[1].replaceAll('"', '');
            }
          }
          return name ?? version ?? 'Linux';
        }
      } else if (!kIsWeb && io.Platform.isMacOS) {
        final result = await io.Process.run('sw_vers', ['-productName', '-productVersion']);
        if (result.exitCode == 0) {
          return result.stdout.toString().trim().replaceAll('\n', ' ');
        }
      }
      // 鏉╂柨娲朌art閹绘劒绶甸惃鍕唨閺堫兛淇婇幁?      return !kIsWeb ? '${io.Platform.operatingSystem} ${io.Platform.operatingSystemVersion}' : 'Web濞村繗顫嶉崳?;
    } catch (e) {
      log.LogManager.logError('閼惧嘲褰囬幙宥勭稊缁崵绮虹増鏈敊璇? $e', 'DeviceUtils');
    }
    return null;
  }

  /// 閼惧嘲褰嘋PU娣団剝浼?  static Future<String?> getCpuInfo() async {
    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 浣跨敤PowerShell閼惧嘲褰嘋PU娣団剝浼?        final result = await io.Process.run(
          'powershell',
          ['(Get-CimInstance Win32_Processor).Name'],
        );
        if (result.exitCode == 0) {
          return result.stdout.toString().trim();
        }
      } else if (!kIsWeb && io.Platform.isLinux) {
        final result = await io.Process.run('cat', ['/proc/cpuinfo']);
        if (result.exitCode == 0) {
          final lines = result.stdout.toString().split('\n');
          for (var line in lines) {
            if (line.startsWith('model name')) {
              return line.split(':')[1].trim();
            }
          }
        }
      } else if (!kIsWeb && io.Platform.isMacOS) {
        final result = await io.Process.run('sysctl', ['-n', 'machdep.cpu.brand_string']);
        if (result.exitCode == 0) {
          return result.stdout.toString().trim();
        }
      }
    } catch (e) {
      log.LogManager.logError('閼惧嘲褰嘋PU娣団剝浼呴敊璇? $e', 'DeviceUtils');
    }
    return null;
  }

  /// 閼惧嘲褰囬幀璇插敶鐎涙ê銇囩亸?鐎涙濡?  static Future<int?> getTotalMemory() async {
    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 浣跨敤PowerShell閼惧嘲褰囬崘鍛摠娣団剝浼?        final result = await io.Process.run(
          'powershell',
          ['(Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory'],
        );
        if (result.exitCode == 0) {
          return int.tryParse(result.stdout.toString().trim());
        }
      } else if (!kIsWeb && io.Platform.isLinux) {
        final result = await io.Process.run('cat', ['/proc/meminfo']);
        if (result.exitCode == 0) {
          final lines = result.stdout.toString().split('\n');
          for (var line in lines) {
            if (line.startsWith('MemTotal:')) {
              final memTotal = int.tryParse(line.split(':')[1].trim().split(' ')[0]);
              return memTotal != null ? memTotal * 1024 : null; // 鏉烆剚宕叉稉鍝勭摟閼?           }
          }
        }
      } else if (!kIsWeb && io.Platform.isMacOS) {
        final result = await io.Process.run('sysctl', ['-n', 'hw.memsize']);
        if (result.exitCode == 0) {
          return int.tryParse(result.stdout.toString().trim());
        }
      }
    } catch (e) {
      log.LogManager.logError('閼惧嘲褰囬幀璇插敶鐎涙ê銇戠拹? $e', 'DeviceUtils');
    }
    return null;
  }

  /// 閼惧嘲褰囬張顒€婀碔P閸︽澘娼?  static Future<String?> getLocalIpAddress() async {
    try {
        // 鐏忔繆鐦懢宄板絿IPv4閸︽澘娼?        final interfaces = await NetworkInterface.list(type: InternetAddressType.IPv4);
        for (var interface in interfaces) {
          // 鐠哄疇绻冮崶鐐靛箚閹恒儱褰涢崪灞炬￥閺佸牊甯撮崣?          if (interface.name == 'lo' || interface.addresses.isEmpty) continue;
          
          for (var address in interface.addresses) {
            // 鏉╂柨娲栫粭顑跨娑擃亝婀侀弫鍫㈡畱IPv4閸︽澘娼?            if (address.type == InternetAddressType.IPv4) {
              return address.address;
            }
          }
        }
        
        // 婵″倹鐏夐幍鍙ョ瑝閸掔檺Pv4閸︽澘娼冮敍灞界毦鐠囨椌Pv6
        final interfacesIPv6 = await NetworkInterface.list(type: InternetAddressType.IPv6);
        for (var interface in interfacesIPv6) {
          // 鐠哄疇绻冮崶鐐靛箚閹恒儱褰涢崪灞炬￥閺佸牊甯撮崣?          if (interface.name == 'lo' || interface.addresses.isEmpty) continue;
          
          for (var address in interface.addresses) {
            // 鏉╂柨娲栫粭顑跨娑擃亝婀侀弫鍫㈡畱IPv6閸︽澘娼?            if (address.type == InternetAddressType.IPv6) {
              return address.address;
            }
          }
        }
      } catch (e) {
      log.LogManager.logError('閼惧嘲褰囬張顒€婀碔P閸︽澘娼冮敊璇? $e', 'DeviceUtils');
    }
    return null;
  }

  /// 閼惧嘲褰囩拋鎯ь槵鐎涙ê鍋嶇捄顖氱窞
  static Future<String> getStoragePath() async {
    if (!kIsWeb && (io.Platform.isAndroid || io.Platform.isIOS)) {
      final directory = await getApplicationDocumentsDirectory();
      return directory.path;
    } else if (!kIsWeb) {
      // 濡楀矂娼板钩鍙颁娇鐢ㄩ悽銊﹀煕閻╊喖缍?      return io.Platform.environment['USERPROFILE'] ?? 
             io.Platform.environment['HOME'] ?? 
             io.Directory.current.path;
    } else {
      // Web骞冲彴鏉╂柨娲栫粚鍝勭摟缁楋缚瑕嗛幋鏍ㄥ絹缁€杞颁繆閹?     return '';
    }
  }

  /// 妫€娴嬨儴顔曟径鍥ㄦЦ閸氾缚璐熼獮铏緲
  static bool isTablet(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return screenWidth >= 600; // 600dp闁哄嫮鏋憀utter Material Design闁汇劌瀚柦鈺呭级閸ф顫岄柛?  }

  /// 妫€娴嬨儲妲搁崥锕佺箾閹恒儱鍩屾禍鎺曚粓缂?  static Future<bool> isConnectedToInternet() async {
    try {
      if (kIsWeb) {
        // Web骞冲彴閻ㄥ嫮缍夌紒婊勵梾閺屻儱褰查懗浠嬫付鐟曚胶澹掑▓濠傤槱閻?        return true; // 缁犫偓閸栨牕顦╅悶鍡礉鐎圭偤妾惔鏃傛暏閸欘垵鍏橀棁鈧憰浣规纯婢跺秵娼呴惃鍕梾閺?     }
      final result = await io.InternetAddress.lookup('8.8.8.8');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// 閼惧嘲褰囩拋鎯ь槵閸烆垯绔撮弽鍥槕缁?  static Future<String> getDeviceIdentifier() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = 'device_identifier';
      
      // 妫€娴嬨儲妲搁崥锕€鍑＄紒蹇旀箒鐎涙ê鍋嶉惃鍕垼鐠囧棛顑?      if (prefs.containsKey(key)) {
        return prefs.getString(key)!;
      }
      
      // 鐢熸垚閺傛壆娈戦崬顖欑閺嶅洩鐦戠粭?      String identifier;
      // 濡楀矂娼板钩鍙颁娇鐢ㄧ拋鎯ь槵娣団剝浼呯敓鎴愰弽鍥槕缁?      if (!kIsWeb && (io.Platform.isWindows || io.Platform.isLinux || io.Platform.isMacOS)) {
        // 濡楀矂娼板钩鍙颁娇鐢ㄧ拋鎯ь槵娣団剝浼呯敓鎴愰弽鍥槕缁?        final cpuInfo = await getCpuInfo() ?? '';
        final memoryInfo = await getTotalMemory() ?? 0;
        identifier = '$cpuInfo-$memoryInfo-${DateTime.now().millisecondsSinceEpoch}';
      } else {
        // 缁夎濮╁钩鍙伴幋鏈〆b浣跨敤閺冨爼妫块幋鍐叉嫲闂呭繑婧€閺?        identifier = DateTime.now().millisecondsSinceEpoch.toString() + 
                    (1000000 + math.Random().nextInt(9000000)).toString();
      }
      
      // 鐎涙ê鍋嶉弽鍥槕缁?      await prefs.setString(key, identifier);
      return identifier;
    } catch (e) {
      log.LogManager.logError('閼惧嘲褰囩拋鎯ь槵閺嶅洩鐦戠粭锕€銇戠拹? $e', 'DeviceUtils');
      return DateTime.now().millisecondsSinceEpoch.toString();
    }
  }
}
\n\n

