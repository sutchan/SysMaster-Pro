// 文件名: process_info.dart
// 版本: 1.0.7
// 更新日期: 2025-11-30
// 作者: Sut
// 描述: 进程信息模型定义

/// 进程信息模型
class ProcessInfo {
  /// 进程ID
  final int pid;
  /// 进程名称
  final String name;
  /// 进程路径
  final String path;
  /// 进程占用CPU百分比
  final double cpuUsage;
  /// 进程占用内存大小（字节）
  final int memoryUsage;
  /// 进程状态
  final ProcessStatus status;
  /// 进程优先级
  final ProcessPriority priority;
  /// 进程启动时间
  final DateTime startTime;
  /// 进程用户
  final String username;
  /// 进程描述
  final String description;

  ProcessInfo({
    required this.pid,
    required this.name,
    required this.path,
    required this.cpuUsage,
    required this.memoryUsage,
    required this.status,
    required this.priority,
    required this.startTime,
    required this.username,
    required this.description,
  });
}

/// 进程状态枚举
enum ProcessStatus {
  running,    // 运行中
  suspended,  // 暂停
  stopped,    // 已停止
  zombie,     // 僵尸进程
  unknown,    // 未知
}

/// 进程优先级枚举
enum ProcessPriority {
  realtime,   // 实时
  high,       // 高
  aboveNormal,// 高于正常
  normal,     // 正常
  belowNormal,// 低于正常
  low,        // 低
  idle,       // 空闲
}

/// 进程组模型
class ProcessGroup {
  /// 进程组名称
  final String name;
  /// 进程组内的进程数量
  final int processCount;
  /// 进程组占用CPU百分比
  final double cpuUsage;
  /// 进程组占用内存大小（字节）
  final int memoryUsage;
  /// 进程组内的进程列表
  final List<ProcessInfo> processes;

  ProcessGroup({
    required this.name,
    required this.processCount,
    required this.cpuUsage,
    required this.memoryUsage,
    required this.processes,
  });
}

/// 进程资源使用统计模型
class ProcessResourceStats {
  /// 总进程数
  final int totalProcesses;
  /// 运行中的进程数
  final int runningProcesses;
  /// 总CPU使用率
  final double totalCpuUsage;
  /// 总内存使用量（字节）
  final int totalMemoryUsage;
  /// 系统可用内存（字节）
  final int availableMemory;
  /// 系统总内存（字节）
  final int totalMemory;

  ProcessResourceStats({
    required this.totalProcesses,
    required this.runningProcesses,
    required this.totalCpuUsage,
    required this.totalMemoryUsage,
    required this.availableMemory,
    required this.totalMemory,
  });
}
