import 'package:process_run/process_run.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../modules/log_manager.dart' as log;


/// 閺夊啴妾哄銉ュ徔缁紮绱濋悽銊ょ艾妫€娴嬨儱鎷扮拠閿嬬湴缁崵绮洪弶鍐
class PermissionUtils {
  /// 妫€娴嬨儲妲搁崥锔芥箒缁狅紕鎮婇崨妯绘綀闂勬劧绱橶indows缁崵绮洪敍?  static Future<bool> hasAdminRights() async {
    if (kIsWeb) {
      return false;
    }

    try {
      // 浣跨敤PowerShell閸涙垝鎶ゆ娴嬨儲妲搁崥锔芥箒缁狅紕鎮婇崨妯绘綀闂?     final result = await runExecutableArguments('powershell', [
        '-Command',
        '([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")'
      ]);

      return result.stdout.toString().trim().toLowerCase() == 'true';
    } catch (e) {
      log.LogManager.logError('妫€娴嬨儳顓搁悶鍡楁喅閺夊啴妾洪敊璇? $e', 'PermissionUtils');
      return false;
    }
  }

  /// 鐠囬攱鐪扮粻锛勬倞閸涙ɑ娼堥梽鎰剁礄Windows缁崵绮洪敍?  static Future<bool> requestAdminRights() async {
    if (kIsWeb) {
      return false;
    }

    // 妫€娴嬨儲妲搁崥锕€鍑＄紒蹇旀箒缁狅紕鎮婇崨妯绘綀闂?   final hasAdmin = await hasAdminRights();
    if (hasAdmin) {
      return true;
    }

    // 濞夈劍鍓伴敍姘躬Windows娑撳绱濋柅姘埗闂団偓鐟曚線鍣搁弬鏉挎儙閸斻劌绨查悽銊р柤鎼村繋浜掗懢宄板絿缁狅紕鎮婇崨妯绘綀闂?    // 鏉╂瑩鍣烽崣顖欎簰鏉╂柨娲杅alse閿涘苯鑻熼崷鈺慖鐏炲倹褰佺粈铏规暏閹寸兘娓剁憰浣蜂簰缁狅紕鎮婇崨妯块煩娴犱粙鍣搁崥顖氱安閻?   log.LogManager.logWarning('闂団偓鐟曚椒浜掔粻锛勬倞閸涙闊╂禒鍊熺箥鐞涘苯绨查悽銊р柤鎼村繋浜掗幍褑顢戠化鑽ょ埠閹垮秳缍?, 'PermissionUtils');
    return false;
  }

  /// 妫€娴嬨儲妲搁崥锔芥箒sudo閺夊啴妾洪敍鍦爄nux缁崵绮洪敍?  static Future<bool> hasSudoRights() async {
    if (kIsWeb) {
      return false;
    }

    try {
      // 妫€娴嬨儱缍嬮崜宥囨暏閹撮攱妲搁崥锕€婀猻udo缂佸嫪鑵?      final result = await runExecutableArguments('groups', []);
      final groups = result.stdout.toString().trim();
      return groups.contains('sudo') || groups.contains('admin');
    } catch (e) {
      log.LogManager.logError('妫€娴嬵櫣udo閺夊啴妾洪敊璇? $e', 'PermissionUtils');
      return false;
    }
  }

  /// 鐠囬攱鐪皊udo閺夊啴妾洪敍鍦爄nux缁崵绮洪敍?  static Future<bool> requestSudoRights() async {
    if (kIsWeb) {
      return false;
    }

    // 閸︹啓inux娑撳绱濋崣顖欎簰闁俺绻冮崨鎴掓姢鐞涘矁顕Ч淇縰do閺夊啴妾?    try {
      // 鐏忔繆鐦幍褑顢戞稉鈧稉顏嗙暆閸楁洜娈憇udo閸涙垝鎶ら敍宀冪箹娴兼碍褰佺粈铏规暏閹寸柉绶崗銉ョ槕閻?     final result = await runExecutableArguments('sudo', ['-n', 'echo', 'test']);
      return result.exitCode == 0;
    } catch (e) {
      log.LogManager.logWarning('闂団偓鐟曚够udo閺夊啴妾烘禒銉﹀⒔鐞涘瞼閮寸紒鐔告惙娴?, 'PermissionUtils');
      return false;
    }
  }

  /// 妫€娴嬨儲妲搁崥锔芥箒閺夊啴妾洪幍褑顢戦幐鍥х暰閸涙垝鎶?  static Future<bool> hasCommandPermission(String command) async {
    try {
      // 鐏忔繆鐦幍褑顢戦崨鎴掓姢閿涘本顥呴弻銉︽Ц閸氾附婀侀弶鍐
      final result = await runExecutableArguments(command, ['--help']);
      return result.exitCode == 0 || result.exitCode == 1; // 婢堆冾樋閺佹澘鎳℃禒銈堢箲閸?閹?鐞涖劎銇氶崣顖滄暏
    } catch (e) {
      log.LogManager.logError('妫€娴嬨儱鎳℃禒銈嗘綀闂勬劕銇戠拹?$command): $e', 'PermissionUtils');
      return false;
    }
  }
}\n\n

