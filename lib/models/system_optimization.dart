// 鏂囦欢鍚? system_optimization.dart
// 鐗堟湰: 1.0.8
// 鏇存柊鏃ユ湡: 2025-12-14
// 浣滆€? Sut
// 鎻忚堪: 绯荤粺浼樺寲鐩稿叧鏁版嵁妯″瀷

// 瑙嗚鏁堟灉绾у埆鏋氫妇
enum VisualEffectsLevel {
  // 瀹屾暣瑙嗚鏁堟灉
  full,
  // 鍩烘湰瑙嗚鏁堟灉
  basic,
  // 鏈€灏忚瑙夋晥鏋?
  minimal,
  // 鍏抽棴瑙嗚鏁堟灉
  off,
}

// 瑙嗚鏁堟灉璁剧疆妯″瀷
class VisualEffectsSettings {
  // 鏄惁鍚敤瑙嗚鏁堟灉
  final bool enabled;
  // 瑙嗚鏁堟灉绾у埆
  final VisualEffectsLevel level;
  // 鏄惁鍚敤绐楀彛鍔ㄧ敾
  final bool windowAnimations;
  // 鏄惁鍚敤妗岄潰缁勫悎
  final bool desktopComposition;
  // 鏄惁鍚敤浠诲姟鏍忓姩鐢?
  final bool taskbarAnimations;
  // 鏄惁鍚敤骞虫粦婊氬姩
  final bool smoothScrolling;

  VisualEffectsSettings({
    required this.enabled,
    required this.level,
    required this.windowAnimations,
    required this.desktopComposition,
    required this.taskbarAnimations,
    required this.smoothScrolling,
  });

  // 浠嶫SON鍒涘缓VisualEffectsSettings瀹炰緥
  factory VisualEffectsSettings.fromJson(Map<String, dynamic> json) {
    return VisualEffectsSettings(
      enabled: json['enabled'] as bool,
      level: VisualEffectsLevel.values.byName(json['level'] as String),
      windowAnimations: json['windowAnimations'] as bool,
      desktopComposition: json['desktopComposition'] as bool,
      taskbarAnimations: json['taskbarAnimations'] as bool,
      smoothScrolling: json['smoothScrolling'] as bool,
    );
  }

  // 杞崲涓篔SON鏍煎紡
  Map<String, dynamic> toJson() {
    return {
      'enabled': enabled,
      'level': level.name,
      'windowAnimations': windowAnimations,
      'desktopComposition': desktopComposition,
      'taskbarAnimations': taskbarAnimations,
      'smoothScrolling': smoothScrolling,
    };
  }
}

// 鐢垫簮璁″垝妯″瀷
class PowerPlan {
  // 鐢垫簮璁″垝ID
  final String id;
  // 鐢垫簮璁″垝鍚嶇О
  final String name;
  // 鐢垫簮璁″垝鎻忚堪
  final String description;

  PowerPlan({
    required this.id,
    required this.name,
    required this.description,
  });

  // 浠嶫SON鍒涘缓PowerPlan瀹炰緥
  factory PowerPlan.fromJson(Map<String, dynamic> json) {
    return PowerPlan(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
    );
  }

  // 杞崲涓篔SON鏍煎紡
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
    };
  }
}

// 鐢垫簮璁剧疆妯″瀷
class PowerSettings {
  // 褰撳墠鐢垫簮璁″垝ID
  final String currentPlan;
  // 鍙敤鐢垫簮璁″垝鍒楄〃
  final List<PowerPlan> plans;

  PowerSettings({
    required this.currentPlan,
    required this.plans,
  });

  // 浠嶫SON鍒涘缓PowerSettings瀹炰緥
  factory PowerSettings.fromJson(Map<String, dynamic> json) {
    return PowerSettings(
      currentPlan: json['currentPlan'] as String,
      plans: (json['plans'] as List)
          .map((plan) => PowerPlan.fromJson(plan as Map<String, dynamic>))
          .toList(),
    );
  }

  // 杞崲涓篔SON鏍煎紡
  Map<String, dynamic> toJson() {
    return {
      'currentPlan': currentPlan,
      'plans': plans.map((plan) => plan.toJson()).toList(),
    };
  }
}

