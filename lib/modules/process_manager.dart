// 杩涚▼绠＄悊妯″潡
// 鏂囦欢鐗堟湰: 1.0.14
// 鏇存柊鏃ユ湡: 2025-12-26
// 浣滆€? Sut
// 鍔熻兘: 绠＄悊鍜岀洃鎺?Windows 绯荤粺涓殑杩涚▼

import 'dart:async';
import 'dart:io';

// 淇dart:io瀵煎叆锛屾坊鍔燩rocess绫绘敮鎸?

// 杩涚▼浼樺厛绾ф灇涓?
enum ProcessPriority {
  idle,
  belowNormal,
  normal,
  aboveNormal,
  high,
  realTime,
}

// 杩涚▼淇℃伅妯″瀷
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

// 杩涚▼璇︾粏淇℃伅妯″瀷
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

// 杩涚▼绾跨▼妯″瀷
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

// 缃戠粶杩炴帴妯″瀷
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

// 鍐呭瓨鏄犲皠妯″瀷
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

// 鍐呭瓨鍖哄煙妯″瀷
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

// 杩涚▼鏍戦」妯″瀷
class ProcessTreeItem {
  final ProcessInfo process;
  final List<ProcessTreeItem> children;

  ProcessTreeItem({
    required this.process,
    required this.children,
  });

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

// 杩涚▼椋庨櫓璇勪及缁撴灉
class ProcessRiskAssessment {
  final int pid;
  final String processName;
  final double riskScore;
  final RiskLevel riskLevel;
  final List<RiskFactor> riskFactors;
  final List<SecurityCheck> securityChecks;
  final List<String> recommendations;

  ProcessRiskAssessment({
    required this.pid,
    required this.processName,
    required this.riskScore,
    required this.riskLevel,
    required this.riskFactors,
    required this.securityChecks,
    required this.recommendations,
  });

  factory ProcessRiskAssessment.fromMap(Map<String, dynamic> map) {
    return ProcessRiskAssessment(
      pid: map['pid'] as int,
      processName: map['processName'] as String,
      riskScore: (map['riskScore'] as num).toDouble(),
      riskLevel: RiskLevel.values[map['riskLevel'] as int],
      riskFactors: (map['riskFactors'] as List)
          .map((e) => RiskFactor.fromMap(e as Map<String, dynamic>))
          .toList(),
      securityChecks: (map['securityChecks'] as List)
          .map((e) => SecurityCheck.fromMap(e as Map<String, dynamic>))
          .toList(),
      recommendations: List<String>.from(map['recommendations'] as List),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'pid': pid,
      'processName': processName,
      'riskScore': riskScore,
      'riskLevel': riskLevel.index,
      'riskFactors': riskFactors.map((e) => e.toMap()).toList(),
      'securityChecks': securityChecks.map((e) => e.toMap()).toList(),
      'recommendations': recommendations,
    };
  }
}

// 椋庨櫓绛夌骇鏋氫妇
enum RiskLevel {
  low,
  medium,
  high,
  critical,
}

// 椋庨櫓鍥犵礌
class RiskFactor {
  final String type;
  final String description;
  final RiskLevel severity;

  RiskFactor({
    required this.type,
    required this.description,
    required this.severity,
  });

  factory RiskFactor.fromMap(Map<String, dynamic> map) {
    return RiskFactor(
      type: map['type'] as String,
      description: map['description'] as String,
      severity: RiskLevel.values[map['severity'] as int],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'description': description,
      'severity': severity.index,
    };
  }
}

// 瀹夊叏妫€鏌?
class SecurityCheck {
  final String name;
  final bool passed;
  final String details;

  SecurityCheck({
    required this.name,
    required this.passed,
    required this.details,
  });

  factory SecurityCheck.fromMap(Map<String, dynamic> map) {
    return SecurityCheck(
      name: map['name'] as String,
      passed: map['passed'] as bool,
      details: map['details'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'passed': passed,
      'details': details,
    };
  }
}

// 璧勬簮浣跨敤鍒嗘瀽缁撴灉
class ResourceUsageAnalysis {
  final int pid;
  final String processName;
  final double cpuUsage;
  final int memoryUsage;
  final int diskUsage;
  final int networkUsage;
  final int threadCount;
  final int handleCount;
  final Map<String, int> ioCounters;
  final int cpuCores;
  final Map<String, dynamic> memoryInfo;
  final List<String> recommendations;

