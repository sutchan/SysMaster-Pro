// æä»¶å? process_info.dart
//  1.0.10
// æ´æ°æ¥æ: 2025-12-14
// ä½è? Sut
// æè¿°: è¿ç¨ä¿¡æ¯æ¨¡åï¼ç¨äºå­å¨åä¼ éè¿ç¨ç¸å³ä¿¡æ?
// è¿ç¨ä¼åçº§æä¸?enum ProcessPriority {
  idle,
  belowNormal,
  normal,
  aboveNormal,
  high,
  realtime,
}

// è¿ç¨ç¶ææä¸?enum ProcessStatus {
  running,
  suspended,
  notResponding,
  terminated,
}

// è¿ç¨åºæ¬ä¿¡æ¯ç±?class ProcessInfo {
  // è¿ç¨ID
  final int pid;
  // è¿ç¨åç§°
  final String name;
  // è¿ç¨è·¯å¾
  final String path;
  // CPUä½¿ç¨çï¼ç¾åæ¯ï¼
  final double cpuUsage;
  // åå­ä½¿ç¨çï¼å­èï¼?  final int memoryUsage;
  // è¿ç¨ä¼åçº?  final ProcessPriority priority;
  // è¿ç¨ç¶æ?  final ProcessStatus status;
  // è¿ç¨å¯å¨æ¶é´
  final DateTime startTime;
  // è¿ç¨æå±ç¨æ·å
  final String username;
  // è¿ç¨æè¿°
  final String description;

  // æé å½æ?  const ProcessInfo({
    required this.pid,
    required this.name,
    required this.path,
    required this.cpuUsage,
    required this.memoryUsage,
    required this.priority,
    required this.status,
    required this.startTime,
    required this.username,
    required this.description,
  });

  // ä»JSONåå»ºProcessInfoå®ä¾
  factory ProcessInfo.fromJson(Map<String, dynamic> json) {
    return ProcessInfo(
      pid: json['pid'] as int,
      name: json['name'] as String,
      path: json['path'] as String,
      cpuUsage: json['cpuUsage'] as double,
      memoryUsage: json['memoryUsage'] as int,
      priority: ProcessPriority.values[json['priority'] as int],
      status: ProcessStatus.values[json['status'] as int],
      startTime: DateTime.parse(json['startTime'] as String),
      username: json['username'] as String,
      description: json['description'] as String,
    );
  }

  // è½¬æ¢ä¸ºJSON
  Map<String, dynamic> toJson() {
    return {
      'pid': pid,
      'name': name,
      'path': path,
      'cpuUsage': cpuUsage,
      'memoryUsage': memoryUsage,
      'priority': priority.index,
      'status': status.index,
      'startTime': startTime.toIso8601String(),
      'username': username,
      'description': description,
    };
  }
}

// è¿ç¨è¯¦ç»ä¿¡æ¯ç±?class ProcessDetail {
  // åºæ¬è¿ç¨ä¿¡æ¯
  final ProcessInfo basicInfo;
  // è¯¦ç»ä¿¡æ¯æ å°
  final Map<String, dynamic> detailedInfo;

  // æé å½æ?  const ProcessDetail({
    required this.basicInfo,
    required this.detailedInfo,
  });

  // ä»JSONåå»ºProcessDetailå®ä¾
  factory ProcessDetail.fromJson(Map<String, dynamic> json) {
    return ProcessDetail(
      basicInfo: ProcessInfo.fromJson(json['basicInfo'] as Map<String, dynamic>),
      detailedInfo: json['detailedInfo'] as Map<String, dynamic>,
    );
  }

  // è½¬æ¢ä¸ºJSON
  Map<String, dynamic> toJson() {
    return {
      'basicInfo': basicInfo.toJson(),
      'detailedInfo': detailedInfo,
    };
  }
}