// 鍚姩搴旂敤妯″瀷
class StartupApp {
  // 搴旂敤ID
  final String id;
  // 搴旂敤鍚嶇О
  final String name;
  // 搴旂敤璺緞
  final String path;
  // 鏄惁鍚敤
  final bool enabled;
  // 鍚姩寤惰繜锛堢锛?
  final int delay;

  StartupApp({
    required this.id,
    required this.name,
    required this.path,
    required this.enabled,
    required this.delay,
  });

  // 浠嶫SON鍒涘缓StartupApp瀹炰緥
  factory StartupApp.fromJson(Map<String, dynamic> json) {
    return StartupApp(
      id: json['id'] as String,
      name: json['name'] as String,
      path: json['path'] as String,
      enabled: json['enabled'] as bool,
      delay: json['delay'] as int,
    );
  }

  // 杞崲涓篔SON鏍煎紡
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'path': path,
      'enabled': enabled,
      'delay': delay,
    };
  }
}

// 绯荤粺淇濇姢璁剧疆妯″瀷
class SystemProtectionSettings {
  // 鏄惁鍚敤绯荤粺淇濇姢
  final bool enabled;
  // 纾佺洏绌洪棿浣跨敤鐧惧垎姣?
  final int diskSpaceUsage;
  // 杩樺師鐐瑰垪琛?
  final List<Map<String, dynamic>> restorePoints;

  SystemProtectionSettings({
    required this.enabled,
    required this.diskSpaceUsage,
    required this.restorePoints,
  });

  // 浠嶫SON鍒涘缓SystemProtectionSettings瀹炰緥
  factory SystemProtectionSettings.fromJson(Map<String, dynamic> json) {
    return SystemProtectionSettings(
      enabled: json['enabled'] as bool,
      diskSpaceUsage: json['diskSpaceUsage'] as int,
      restorePoints:
          List<Map<String, dynamic>>.from(json['restorePoints'] as List),
    );
  }

  // 杞崲涓篔SON鏍煎紡
  Map<String, dynamic> toJson() {
    return {
      'enabled': enabled,
      'diskSpaceUsage': diskSpaceUsage,
      'restorePoints': restorePoints,
    };
  }
}

// 绯荤粺璁剧疆妯″瀷
class SystemSettings {
  // 瑙嗚鏁堟灉璁剧疆
  final VisualEffectsSettings visualEffects;
  // 鐢垫簮璁剧疆
  final PowerSettings powerSettings;
  // 鍚姩搴旂敤鍒楄〃
  final List<StartupApp> startupApps;
  // 璁″垝浠诲姟鍒楄〃
  final List<Map<String, dynamic>> scheduledTasks;
  // 绯荤粺淇濇姢璁剧疆
  final SystemProtectionSettings systemProtection;

  SystemSettings({
    required this.visualEffects,
    required this.powerSettings,
    required this.startupApps,
    required this.scheduledTasks,
    required this.systemProtection,
  });

  // 浠嶫SON鍒涘缓SystemSettings瀹炰緥
  factory SystemSettings.fromJson(Map<String, dynamic> json) {
    return SystemSettings(
      visualEffects: VisualEffectsSettings.fromJson(
          json['visualEffects'] as Map<String, dynamic>),
      powerSettings:
          PowerSettings.fromJson(json['powerSettings'] as Map<String, dynamic>),
      startupApps: (json['startupApps'] as List)
          .map((app) => StartupApp.fromJson(app as Map<String, dynamic>))
          .toList(),
      scheduledTasks:
          List<Map<String, dynamic>>.from(json['scheduledTasks'] as List),
      systemProtection: SystemProtectionSettings.fromJson(
          json['systemProtection'] as Map<String, dynamic>),
    );
  }

  // 杞崲涓篔SON鏍煎紡
  Map<String, dynamic> toJson() {
    return {
      'visualEffects': visualEffects.toJson(),
      'powerSettings': powerSettings.toJson(),
      'startupApps': startupApps.map((app) => app.toJson()).toList(),
      'scheduledTasks': scheduledTasks,
      'systemProtection': systemProtection.toJson(),
    };
  }
}

// 浼樺寲寤鸿妯″瀷
class OptimizationSuggestion {
  // 寤鸿ID
  final String id;
  // 寤鸿鏍囬
  final String title;
  // 寤鸿鎻忚堪
  final String description;
  // 褰卞搷绾у埆(1-5)
  final int impactLevel;
  // 鏄惁宸插簲鐢?
  final bool isApplied;
  // 寤鸿鍒嗙被
  final String category;

