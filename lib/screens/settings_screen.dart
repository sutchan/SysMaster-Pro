import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/app_config.dart';
import '../utils/config_manager.dart';
import '../modules/log_manager.dart' as log;
import '../utils/system_monitor_util.dart';
import '../utils/system_optimizer_util.dart' show SystemOptimizerUtil, CleanupOptions;
// import '../utils/system_optimizer.dart'; // 涓嶅瓨鍦ㄧ殑鏂囦欢锛屽凡娉ㄩ噴
// import '../utils/file_util.dart'; // 鏆傛椂娉ㄩ噴锛屽悗缁渶瑕佹椂鍙栨秷

// 鏉′欢瀵煎叆鏂囦欢绯荤粺鐩稿叧搴?import 'dart:io' if (dart.library.html) 'dart:html' as io;

/// 璁剧疆椤甸潰锛屽厑璁哥敤鎴烽厤缃簲鐢ㄧ▼搴忕殑鍚勯」鍙傛暟
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  SettingsScreenState createState() => SettingsScreenState();
}

class SettingsScreenState extends State<SettingsScreen> {
  // 搴旂敤閰嶇疆
  AppConfig _config = AppConfig.defaultConfig();
  bool _isLoading = true;
  bool _hasChanges = false;

  // 鍒濆鍖栭厤缃? @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  /// 浠庡瓨鍌ㄤ腑鍔犺浇璁剧疆
  Future<void> _loadSettings() async {
    try {
      // 鍒濆鍖?LogManager
      log.LogManager.init();

      final config = await ConfigManager.loadConfig();
      setState(() {
        _config = config;
        _isLoading = false;
      });
      log.LogManager.logInfo('璁剧疆鍔犺浇鎴愬姛', 'SettingsScreen');
    } catch (e) {
        log.LogManager.logError('鍒濆鍖栬缃け璐?$e', 'SettingsScreen');
      setState(() {
        _isLoading = false;
        // 浣跨敤榛樿閰嶇疆
        _config = AppConfig.defaultConfig();
      });
      _showSnackBar('鍔犺浇璁剧疆閿欒锛屽凡浣跨敤榛樿閰嶇疆);
    }
  }

  /// 淇濆瓨璁剧疆鍒板瓨鍌ㄤ腑
  Future<void> _saveSettings() async {
    try {
      log.LogManager.logInfo('寮€濮嬩繚瀛樿缃? 'SettingsScreen');
      // 杈撳嚭淇濆瓨鐨勯厤缃俊鎭埌鏃ュ織
      log.LogManager.logInfo(
          '淇濆瓨鐨勯厤缃? 涓婚=${_config.themeMode.toString()}, 閼奉亜濮╅崥顖氬З=${_config.autoStart}, 闁氨鐓?${_config.showNotifications}',
          'SettingsScreen');
      log.LogManager.logInfo(
          '绯荤粺浼樺寲閰嶇疆: 鍐呭瓨=${_config.memoryOptimizationEnabled}, 閸氼垰濮╂い?${_config.startupOptimizationEnabled}, 閺堝秴濮?${_config.servicesOptimizationEnabled}',
          'SettingsScreen');
      log.LogManager.logInfo(
          '鏃ュ織閰嶇疆: 绛夌骇=${_config.logLevel.toString().split('.').last}, 閺堚偓婢堆冦亣鐏?${_config.maxLogSizeMB}MB',
          'SettingsScreen');

      // 淇濆瓨閰嶇疆
      await ConfigManager.saveConfig(_config);

      // 鏇存柊 LogManager 鐨勬棩蹇楃瓑绾?     log.LogManager.setLogLevelFromString(_config.logLevel.toString().split('.').last);

      // 閫氱煡搴旂敤绋嬪簭鏇存柊涓婚
      if (!mounted) return;
      if (ModalRoute.of(context)?.isCurrent == false) {
        Navigator.pop(context);
      } else {
        // 鏇存柊褰撳墠椤甸潰浠ュ簲鐢ㄦ柊涓婚
        setState(() {});
      }

      // 鏄剧ず淇濆瓨鎴愬姛鎻愮ず
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('璁剧疆宸叉垚鍔熶繚瀛?,
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      }

      setState(() {
        _hasChanges = false;
      });
      log.LogManager.logInfo('璁剧疆宸蹭繚瀛? 'SettingsScreen');
    } catch (e) {
      log.LogManager.logError('淇濆瓨璁剧疆閿欒: $e', 'SettingsScreen');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('淇濆瓨璁剧疆閿欒: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  /// 鏄剧ず SnackBar 娑堟伅
  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  /// 澶勭悊璁剧疆鍙樻洿
  void _handleSettingChange(String key, dynamic value) {
    setState(() {
      switch (key) {
        case 'themeMode':
          _config = _config.copyWith(themeMode: value as ThemeMode);
          break;
        case 'autoStart':
          _config = _config.copyWith(autoStart: value);
          // 娴犲懎婀棃婵縠b骞冲彴婢跺嫮鎮婇懛顏勫З閸氼垰濮╄缃?          if (!kIsWeb) {
            _applyAutoStartSetting(value);
          }
          break;
        case 'showNotifications':
          _config = _config.copyWith(showNotifications: value);
          break;
        case 'minimizeToTray':
          _config = _config.copyWith(minimizeToTray: value);
          break;
        case 'refreshRate':
          _config = _config.copyWith(refreshRate: value);
          break;
        case 'language':
          _config = _config.copyWith(language: value);
          break;
        case 'checkUpdates':
          _config = _config.copyWith(checkUpdates: value);
          break;
        case 'darkTheme':
          _config = _config.copyWith(darkTheme: value);
          break;
        case 'showSystemTray':
          _config = _config.copyWith(showSystemTray: value as bool);
          break;
        case 'memoryOptimizationEnabled':
          _config = _config.copyWith(memoryOptimizationEnabled: value as bool);
          if (value) {
            _performOptimization('鍐呭瓨浼樺寲', () => _optimizeSystem('memory'));
          }
          break;
        case 'startupOptimizationEnabled':
          _config = _config.copyWith(startupOptimizationEnabled: value as bool);
          if (value) {
            _performOptimization('鍚姩椤逛紭鍖? () => _optimizeSystem('startup'));
          }
          break;
        case 'servicesOptimizationEnabled':
          _config = _config.copyWith(servicesOptimizationEnabled: value as bool);
          if (value) {
            _performOptimization('鏈嶅姟浼樺寲', () => _optimizeSystem('services'));
          }
          break;
        case 'diskCleanupEnabled':
          _config = _config.copyWith(diskCleanupEnabled: value as bool);
          if (value) {
            _performOptimization('纾佺洏娓呯悊', () => _optimizeSystem('disk'));
          }
          break;
        case 'networkOptimizationEnabled':
          _config = _config.copyWith(networkOptimizationEnabled: value as bool);
          if (value) {
            _performOptimization('缃戠粶浼樺寲', () => _optimizeSystem('network'));
          }
          break;
        case 'logLevel':
            // 灏嗗瓧绗︿覆鍊艰浆鎹负 LogLevel 鏋氫妇
            String levelStr = value as String; // 纭繚鍊间负瀛楃涓茬被鍨?           LogLevel logLevel;
            switch (levelStr.toLowerCase()) {
              case 'verbose':
                logLevel = LogLevel.verbose;
                break;
              case 'debug':
                logLevel = LogLevel.debug;
                break;
              case 'info':
                logLevel = LogLevel.info;
                break;
              case 'warning':
                logLevel = LogLevel.warning;
                break;
              case 'error':
                logLevel = LogLevel.error;
                break;
              default:
                logLevel = LogLevel.info; // 姒涙顓荤痪褍鍩?                levelStr = 'info'; // 纭繚浣跨敤鏈夋晥鐨勫瓧绗︿覆鍊?           }
            _config = _config.copyWith(logLevel: logLevel);
            log.LogManager.setLogLevelFromString(levelStr); // 璁剧疆鏃ュ織绛夌骇
          break;
        case 'maxLogSizeMB':
          _config = _config.copyWith(maxLogSizeMB: value);
          break;
        case 'autoCleanupEnabled':
          _config = _config.copyWith(autoCleanupEnabled: value as bool);
          break;
        case 'cleanupFrequency':
          _config = _config.copyWith(cleanupFrequency: value as CleanupTaskFrequency);
          break;
        case 'cleanupHour':
          _config = _config.copyWith(cleanupHour: value as int);
          break;
        case 'cleanupMinute':
          _config = _config.copyWith(cleanupMinute: value as int);
          break;
        case 'browserCleanupTargets':
            // 绾喕绻氬锝団€樻径鍕倞缁鐎锋潪顒佸床
            if (value is List) {
              // 鏉╂瑩鍣烽崣顖濆厴闂団偓鐟曚焦鐗撮幑顔肩杽闂勫懏鍎忛崘浣冩祮閹广垹鍘撶槐鐘佃閸?              _config = _config.copyWith(browserCleanupTargets: value.cast<BrowserTarget>());
            }
            break;
        case 'secureDeletionEnabled':
          _config = _config.copyWith(secureDeletionEnabled: value as bool);
          break;
        case 'secureDeletionPasses':
          _config = _config.copyWith(secureDeletionPasses: value as int);
          break;
        case 'performanceConfig':
          _config = _config.copyWith(performanceConfig: value);
          break;
      }
      _hasChanges = true;
    });
  }

  /// 鎼存梻鏁ゅ鈧張楦垮殰閸氼垰濮╄缃?  Future<void> _applyAutoStartSetting(bool enable) async {
    try {
      log.LogManager.logInfo('濮濓絽婀弴瀛樻煀瀵偓閺堥缚鍤滈崥顖氬З璁剧疆: $enable', 'SettingsScreen');
      // 鐠嬪啰鏁onfigManager閻ㄥ嫭鏌熷▔鏇熸降璁剧疆瀵偓閺堥缚鍤滈崥顖氬З
      final success = await ConfigManager().setStartupWithWindows(enable);
      if (success) {
        log.LogManager.logInfo('瀵偓閺堥缚鍤滈崥顖氬З璁剧疆閺囧瓨鏌婃垚鍔?, 'SettingsScreen');
      } else {
        log.LogManager.logWarning('瀵偓閺堥缚鍤滈崥顖氬З璁剧疆閺囧瓨鏌婇敊璇?, 'SettingsScreen');
        if (mounted) {
          _showSnackBar('鎼存梻鏁ゅ鈧張楦垮殰閸氼垰濮╄缃敊璇敍宀冾嚞绾喕绻氶幃銊︽箒鐡掑啿顧勯弶鍐');
        }
      }
    } catch (e) {
      log.LogManager.logError('閺囧瓨鏌婂鈧張楦垮殰閸氼垰濮╄缃弮璺哄毉闁? $e', 'SettingsScreen');
      if (mounted) {
        _showSnackBar('鎼存梻鏁ゅ鈧張楦垮殰閸氼垰濮╄缃弮璺哄絺閻㈢喖鏁婄拠?);
      }
    }
  }

  /// 閹笛嗩攽娴兼ê瀵查幙宥勭稊楠炶埖妯夌粈楦跨箻鎼?  Future<void> _performOptimization(
      String name, Future<bool> Function() optimizationFunction) async {
    try {
      if (!mounted) return;

      // 閺勫墽銇氶崝鐘烘祰閹稿洨銇氶崳?      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: Text('濮濓絽婀幍褑顢?name'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text('濮濓絽婀导妯哄绯荤粺閿涘矁顕粙宥呪偓?..'),
            ],
          ),
        ),
      );

      // 閹笛嗩攽娴兼ê瀵?      final success = await optimizationFunction();

      // 鍏抽棴鐎电鐦藉?      if (mounted) {
        Navigator.pop(context);

        // 閺勫墽銇氱紒鎾寸亯
        if (success) {
          _showSnackBar('$name閹笛嗩攽鎴愬姛');
        } else {
          _showSnackBar('$name閹笛嗩攽鐎瑰本鍨氶敍灞肩稻闁劌鍨庨幙宥勭稊閸欘垵鍏橀張顏呭灇閸?);
        }
      }
    } catch (e) {
      log.LogManager.logError('閹笛嗩攽$name閿欒: $e', 'SettingsScreen');
      if (mounted) {
        Navigator.pop(context);
        _showSnackBar('閹笛嗩攽$name閺冭泛褰傞悽鐔兼晩鐠? $e');
      }
    }
  }

  Future<bool> _optimizeSystem(String optimizationType) async {
    // 浣跨敤SystemOptimizerUtil閸楁洑绶ラ幍褑顢戞导妯哄閹垮秳缍?    final optimizer = SystemOptimizerUtil.instance;
    
    // 閺嶈宓佹导妯哄缁鐎烽幍褑顢戞稉宥呮倱閻ㄥ嫭鎼锋担?    switch (optimizationType) {
      case 'memory':
        // 閹笛嗩攽鍐呭瓨浼樺寲
        await optimizer.cleanupSystemTrash(CleanupOptions(includeTemporaryFiles: true));
        return true;
      case 'startup':
        // 閹笛嗩攽鍚姩椤逛紭鍖?       // 浣跨敤姒涙顓绘竻鐞嗛€夐」
        await optimizer.cleanupSystemTrash(CleanupOptions());
        return true;
      case 'services':
      case 'disk':
      case 'network':
        // 閸忔湹绮导妯哄缁鐎蜂娇鐢ㄦ妯款吇娓呯悊閫夐」
        await optimizer.cleanupSystemTrash(CleanupOptions());
        return true;
      default:
        return false;
    }
  }

  /// 闁插秶鐤嗛幍鈧張澶庮啎缂?  void _resetSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('闁插秶鐤嗛幍鈧張澶庮啎缂?),
        content: const Text('绾喖鐣剧憰浣哥殺閹碘偓閺堝顔曠純顕€鍣哥純顔昏礋姒涙顓婚崐鐓庢偋閿涚喐顒濋幙宥勭稊娑撳秴褰查幘銈夋敘閵?),
        actions: [
          TextButton(
            onPressed: () {
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('鍙栨秷'),
          ),
          TextButton(
            onPressed: () async {
              try {
                // 閼惧嘲褰囨妯款吇闁板秶鐤?                final defaultConfig = AppConfig.defaultConfig();
                setState(() {
                  _config = defaultConfig;
                  _hasChanges = true;
                });
                // 缁斿宓嗕繚瀛樻妯款吇闁板秶鐤?                await ConfigManager.saveConfig(defaultConfig);
                // 闁插秶鐤哃ogManager閻ㄥ嫭妫╄箛妤冮獓閸?                log.LogManager.setLogLevelFromString(defaultConfig.logLevel.toString().split('.').last);
                // 閺囧瓨鏌婂鈧張楦垮殰閸氼垰濮╄缃?                await _applyAutoStartSetting(defaultConfig.autoStart);

                _showSnackBar('閹碘偓閺堝顔曠純顔煎嚒闁插秶鐤嗘稉娲帛鐠併倕鈧?);
                log.LogManager.logInfo('璁剧疆瀹告煡鍣哥純顔昏礋姒涙顓婚崐?, 'SettingsScreen');
              } catch (e) {
                _showSnackBar('闁插秶鐤嗚缃敊璇? $e');
                log.LogManager.logError('闁插秶鐤嗚缃敊璇? $e', 'SettingsScreen');
              }
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('闁插秶鐤?),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text('璁剧疆')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('璁剧疆'),
        actions: [
          if (_hasChanges)
            TextButton(
              onPressed: _saveSettings,
              style: TextButton.styleFrom(
                foregroundColor: Colors.blue,
              ),
              child: const Text('淇濆瓨'),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildGeneralSection(),
            const SizedBox(height: 24),
            _buildAppearanceSection(),
            const SizedBox(height: 24),
            _buildBehaviorSection(),
            const SizedBox(height: 24),
            _buildSystemOptimizationSection(),
            const SizedBox(height: 24),
            _buildCleanupTasksSection(),
            const SizedBox(height: 24),
            _buildLogsSection(),
            const SizedBox(height: 24),
            _buildSystemSection(),
            const SizedBox(height: 24),
            _buildAboutSection(),
            const SizedBox(height: 50), // 鎼存洟鍎撮悾娆庣娴滄稓鈹栭惂?          ],
        ),
      ),
    );
  }

  /// 閺嬪嫬缂撻€氱敤璁剧疆闁劌鍨?  Widget _buildGeneralSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '閫氱敤',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildLanguageSelector(),
            _buildCheckUpdatesToggle(),
          ],
        ),
      ),
    );
  }

  /// 閺嬪嫬缂撳瑙傝缃柈銊ュ瀻
  Widget _buildAppearanceSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '澶栬',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildThemeSelector(),
            _buildRefreshRateSelector(),
          ],
        ),
      ),
    );
  }

  /// 閺嬪嫬缂撹涓鸿缃柈銊ュ瀻
  Widget _buildBehaviorSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '琛屼负',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildAutoStartToggle(),
            _buildShowNotificationsToggle(),
            _buildMinimizeToTrayToggle(),
            _buildShowSystemTrayToggle(),
          ],
        ),
      ),
    );
  }

  /// 閺嬪嫬缂撶郴缁熶紭鍖栬缃柈銊ュ瀻
  Widget _buildSystemOptimizationSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '绯荤粺浼樺寲',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildMemoryOptimizationToggle(),
            _buildStartupOptimizationToggle(),
            _buildServicesOptimizationToggle(),
            _buildDiskCleanupToggle(),
            _buildNetworkOptimizationToggle(),
          ],
        ),
      ),
    );
  }

  /// 閺嬪嫬缂撴竻鐞嗕换鍔￠柊宥囩枂闁劌鍨?  Widget _buildCleanupTasksSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '娓呯悊浠诲姟',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildAutoCleanupToggle(),
            if (_config.autoCleanupEnabled) ...[
              _buildCleanupFrequencySelector(),
              _buildCleanupTimeSelector(),
              _buildBrowserCleanupTargets(),
              _buildPerformanceMonitorOptions(),
              _buildSecureDeletionOptions(),
            ],
          ],
        ),
      ),
    );
  }

  /// 閺嬪嫬缂撻懛顏勫З娓呯悊瀵偓閸?  Widget _buildAutoCleanupToggle() {
    return SwitchListTile(
      title: const Text('鍚敤閼奉亜濮╂竻鐞嗕换鍔?),
      subtitle: const Text('鐎规碍婀￠懛顏勫З閹笛嗩攽绯荤粺娓呯悊閹垮秳缍?),
      value: _config.autoCleanupEnabled,
      onChanged: (value) {
        _handleSettingChange('autoCleanupEnabled', value);
      },
    );
  }

  /// 閺嬪嫬缂撴竻鐞嗘０鎴犲芳闁瀚ㄩ崳?  Widget _buildCleanupFrequencySelector() {
    return DropdownButtonFormField<CleanupTaskFrequency>(
      value: _config.cleanupFrequency,
      decoration: const InputDecoration(
        labelText: '娓呯悊妫版垹宸?,
        helperText: '璁剧疆閼奉亜濮╂竻鐞嗛惃鍕⒔鐞涘矂顣堕悳?,
      ),
      items: [
        DropdownMenuItem(
          value: CleanupTaskFrequency.daily,
          child: const Text('濮ｅ繐銇?),
        ),
        DropdownMenuItem(
          value: CleanupTaskFrequency.weekly,
          child: const Text('濮ｅ繐鎳?),
        ),
        DropdownMenuItem(
          value: CleanupTaskFrequency.monthly,
          child: const Text('濮ｅ繑婀€'),
        ),
      ],
      onChanged: (value) {
        if (value != null) {
          _handleSettingChange('cleanupFrequency', value);
        }
      },
    );
  }

  /// 閺嬪嫬缂撴竻鐞嗛弮鍫曟？闁瀚ㄩ崳?  Widget _buildCleanupTimeSelector() {
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<int>(
            value: _config.cleanupHour,
            decoration: const InputDecoration(
              labelText: '鐏忓繑妞?,
              helperText: '闁瀚ㄦ竻鐞嗛幍褑顢戦惃鍕毈閺?,
            ),
            items: List<int>.generate(24, (i) => i).map((hour) {
              return DropdownMenuItem<int>(
                value: hour,
                child: Text('$hour:00'),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                _handleSettingChange('cleanupHour', value);
              }
            },
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: DropdownButtonFormField<int>(
            value: _config.cleanupMinute,
            decoration: const InputDecoration(
              labelText: '閸掑棝鎸?,
              helperText: '闁瀚ㄦ竻鐞嗛幍褑顢戦惃鍕瀻闁?,
            ),
            items: List<int>.generate(60, (i) => i)
                .where((minute) => minute % 5 == 0)
                .map((minute) {
              return DropdownMenuItem<int>(
                value: minute,
                child: Text(minute.toString().padLeft(2, '0')),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                _handleSettingChange('cleanupMinute', value);
              }
            },
          ),
        ),
      ],
    );
  }

  /// 閺嬪嫬缂撳ù蹇氼潔閸ｃ劍绔婚悶鍡欐窗閺嶅洭鈧瀚ㄩ崳?  Widget _buildBrowserCleanupTargets() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('娴忚鍣ㄦ暟鎹竻鐞?),
        const SizedBox(height: 8),
        _buildBrowserCheckbox('Chrome', 'chrome'),
        _buildBrowserCheckbox('Edge', 'edge'),
        _buildBrowserCheckbox('Firefox', 'firefox'),
        _buildBrowserCheckbox('Opera', 'opera'),
      ],
    );
  }

  /// 鐏忓棙绁荤憴鍫濇珤鐎涙顑佹稉鏌ユ暛鏉烆剚宕叉稉绡塺owserTarget閺嬫矮濡?  BrowserTarget _stringToBrowserTarget(String browserKey) {
    switch (browserKey) {
      case 'chrome':
        return BrowserTarget.chrome;
      case 'firefox':
        return BrowserTarget.firefox;
      case 'edge':
        return BrowserTarget.edge;
      case 'opera':
        return BrowserTarget.opera;
      default:
        return BrowserTarget.chrome; // 姒涙顓婚崐?    }
  }

  /// 閺嬪嫬缂撳ù蹇氼潔閸ｃ劌顦查柅澶嬵攱
  Widget _buildBrowserCheckbox(String label, String browserKey) {
    final browserTarget = _stringToBrowserTarget(browserKey);
    final isChecked = _config.browserCleanupTargets.contains(browserTarget);

    return CheckboxListTile(
      title: Text(label),
      value: isChecked,
      onChanged: (checked) {
        final newTargets = List<BrowserTarget>.from(_config.browserCleanupTargets);
        if (checked != null) {
          if (checked && !isChecked) {
            newTargets.add(browserTarget);
          } else if (!checked && isChecked) {
            newTargets.remove(browserTarget);
          }
          _handleSettingChange('browserCleanupTargets', newTargets);
        }
      },
    );
  }

  /// 濠婃垵娼￠崚妤勩€冩い鍦矋娴?  Widget sliderListTile({
    required String title,
    String? subtitle,
    required double value,
    required double min,
    required double max,
    int? divisions,
    required void Function(double) onChanged,
  }) {
    return ListTile(
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: SizedBox(
        width: 150,
        child: Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
        ),
      ),
    );
  }

  /// 閺嬪嫬缂撻幀褑鍏橀惄鎴炲付閫夐」
  Widget _buildPerformanceMonitorOptions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('纾佺洏璇婚€熸參闃堝€?),
        const SizedBox(height: 8),
        sliderListTile(
            title: '纾佺洏璇婚€熸參闃堝€?
            subtitle: '${_config.performanceConfig.diskReadSpeedLowThreshold} KB/s',
           value: _config.performanceConfig.diskReadSpeedLowThreshold.toDouble(),
           min: 100,
           max: 5000,
           divisions: 49,
           onChanged: (value) {
             final newPerformanceConfig = _config.performanceConfig.copyWith(
               diskReadSpeedLowThreshold: value.toInt(),
             );
            _handleSettingChange('performanceConfig', newPerformanceConfig);
          },
        ),
        sliderListTile(
            title: '纾佺洏鍐欏叆鎱㈤槇鍊?
            subtitle: '${_config.performanceConfig.diskWriteSpeedLowThreshold} KB/s',
           value: _config.performanceConfig.diskWriteSpeedLowThreshold.toDouble(),
           min: 100,
           max: 5000,
           divisions: 49,
           onChanged: (value) {
             final newPerformanceConfig = _config.performanceConfig.copyWith(
               diskWriteSpeedLowThreshold: value.toInt(),
             );
            _handleSettingChange('performanceConfig', newPerformanceConfig);
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  /// 閺嬪嫬缂撶€瑰鍙忛崚鐘绘珟閫夐」
  Widget _buildSecureDeletionOptions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          title: const Text('鍚敤鐎瑰鍙忛崚鐘绘珟'),
          subtitle: const Text('浣跨敤澶氭瑕嗙洊纭繚鏁版嵁涓嶅彲鎭㈠'),
          value: _config.secureDeletionEnabled,
          onChanged: (value) {
            _handleSettingChange('secureDeletionEnabled', value);
          },
        ),
        if (_config.secureDeletionEnabled)
          DropdownButtonFormField<int>(
            value: _config.secureDeletionPasses,
            decoration: const InputDecoration(
              labelText: '瑕嗙洊娆℃暟',
              helperText: '鏁版嵁瀹夊叏鍒犻櫎鐨勮鐩栨鏁?
            ),
            items: [1, 3, 7, 35].map((passes) {
              return DropdownMenuItem<int>(
                value: passes,
                child: Text('$passes 濞?),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                _handleSettingChange('secureDeletionPasses', value);
              }
            },
          ),
      ],
    );
  }

  /// 閺嬪嫬缂撳唴瀛樹紭鍖栧鈧崗?  Widget _buildMemoryOptimizationToggle() {
    return SwitchListTile(
      title: const Text('鍚敤鍐呭瓨浼樺寲'),
      subtitle: const Text('瀹氭湡娓呯悊绯荤粺鍐呭瓨'),
      value: _config.memoryOptimizationEnabled,
      onChanged: (value) {
        _handleSettingChange('memoryOptimizationEnabled', value);
      },
    );
  }

  /// 閺嬪嫬缂撻崥顖氬З妞ら€涚喘閸栨牕绱戦崗?  Widget _buildStartupOptimizationToggle() {
    return SwitchListTile(
      title: const Text('鍚敤鍚姩椤逛紭鍖?,
      subtitle: const Text('绠＄悊Windows鍚姩椤?,
      value: _config.startupOptimizationEnabled,
      onChanged: (value) {
        _handleSettingChange('startupOptimizationEnabled', value);
      },
    );
  }

  /// 閺嬪嫬缂撶郴缁熸湇鍔′紭鍖栧鈧崗?  Widget _buildServicesOptimizationToggle() {
    return SwitchListTile(
      title: const Text('鍚敤绯荤粺鏈嶅姟浼樺寲'),
      subtitle: const Text('浼樺寲Windows绯荤粺鏈嶅姟'),
      value: _config.servicesOptimizationEnabled,
      onChanged: (value) {
        _handleSettingChange('servicesOptimizationEnabled', value);
      },
    );
  }

  /// 閺嬪嫬缂撶鐩樻竻鐞嗗鈧崗?  Widget _buildDiskCleanupToggle() {
    return SwitchListTile(
      title: const Text('鍚敤纾佺洏娓呯悊'),
      subtitle: const Text('娓呯悊涓存椂鏂囦欢鍜岀紦瀛?,
      value: _config.diskCleanupEnabled,
      onChanged: (value) {
        _handleSettingChange('diskCleanupEnabled', value);
      },
    );
  }

  /// 閺嬪嫬缂撶綉缁滀紭鍖栧鈧崗?  Widget _buildNetworkOptimizationToggle() {
    return SwitchListTile(
      title: const Text('鍚敤缃戠粶浼樺寲'),
      subtitle: const Text('浼樺寲缃戠粶璁剧疆'),
      value: _config.networkOptimizationEnabled,
      onChanged: (value) {
        _handleSettingChange('networkOptimizationEnabled', value);
      },
    );
  }

  /// 閺嬪嫬缂撶郴缁熻缃柈銊ュ瀻
  Widget _buildSystemSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '绯荤粺',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildSystemInfoCard(),
          ],
        ),
      ),
    );
  }

  /// 閺嬪嫬缂撴棩蹇楄缃柈銊ュ瀻
  Widget _buildLogsSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '鏃ュ織璁剧疆',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildLogLevelSelector(),
            _buildLogSizeSelector(),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    _clearLogs();
                  },
                  child: const Text('濞撳懘娅庨弮銉ョ箶'),
                ),
                TextButton(
                  onPressed: () {
                    _openLogsFolder();
                  },
                  child: const Text('閹垫挸绱戦弮銉ョ箶鏂囦欢婢?),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 閺嬪嫬缂撻弮銉ョ箶缁狙冨焼闁瀚ㄩ崳?  Widget _buildLogLevelSelector() {
    return DropdownButtonFormField<String>(
      value: _config.logLevel.toString().split('.').last,
      decoration: const InputDecoration(
        labelText: '閺冦儱绻旂痪褍鍩?,
        helperText: '璁剧疆閺冦儱绻旂拋鏉跨秿閻ㄥ嫯顕涚紒鍡欌柤鎼?,
      ),
      items: _logLevelOptions.entries.map((entry) {
        return DropdownMenuItem<String>(
          value: entry.key,
          child: Text(entry.value),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          _handleSettingChange('logLevel', value);
          // 閺囧瓨鏌奓ogManager閻ㄥ嫭妫╄箛妤冮獓閸?          log.LogManager.setLogLevelFromString(value);
          _showSnackBar('閺冦儱绻旂痪褍鍩嗗鍙夋纯閺€?);
        }
      },
    );
  }

  /// 閸欘垳鏁ら惃鍕）韫囨楠囬崚顐︹偓澶愩€?  final Map<String, String> _logLevelOptions = {
    'error': '娴犲懘鏁婄拠?,
    'warning': '鐠€锕€鎲￠崪宀勬晩鐠?,
    'info': '娣団剝浼呴妴浣筋劅閸涘﹤鎷伴柨娆掝嚖',
    'debug': '鐠嬪啳鐦妴浣蜂繆閹垬鈧浇顒熼崨濠傛嫲闁挎瑨顕?,
    'verbose': '鐠囷妇绮忕拋鏉跨秿閹碘偓閺堝淇婇幁?,
  };

  /// 閺嬪嫬缂撻弮銉ョ箶婢堆冪毈闁瀚ㄩ崳?  Widget _buildLogSizeSelector() {
    return DropdownButtonFormField<int>(
      value: _config.maxLogSizeMB,
      decoration: const InputDecoration(
        labelText: '閺堚偓婢堆勬）韫囨銇囩亸?,
        helperText: '閸楁洑閲滈弮銉ョ箶鏂囦欢閻ㄥ嫭娓舵径褍銇囩亸蹇ョ礄MB閿?,
      ),
      items: [5, 10, 20, 50, 100].map((size) {
        return DropdownMenuItem<int>(
          value: size,
          child: Text('$size MB'),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          _handleSettingChange('maxLogSizeMB', value);
          _showSnackBar('閺堚偓婢堆勬）韫囨銇囩亸蹇撳嚒閺囧瓨鏁?);
        }
      },
    );
  }

  /// 濞撳懘娅庨弮銉ョ箶
  void _clearLogs() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('濞撳懘娅庨弮銉ョ箶'),
        content: const Text('绾喖鐣剧憰浣圭闂勩倖澧嶉張澶嬫）韫囨鏋冩禒璺烘偋閿涚喐顒濋幙宥勭稊娑撳秴褰查幘銈夋敘閵?),
        actions: [
          TextButton(
            onPressed: () {
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('鍙栨秷'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await log.LogManager.clearLogs();
                _showSnackBar('閺冦儱绻斿鍙夌闂?);
              } catch (e) {
                _showSnackBar('濞撳懘娅庨弮銉ョ箶閿欒: $e');
              }
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('濞撳懘娅?),
          ),
        ],
      ),
    );
  }

  /// 閹垫挸绱戦弮銉ョ箶鏂囦欢婢?  void _openLogsFolder() {
    try {
      // 閸︹晸indows娑撳﹥澧﹀鈧弮銉ョ箶鏂囦欢婢?      String logFolderPath = log.LogManager.getLogFolderPath();
      if (!kIsWeb) {
        if (io.Directory(logFolderPath).existsSync()) {
          io.Process.start('explorer.exe', [logFolderPath]);
          log.LogManager.logInfo('瀹稿弶澧﹀鈧弮銉ョ箶鏂囦欢婢?, 'SettingsScreen');
        } else {
          _showSnackBar('閺冦儱绻旀枃浠舵径閫涚瑝鐎涙ê婀?);
        }
      } else {
        log.LogManager.logWarning('Web骞冲彴娑撳秵鏁幐浣瑰ⅵ瀵偓鏂囦欢婢?, 'SettingsScreen');
        _showSnackBar('Web骞冲彴娑撳秵鏁幐浣诡劃閹垮秳缍?);
      }
    } catch (e) {
      log.LogManager.logError('閹垫挸绱戦弮銉ョ箶鏂囦欢婢剁懓銇戠拹? $e', 'SettingsScreen');
      _showSnackBar('閺冪姵纭堕幍鎾崇磻閺冦儱绻旀枃浠舵径?);
    }
  }

  /// 閺嬪嫬缂撻崗鍏呯艾闁劌鍨?  Widget _buildAboutSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '閸忓厖绨?,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text('SysMaster Pro'),
            const Text('鐗堟湰: 1.0.0'),
            const SizedBox(height: 8),
            const Text('娑撴挷璐焀indows绯荤粺浼樺寲鐠佹崘顓搁惃鍕兇缂佺喓顓搁悶鍡椾紣閸?),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () {
                _showAboutDialog();
              },
              child: const Text('閺屻儳婀呯拠锔藉剰'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                _resetSettings();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: const Text('闁插秶鐤嗛幍鈧張澶庮啎缂?),
            ),
          ],
        ),
      ),
    );
  }

  /// 閺嬪嫬缂撶拠顓♀枅闁瀚ㄩ崳?  Widget _buildLanguageSelector() {
    return DropdownButtonFormField<String>(
      value: _config.language,
      decoration: const InputDecoration(
        labelText: '鐠囶叀鈻?,
        helperText: '鎼存梻鏁ら悾宀勬桨鐠囶叀鈻?,
      ),
      items: _availableLanguages.entries.map((entry) {
        return DropdownMenuItem<String>(
          value: entry.key,
          child: Text(entry.value),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          _handleSettingChange('language', value);
          _showSnackBar('鐠囶叀鈻堣缃鍙夋纯閺€鐧哥礉鎼存梻鏁ょ亸鍡楁躬闁插秴鎯庨崥搴ｆ晸閺?);
        }
      },
    );
  }

  /// 閸欘垳鏁ょ拠顓♀枅閸掓銆?  final Map<String, String> _availableLanguages = {
    'zh_CN': '缁犫偓娴ｆ挷鑵戦弬?,
    'en_US': 'English (US)',
    // 閸欘垯浜掑ǎ璇插閺囨潙顦跨拠顓♀枅
  };

  /// 閺嬪嫬缂撴稉濠氼暯闁瀚ㄩ崳?  Widget _buildThemeSelector() {
    return ListTile(
      title: const Text('娑撳顣?),
      subtitle: Text(_getThemeDisplayName(_config.themeMode)),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        _showThemeSelectionDialog();
      },
    );
  }

  /// 閼惧嘲褰囨稉濠氼暯閺勫墽銇氶崥宥囆?  String _getThemeDisplayName(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return '鐠虹喖娈㈢郴缁?;
      case ThemeMode.light:
        return '濞村懓澹?;
      case ThemeMode.dark:
        return '濞ｈ精澹?;
    }
    // 閻炲棜顔戞稉濠佺瑝娴兼碍澧界悰灞藉煂鏉╂瑩鍣烽敍灞芥礈娑撳搫鍑＄紒蹇斿厹閻╂牔绨￠幍鈧張澶婂讲閼崇晫娈慣hemeMode閸?  }

  /// 閺勫墽銇氭稉濠氼暯闁瀚ㄧ€电鐦藉?  void _showThemeSelectionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('闁瀚ㄦ稉濠氼暯'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('鐠虹喖娈㈢郴缁?),
              trailing: _config.themeMode == ThemeMode.system
                  ? const Icon(Icons.check)
                  : null,
              onTap: () {
                _handleSettingChange('themeMode', ThemeMode.system);
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('濞村懓澹?),
              trailing: _config.themeMode == ThemeMode.light
                  ? const Icon(Icons.check)
                  : null,
              onTap: () {
                _handleSettingChange('themeMode', ThemeMode.light);
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('濞ｈ精澹?),
              trailing: _config.themeMode == ThemeMode.dark
                  ? const Icon(Icons.check)
                  : null,
              onTap: () {
                _handleSettingChange('themeMode', ThemeMode.dark);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// 閺嬪嫬缂撴洿鏂版０鎴犲芳闁瀚ㄩ崳?  Widget _buildRefreshRateSelector() {
    return DropdownButtonFormField<int>(
      value: _config.refreshRate,
      decoration: const InputDecoration(
        labelText: '鏁版嵁鏇存柊妫版垹宸?,
        helperText: '鐎圭偞妞傞幀褑鍏樻暟鎹惃鍕煕閺備即鈧喎瀹?,
      ),
      items: _refreshRateOptions.map((option) {
        return DropdownMenuItem<int>(
          value: option,
          child: Text('$option缁?),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          _handleSettingChange('refreshRate', value);
          _showSnackBar('鏇存柊妫版垹宸煎鍙夋纯閺€?);
        }
      },
    );
  }

  /// 閸欘垳鏁ら惃鍕煕閺備即顣堕悳鍥偓澶愩€嶉敍鍫㈩潡閿?  final List<int> _refreshRateOptions = [1, 2, 3, 5, 10, 15];

  /// 閺嬪嫬缂撳鈧張楦垮殰閸氼垰濮╁鈧崗?  Widget _buildAutoStartToggle() {
    return SwitchListTile(
      title: const Text('瀵偓閺堥缚鍤滈崥顖氬З'),
      subtitle: const Text('Windows閸氼垰濮╅弮鎯板殰閸斻劏绻嶇悰宀€鈻兼惔?),
      value: _config.autoStart,
      onChanged: (value) {
        _handleSettingChange('autoStart', value);
      },
    );
  }

  /// 閺嬪嫬缂撻弰鍓с仛闁氨鐓″鈧崗?  Widget _buildShowNotificationsToggle() {
    return SwitchListTile(
      title: const Text('閺勫墽銇氶柅姘辩叀'),
      subtitle: const Text('閸忎浇顔忕粙瀣碍閺勫墽銇氱郴缁熼柅姘辩叀'),
      value: _config.showNotifications,
      onChanged: (value) {
        _handleSettingChange('showNotifications', value);
      },
    );
  }

  /// 閺嬪嫬缂撻張鈧亸蹇撳閸掔増澧惄妯虹磻閸?  Widget _buildMinimizeToTrayToggle() {
    return SwitchListTile(
      title: const Text('閺堚偓鐏忓繐瀵查崚鐗堝閻?),
      subtitle: const Text('鍏抽棴缁愭褰涢弮鑸垫付鐏忓繐瀵查崚鎵兇缂佺喐澧惄?),
      value: _config.minimizeToTray,
      onChanged: (value) {
        _handleSettingChange('minimizeToTray', value);
      },
    );
  }

  /// 閺嬪嫬缂撻弰鍓с仛绯荤粺閹垫娲忓鈧崗?  Widget _buildShowSystemTrayToggle() {
    return SwitchListTile(
      title: const Text('閺勫墽銇氱郴缁熼幍妯兼磸'),
      subtitle: const Text('閸︺劋鎹㈤崝鈩冪埉閺勫墽銇氱粙瀣碍閸ョ偓鐖?),
      value: _config.showSystemTray,
      onChanged: (value) {
        _handleSettingChange('showSystemTray', value);
      },
    );
  }

  /// 閺嬪嫬缂撴娴嬨儲娲块弬鏉跨磻閸?  Widget _buildCheckUpdatesToggle() {
    return SwitchListTile(
      title: const Text('閼奉亜濮╂娴嬨儲娲块弬?),
      subtitle: const Text('鐎规碍婀℃娴嬨儳鈻兼惔蹇旀纯閺?),
      value: _config.checkUpdates,
      onChanged: (value) {
        _handleSettingChange('checkUpdates', value);
      },
    );
  }

  /// 閺嬪嫬缂撶郴缁熸穱鈩冧紖閸楋紕澧?  Widget _buildSystemInfoCard() {
    return FutureBuilder<Map<String, String>>(
      future: SystemMonitorUtil.getSystemInfo(),
      builder: (context, snapshot) {
        // 姒涙顓婚弰鍓с仛閸旂姾娴囬悩鑸碘偓?        if (!snapshot.hasData) {
          return Card(
            elevation: 1,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Windows绯荤粺娣団剝浼?,
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  _buildSystemInfoRow('閹垮秳缍旂郴缁?', '閸旂姾娴囨稉?..'),
                  _buildSystemInfoRow('绯荤粺鐗堟湰:', '閸旂姾娴囨稉?..'),
                  _buildSystemInfoRow('婢跺嫮鎮婇崳?', '閸旂姾娴囨稉?..'),
                  _buildSystemInfoRow('閸愬懎鐡?', '閸旂姾娴囨稉?..'),
                ],
              ),
            ),
          );
        }

        final systemInfo = snapshot.data!;

        return Card(
          elevation: 1,
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('绯荤粺娣団剝浼?,
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                _buildSystemInfoRow('閹垮秳缍旂郴缁?', systemInfo['os'] ?? '閺堫亞鐓?),
                _buildSystemInfoRow('绯荤粺鐗堟湰:', systemInfo['version'] ?? '閺堫亞鐓?),
                _buildSystemInfoRow('婢跺嫮鎮婇崳?', systemInfo['processor'] ?? '閺堫亞鐓?),
                _buildSystemInfoRow('閸愬懎鐡?', systemInfo['memory'] ?? '閺堫亞鐓?),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        _openSystemInfo();
                      },
                      child: const Text('閹垫挸绱戠拠锔剧矎绯荤粺娣団剝浼?),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// 閺嬪嫬缂撶郴缁熸穱鈩冧紖鐞?  Widget _buildSystemInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  /// 閹垫挸绱戠郴缁熸穱鈩冧紖
  void _openSystemInfo() {
    try {
      // 閸︹晸indows娑撳﹥澧﹀鈧郴缁熸穱鈩冧紖
      if (!kIsWeb && io.Platform.isWindows) {
        io.Process.start('msinfo32.exe', []);
        log.LogManager.logInfo('瀹稿弶澧﹀鈧郴缁熸穱鈩冧紖闂堛垺婢?, 'SettingsScreen');
      } else {
        log.LogManager.logWarning('Web骞冲彴娑撳秵鏁幐浣界箥鐞涘瞼閮寸紒鐔蜂紣閸?, 'SettingsScreen');
        _showSnackBar('Web骞冲彴娑撳秵鏁幐浣诡劃閹垮秳缍?);
      }
    } catch (e) {
      log.LogManager.logError('閹垫挸绱戠郴缁熸穱鈩冧紖閿欒: $e', 'SettingsScreen');
      _showSnackBar('閺冪姵纭堕幍鎾崇磻绯荤粺娣団剝浼呴棃銏℃緲');
    }
  }





  /// 閺勫墽銇氶崗鍏呯艾鐎电鐦藉?  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AboutDialog(
        applicationName: 'SysMaster Pro',
        applicationVersion: '1.0.0',
        applicationIcon: const Icon(Icons.supervised_user_circle, size: 48),
        applicationLegalese: '婕?2025 SutChan. All rights reserved.',
        children: const [
          SizedBox(height: 12),
          Text('娑撴挷璐焀indows绯荤粺浼樺寲鐠佹崘顓搁惃鍕兇缂佺喓顓搁悶鍡椾紣閸?),
          Text('浣跨敤Flutter濡楀棙鐏﹀鈧崣?),
        ],
      ),
    );
  }
}
\n\n

