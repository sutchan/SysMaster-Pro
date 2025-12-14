//  process_info.dart
//  1.0.10
// : 2025-12-14
//  Sut
// :  
// enum ProcessPriority {
  idle,
  belowNormal,
  normal,
  aboveNormal,
  high,
  realtime,
}

// enum ProcessStatus {
  running,
  suspended,
  notResponding,
  terminated,
}

// class ProcessInfo {
  // ID
  final int pid;
  // 
  final String name;
  // 
  final String path;
  // CPU
  final double cpuUsage;
  //   final int memoryUsage;
  //   final ProcessPriority priority;
  //   final ProcessStatus status;
  // 
  final DateTime startTime;
  // 
  final String username;
  // 
  final String description;

  //    const ProcessInfo({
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

  // JSONProcessInfo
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

  // JSON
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

// class ProcessDetail {
  // 
  final ProcessInfo basicInfo;
  //  
  final Map<String, dynamic> detailedInfo;

  //    const ProcessDetail({
    required this.basicInfo,
    required this.detailedInfo,
  });

  // JSONProcessDetail
  factory ProcessDetail.fromJson(Map<String, dynamic> json) {
    return ProcessDetail(
      basicInfo: ProcessInfo.fromJson(json['basicInfo'] as Map<String, dynamic>),
      detailedInfo: json['detailedInfo'] as Map<String, dynamic>,
    );
  }

  // JSON
  Map<String, dynamic> toJson() {
    return {
      'basicInfo': basicInfo.toJson(),
      'detailedInfo': detailedInfo,
    };
  }
}