  OptimizationSuggestion({
    required this.id,
    required this.title,
    required this.description,
    required this.impactLevel,
    required this.isApplied,
    required this.category,
  });

  // 浠嶫SON鍒涘缓OptimizationSuggestion瀹炰緥
  factory OptimizationSuggestion.fromJson(Map<String, dynamic> json) {
    return OptimizationSuggestion(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      impactLevel: json['impactLevel'] as int,
      isApplied: json['isApplied'] as bool,
      category: json['category'] as String,
    );
  }

  // 杞崲涓篔SON鏍煎紡
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'impactLevel': impactLevel,
      'isApplied': isApplied,
      'category': category,
    };
  }
}

// 浼樺寲缁撴灉妯″瀷
class OptimizationResult {
  // 鏄惁鎴愬姛
  final bool success;
  // 缁撴灉娑堟伅
  final String message;
  // 浼樺寲椤圭洰鏁伴噺
  final int optimizedCount;
  // 浼樺寲鍓嶅垎鏁?
  final int beforeScore;
  // 浼樺寲鍚庡垎鏁?
  final int afterScore;
  // 浼樺寲鏃堕棿
  final DateTime timestamp;

  OptimizationResult({
    required this.success,
    required this.message,
    required this.optimizedCount,
    required this.beforeScore,
    required this.afterScore,
    required this.timestamp,
  });

  // 浠嶫SON鍒涘缓OptimizationResult瀹炰緥
  factory OptimizationResult.fromJson(Map<String, dynamic> json) {
    return OptimizationResult(
      success: json['success'] as bool,
      message: json['message'] as String,
      optimizedCount: json['optimizedCount'] as int,
      beforeScore: json['beforeScore'] as int,
      afterScore: json['afterScore'] as int,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  // 杞崲涓篔SON鏍煎紡
  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'optimizedCount': optimizedCount,
      'beforeScore': beforeScore,
      'afterScore': afterScore,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}

// 鏈嶅姟鐘舵€佹灇涓?
enum ServiceStatus {
  // 杩愯涓?
  running,
  // 宸插仠姝?
  stopped,
  // 宸叉殏鍋?
  paused,
  // 姝ｅ湪鍚姩
  starting,
  // 姝ｅ湪鍋滄
  stopping,
}

// 鏈嶅姟鍚姩绫诲瀷鏋氫妇
enum ServiceStartupType {
  // 鑷姩
  automatic,
  // 鎵嬪姩
  manual,
  // 绂佺敤
  disabled,
  // 寤惰繜鑷姩
  delayedAutomatic,
}

// 鏈嶅姟椤规ā鍨?
class ServiceItem {
  // 鏈嶅姟ID
  final String id;
  // 鏈嶅姟鍚嶇О
  final String name;
  // 鏈嶅姟鏄剧ず鍚嶇О
  final String displayName;
  // 鏈嶅姟鎻忚堪
  final String description;
  // 鏈嶅姟鐘舵€?
  final ServiceStatus status;
  // 鏈嶅姟鍚姩绫诲瀷
  final ServiceStartupType startupType;
  // 鏈嶅姟璇勫垎
  final int score;
  // 鏈嶅姟璺緞
  final String path;
  // 杩涚▼ID
  final int? processId;

  ServiceItem({
    required this.id,
    required this.name,
    required this.displayName,
    required this.description,
    required this.status,
    required this.startupType,
    required this.score,
    required this.path,
    this.processId,
  });

  // 浠嶫SON鍒涘缓ServiceItem瀹炰緥
  factory ServiceItem.fromJson(Map<String, dynamic> json) {
    return ServiceItem(
      id: json['id'] as String,
      name: json['name'] as String,
      displayName: json['displayName'] as String,
      description: json['description'] as String,
      status: ServiceStatus.values.byName(json['status'] as String),
      startupType:
          ServiceStartupType.values.byName(json['startupType'] as String),
      score: json['score'] as int,
      path: json['path'] as String,
      processId: json['processId'] as int?,
    );
  }

  // 杞崲涓篔SON鏍煎紡
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'displayName': displayName,
      'description': description,
      'status': status.name,
      'startupType': startupType.name,
      'score': score,
      'path': path,
      'processId': processId,
    };
  }
}

