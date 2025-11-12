import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/system_optimizer.dart';
import '../modules/log_manager.dart' as log;

/// 缁崵绮烘导妯哄閸ｂ墥rovider缁?class SystemOptimizerProvider extends ChangeNotifier {
  SystemOptimizerState _state = SystemOptimizerState();
  SystemOptimizerState get state => _state;

  /// 闁氨鐓￠幍鈧張澶屾磧閸氼剙娅掗敍鍫滃▏閻⑩€揾angeNotifier閻ㄥ埖otifyListeners閺傝纭堕敍?
  /// 閸掓繂顫愰崠鏍ㄦ殶閹?  Future<void> initialize() async {
    try {
      _updateState(isLoading: true);

      // 閼惧嘲褰囨妯款吇娴兼ê瀵叉い?      final defaultItems = _getDefaultOptimizationItems();

      // 濡剝瀚欓懢宄板絿閸氼垰濮╂い鐟版嫲閺堝秴濮熸暟鎹?      final startupApps = await _fetchStartupApps();
      final services = await _fetchServices();

      _updateState(
        optimizationItems: defaultItems,
        startupApps: startupApps,
        services: services,
        isLoading: false,
      );

      log.LogManager.logInfo('缁崵绮烘导妯哄閸ｃ劍鏆熼幑顔煎灥婵瀵茬€瑰本鍨?, 'SystemOptimizerProvider');
    } catch (e) {
      _updateState(
        error: '閸掓繂顫愰崠鏍с亼鐠? $e',
        isLoading: false,
      );
      log.LogManager.logError('閸掓繂顫愰崠鏍兇缂佺喍绱崠鏍ф珤鏁版嵁闁挎瑨顕? $e', 'SystemOptimizerProvider');
      rethrow;
    }
  }

  /// 閼惧嘲褰囨妯款吇娴兼ê瀵叉い?  List<OptimizationItem> _getDefaultOptimizationItems() {
    return [
      OptimizationItem(
        title: '娓呯悊缁崵绮烘稉瀛樻鏂囦欢',
        description: '娓呯悊娑撳瓨妞傛枃浠堕妴浣虹处鐎涙ê鎷伴弮銉ョ箶鏂囦欢',
        isSelected: true,
        icon: Icons.delete_outline,
      ),
      OptimizationItem(
        title: '娴兼ê瀵查崥顖氬З妞?,
        description: '缁備胶鏁ゆ稉宥夋付鐟曚胶娈戦崥顖氬З缁嬪绨?,
        isSelected: true,
        icon: Icons.launch_outlined,
      ),
      OptimizationItem(
        title: '娴兼ê瀵茬化鑽ょ埠閺堝秴濮?,
        description: '缁備胶鏁ら幋鏍ф鏉╃喍绗夎箛鍛邦洣閻ㄥ嫮閮寸紒鐔告箛閸?,
        isSelected: false,
        icon: Icons.settings_system_daydream,
      ),
      OptimizationItem(
        title: '闁插﹥鏂侀崘鍛摠',
        description: '娓呯悊閸愬懎鐡ㄩ崪宀勩€夐棃銏℃瀮娴?,
        isSelected: true,
        icon: Icons.memory,
      ),
      OptimizationItem(
        title: '娴兼ê瀵茬純鎴犵捕璁剧疆',
        description: '娴兼ê瀵睺CP/IP璁剧疆閸滃瓕NS缂傛挸鐡?,
        isSelected: false,
        icon: Icons.wifi,
      ),
    ];
  }

  /// 濡剝瀚欓懢宄板絿閸氼垰濮╂い瑙勬殶閹?  Future<List<StartupApp>> _fetchStartupApps() async {
    // 濡剝瀚欑純鎴犵捕瀵ゆ儼绻?    await Future.delayed(const Duration(milliseconds: 500));

    return [
      StartupApp(
        id: '1',
        name: 'SysMaster-Pro',
        path: 'C:\\Program Files\\SysMaster\\SysMaster-Pro.exe',
        isEnabled: true,
        impactScore: 3,
      ),
      StartupApp(
        id: '2',
        name: 'Chrome',
        path: 'C:\\Program Files\\Google\\Chrome\\chrome.exe',
        isEnabled: true,
        impactScore: 5,
      ),
      StartupApp(
        id: '3',
        name: 'Discord',
        path: 'C:\\Program Files\\Discord\\Discord.exe',
        isEnabled: true,
        impactScore: 4,
      ),
      StartupApp(
        id: '4',
        name: 'Steam',
        path: 'C:\\Program Files\\Steam\\Steam.exe',
        isEnabled: false,
        impactScore: 6,
      ),
      StartupApp(
        id: '5',
        name: 'Microsoft Office',
        path: 'C:\\Program Files\\Microsoft Office\\Office16\\OUTLOOK.EXE',
        isEnabled: true,
        impactScore: 4,
      ),
    ];
  }

  /// 濡剝瀚欓懢宄板絿缁崵绮洪張宥呭鏁版嵁
  Future<List<SystemService>> _fetchServices() async {
    // 濡剝瀚欑純鎴犵捕瀵ゆ儼绻?    await Future.delayed(const Duration(milliseconds: 500));

    return [
      SystemService(
        id: '1',
        name: 'Windows Update',
        description: 'Windows閺囧瓨鏌婇張宥呭',
        status: ServiceStatus.running,
        startupType: ServiceStartupType.automatic,
        isOptimized: false,
        canBeDisabled: true,
      ),
      SystemService(
        id: '2',
        name: 'Print Spooler',
        description: '閹垫挸宓冮張鍝勬倵閸欐澘顦╅悶鍡樻箛閸?,
        status: ServiceStatus.stopped,
        startupType: ServiceStartupType.automatic,
        isOptimized: true,
        canBeDisabled: true,
      ),
      SystemService(
        id: '3',
        name: 'Windows Search',
        description: 'Windows閹兼粎鍌ㄩ張宥呭',
        status: ServiceStatus.running,
        startupType: ServiceStartupType.automatic,
        isOptimized: false,
        canBeDisabled: true,
      ),
      SystemService(
        id: '4',
        name: 'Firewall',
        description: 'Windows闂冭尙浼€婢ф瑦婀囬崝?,
        status: ServiceStatus.running,
        startupType: ServiceStartupType.automatic,
        isOptimized: false,
        canBeDisabled: false,
      ),
      SystemService(
        id: '5',
        name: 'Background Intelligent Transfer Service',
        description: '閸氬骸褰撮弲楦垮厴娴肩姾绶張宥呭',
        status: ServiceStatus.running,
        startupType: ServiceStartupType.automatic,
        isOptimized: true,
        canBeDisabled: true,
      ),
    ];
  }

  /// 閺囧瓨鏌婃导妯哄妞ゅ綊鈧瀚ㄩ悩鑸碘偓?  void updateOptimizationItemSelection(String title, bool isSelected) {
    final updatedItems = _state.optimizationItems.map((item) {
      if (item.title == title) {
        return item.copyWith(isSelected: isSelected);
      }
      return item;
    }).toList();

    _updateState(optimizationItems: updatedItems);
  }

  /// 閺囧瓨鏌婇崥顖氬З妞ゅ湱濮搁幀?  void updateStartupAppStatus(String id, bool isEnabled) {
    final updatedApps = _state.startupApps.map((app) {
      if (app.id == id) {
        return app.copyWith(isEnabled: isEnabled);
      }
      return app;
    }).toList();

    _updateState(startupApps: updatedApps);
  }

  /// 閺囧瓨鏌婇張宥呭閸氼垰濮╃猾璇茬€?  void updateServiceStartupType(String id, ServiceStartupType startupType) {
    final updatedServices = _state.services.map((service) {
      if (service.id == id) {
        return service.copyWith(
          startupType: startupType,
          isOptimized: true,
        );
      }
      return service;
    }).toList();

    _updateState(services: updatedServices);
  }

  /// 鎼存梻鏁ゆ导妯哄
  Future<void> applyOptimizations() async {
    try {
      _updateState(isApplying: true, cleanProgress: 0);

      // 閼惧嘲褰囬柅澶夎厬閻ㄥ嫪绱崠鏍€?      final selectedItems =
          _state.optimizationItems.where((item) => item.isSelected).toList();

      // 濡剝瀚欓幍褑顢戝В蹇庨嚋娴兼ê瀵叉い?      for (int i = 0; i < selectedItems.length; i++) {
        final item = selectedItems[i];
        _updateState(currentOptimizationStep: item.title);

        // 濡剝瀚欐导妯哄杩涘害
        for (int progress = 0; progress <= 100; progress += 20) {
          final overallProgress =
              ((i * 100 + progress) / selectedItems.length).round();
          _updateState(cleanProgress: overallProgress);
          await Future.delayed(const Duration(milliseconds: 200));
        }

        log.LogManager.logInfo(
            '瀹告彃鐣幋鎰喘閸? ${item.title}', 'SystemOptimizerProvider');
      }

      // 娣囨繂鐡ㄦ导妯哄闁板秶鐤?      await _saveOptimizationSettings();

      _updateState(
        isApplying: false,
        cleanProgress: 100,
        lastOptimizationTime: DateTime.now(),
      );

      log.LogManager.logInfo('閹碘偓閺堝绱崠鏍у嚒鐎瑰本鍨?, 'SystemOptimizerProvider');
    } catch (e) {
      _updateState(
        isApplying: false,
        error: '鎼存梻鏁ゆ导妯哄閿欒: $e',
      );
      log.LogManager.logError('鎼存梻鏁ゆ导妯哄閺冭泛褰傞悽鐔兼晩鐠? $e', 'SystemOptimizerProvider');
    }
  }

  /// 娣囨繂鐡ㄦ导妯哄闁板秶鐤嗛崚鐗堟拱閸︽澘鐡ㄩ崒?  Future<void> _saveOptimizationSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // 娣囨繂鐡ㄦ导妯哄妞ゅ綊鈧瀚ㄩ悩鑸碘偓?      final selectedItemsJson = _state.optimizationItems
          .map((item) => {'title': item.title, 'isSelected': item.isSelected})
          .toList();
      await prefs.setString(
          'optimization_items',
          // 鏉╂瑩鍣锋惔鏃囶嚉浣跨敤jsonEncode閿涘奔绲炬稉杞扮啊缁犫偓閸栨牗鍨滄禒顑垮▏閻劌鐡х粭锔胯
          selectedItemsJson.toString());

      // 娣囨繂鐡ㄩ崥顖氬З妞ゅ湱濮搁幀?      final startupAppsJson = _state.startupApps
          .map((app) => {'id': app.id, 'isEnabled': app.isEnabled})
          .toList();
      await prefs.setString('startup_apps', startupAppsJson.toString());

      // 娣囨繂鐡ㄩ張宥呭閻樿埖鈧?      final servicesJson = _state.services
          .where((service) => service.isOptimized)
          .map((service) => {
                'id': service.id,
                'startupType': service.startupType.index,
              })
          .toList();
      await prefs.setString('optimized_services', servicesJson.toString());

      // 娣囨繂鐡ㄩ張鈧崥搴濈喘閸栨牗妞傞梻?      await prefs.setInt(
          'last_optimization_time', DateTime.now().millisecondsSinceEpoch);
    } catch (e) {
      log.LogManager.logError('娣囨繂鐡ㄦ导妯哄闁板秶鐤嗛敊璇? $e', 'SystemOptimizerProvider');
      throw e;
    }
  }

  /// 閸旂姾娴囨导妯哄闁板秶鐤?  Future<void> loadOptimizationSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // 閸旂姾娴囬張鈧崥搴濈喘閸栨牗妞傞梻?      final lastOptimizationTimeMillis = prefs.getInt('last_optimization_time');
      if (lastOptimizationTimeMillis != null) {
        _updateState(
            lastOptimizationTime: DateTime.fromMillisecondsSinceEpoch(
                lastOptimizationTimeMillis));
      }

      // 鏉╂瑩鍣烽崣顖欎簰濞ｈ濮為崝鐘烘祰閸忔湹绮导妯哄闁板秶鐤嗛惃鍕偓鏄忕帆
    } catch (e) {
      log.LogManager.logError('閸旂姾娴囨导妯哄闁板秶鐤嗛敊璇? $e', 'SystemOptimizerProvider');
    }
  }

  /// 闁插秶鐤嗘导妯哄妞?  void resetOptimizationItems() {
    final defaultItems = _getDefaultOptimizationItems();
    _updateState(optimizationItems: defaultItems);
  }

  /// 閹俱倝鏀㈤張宥呭娴兼ê瀵?  void undoServiceOptimizations() {
    final updatedServices = _state.services.map((service) {
      if (service.isOptimized && service.canBeDisabled) {
        return service.copyWith(
          startupType: ServiceStartupType.automatic,
          isOptimized: false,
        );
      }
      return service;
    }).toList();

    _updateState(services: updatedServices);
  }

  /// 閹俱倝鏀㈤崥顖氬З妞ら€涚喘閸?  void undoStartupOptimizations() {
    final updatedApps = _state.startupApps.map((app) {
      if (!app.isEnabled) {
        return app.copyWith(isEnabled: true);
      }
      return app;
    }).toList();

    _updateState(startupApps: updatedApps);
  }

  /// 閼惧嘲褰囬崥顖氬З妞ら€涚喘閸栨牕缂撶拋?  List<OptimizationSuggestion> getStartupOptimizationSuggestions() {
    final suggestions = <OptimizationSuggestion>[];

    // 閺屻儲澹樻妯哄閸濆秳绗栧惎鐢ㄩ惃鍕儙閸斻劑銆?    final highImpactApps = _state.startupApps
        .where((app) => app.isEnabled && app.impactScore >= 4)
        .toList();

    if (highImpactApps.isNotEmpty) {
      suggestions.add(OptimizationSuggestion(
        title: '缁備胶鏁ゆ妯哄閸濆秴鎯庨崝銊┿€?,
        description: '閸欐垹骞?{highImpactApps.length}娑擃亪鐝ぐ鍗炴惙閸氼垰濮╂い鐧哥礉瀵ら缚顔呯粋浣烘暏娴犮儲褰佹妯烘儙閸斻劑鈧喎瀹?,
        severity: OptimizationSeverity.high,
        affectedItems: highImpactApps.map((app) => app.name).toList(),
      ));
    }

    return suggestions;
  }

  /// 閼惧嘲褰囬張宥呭娴兼ê瀵插楦款唴
  List<OptimizationSuggestion> getServiceOptimizationSuggestions() {
    final suggestions = <OptimizationSuggestion>[];

    // 閺屻儲澹橀崣顖滎洣閻劋绲鹃懛顏勫З閸氼垰濮╅惃鍕箛閸?    final optimizableServices = _state.services
        .where((service) =>
            service.canBeDisabled &&
            service.startupType == ServiceStartupType.automatic &&
            !service.isOptimized)
        .toList();

    if (optimizableServices.isNotEmpty) {
      suggestions.add(OptimizationSuggestion(
        title: '娴兼ê瀵茬化鑽ょ埠閺堝秴濮?,
        description: '閸欐垹骞?{optimizableServices.length}娑擃亜褰叉导妯哄閻ㄥ嫮閮寸紒鐔告箛閸斺槄绱濆楦款唴鐠嬪啯鏆ｉ崥顖氬З缁鐎?,
        severity: OptimizationSeverity.medium,
        affectedItems:
            optimizableServices.map((service) => service.name).toList(),
      ));
    }

    return suggestions;
  }

  /// 鐠侊紕鐣婚弫缈犵秼娴兼ê瀵查崚鍡樻殶
  int calculateOptimizationScore() {
    // 閸╄櫣顢呴崚鍡樻殶
    int score = 100;

    // 閸氼垰濮╂い纭呯槑閸掑棴绱欏В蹇庨嚋妤傛ê濂栭崫宥呮儙閻劑銆嶉幍?0閸掑棴绱?    final highImpactEnabledApps = _state.startupApps
        .where((app) => app.isEnabled && app.impactScore >= 4)
        .length;
    score -= highImpactEnabledApps * 10;

    // 閺堝秴濮熺拠鍕瀻閿涘牊鐦℃稉顏勫讲娴兼ê瀵叉担鍡樻弓娴兼ê瀵查惃鍕箛閸斺剝澧?閸掑棴绱?    final unoptimizedServices = _state.services
        .where((service) =>
            service.canBeDisabled &&
            service.startupType == ServiceStartupType.automatic &&
            !service.isOptimized)
        .length;
    score -= unoptimizedServices * 5;

    // 绾喕绻氶崚鍡樻殶閸?-100娑斿妫?    return score.clamp(0, 100);
  }

  /// 鐢熸垚娴兼ê瀵查幎銉ユ啞
  OptimizationReport generateOptimizationReport() {
    final startupSuggestions = getStartupOptimizationSuggestions();
    final serviceSuggestions = getServiceOptimizationSuggestions();
    final allSuggestions = [...startupSuggestions, ...serviceSuggestions];

    return OptimizationReport(
      timestamp: DateTime.now(),
      optimizationScore: calculateOptimizationScore(),
      suggestions: allSuggestions,
      optimizedItems: allSuggestions.length,
      potentialPerformanceGain: allSuggestions.length * 5, // 濡剝瀚欓幀褑鍏橀幓鎰磳閻ф儳鍨庡В?    );
  }

  /// 濞撳懘娅庢导妯哄闁挎瑨顕ら悩鑸碘偓?  void clearError() {
    _updateState(error: null);
  }

  /// 閺囧瓨鏌婇悩鑸碘偓?  void _updateState({
    List<OptimizationItem>? optimizationItems,
    List<StartupApp>? startupApps,
    List<SystemService>? services,
    bool? isLoading,
    bool? isApplying,
    String? currentOptimizationStep,
    int? cleanProgress,
    String? error,
    DateTime? lastOptimizationTime,
  }) {
    _state = _state.copyWith(
      optimizationItems: optimizationItems,
      startupApps: startupApps,
      services: services,
      isLoading: isLoading,
      isApplying: isApplying,
      currentOptimizationStep: currentOptimizationStep,
      cleanProgress: cleanProgress,
      error: error,
      lastOptimizationTime: lastOptimizationTime,
    );
    notifyListeners();
  }
}