  ResourceUsageAnalysis({
    required this.pid,
    required this.processName,
    required this.cpuUsage,
    required this.memoryUsage,
    required this.diskUsage,
    required this.networkUsage,
    required this.threadCount,
    required this.handleCount,
    required this.ioCounters,
    required this.cpuCores,
    required this.memoryInfo,
    required this.recommendations,
  });

  factory ResourceUsageAnalysis.fromMap(Map<String, dynamic> map) {
    return ResourceUsageAnalysis(
      pid: map['pid'] as int,
      processName: map['processName'] as String,
      cpuUsage: (map['cpuUsage'] as num).toDouble(),
      memoryUsage: map['memoryUsage'] as int,
      diskUsage: map['diskUsage'] as int,
      networkUsage: map['networkUsage'] as int,
      threadCount: map['threadCount'] as int,
      handleCount: map['handleCount'] as int,
      ioCounters: Map<String, int>.from(map['ioCounters'] as Map),
      cpuCores: map['cpuCores'] as int,
      memoryInfo: Map<String, dynamic>.from(map['memoryInfo'] as Map),
      recommendations: List<String>.from(map['recommendations'] as List),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'pid': pid,
      'processName': processName,
      'cpuUsage': cpuUsage,
      'memoryUsage': memoryUsage,
      'diskUsage': diskUsage,
      'networkUsage': networkUsage,
      'threadCount': threadCount,
      'handleCount': handleCount,
      'ioCounters': ioCounters,
      'cpuCores': cpuCores,
      'memoryInfo': memoryInfo,
      'recommendations': recommendations,
    };
  }
}

// 渚濊禆鍒嗘瀽缁撴灉
class DependencyAnalysis {
  final int pid;
  final String processName;
  final List<DependencyModule> modules;
  final List<String> missingDependencies;
  final String analysisResult;
  final String recommendation;

  DependencyAnalysis({
    required this.pid,
    required this.processName,
    required this.modules,
    required this.missingDependencies,
    required this.analysisResult,
    required this.recommendation,
  });

  factory DependencyAnalysis.fromMap(Map<String, dynamic> map) {
    return DependencyAnalysis(
      pid: map['pid'] as int,
      processName: map['processName'] as String,
      modules: (map['modules'] as List)
          .map((e) => DependencyModule.fromMap(e as Map<String, dynamic>))
          .toList(),
      missingDependencies:
          List<String>.from(map['missingDependencies'] as List),
      analysisResult: map['analysisResult'] as String,
      recommendation: map['recommendation'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'pid': pid,
      'processName': processName,
      'modules': modules.map((e) => e.toMap()).toList(),
      'missingDependencies': missingDependencies,
      'analysisResult': analysisResult,
      'recommendation': recommendation,
    };
  }
}

// 渚濊禆妯″潡妯″瀷
class DependencyModule {
  final String name;
  final String path;
  final String version;
  final String company;
  final String description;
  final bool isSystemModule;
  final bool isSigned;

  DependencyModule({
    required this.name,
    required this.path,
    required this.version,
    required this.company,
    required this.description,
    required this.isSystemModule,
    required this.isSigned,
  });

  factory DependencyModule.fromMap(Map<String, dynamic> map) {
    return DependencyModule(
      name: map['name'] as String,
      path: map['path'] as String,
      version: map['version'] as String,
      company: map['company'] as String,
      description: map['description'] as String,
      isSystemModule: map['isSystemModule'] as bool,
      isSigned: map['isSigned'] as bool,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'path': path,
      'version': version,
      'company': company,
      'description': description,
      'isSystemModule': isSystemModule,
      'isSigned': isSigned,
    };
  }
}

// 杩涚▼鎶ュ憡妯″瀷
class ProcessReport {
  final int pid;
  final String processName;
  final String path;
  final DateTime reportTime;
  final ProcessDetail processDetail;
  final ProcessRiskAssessment riskAssessment;
  final ResourceUsageAnalysis resourceUsage;
  final DependencyAnalysis dependencyAnalysis;

  ProcessReport({
    required this.pid,
    required this.processName,
    required this.path,
    required this.reportTime,
    required this.processDetail,
    required this.riskAssessment,
    required this.resourceUsage,
    required this.dependencyAnalysis,
  });

