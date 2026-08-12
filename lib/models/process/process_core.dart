// lib/models/process/process_core.dart v1.6.3
// 进程核心数据模型（从 process_models.dart 抽离）。
// 包含进程优先级/信息/详情/线程/连接/内存映射/进程树等。

// 进程优先级枚举
enum ProcessPriority {
  idle,
  belowNormal,
  normal,
  aboveNormal,
  high,
  realTime,
}

// 进程信息类型
class ProcessInfo {
  final int pid;
  final String name;
  final String path;
  final int parentPid;
  final ProcessPriority priority;
  final double cpuUsage;
  final int memoryUsage;
  final int threadCount;
  final DateTime startTime;
  final String status;

  ProcessInfo({
    required this.pid,
    required this.name,
    required this.path,
    required this.parentPid,
    required this.priority,
    required this.cpuUsage,
    required this.memoryUsage,
    required this.threadCount,
    required this.startTime,
    required this.status,
  });

  factory ProcessInfo.fromMap(Map<String, dynamic> map) {
    return ProcessInfo(
      pid: map['pid'] as int,
      name: map['name'] as String,
      path: map['path'] as String,
      parentPid: map['parentPid'] as int,
      priority: ProcessPriority.values[map['priority'] as int],
      cpuUsage: map['cpuUsage'] as double,
      memoryUsage: map['memoryUsage'] as int,
      threadCount: map['threadCount'] as int,
      startTime: DateTime.fromMillisecondsSinceEpoch(map['startTime'] as int),
      status: map['status'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'pid': pid,
      'name': name,
      'path': path,
      'parentPid': parentPid,
      'priority': priority.index,
      'cpuUsage': cpuUsage,
      'memoryUsage': memoryUsage,
      'threadCount': threadCount,
      'startTime': startTime.millisecondsSinceEpoch,
      'status': status,
    };
  }
}

// 进程详细信息类型
class ProcessDetail extends ProcessInfo {
  final List<String> modules;
  final List<NetworkConnection> networkConnections;
  final Map<String, String> environmentVariables;
  final MemoryMap memoryMap;
  final List<ProcessThread> threads;

  ProcessDetail({
    required super.pid,
    required super.name,
    required super.path,
    required super.parentPid,
    required super.priority,
    required super.cpuUsage,
    required super.memoryUsage,
    required super.threadCount,
    required super.startTime,
    required super.status,
    required this.modules,
    required this.networkConnections,
    required this.environmentVariables,
    required this.memoryMap,
    required this.threads,
  });

  factory ProcessDetail.fromMap(Map<String, dynamic> map) {
    return ProcessDetail(
      pid: map['pid'] as int,
      name: map['name'] as String,
      path: map['path'] as String,
      parentPid: map['parentPid'] as int,
      priority: ProcessPriority.values[map['priority'] as int],
      cpuUsage: map['cpuUsage'] as double,
      memoryUsage: map['memoryUsage'] as int,
      threadCount: map['threadCount'] as int,
      startTime: DateTime.fromMillisecondsSinceEpoch(map['startTime'] as int),
      status: map['status'] as String,
      modules: List<String>.from(map['modules'] as List),
      networkConnections: (map['networkConnections'] as List)
          .map((e) => NetworkConnection.fromMap(e as Map<String, dynamic>))
          .toList(),
      environmentVariables:
          Map<String, String>.from(map['environmentVariables'] as Map),
      memoryMap: MemoryMap.fromMap(map['memoryMap'] as Map<String, dynamic>),
      threads: (map['threads'] as List)
          .map((e) => ProcessThread.fromMap(e as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      ...super.toMap(),
      'modules': modules,
      'networkConnections': networkConnections.map((e) => e.toMap()).toList(),
      'environmentVariables': environmentVariables,
      'memoryMap': memoryMap.toMap(),
      'threads': threads.map((e) => e.toMap()).toList(),
    };
  }
}

// 进程线程类型
class ProcessThread {
  final int threadId;
  final String status;
  final double cpuUsage;
  final int startTime;

  ProcessThread({
    required this.threadId,
    required this.status,
    required this.cpuUsage,
    required this.startTime,
  });

  factory ProcessThread.fromMap(Map<String, dynamic> map) {
    return ProcessThread(
      threadId: map['threadId'] as int,
      status: map['status'] as String,
      cpuUsage: map['cpuUsage'] as double,
      startTime: map['startTime'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'threadId': threadId,
      'status': status,
      'cpuUsage': cpuUsage,
      'startTime': startTime,
    };
  }
}

// 网络连接类型
class NetworkConnection {
  final String localAddress;
  final int localPort;
  final String remoteAddress;
  final int remotePort;
  final String protocol;
  final String status;

  NetworkConnection({
    required this.localAddress,
    required this.localPort,
    required this.remoteAddress,
    required this.remotePort,
    required this.protocol,
    required this.status,
  });

  factory NetworkConnection.fromMap(Map<String, dynamic> map) {
    return NetworkConnection(
      localAddress: map['localAddress'] as String,
      localPort: map['localPort'] as int,
      remoteAddress: map['remoteAddress'] as String,
      remotePort: map['remotePort'] as int,
      protocol: map['protocol'] as String,
      status: map['status'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'localAddress': localAddress,
      'localPort': localPort,
      'remoteAddress': remoteAddress,
      'remotePort': remotePort,
      'protocol': protocol,
      'status': status,
    };
  }
}

// 内存映射类型
class MemoryMap {
  final int totalSize;
  final int allocatedSize;
  final int freeSize;
  final List<MemoryRegion> regions;

  MemoryMap({
    required this.totalSize,
    required this.allocatedSize,
    required this.freeSize,
    required this.regions,
  });

  factory MemoryMap.fromMap(Map<String, dynamic> map) {
    return MemoryMap(
      totalSize: map['totalSize'] as int,
      allocatedSize: map['allocatedSize'] as int,
      freeSize: map['freeSize'] as int,
      regions: (map['regions'] as List)
          .map((e) => MemoryRegion.fromMap(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'totalSize': totalSize,
      'allocatedSize': allocatedSize,
      'freeSize': freeSize,
      'regions': regions.map((e) => e.toMap()).toList(),
    };
  }
}

// 内存区域类型
class MemoryRegion {
  final String addressRange;
  final int size;
  final String state;
  final String protection;
  final String type;
  final String moduleName;

  MemoryRegion({
    required this.addressRange,
    required this.size,
    required this.state,
    required this.protection,
    required this.type,
    required this.moduleName,
  });

  factory MemoryRegion.fromMap(Map<String, dynamic> map) {
    return MemoryRegion(
      addressRange: map['addressRange'] as String,
      size: map['size'] as int,
      state: map['state'] as String,
      protection: map['protection'] as String,
      type: map['type'] as String,
      moduleName: map['moduleName'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'addressRange': addressRange,
      'size': size,
      'state': state,
      'protection': protection,
      'type': type,
      'moduleName': moduleName,
    };
  }
}

// 进程树项类型
class ProcessTreeItem {
  final ProcessInfo process;
  final List<ProcessTreeItem> children;

  ProcessTreeItem({required this.process, required this.children});

  factory ProcessTreeItem.fromMap(Map<String, dynamic> map) {
    return ProcessTreeItem(
      process: ProcessInfo.fromMap(map['process'] as Map<String, dynamic>),
      children: (map['children'] as List)
          .map((e) => ProcessTreeItem.fromMap(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'process': process.toMap(),
      'children': children.map((e) => e.toMap()).toList(),
    };
  }
}
