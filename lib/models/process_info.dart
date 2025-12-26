// 文件名: process_info.dart
// 版本: 1.0.11
// 更新日期: 2025-12-23
// 作者: Sut
// 描述: 进程信息相关数据类型

// 进程优先级枚举
enum ProcessPriority {
  idle,
  belowNormal,
  normal,
  aboveNormal,
  high,
  realTime,
}

// 进程状态枚举
enum ProcessStatus {
  running,
  suspended,
  notResponding,
  terminated,
}

// 进程基本信息类
class ProcessInfo {
  // 进程ID
  final int pid;
  // 进程名称
  final String name;
  // 进程路径
  final String path;
  // CPU使用率
  final double cpuUsage;
  // 内存使用率
  final int memoryUsage;
  // 进程优先级
  final ProcessPriority priority;
  // 进程状态
  final ProcessStatus status;
  // 启动时间
  final DateTime startTime;
  // 用户名
  final String username;
  // 进程描述
  final String description;

  // 构造函数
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

  // 从JSON创建ProcessInfo实例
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

  // 转换为JSON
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

// 进程详细信息类
class ProcessDetail {
  // 基本信息
  final ProcessInfo basicInfo;
  // 详细信息
  final Map<String, dynamic> detailedInfo;

  // 构造函数
  const ProcessDetail({
    required this.basicInfo,
    required this.detailedInfo,
  });

  // 从JSON创建ProcessDetail实例
  factory ProcessDetail.fromJson(Map<String, dynamic> json) {
    return ProcessDetail(
      basicInfo:
          ProcessInfo.fromJson(json['basicInfo'] as Map<String, dynamic>),
      detailedInfo: json['detailedInfo'] as Map<String, dynamic>,
    );
  }

  // 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'basicInfo': basicInfo.toJson(),
      'detailedInfo': detailedInfo,
    };
  }
}

// 进程资源统计类
class ProcessResourceStats {
  // 总进程数
  final int totalProcesses;
  // 运行中进程数
  final int runningProcesses;
  // 总CPU使用率
  final double totalCpuUsage;
  // 总内存使用量
  final int totalMemoryUsage;
  // 可用内存
  final int availableMemory;
  // 总内存
  final int totalMemory;

  // 构造函数
  const ProcessResourceStats({
    required this.totalProcesses,
    required this.runningProcesses,
    required this.totalCpuUsage,
    required this.totalMemoryUsage,
    required this.availableMemory,
    required this.totalMemory,
  });

  // 从JSON创建ProcessResourceStats实例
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

  // 转换为JSON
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