  factory ProcessReport.fromMap(Map<String, dynamic> map) {
    return ProcessReport(
      pid: map['pid'] as int,
      processName: map['processName'] as String,
      path: map['path'] as String,
      reportTime: DateTime.fromMillisecondsSinceEpoch(map['reportTime'] as int),
      processDetail:
          ProcessDetail.fromMap(map['processDetail'] as Map<String, dynamic>),
      riskAssessment: ProcessRiskAssessment.fromMap(
          map['riskAssessment'] as Map<String, dynamic>),
      resourceUsage: ResourceUsageAnalysis.fromMap(
          map['resourceUsage'] as Map<String, dynamic>),
      dependencyAnalysis: DependencyAnalysis.fromMap(
          map['dependencyAnalysis'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'pid': pid,
      'processName': processName,
      'path': path,
      'reportTime': reportTime.millisecondsSinceEpoch,
      'processDetail': processDetail.toMap(),
      'riskAssessment': riskAssessment.toMap(),
      'resourceUsage': resourceUsage.toMap(),
      'dependencyAnalysis': dependencyAnalysis.toMap(),
    };
  }
}

// 杩涚▼绠＄悊鏈嶅姟
class ProcessManagerService {
  // 鑾峰彇杩涚▼鍒楄〃
  Future<List<ProcessInfo>> getProcessList({bool simulate = false}) async {
    final processList = <ProcessInfo>[];

    if (simulate) {
      // 妯℃嫙杩斿洖杩涚▼鍒楄〃
      return [
        ProcessInfo(
          pid: 1234,
          name: 'test.exe',
          path: 'C:\\Test\\test.exe',
          parentPid: 5678,
          priority: ProcessPriority.normal,
          cpuUsage: 5.5,
          memoryUsage: 1024 * 1024,
          threadCount: 4,
          startTime: DateTime.now(),
          status: 'Running',
        ),
        ProcessInfo(
          pid: 5678,
          name: 'explorer.exe',
          path: 'C:\\Windows\\explorer.exe',
          parentPid: 0,
          priority: ProcessPriority.normal,
          cpuUsage: 3.2,
          memoryUsage: 2048 * 1024,
          threadCount: 8,
          startTime: DateTime.now().subtract(const Duration(hours: 1)),
          status: 'Running',
        ),
      ];
    }

    try {
      // 浣跨敤 WMI 鏌ヨ鑾峰彇杩涚▼鍒楄〃
      final result = await Process.run(
        'wmic',
        [
          'process',
          'get',
          'ProcessId,Name,ExecutablePath,ParentProcessId,Priority,ThreadCount,CreationDate,Status',
          '/format:csv'
        ],
        runInShell: true,
      );

      if (result.exitCode == 0) {
        final output = result.stdout.toString();
        final lines = output.split('\n');

        // 璺宠繃鏍囬琛?
        for (int i = 1; i < lines.length; i++) {
          final line = lines[i].trim();
          if (line.isEmpty) continue;

          final parts = line.split(',');
          if (parts.length >= 8) {
            try {
              final pid = int.tryParse(parts[1]) ?? 0;
              final name = parts[2];
              final path = parts[3];
              final parentPid = int.tryParse(parts[4]) ?? 0;
              final priorityStr = parts[5];
              final threadCount = int.tryParse(parts[6]) ?? 0;
              final creationDateStr = parts[7];
              final status = parts.length > 8 ? parts[8] : '';

              // 瑙ｆ瀽浼樺厛绾?
              ProcessPriority priority = ProcessPriority.normal;
              switch (priorityStr) {
                case '4':
                case 'Idle':
                  priority = ProcessPriority.idle;
                  break;
                case '6':
                case 'Below Normal':
                  priority = ProcessPriority.belowNormal;
                  break;
                case '8':
                case 'Normal':
                  priority = ProcessPriority.normal;
                  break;
                case '10':
                case 'Above Normal':
                  priority = ProcessPriority.aboveNormal;
                  break;
                case '13':
                case 'High':
                  priority = ProcessPriority.high;
                  break;
                case '24':
                case 'Real Time':
                  priority = ProcessPriority.realTime;
                  break;
              }

              // 瑙ｆ瀽鍒涘缓鏃堕棿
              DateTime startTime = DateTime.now();
              if (creationDateStr.length >= 14) {
                try {
                  final year = int.parse(creationDateStr.substring(0, 4));
                  final month = int.parse(creationDateStr.substring(4, 6));
                  final day = int.parse(creationDateStr.substring(6, 8));
                  final hour = int.parse(creationDateStr.substring(8, 10));
                  final minute = int.parse(creationDateStr.substring(10, 12));
                  final second = int.parse(creationDateStr.substring(12, 14));

                  startTime = DateTime(year, month, day, hour, minute, second);
                } catch (e) {
                  // 瑙ｆ瀽澶辫触浣跨敤褰撳墠鏃堕棿
                }
              }

              // 鑾峰彇CPU浣跨敤鐜囧拰鍐呭瓨浣跨敤鐜囷紙绠€鍖栧鐞嗭紝瀹為檯椤圭洰涓渶瑕佹洿绮剧‘鐨勬柟娉曪級
              final cpuUsage = 0.0;
              final memoryUsage = 0;

              processList.add(ProcessInfo(
                pid: pid,
                name: name,
                path: path,
                parentPid: parentPid,
                priority: priority,
                cpuUsage: cpuUsage,
                memoryUsage: memoryUsage,
                threadCount: threadCount,
                startTime: startTime,
                status: status,
              ));
            } catch (e) {
              // 璺宠繃瑙ｆ瀽澶辫触鐨勮繘绋?
              continue;
            }
          }
        }
      }
    } catch (e) {
      // 澶勭悊寮傚父
      print('鑾峰彇杩涚▼鍒楄〃澶辫触: $e');
    }

    return processList;
  }

  // 鑾峰彇杩涚▼璇︾粏淇℃伅
  Future<ProcessDetail> getProcessDetail(int pid,
      {bool simulate = false}) async {
    if (simulate) {
      // 妯℃嫙杩斿洖杩涚▼璇︾粏淇℃伅
      return ProcessDetail(
        pid: pid,
        name: 'test.exe',
        path: 'C:\\Test\\test.exe',
        parentPid: 5678,
        priority: ProcessPriority.normal,
        cpuUsage: 5.5,
        memoryUsage: 1024 * 1024,
        threadCount: 4,
        startTime: DateTime.now(),
        status: 'Running',
        modules: ['kernel32.dll', 'user32.dll', 'gdi32.dll'],
        networkConnections: [
          NetworkConnection(
            localAddress: '127.0.0.1',
            localPort: 12345,
            remoteAddress: '192.168.1.1',
            remotePort: 80,
            protocol: 'TCP',
            status: 'ESTABLISHED',
          ),
        ],
        environmentVariables: {
          'PATH': 'C:\\Windows\\System32',
          'TEMP': 'C:\\Temp'
        },
        memoryMap: MemoryMap(
          totalSize: 4096 * 1024 * 1024,
          allocatedSize: 2048 * 1024 * 1024,
          freeSize: 2048 * 1024 * 1024,
          regions: [
            MemoryRegion(
              addressRange: '0x0000000000010000-0x0000000000020000',
              size: 65536,
              state: 'COMMIT',
              protection: 'PAGE_READWRITE',
              type: 'PRIVATE',
              moduleName: 'test.exe',
            ),
          ],
        ),
        threads: [
          ProcessThread(
            threadId: 12345,
            status: 'Running',
            cpuUsage: 2.5,
            startTime: DateTime.now().millisecondsSinceEpoch,
          ),
          ProcessThread(
            threadId: 12346,
            status: 'Running',
            cpuUsage: 3.0,
            startTime: DateTime.now().millisecondsSinceEpoch,
          ),
        ],
      );
    }

    try {
      // 棣栧厛鑾峰彇杩涚▼鍩烘湰淇℃伅
      final processList = await getProcessList(simulate: simulate);
      final baseProcess = processList.firstWhere(
        (process) => process.pid == pid,
        orElse: () => ProcessInfo(
          pid: pid,
          name: 'Unknown',
          path: '',
          parentPid: 0,
          priority: ProcessPriority.normal,
          cpuUsage: 0.0,
          memoryUsage: 0,
          threadCount: 0,
          startTime: DateTime.now(),
          status: 'Unknown',
        ),
      );

      // 鑾峰彇杩涚▼妯″潡淇℃伅
      final modulesResult = await Process.run(
        'wmic',
        [
          'process',
          'where',
          'ProcessId=$pid',
          'get',
          'ExecutablePath',
          '/format:csv'
        ],
        runInShell: true,
      );

      final modules = <String>[];
      if (modulesResult.exitCode == 0) {
        final output = modulesResult.stdout.toString();
        final lines = output.split('\n');
        for (int i = 1; i < lines.length; i++) {
          final line = lines[i].trim();
          if (line.isNotEmpty) {
            final parts = line.split(',');
            if (parts.length >= 2) {
              modules.add(parts[1]);
            }
          }
        }
      }

      // 浣跨敤榛樿鍊煎垱寤虹綉缁滆繛鎺ュ垪琛紙绠€鍖栧疄鐜帮級
      final networkConnections = <NetworkConnection>[];

      // 浣跨敤榛樿鍊煎垱寤虹幆澧冨彉閲忥紙绠€鍖栧疄鐜帮級
      final environmentVariables = <String, String>{};

      // 浣跨敤榛樿鍊煎垱寤哄唴瀛樻槧灏勶紙绠€鍖栧疄鐜帮級
      final memoryMap = MemoryMap(
        totalSize: 0,
        allocatedSize: 0,
        freeSize: 0,
        regions: [],
      );

      // 浣跨敤榛樿鍊煎垱寤虹嚎绋嬪垪琛紙绠€鍖栧疄鐜帮級
      final threads = <ProcessThread>[];

      return ProcessDetail(
        pid: baseProcess.pid,
        name: baseProcess.name,
        path: baseProcess.path,
        parentPid: baseProcess.parentPid,
        priority: baseProcess.priority,
        cpuUsage: baseProcess.cpuUsage,
        memoryUsage: baseProcess.memoryUsage,
        threadCount: baseProcess.threadCount,
        startTime: baseProcess.startTime,
        status: baseProcess.status,
        modules: modules,
        networkConnections: networkConnections,
        environmentVariables: environmentVariables,
        memoryMap: memoryMap,
        threads: threads,
      );
    } catch (e) {
      print('鑾峰彇杩涚▼璇︾粏淇℃伅澶辫触: $e');
      // 杩斿洖榛樿鍊?
      return ProcessDetail(
        pid: pid,
        name: 'Unknown',
        path: '',
        parentPid: 0,
        priority: ProcessPriority.normal,
        cpuUsage: 0.0,
        memoryUsage: 0,
        threadCount: 0,
        startTime: DateTime.now(),
        status: 'Unknown',
        modules: [],
        networkConnections: [],
        environmentVariables: {},
        memoryMap: MemoryMap(
          totalSize: 0,
          allocatedSize: 0,
          freeSize: 0,
          regions: [],
        ),
        threads: [],
      );
    }
  }

  // 缁撴潫杩涚▼
  Future<bool> terminateProcess(int pid, bool force) async {
    try {
      // 浣跨敤 taskkill 鍛戒护缁撴潫杩涚▼
      final args = <String>[];
      args.add('/pid');
      args.add(pid.toString());

      if (force) {
        args.add('/f');
      }

      final result = await Process.run(
        'taskkill',
        args,
        runInShell: true,
      );

      // taskkill 鎴愬姛缁撴潫杩涚▼鏃惰繑鍥炵爜涓?0
      return result.exitCode == 0;
    } catch (e) {
      // 澶勭悊寮傚父
      print('缁撴潫杩涚▼澶辫触: $e');
      return false;
    }
  }

  // 璋冩暣杩涚▼浼樺厛绾?
  Future<bool> setProcessPriority(int pid, ProcessPriority priority) async {
    try {
      // 鏄犲皠浼樺厛绾ф灇涓惧埌 wmic 浼樺厛绾у€?
      int priorityValue = 8; // 榛樿 Normal

      switch (priority) {
        case ProcessPriority.idle:
          priorityValue = 4;
          break;
        case ProcessPriority.belowNormal:
          priorityValue = 6;
          break;
        case ProcessPriority.normal:
          priorityValue = 8;
          break;
        case ProcessPriority.aboveNormal:
          priorityValue = 10;
          break;
        case ProcessPriority.high:
          priorityValue = 13;
          break;
        case ProcessPriority.realTime:
          priorityValue = 24;
          break;
      }

      // 浣跨敤 wmic 鍛戒护璋冩暣杩涚▼浼樺厛绾?
      final result = await Process.run(
        'wmic',
        [
          'process',
          'where',
          'ProcessId=$pid',
          'CALL',
          'setpriority',
          priorityValue.toString(),
        ],
        runInShell: true,
      );

      // wmic 鎴愬姛鎵ц鏃惰繑鍥炵爜涓?0
      return result.exitCode == 0;
    } catch (e) {
      // 澶勭悊寮傚父
      print('璋冩暣杩涚▼浼樺厛绾уけ璐? $e');
      return false;
    }
  }

  // 鏆傚仠杩涚▼
  Future<bool> suspendProcess(int pid) async {
    try {
      // 浣跨敤 PowerShell 鍛戒护鏆傚仠杩涚▼
      final result = await Process.run(
        'powershell.exe',
        [
          '-Command',
          'Stop-Process -Id $pid -Suspend -ErrorAction SilentlyContinue'
        ],
        runInShell: true,
      );

      return result.exitCode == 0;
    } catch (e) {
      print('鏆傚仠杩涚▼澶辫触: $e');
      return false;
    }
  }

  // 鎭㈠杩涚▼
  Future<bool> resumeProcess(int pid) async {
    try {
      // 浣跨敤 PowerShell 鍛戒护鎭㈠杩涚▼
      final result = await Process.run(
        'powershell.exe',
        ['-Command', 'Resume-Process -Id $pid -ErrorAction SilentlyContinue'],
        runInShell: true,
      );

      return result.exitCode == 0;
    } catch (e) {
      print('鎭㈠杩涚▼澶辫触: $e');
      return false;
    }
  }

  // 鑾峰彇杩涚▼鏍?
  Future<List<ProcessTreeItem>> getProcessTree() async {
    // 鑾峰彇杩涚▼鍒楄〃骞舵瀯寤虹埗瀛愬叧绯?
    final processList = await getProcessList();
    final Map<int, ProcessTreeItem> itemMap = {};
    final List<ProcessTreeItem> roots = [];
    // 鍒涘缓鎵€鏈夎妭鐐?
    for (final process in processList) {
      itemMap[process.pid] = ProcessTreeItem(
        process: process,
        children: [],
      );
    }
    // 寤虹珛鐖跺瓙鍏崇郴
    for (final process in processList) {
      final item = itemMap[process.pid]!;
      if (process.parentPid == 0 || !itemMap.containsKey(process.parentPid)) {
        // 鏃犵埗杩涚▼鎴栫埗杩涚▼涓嶅湪鍒楄〃涓紝浣滀负鏍硅妭鐐?
        roots.add(item);
      } else {
        // 娣诲姞鍒扮埗鑺傜偣鐨?children 涓?
        itemMap[process.parentPid]!.children.add(item);
      }
    }
    return roots;
  }
}

// 杩涚▼鍒嗘瀽鏈嶅姟
class ProcessAnalyzerService {
  final ProcessManagerService _processManager = ProcessManagerService();

  // 璇勪及杩涚▼椋庨櫓
  Future<ProcessRiskAssessment> assessProcessRisk(int pid) async {
    final processDetail = await _processManager.getProcessDetail(pid);
    final riskFactors = <RiskFactor>[];
    final securityChecks = <SecurityCheck>[];
    final recommendations = <String>[];
    double totalRiskScore = 0.0;

    if (processDetail.path.isEmpty) {
      riskFactors.add(RiskFactor(
        type: 'UnknownPath',
        description: '杩涚▼璺緞鏈煡锛屽彲鑳藉瓨鍦ㄩ闄?,
        severity: RiskLevel.high,
      ));
      totalRiskScore += 30.0;
    } else if (!processDetail.path.startsWith('C:\\Windows') &&
        !processDetail.path.startsWith('C:\\Program')) {
      riskFactors.add(RiskFactor(
        type: 'NonStandardPath',
        description: '杩涚▼涓嶅湪鏍囧噯绯荤粺鐩綍涓?,
        severity: RiskLevel.medium,
      ));
      totalRiskScore += 20.0;
    }

    if (processDetail.memoryUsage > 500 * 1024 * 1024) {
      riskFactors.add(RiskFactor(
        type: 'HighMemoryUsage',
        description: '鍐呭瓨鍗犵敤杩囬珮 (>500MB)',
        severity: RiskLevel.medium,
      ));
      totalRiskScore += 15.0;
    }

    if (processDetail.cpuUsage > 50.0) {
      riskFactors.add(RiskFactor(
        type: 'HighCpuUsage',
        description: 'CPU鍗犵敤鐜囪繃楂?(>50%)',
        severity: RiskLevel.medium,
      ));
      totalRiskScore += 15.0;
    }

    if (processDetail.threads.length > 100) {
      riskFactors.add(RiskFactor(
        type: 'HighThreadCount',
        description: '绾跨▼鏁伴噺寮傚父 (>100)',
        severity: RiskLevel.high,
      ));
      totalRiskScore += 20.0;
    }

    for (final module in processDetail.modules) {
      if (module.endsWith('.dll') && !module.startsWith('C:\\Windows')) {
        final unsignedDlls = ['.dll'];
        for (final ud in unsignedDlls) {
          if (module.toLowerCase().endsWith(ud) &&
              !module.toLowerCase().contains('microsoft')) {
            securityChecks.add(SecurityCheck(
              name: 'ModuleSignature_$module',
              passed: false,
              details: '妯″潡 $module 鏈鍚嶆垨鏉ユ簮涓嶆槑',
            ));
            totalRiskScore += 10.0;
            break;
          }
        }
      }
    }

    if (processDetail.networkConnections.isNotEmpty) {
      bool hasExternalConnection = false;
      for (final conn in processDetail.networkConnections) {
        if (!conn.remoteAddress.startsWith('127.') &&
            !conn.remoteAddress.startsWith('192.168.') &&
            !conn.remoteAddress.startsWith('10.')) {
          hasExternalConnection = true;
          recommendations.add('妫€娴嬪埌澶栭儴缃戠粶杩炴帴锛岃纭璇ヨ繘绋嬬殑缃戠粶琛屼负鏄惁姝ｅ父');
          break;
        }
      }
      if (hasExternalConnection) {
        riskFactors.add(RiskFactor(
          type: 'ExternalNetworkConnection',
          description: '瀛樺湪澶栭儴缃戠粶杩炴帴',
          severity: RiskLevel.medium,
        ));
        totalRiskScore += 15.0;
      }
    }

    final isSystemProcess =
        processDetail.path.startsWith('C:\\Windows\\system32') ||
            processDetail.path.startsWith('C:\\Program Files\\');
    securityChecks.add(SecurityCheck(
      name: 'SystemProcessVerification',
      passed: isSystemProcess,
      details: isSystemProcess ? '杩涚▼涓虹郴缁熸爣鍑嗚繘绋嬫垨宸插畨瑁呯▼搴? : '杩涚▼涓嶆槸绯荤粺鏍囧噯杩涚▼',
    ));

    if (totalRiskScore > 70) {
      recommendations.add('寤鸿绔嬪嵆缁堟璇ヨ繘绋?);
    } else if (totalRiskScore > 40) {
      recommendations.add('寤鸿鍏虫敞璇ヨ繘绋嬬殑琛屼负');
      recommendations.add('鍙互浣跨敤浠诲姟绠＄悊鍣ㄦ煡鐪嬫洿澶氳缁嗕俊鎭?);
    } else {
      recommendations.add('璇ヨ繘绋嬮闄╄緝浣庯紝浣嗕粛寤鸿瀹氭湡妫€鏌?);
    }

    RiskLevel riskLevel;
    if (totalRiskScore >= 75) {
      riskLevel = RiskLevel.critical;
    } else if (totalRiskScore >= 50) {
      riskLevel = RiskLevel.high;
    } else if (totalRiskScore >= 25) {
      riskLevel = RiskLevel.medium;
    } else {
      riskLevel = RiskLevel.low;
    }

    totalRiskScore = totalRiskScore.clamp(0.0, 100.0);

    return ProcessRiskAssessment(
      pid: pid,
      processName: processDetail.name,
      riskScore: totalRiskScore,
      riskLevel: riskLevel,
      riskFactors: riskFactors,
      securityChecks: securityChecks,
      recommendations: recommendations,
    );
  }

  // 鍒嗘瀽璧勬簮鍗犵敤
  Future<ResourceUsageAnalysis> analyzeResourceUsage(int pid) async {
    final processDetail = await _processManager.getProcessDetail(pid);
    final recommendations = <String>[];
    int diskUsage = 0;
    int networkUsage = 0;

    for (final conn in processDetail.networkConnections) {
      if (conn.status == 'ESTABLISHED') {
        networkUsage += 1024;
      }
    }

    if (processDetail.memoryUsage > 200 * 1024 * 1024) {
      recommendations.add('鍐呭瓨鍗犵敤杈冮珮锛屽缓璁紭鍖栨垨缁堟璇ヨ繘绋?);
    }
    if (processDetail.cpuUsage > 30.0) {
      recommendations.add('CPU鍗犵敤杈冮珮锛屽彲鑳藉奖鍝嶇郴缁熸€ц兘');
    }
    if (processDetail.threadCount > 50) {
      recommendations.add('绾跨▼鏁伴噺杈冨锛屽彲鑳藉瓨鍦ㄨ祫婧愭硠婕忛闄?);
    }
    if (processDetail.threads.length > 0 && recommendations.isEmpty) {
      recommendations.add('璧勬簮浣跨敤鎯呭喌姝ｅ父');
    }

    final ioCounters = <String, int>{
      'readBytes': 0,
      'writeBytes': 0,
    };

    final memoryInfo = <String, dynamic>{
      'totalVirtualMemory': processDetail.memoryMap.totalSize,
      'allocatedVirtualMemory': processDetail.memoryMap.allocatedSize,
      'freeVirtualMemory': processDetail.memoryMap.freeSize,
      'regionCount': processDetail.memoryMap.regions.length,
    };

    final cpuCores = Platform.numberOfProcessors;

    return ResourceUsageAnalysis(
      pid: pid,
      processName: processDetail.name,
      cpuUsage: processDetail.cpuUsage,
      memoryUsage: processDetail.memoryUsage,
      diskUsage: diskUsage,
      networkUsage: networkUsage,
      threadCount: processDetail.threadCount,
      handleCount: processDetail.threads.length,
      ioCounters: ioCounters,
      cpuCores: cpuCores,
      memoryInfo: memoryInfo,
      recommendations: recommendations,
    );
  }

  // 鍒嗘瀽杩涚▼渚濊禆
  Future<DependencyAnalysis> analyzeDependencies(int pid) async {
    final processDetail = await _processManager.getProcessDetail(pid);
    final modules = <DependencyModule>[];
    final missingDependencies = <String>[];
    String analysisResult = '鍒嗘瀽瀹屾垚';
    String recommendation = '';

    for (final module in processDetail.modules) {
      final isSystemModule = module.startsWith('C:\\Windows\\system32') ||
          module.startsWith('C:\\Windows\\SysWOW64');

      modules.add(DependencyModule(
        name: module,
        path: module,
        version: 'Unknown',
        company: isSystemModule ? 'Microsoft Corporation' : 'Unknown',
        description: isSystemModule ? '绯荤粺妯″潡' : '绗笁鏂规ā鍧?,
        isSystemModule: isSystemModule,
        isSigned: isSystemModule,
      ));
    }

    final systemModules = <String>[
      'kernel32.dll',
      'user32.dll',
      'gdi32.dll',
      'advapi32.dll',
      'shell32.dll',
      'ws2_32.dll',
      'msvcrt.dll',
      'ntdll.dll'
    ];

    bool hasCriticalSystemModule = false;
    for (final module in modules) {
      final moduleName = module.name.toLowerCase();
      for (final systemModule in systemModules) {
        if (moduleName.endsWith(systemModule)) {
          hasCriticalSystemModule = true;
          break;
        }
      }
    }

    if (!hasCriticalSystemModule && modules.isNotEmpty) {
      analysisResult = '璀﹀憡: 杩涚▼缂哄皯閮ㄥ垎鏍囧噯绯荤粺妯″潡';
      recommendation = '寤鸿妫€鏌ヨ杩涚▼鐨勫畬鏁存€э紝鍙兘瀛樺湪寮傚父';
      missingDependencies.add('鏍囧噯绯荤粺妯″潡妫€娴嬪紓甯?);
    }

    if (modules.isEmpty) {
      analysisResult = '鏃犳硶鑾峰彇妯″潡淇℃伅';
      recommendation = '鍙兘鏄郴缁熻繘绋嬫垨鏉冮檺涓嶈冻';
    } else if (missingDependencies.isEmpty) {
      recommendation = '渚濊禆鍒嗘瀽姝ｅ父锛屾湭鍙戠幇鏄庢樉闂';
    }

    return DependencyAnalysis(
      pid: pid,
      processName: processDetail.name,
      modules: modules,
      missingDependencies: missingDependencies,
      analysisResult: analysisResult,
      recommendation: recommendation,
    );
  }

  // 鐢熸垚杩涚▼鎶ュ憡
  Future<ProcessReport> generateProcessReport(int pid) async {
    final processDetail = await _processManager.getProcessDetail(pid);
    final riskAssessment = await assessProcessRisk(pid);
    final resourceUsage = await analyzeResourceUsage(pid);
    final dependencyAnalysis = await analyzeDependencies(pid);

    return ProcessReport(
      pid: pid,
      processName: processDetail.name,
      path: processDetail.path,
      reportTime: DateTime.now(),
      processDetail: processDetail,
      riskAssessment: riskAssessment,
      resourceUsage: resourceUsage,
      dependencyAnalysis: dependencyAnalysis,
    );
  }
}