// 缃戠粶閫傞厤鍣ㄦā鍨?
class NetworkAdapter {
  // 閫傞厤鍣ㄥ悕绉?
  final String name;
  // 閫傞厤鍣ㄦ弿杩?
  final String description;
  // 鏄惁鍚敤
  final bool isEnabled;
  // IP鍦板潃鍒楄〃
  final List<String> ipAddresses;
  // MAC鍦板潃
  final String macAddress;
  // 杩炴帴閫熷害锛圡bps锛?
  final int speed;

  NetworkAdapter({
    required this.name,
    required this.description,
    required this.isEnabled,
    required this.ipAddresses,
    required this.macAddress,
    required this.speed,
  });

  // 浠嶫SON鍒涘缓NetworkAdapter瀹炰緥
  factory NetworkAdapter.fromJson(Map<String, dynamic> json) {
    return NetworkAdapter(
      name: json['name'] as String,
      description: json['description'] as String,
      isEnabled: json['isEnabled'] as bool,
      ipAddresses: List<String>.from(json['ipAddresses'] as List),
      macAddress: json['macAddress'] as String,
      speed: json['speed'] as int,
    );
  }

  // 杞崲涓篔SON鏍煎紡
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'isEnabled': isEnabled,
      'ipAddresses': ipAddresses,
      'macAddress': macAddress,
      'speed': speed,
    };
  }
}

// 缃戠粶淇℃伅妯″瀷
class NetworkInfo {
  // 鏄惁宸茶繛鎺?
  final bool isConnected;
  // 缃戠粶绫诲瀷
  final String networkType;
  // 涓嬭浇閫熷害锛圡bps锛?
  final double downloadSpeed;
  // 涓婁紶閫熷害锛圡bps锛?
  final double uploadSpeed;
  // 寤惰繜锛坢s锛?
  final int latency;
  // 缃戠粶璇勫垎
  final int score;
  // 缃戠粶閫傞厤鍣ㄥ垪琛?
  final List<NetworkAdapter> adapters;

  NetworkInfo({
    required this.isConnected,
    required this.networkType,
    required this.downloadSpeed,
    required this.uploadSpeed,
    required this.latency,
    required this.score,
    required this.adapters,
  });

  // 浠嶫SON鍒涘缓NetworkInfo瀹炰緥
  factory NetworkInfo.fromJson(Map<String, dynamic> json) {
    return NetworkInfo(
      isConnected: json['isConnected'] as bool,
      networkType: json['networkType'] as String,
      downloadSpeed: json['downloadSpeed'] as double,
      uploadSpeed: json['uploadSpeed'] as double,
      latency: json['latency'] as int,
      score: json['score'] as int,
      adapters: (json['adapters'] as List)
          .map((adapter) =>
              NetworkAdapter.fromJson(adapter as Map<String, dynamic>))
          .toList(),
    );
  }

  // 杞崲涓篔SON鏍煎紡
  Map<String, dynamic> toJson() {
    return {
      'isConnected': isConnected,
      'networkType': networkType,
      'downloadSpeed': downloadSpeed,
      'uploadSpeed': uploadSpeed,
      'latency': latency,
      'score': score,
      'adapters': adapters.map((adapter) => adapter.toJson()).toList(),
    };
  }
}

// 璁剧疆鍒嗙被鏋氫妇
enum SettingCategory {
  // 瑙嗚鏁堟灉璁剧疆
  visualEffects,
  // 鐢垫簮璁剧疆
  powerSettings,
  // 鍚姩搴旂敤璁剧疆
  startupApps,
  // 璁″垝浠诲姟璁剧疆
  scheduledTasks,
  // 绯荤粺淇濇姢璁剧疆
  systemProtection,
}

// 浼樺寲澶囦唤妯″瀷
class OptimizationBackup {
  // 澶囦唤ID
  final String id;
  // 澶囦唤鏃堕棿
  final DateTime timestamp;
  // 澶囦唤鏁版嵁
  final Map<String, dynamic> backupData;

  OptimizationBackup({
    required this.id,
    required this.timestamp,
    required this.backupData,
  });

  // 浠嶫SON鍒涘缓OptimizationBackup瀹炰緥
  factory OptimizationBackup.fromJson(Map<String, dynamic> json) {
    return OptimizationBackup(
      id: json['id'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      backupData: json['backupData'] as Map<String, dynamic>,
    );
  }

  // 杞崲涓篔SON鏍煎紡
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'backupData': backupData,
    };
  }
}

