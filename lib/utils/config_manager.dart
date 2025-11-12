import 'dart:async';
import 'dart:convert';
import 'package:path/path.dart' as path;
import '../modules/log_manager.dart' as log;
import '../models/app_config.dart';
import './file_util.dart';

// 閺嶈宓佸钩鍙伴弶鈥叉鐎电厧鍙嗘枃浠剁化鑽ょ埠閸滃矁鐭惧鍕絹娓氭稖鈧懎绨?import 'dart:io' if (dart.library.html) 'dart:html' as io;
import 'package:flutter/foundation.dart' show kIsWeb;
// 娴犲懎婀棃婵縠b骞冲彴鐎电厧鍙唒ath_provider
import 'package:path_provider/path_provider.dart' if (dart.library.html) './web_path_provider.dart';

// 娑撶eb骞冲彴鐎规矮绠烶rocessResult缁浜掓穱婵婄槈閸忕厧顔愰幀?class ProcessResult {
  final int pid;
  final int exitCode;
  final String stdout;
  final String stderr;
  
  ProcessResult(this.pid, this.exitCode, this.stdout, this.stderr);
}

// 闂佹澘绉堕悿鍡樻瀮娴犲爼宕ュ鍛煑闂?const String _configFileName = 'app_config.json';

/// 闂佹澘绉堕悿鍡欑不閿涘嫭鍊為柛锝冨妿鐞氼偊鏁嶅畝鍐槹閻犳劧绲芥慨鐐存姜閽樺瀚插ǎ鍥ㄧ箓閻°劍鎯旈弮鍌涙殢缂佸顑呯花顓㈡煀瀹ュ洨鏋?class ConfigManager {
  late io.File _configFile;
  late AppConfig _config;
  bool _isInitialized = false;

  /// 濞戞挸顭烽。浠嬪矗濡粯绾柛銉у仩閻ㄧ喖宕欓懞銉︽闁挎稑鐬奸弫銈嗙鎼粹剝韬☉鎾愁煼椤ｄ粙寮寸€涙ɑ鏆柡鍐ㄧ埣閳ь剚姘ㄩ悡鈩冩償閺冨倹鏆忕紒瀣儏缁厽娲块弬?  static void Function(AppConfig)? onThemeChanged;

  /// 闁哄瀚伴埀顒傚Т閸ら亶寮?  ConfigManager() {
    _initialize();
  }

  /// 閼惧嘲褰囪ぐ鎾冲闁板秶鐤嗙€电钖?  AppConfig get config => _config;

  /// 闁告帗绻傞～鎰板礌閺嶎厼甯崇紓鍐惧枤椤撴悂鎮堕崱妤佺彜
  Future<void> _initialize() async {
    try {
      if (kIsWeb) {
        log.LogManager.logInfo('Web骞冲彴: 闂佹澘绉堕悿鍡欑不閿涘嫭鍊為柛锝冨妼閸ㄥ灚鎱ㄧ€ｎ亜顕?, 'ConfigManager');
        
        // Web骞冲彴浣跨敤闁惧繑纰嶇€氭瑧鎹勯姘辩獮
        final virtualPath = '/web/config/app_config.json';
        
        // 闁告帗绻傞～鎰板礌閺嶎厼甯崇紓鍐惧枛椤曨喚鎸?        _config = AppConfig.defaultConfig();
        
        // 闁汇垹褰夌花鐞杄b骞冲彴浣跨敤localStorage闁挎稑鏈崹婊勭椤戣法鐟濋梻鍥ｅ亾閻熸洑鑳跺﹢锛勨偓鍦仧濞堟厭ile閻庣數顢婇挅?        // 濞达絽妫濆〒鍓佹啺娴ｉ顏卞☉鎿冧海閻儳顕ラ崟顓熸殢濞存粌閿璱leUtil闁瑰灝绉崇紞?        _configFile = io.File(virtualPath);
        
        _isInitialized = true;
        log.LogManager.logInfo('Web骞冲彴: 闂佹澘绉堕悿鍡欑不閿涘嫭鍊為柛锝冨妼閸ㄥ灚鎱ㄧ€ｎ亜顕ф垚鍔?, 'ConfigManager');
      } else {
        // 閼惧嘲褰囨惔鏃傛暏鏁版嵁閻╊喖缍?        final directory = await getApplicationSupportDirectory();
        final configDir = path.join(directory.path, 'config');

        // 缁绢収鍠曠换姘舵煀瀹ュ洨鏋傞柣鈺婂枛缂嶅秶鈧稒锚濠€顏堟晬鐏炵厧鈻忛柣?FileUtil
        await FileUtil.createDirectory(configDir);

        // 璁剧疆闂佹澘绉堕悿鍡樻瀮娴犲墎鎹勯姘辩獮
        _configFile = io.File(path.join(configDir, _configFileName));

        // 闁告帗绻傞～鎰板礌閺嶎厼甯崇紓鍐惧枛椤曨喚鎸?        _config = AppConfig.defaultConfig();

        _isInitialized = true;
        log.LogManager.logInfo('闂佹澘绉堕悿鍡欑不閿涘嫭鍊為柛锝冨妼閸ㄥ灚鎱ㄧ€ｎ亜顕ф垚鍔?, 'ConfigManager');
      }
    } catch (e) {
      log.LogManager.logError('闂佹澘绉堕悿鍡欑不閿涘嫭鍊為柛锝冨妼閸ㄥ灚鎱ㄧ€ｎ亜顕ч柨娆掝嚖: $e', 'ConfigManager');
      // 濠碘€冲€归悘澶愬礆濠靛棭娼楅柛鏍ㄧ墪閵囨垹鎷归妷顖滅浣跨敤濮掓稒顭堥濠氭煀瀹ュ洨鏋?      _config = AppConfig.defaultConfig();
      _isInitialized = false;
    }
  }

  // 闁哄洤鐡ㄩ弻濠囨煀瀹ュ洨鏋傞柣銊ュ閺岀喎鈻旈弴鐐插殥闁革负鍔岄幃妤呮閵忕姷鏆板☉?
  /// 閸旂姾娴囬柊宥囩枂鏂囦欢楠炴儼绻戦崶鐐哄帳缂冾喖顕挒?  static Future<AppConfig> loadConfig() async {
    final configManager = ConfigManager();
    log.LogManager.logInfo('瀵偓婵濮炴潪浠嬪帳缂?, 'ConfigManager');

    try {
      if (!configManager._isInitialized) {
        await configManager._initialize();
      }

      // 濡偓濞村鍎甸崢銈囩磾椤旇姤鐎ù鐘哄煐濡叉悂宕ラ敃鈧悺銊╁捶椤帞绀変娇鐢?FileUtil
      if (await FileUtil.fileExists(configManager._configFile.path)) {
        // 閻犲洩顕цぐ鍥煀瀹ュ洨鏋傛枃浠堕柛鎰噹椤旀劙鏁嶇仦鐓庘枏闁?FileUtil
        final jsonString =
            await FileUtil.readFileContent(configManager._configFile.path);
        final jsonMap = json.decode(jsonString) as Map<String, dynamic>;

        // 閻熸瑱绲鹃悗浠嬫煀瀹ュ洨鏋?        configManager._config = AppConfig.fromJson(jsonMap);
        log.LogManager.logInfo('闁板秶鐤嗛崝鐘烘祰鎴愬姛', 'ConfigManager');
      } else {
        // 濠碘€冲€归悘澶愭煀瀹ュ洨鏋傛枃浠跺☉鎾崇Т閻°劑宕烽…鎺旂闁告帗绋戠紓鎾搭渶濡鍚囬梺鏉跨Ф閻ゅ棙鏋冩禒?        log.LogManager.logInfo('闁板秶鐤嗘枃浠舵稉宥呯摠閸︻煉绱濋崚娑樼紦姒涙顓婚柊宥囩枂', 'ConfigManager');
        await ConfigManager.saveConfig(configManager._config);
      }

      return configManager._config;
    } catch (e) {
      log.LogManager.logError('閸旂姾娴囬柊宥囩枂閿欒: $e', 'ConfigManager');
      // 閸旂姾娴囬敊璇弮鏈靛▏閻劑绮拋銈夊帳缂?      return AppConfig.defaultConfig();
    }
  }

  /// 濞ｅ洦绻傞悺銊╂煀瀹ュ洨鏋傛枃浠?  static Future<void> saveConfig(AppConfig config) async {
    final configManager = ConfigManager();
    log.LogManager.logInfo('鐎殿喒鍋撳┑顔碱儎缁绘氨鈧稒锕㈤崢銈囩磾?, 'ConfigManager');

    try {
      if (!configManager._isInitialized) {
        await configManager._initialize();
      }

      // 閺囧瓨鏌婇崘鍛摠娑擃厾娈戦柊宥囩枂
      configManager._config = config;

      // 閺夌儐鍓氬畷鏌ユ煀瀹ュ洨鏋傚☉鎾剁槷SON閻庢稒顨堥浣圭▔?      final jsonString = json.encode(configManager._config.toJson());

      // 鍐欏叆闂佹澘绉堕悿鍡樻瀮娴犲爼鏁嶇仦鐓庘枏闁?FileUtil
      await FileUtil.writeFileContent(
          configManager._configFile.path, jsonString);

      // 濠碘€冲€归悘澶嬬┍濠靛棛鎽犳垚鍔熷☉鎾存煣鐎靛本锛愬Ο鍝勫殥闁哄洤鐡ㄩ弫濂告晬瀹€鍐冩洟宕ｉ幋婊冪槣濡増锚瑜板寮撮弶鎴炵閻?      if (onThemeChanged != null) {
        onThemeChanged!(config);
      }

      log.LogManager.logInfo('闂佹澘绉堕悿鍡樼┍濠靛棛鎽犳垚鍔?, 'ConfigManager');
    } catch (e) {
      log.LogManager.logError('濞ｅ洦绻傞悺銊╂煀瀹ュ洨鏋傞柨娆掝嚖: $e', 'ConfigManager');
      throw Exception('濞ｅ洦绻傞悺銊╂煀瀹ュ洨鏋傞柨娆掝嚖');
    }
  }

  // 闂傚牊鐟﹂埀顑跨劍閺岀喎鈻旈弴鐐插殥閻庡湱鍋熼獮鍥晬鐏炶偐鐟濋梻鍥ｅ亾閻熸洑绀侀悿鍕瑹鐎ｎ偅鐓欐繛?
  /// 閼惧嘲褰囪ぐ鎾冲闁板秶鐤?  AppConfig getConfig() {
    if (!_isInitialized) {
      // 婵″倹鐏夌亸姘弓閸掓繂顫愰崠鏍电礉鏉╂柨娲栨妯款吇闁板秶鐤?      log.LogManager.logWarning('闁板秶鐤嗙粻锛勬倞閸ｃ劌鐨婚張顏勫灥婵瀵查敍宀冪箲閸ョ偤绮拋銈夊帳缂?, 'ConfigManager');
      return AppConfig(performanceConfig: PerformanceConfig());
    }
    return _config;
  }

  /// 闁哄洤鐡ㄩ弻濠囨煀瀹ュ洨鏋?  void updateConfig(AppConfig newConfig) {
    _config = newConfig;
    log.LogManager.logInfo('闂佹澘绉堕悿鍡楊啅閸欏绾柡?, 'ConfigManager');
  }

  /// 闂佹彃绉堕悿鍡樼▔濞差亞甯涢悹浣靛€濋崢銈囩磾?  Future<void> resetToDefaultConfig() async {
    log.LogManager.logInfo('闂佹彃绉堕悿鍡樼▔濞差亞甯涢悹浣靛€濋崢銈囩磾?, 'ConfigManager');
    _config = AppConfig.defaultConfig();
    await ConfigManager.saveConfig(_config);
  }

  /// 閻庣數鍘ч崵顓㈡煀瀹ュ洨鏋傞柛鎺斿鐎垫氨鈧淇洪惌鎯ь嚗?  Future<bool> exportConfig(String exportPath) async {
    log.LogManager.logInfo('閻庣數鍘ч崵顓㈡煀瀹ュ洨鏋傞柛? $exportPath', 'ConfigManager');

    try {
      // 缁绢収鍠曠换姘舵儎椤旇偐绉块悗娑櫭﹢顏堟晬鐏炵厧鈻忛柣?FileUtil
      final directory = path.dirname(exportPath);
      await FileUtil.createDirectory(directory);

      // 濠㈣泛绉撮崺妤呮煀瀹ュ洨鏋傛枃浠堕柨娑樺婵炲洭鎮?FileUtil
      await FileUtil.copyFile(_configFile.path, exportPath);

      log.LogManager.logInfo('闂佹澘绉堕悿鍡欌偓鐢靛帶閸ゎ厽鍨氶崝?, 'ConfigManager');
      return true;
    } catch (e) {
      log.LogManager.logError('閻庣數鍘ч崵顓㈡煀瀹ュ洨鏋傞柨娆掝嚖: $e', 'ConfigManager');
      return false;
    }
  }

  /// 濞寸姴瀛╃€垫氨鈧淇洪惌鎯ь嚗閸曨偒鍤ら柛蹇嬪劦閸樸倗绱?  Future<bool> importConfig(String importPath) async {
    log.LogManager.logInfo('濞? $importPath 閻庣數鍘ч崣鍡涙煀瀹ュ洨鏋?, 'ConfigManager');

    try {
      // 濡偓濞村鍎遍閬嶅礂閵夛附鐎ù鐘哄煐濡叉悂宕ラ敃鈧悺銊╁捶椤帞绀変娇鐢?FileUtil
      if (!await FileUtil.fileExists(importPath)) {
        log.LogManager.logError('閻庣數鍘ч崣鍡樻瀮娴犺埖绋夊鍛憼闁? $importPath', 'ConfigManager');
        return false;
      }

      // 閻犲洩顕цぐ鍥嵁閸洜宕ｉ悹鍥︾椤曢亶宕楅妷褎鐣遍梺鏉跨Ф閻ゅ棝鏁嶇仦鐓庘枏闁?FileUtil
      final jsonString = await FileUtil.readFileContent(importPath);
      final jsonMap = json.decode(jsonString) as Map<String, dynamic>;

      // 閻忓繑绻嗛惁顖滄喆閿濆棛鈧粙鏌婂鍥╂瀭濞寸姰鍎甸悰娆戞嫚娴ｅ湱澹愮€?      final importedConfig = AppConfig.fromJson(jsonMap);

      // 濠㈣泛娲ｉ崬銈堛亹閹惧啿顤呴梺鏉跨Ф閻?      final backupPath =
          '${_configFile.path}.backup.${DateTime.now().millisecondsSinceEpoch}';
      await FileUtil.copyFile(_configFile.path, backupPath);
      log.LogManager.logInfo('鐎瑰憡褰冮崹鍗烆嚈濞差亜甯崇紓鍐惧枛椤︻剚绂? $backupPath', 'ConfigManager');

      // 濠㈣泛绉撮崺妤冣偓鐢靛帶閸欏棝鎯冮崟顖氬赋缂傚喚鍠楅弸鍐╃鐠佸湱绀変娇鐢?FileUtil
      await FileUtil.copyFile(importPath, _configFile.path);

      // 閺囧瓨鏌婇崘鍛摠娑擃厾娈戦柊宥囩枂
      _config = importedConfig;

      log.LogManager.logInfo('闂佹澘绉堕悿鍡欌偓鐢靛帶閸欏棙鍨氶崝?, 'ConfigManager');
      return true;
    } catch (e) {
      log.LogManager.logError('閻庣數鍘ч崣鍡涙煀瀹ュ洨鏋傞柨娆掝嚖: $e', 'ConfigManager');
      return false;
    }
  }

  /// 閼惧嘲褰囬柊宥囩枂鏂囦欢鐠侯垰绶?  String getConfigFilePath() {
    if (_isInitialized) {
      return _configFile.path;
    }
    
    // Web骞冲彴濠㈣泛瀚幃濠囨惞濮橆厼鐝悹渚灠缁?    if (kIsWeb) {
      log.LogManager.logInfo('Web骞冲彴: 浣跨敤姒涙顓婚搹姘珯闁板秶鐤嗘枃浠剁捄顖氱窞', 'ConfigManager');
      return '/virtual/app_data/$_configFileName';
    }
    
    log.LogManager.logWarning('闁板秶鐤嗙粻锛勬倞閸ｃ劌鐨婚張顏勫灥婵瀵查敍灞炬￥濞夋洝骞忛崣鏍帳缂冾喗鏋冩禒鎯扮熅瀵?, 'ConfigManager');
    return '';
  }

  /// 妫€娴嬨儵鍘ょ純顔芥瀮娴犺埖妲搁崥锕€鐡ㄩ崷?  Future<bool> isConfigFileExists() async {
    if (!_isInitialized) {
      await _initialize();
    }
    return await _configFile.exists();
  }

  /// 閼惧嘲褰囬柊宥囩枂鏂囦欢婢堆冪毈
  Future<int> getConfigFileSize() async {
    if (!_isInitialized) {
      await _initialize();
    }

    try {
      // 浣跨敤 FileUtil 閼惧嘲褰囨枃浠舵径褍鐨?      return await FileUtil.getFileSize(_configFile.path);
    } catch (e) {
      log.LogManager.logError('閼惧嘲褰囬柊宥囩枂鏂囦欢婢堆冪毈閿欒: $e', 'ConfigManager');
      return 0;
    }
  }

  /// 璁剧疆閼奉亜濮╅崥顖氬З
  Future<bool> setStartupWithWindows(bool enable) async {
    log.LogManager.logInfo('璁剧疆闂呭繒閮寸紒鐔锋儙閸? $enable', 'ConfigManager');

    try {
      if (kIsWeb) {
        // Web骞冲彴娑撳秵鏁幐浣筋啎缂冾喚閮寸紒鐔锋儙閸斻劑銆?        log.LogManager.logWarning('Web骞冲彴娑撳秵鏁幐浣筋啎缂冾喚閮寸紒鐔锋儙閸斻劑銆嶅姛鑳?, 'ConfigManager');
        // 濞寸姴绉堕崝褔寮寸€涙ɑ鐓€闂佹澘绉堕悿鍡涙晬鐏為棿绨板〒姘辩瑤I闁煎疇妫勯¨鍕矗瀹ュ棙衼闁活潿鍔嶉崺娑㈡儍閸曨垪鍋撴径瀣仴
        final updatedConfig = AppConfig(
          themeMode: _config.themeMode,
          darkTheme: _config.darkTheme,
          autoStart: enable,
          showNotifications: _config.showNotifications,
          minimizeToTray: _config.minimizeToTray,
          showSystemTray: _config.showSystemTray,
          refreshRate: _config.refreshRate,
          language: _config.language,
          checkUpdates: _config.checkUpdates,
          memoryOptimizationEnabled: _config.memoryOptimizationEnabled,
          startupOptimizationEnabled: _config.startupOptimizationEnabled,
          servicesOptimizationEnabled: _config.servicesOptimizationEnabled,
          diskCleanupEnabled: _config.diskCleanupEnabled,
          networkOptimizationEnabled: _config.networkOptimizationEnabled,
          memoryCleanLevel: _config.memoryCleanLevel,
          memoryCleanupTypes: _config.memoryCleanupTypes,
          diskCleanupOptions: _config.diskCleanupOptions,
          optimizeTcpSettings: _config.optimizeTcpSettings,
          flushDnsOnOptimization: _config.flushDnsOnOptimization,
          startupExceptions: _config.startupExceptions,
          serviceExceptions: _config.serviceExceptions,
          logLevel: _config.logLevel,
          maxLogSizeMB: _config.maxLogSizeMB,
          developerMode: _config.developerMode,
          requiresConfirmationForDangerousActions: _config.requiresConfirmationForDangerousActions,
          autoCleanupEnabled: _config.autoCleanupEnabled,
          cleanupFrequency: _config.cleanupFrequency,
          cleanupHour: _config.cleanupHour,
          cleanupMinute: _config.cleanupMinute,
          browserCleanupTargets: _config.browserCleanupTargets,
          secureDeletionEnabled: _config.secureDeletionEnabled,
          secureDeletionPasses: _config.secureDeletionPasses,
          performanceConfig: _config.performanceConfig,
        );
        _config = updatedConfig;
        await ConfigManager.saveConfig(_config);
        return true; // 閺夆晜鏌ㄥú鏉ue閻炴稏鍔庨妵姘舵煀瀹ュ洨鏋傜€圭寮跺ú鍧楀棘鐢喚绀夐柛妤€鍘栨繛鍥礉閻旇鍘村☉鎾崇Т瑜版煡鎮?      } else if (!kIsWeb && io.Platform.isWindows) {
        // 濞夈劍鍓伴敍姘叏閺€瑙勬暈閸愬矁銆冮崣顖濆厴娴兼艾濂栭崫宥囬兇缂佺喓菙鐎规碍鈧?        log.LogManager.logWarning('娣囶喗鏁肩化鑽ょ埠閸氼垰濮╂い褰掓付鐟曚胶鏁ら幋閿嬫绾喗宸块弶鍐跨礉閸欘垵鍏樿ぐ鍗炴惙缁崵绮洪幀褑鍏橀崪宀€菙鐎规碍鈧?, 'ConfigManager');

        final startupKey =
            'HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Run';
        final appName = 'SysMasterPro';
        final appPath = io.Platform.resolvedExecutable;

        // 闁圭瑳鍡╂斀婵炲鍔岄崬鐣屾偘閵娿倖鍙忛柡鈧憴鍕儥濞?        try {
          if (enable) {
            // 婵烇綀顕ф慨鐐哄礆閺夋寧鍎欓柛鏂诲姂閵?            final result = await run('reg', ['add', startupKey, '/v', appName, '/d', appPath, '/f']);
            if (result.exitCode == 0) {
              log.LogManager.logInfo('鎴愬姛婵烇綀顕ф慨鐐哄礆閹殿噣鍏囩紓浣哄枎閹酣宕濋妸鈹库偓?, 'ConfigManager');
            } else {
              log.LogManager.logError(
                  '婵烇綀顕ф慨鐐靛寲閼姐倗鍩犻柛姘煎灠婵晜銇勯悷鑸杭閻犳劑鍎荤槐婵嬫煥濞嗘帩鍤栭柣? ${result.exitCode}', 'ConfigManager');
              log.LogManager.logError('闂佹寧鐟ㄩ銈嗘綇閹惧啿姣? ${result.stderr}', 'ConfigManager');
              return false;
            }
          } else {
            // 濞寸姴楠搁幆搴ㄥ礉閵娾斂鈧秶绮旀繝姘彑
            final result = await run('reg', ['delete', startupKey, '/v', appName, '/f']);
            // reg delete 闁告稒鍨濋幎銈夊捶閵娾晜鏆涘☉鎾崇Т閻°劑宕烽妸锔筋槯濞戞梻鍠嶇槐鐗堟交閺傛寧绀€闂佹寧鐟ㄩ銈夋儘?闁挎稑鐭佺换鏍及椤栨侗鍔€閻㈩垰鎽滃▓?            if (result.exitCode == 0 || result.exitCode == 1) {
              log.LogManager.logInfo('鎴愬姛濞寸姴娴烽柈瀵哥磼閻旈攱鍎欓柛鏂诲姂閵嗗秶绮旀繝姘彑', 'ConfigManager');
            } else {
              log.LogManager.logError(
                  '濞寸姴娴烽柈瀵哥磼閻旈攱鍎欓柛鏂诲姂閵嗗秶绮旀繝姘彑闁挎瑨顕ら柨娑樼焸閺佸﹦鎷犻婊呭灣: ${result.exitCode}', 'ConfigManager');
              log.LogManager.logError('闂佹寧鐟ㄩ銈嗘綇閹惧啿姣? ${result.stderr}', 'ConfigManager');
              return false;
            }
          }
        } catch (regError) {
          log.LogManager.logError('閹笛嗩攽濞夈劌鍞界悰銊︽惙娴ｆ粌銇戠拹? $regError', 'ConfigManager');
          // 閸楀厖濞囧▔銊ュ斀鐞涖劍鎼锋担婊冦亼鐠愩儻绱濋幋鎴滄粦娴犲秶鍔ч弴瀛樻煀闁板秶鐤嗘枃浠堕敍灞芥礈娑撹櫣鏁ら幋宄扮瑖閺堟稖顔曠純顔昏礋鏉╂瑤閲滈悩鑸碘偓?       }

        // 闁哄洤鐡ㄩ弻濠囨煀瀹ュ洨鏋?        final updatedConfig = AppConfig(
          themeMode: _config.themeMode,
          darkTheme: _config.darkTheme,
          autoStart: enable,
          showNotifications: _config.showNotifications,
          minimizeToTray: _config.minimizeToTray,
          showSystemTray: _config.showSystemTray,
          refreshRate: _config.refreshRate,
          language: _config.language,
          checkUpdates: _config.checkUpdates,
          memoryOptimizationEnabled: _config.memoryOptimizationEnabled,
          startupOptimizationEnabled: _config.startupOptimizationEnabled,
          servicesOptimizationEnabled: _config.servicesOptimizationEnabled,
          diskCleanupEnabled: _config.diskCleanupEnabled,
          networkOptimizationEnabled: _config.networkOptimizationEnabled,
          memoryCleanLevel: _config.memoryCleanLevel,
          memoryCleanupTypes: _config.memoryCleanupTypes,
          diskCleanupOptions: _config.diskCleanupOptions,
          optimizeTcpSettings: _config.optimizeTcpSettings,
          flushDnsOnOptimization: _config.flushDnsOnOptimization,
          startupExceptions: _config.startupExceptions,
          serviceExceptions: _config.serviceExceptions,
          logLevel: _config.logLevel,
          maxLogSizeMB: _config.maxLogSizeMB,
          developerMode: _config.developerMode,
          requiresConfirmationForDangerousActions: _config.requiresConfirmationForDangerousActions,
          autoCleanupEnabled: _config.autoCleanupEnabled,
          cleanupFrequency: _config.cleanupFrequency,
          cleanupHour: _config.cleanupHour,
          cleanupMinute: _config.cleanupMinute,
          browserCleanupTargets: _config.browserCleanupTargets,
          secureDeletionEnabled: _config.secureDeletionEnabled,
          secureDeletionPasses: _config.secureDeletionPasses,
          performanceConfig: _config.performanceConfig,
        );
        _config = updatedConfig;
        await ConfigManager.saveConfig(_config);
        log.LogManager.logInfo('閸氼垰濮╂い纭咁啎缂冾喖鍑￠弴瀛樻煀', 'ConfigManager');
        return true;
      }
    } catch (e) {
      log.LogManager.logError('璁剧疆闂呭繒閮寸紒鐔锋儙閸斻劌銇戠拹? $e', 'ConfigManager');
    }
    return false;
  }

  /// 濡偓濞村鍎辩紞瀣礈瀹ュ棙笑闁告熬绠戦崙陇顔曠純顔界▔閸濆嫮纾婚柡鍫ョ細閸ゆ粓宕ラ姘?  Future<bool> isAutoStartEnabled() async {
    try {
      if (kIsWeb) {
        // Web骞冲彴濞戞挸绉甸弫顕€骞愭担娲厙缂備胶鍠庨幆搴ㄥ礉閵娾斂鈧秵顥呭ù?        log.LogManager.logInfo('Web骞冲彴: 閺夆晜鏌ㄥú鏍煀瀹ュ洨鏋傚☉鎿冨幘濞堟垿鎳涢鍕楅柛姘煎灠婵晞顔曠純?, 'ConfigManager');
        return _config.autoStart; // 閺夆晜鏌ㄥú鏍煀瀹ュ洨鏋傚☉鎿冨幘濞堟垿宕?      } else if (!kIsWeb && io.Platform.isWindows) {
        final startupKey =
            'HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Run';
        final appName = 'SysMasterPro';

        final result = await run('reg', ['query', startupKey, '/v', appName]);
        // 闁哄被鍎撮妤佺▔瀹ュ懐鎽犻柛锔哄妿濞堟垿鏌ㄩ灏栧亾閸忓吋顦ч弶鈺傛煥濞叉牠鏌ㄥ▎鎺濆殩闁?闁挎稑鐭佺换鏍及椤栨侗鍔€閻㈩垰鎽滃▓?        return result.exitCode == 0;
      }
    } catch (e) {
      log.LogManager.logError('濡偓濞村鍎辩槐鎴﹀嫉妤﹀灝娈伴柛姘煎灠婵晠鎮╅懜纰樺亾娴ｆ悶浜奸悹? $e', 'ConfigManager');
    }
    return false;
  }

  // 閺夊牆鎳庢慨顏堝棘鐟欏嫮銆婇柨娑欎亢缁诲秶鎮扮仦鑺ュ殥濞寸姰鍊涢、鎴﹀川閹存帗濮?  // 婵炲鍔嶉崜浼存晬濮樻剚鍤夐柡鍌濐潐绾爼姊介幇顒€鐓戦柛娆樹海閸忔ɑ娼婚幇顖ｆ斀缂備礁绻楃换鍐偓鐟邦槸閸欏繑顨ュ畝鍐闁汇劌瀚▍褔宕ュ鍛闁告稒鍨濋幎?  Future<ProcessResult> run(String executable, List<String> arguments) async {
    // Web骞冲彴濞戞挸绉甸弫顕€骞愭担鐟扳挃閻炴稑鑻幊鈩冪閵堝牜鏀介柛娑欏灊閹?    if (kIsWeb) {
      log.LogManager.logWarning('Web骞冲彴濞戞挸绉甸弫顕€骞愭担鐟扳挃閻炴稑鑻幊鈩冪閵堝牜鏀介柛娑欏灊閹?, 'ConfigManager');
      return ProcessResult(1, 1, '', 'Web骞冲彴濞戞挸绉甸弫顕€骞愭担鐟扳挃閻炴稑鑻幊鈩冪閵堝牜鏀介柛娑欏灊閹?);
    }

    try {
      // 閻庣懓顦崣蹇旑梾濞村鍎荤槐鐗堫殽瀹€鍐闁告稒鍨濋幎銈嗘Ц閸氾箓宕烽妸褎顏ら柛姘Т瀹曠喐绋?      if (!_isSafeCommand(executable, arguments)) {
        log.LogManager.logWarning(
            '閻忓繑绻嗛惁顖涙交閹邦垼鏀介柡鍫簼瀹稿潡寮堕崘顏呯暠闁告稒鍨濋幎? $executable ${arguments.join(' ')}闁挎稑鏈幖閿嬫媴濠婂棭娼堕柟閿嬪笧缁?,
            'ConfigManager');
        return ProcessResult(
            -1, 1, '', 'Command not allowed for security reasons');
      }

      log.LogManager.logInfo(
          '閺夆晜鍔橀、鎴﹀川閹存帗濮? $executable ${arguments.join(' ')}', 'ConfigManager');
      final process = await io.Process.start(executable, arguments);
      final stdout = await process.stdout.transform(utf8.decoder).join();
      final stderr = await process.stderr.transform(utf8.decoder).join();
      final exitCode = await process.exitCode;

      if (exitCode != 0) {
        log.LogManager.logWarning(
          '闁告稒鍨濋幎銈夊箥瑜戦、鎴炴交閺傛寧绀€闂傚牏鍋ゅù鍌炴焻閳ь剟宕欓搹鍦灣: $exitCode, 闁告稒鍨濋幎? $executable ${arguments.join(' ')}',
          'ConfigManager');
      }

      return ProcessResult(process.pid, exitCode, stdout, stderr);
    } catch (e) {
      log.LogManager.logError('閺夆晜鍔橀、鎴﹀川閹存帗濮㈤柨娆掝嚖: $executable ${arguments.join(' ')}, 闂佹寧鐟ㄩ? $e', 'ConfigManager');
      return ProcessResult(-1, 1, '', e.toString());
    }
  }

  /// 濡偓濞村鍎遍幊鈩冪閵堝棙笑闁告熬绠戦悾銊╁礂椤帞绀勭紒澶夌劍濠€浣规綇閸涱厼袠闁哄倽顫夌涵鍫曟晬?  bool _isSafeCommand(String executable, List<String> arguments) {
    // 闁告稒鍨濋幎銈夋儌閽樺鍊抽柛妤佹穿缁辨繈宕ｉ鍕笒閻犱焦鐡曠换宥囨偘瀹€鈧划鈩冩交閸ヮ剛宕ｉ悹鍥﹁兌濞堟垹鈧懓顦崣蹇涘川閹存帗濮?    final safeCommands = {
      'reg': ['query', 'add', 'delete'],
      'ipconfig': ['/all', '/flushdns'],
      'tasklist': [],
      'wmic': [],
      'powershell': [],
      'cmd': ['/c', 'echo']
    };

    // 闁圭粯鍔曡ぐ鍥川閹存帗濮㈤柣銊ュ閻斺偓闁哄牜鍓欓幃鏇犵矓鐢喚绀勯柛妯侯煼濞呭海鎹勯姘辩獮闁?    final commandName = !kIsWeb ? 
        executable.split(io.Platform.pathSeparator).last.toLowerCase() : 
        executable.split('/').last.toLowerCase();

    // 濡偓濞村鍎遍幊鈩冪閵堝棙笑闁告熬绠戝﹢顏堟儌閽樺鍊抽柛妤佹磻閼?    if (!safeCommands.containsKey(commandName)) {
      return false;
    }

    // 閻庣敻鈧稓鑹鹃柣妤冩嚀閻ｉ箖宕ㄩ幋鎺撳Б闁挎稑鏈ˉ鍛村蓟閵壯屽剳濞戞挴鍋撳☉鎿冧簻瀵剟寮悧鍫熜﹂柛姘剧畱濠€顏堝礂娴ｇ瓔鍟呴柛鎺擃殙閵嗗啯绋?    if (safeCommands[commandName]!.isNotEmpty && arguments.isNotEmpty) {
      final firstArg = arguments[0].toLowerCase();
      if (!safeCommands[commandName]!.any((arg) => firstArg.startsWith(arg))) {
        return false;
      }
    }

    // 闂冨弶顒涢崨鎴掓姢濞夈劌鍙嗛弨璇插毊
    for (final arg in arguments) {
      if (arg.contains('&&') ||
          arg.contains('||') ||
          arg.contains('|') ||
          arg.contains('>') ||
          arg.contains('<')) {
        log.LogManager.logWarning('濡偓濞村鍩岄崣顖濆厴閻ㄥ嫬鎳℃禒銈嗘暈閸忋儲绱″ú? $arg', 'ConfigManager');
        return false;
      }
    }

    return true;
  }
}
\n\n

