// 鏂囦欢鍚? process_info.dart
// 鐗堟湰: 1.0.11
// 鏇存柊鏃ユ湡: 2025-12-23
// 浣滆€? Sut
// 鎻忚堪: 杩涚▼淇℃伅鐩稿叧鏁版嵁绫诲瀷

// 杩涚▼浼樺厛绾ф灇涓?
enum ProcessPriority {
  idle,
  belowNormal,
  normal,
  aboveNormal,
  high,
  realTime,
}

// 杩涚▼鐘舵€佹灇涓?
enum ProcessStatus {
  running,
  suspended,
  notResponding,
  terminated,
}

// 杩涚▼鍩烘湰淇℃伅绫?
class ProcessInfo {
  // 杩涚▼ID
  final int pid;
  // 杩涚▼鍚嶇О
  final String name;
  // 杩涚▼璺緞
  final String path;
  // CPU浣跨敤鐜?
  final double cpuUsage;
  // 鍐呭瓨浣跨敤鐜?
  final int memoryUsage;
  // 杩涚▼浼樺厛绾?
  final ProcessPriority priority;
  // 杩涚▼鐘舵€?
  final ProcessStatus status;
  // 鍚姩鏃堕棿
  final DateTime startTime;
  // 鐢ㄦ埛鍚?
  final String username;
  // 杩涚▼鎻忚堪
  final String description;

  // 鏋勯€犲嚱鏁?
  const ProcessInfo({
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

  // 浠嶫SON鍒涘缓ProcessInfo瀹炰緥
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

  // 杞崲涓篔SON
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

// 杩涚▼璇︾粏淇℃伅绫?
class ProcessDetail {
  // 鍩烘湰淇℃伅
  final ProcessInfo basicInfo;
  // 璇︾粏淇℃伅
  final Map<String, dynamic> detailedInfo;

  // 鏋勯€犲嚱鏁?
  const ProcessDetail({
    required this.basicInfo,
    required this.detailedInfo,
  });

  // 浠嶫SON鍒涘缓ProcessDetail瀹炰緥
  factory ProcessDetail.fromJson(Map<String, dynamic> json) {
    return ProcessDetail(
      basicInfo:
          ProcessInfo.fromJson(json['basicInfo'] as Map<String, dynamic>),
      detailedInfo: json['detailedInfo'] as Map<String, dynamic>,
    );
  }

  // 杞崲涓篔SON
  Map<String, dynamic> toJson() {
    return {
      'basicInfo': basicInfo.toJson(),
      'detailedInfo': detailedInfo,
    };
  }
}

// 杩涚▼璧勬簮缁熻绫?
class ProcessResourceStats {
  // 鎬昏繘绋嬫暟
  final int totalProcesses;
  // 杩愯涓繘绋嬫暟
  final int runningProcesses;
  // 鎬籆PU浣跨敤鐜?
  final double totalCpuUsage;
  // 鎬诲唴瀛樹娇鐢ㄩ噺
  final int totalMemoryUsage;
  // 鍙敤鍐呭瓨
  final int availableMemory;
  // 鎬诲唴瀛?
  final int totalMemory;

  // 鏋勯€犲嚱鏁?
  const ProcessResourceStats({
    required this.totalProcesses,
    required this.runningProcesses,
    required this.totalCpuUsage,
    required this.totalMemoryUsage,
    required this.availableMemory,
    required this.totalMemory,
  });

  // 浠嶫SON鍒涘缓ProcessResourceStats瀹炰緥
  factory ProcessResourceStats.fromJson(Map<String, dynamic> json) {
    return ProcessResourceStats(
      totalProcesses: json['totalProcesses'] as int,
      runningProcesses: json['runningProcesses'] as int,
      totalCpuUsage: json['totalCpuUsage'] as double,
      totalMemoryUsage: json['totalMemoryUsage'] as int,
      availableMemory: json['availableMemory'] as int,
      totalMemory: json['totalMemory'] as int,
    );
  }

  // 杞崲涓篔SON
  Map<String, dynamic> toJson() {
    return {
      'totalProcesses': totalProcesses,
      'runningProcesses': runningProcesses,
      'totalCpuUsage': totalCpuUsage,
      'totalMemoryUsage': totalMemoryUsage,
      'availableMemory': availableMemory,
      'totalMemory': totalMemory,
    };
  }
}

