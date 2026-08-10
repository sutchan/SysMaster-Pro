// lib/modules/process_manager.dart v1.5.1

import 'dart:async';
import 'dart:io';
import '../models/process/process_models.dart';
import '../utils/command_executor.dart';

// 进程管理服务
class ProcessManagerService {
  // 获取进程列表
  Future<List<ProcessInfo>> getProcessList({bool simulate = false}) async {
    final processList = <ProcessInfo>[];

    if (simulate) {
      // 模拟返回进程列表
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
      // 使用WMI查询获取进程列表
      final result = await CommandExecutor.run(
        'wmic',
        [
          'process',
          'get',
          'ProcessId,Name,ExecutablePath,ParentProcessId,Priority,ThreadCount,CreationDate,Status',
          '/format:csv'
        ],
        runInShell: false,
      );

      if (result.exitCode == 0) {
        final output = result.stdout.toString();
        final lines = output.split('\n');

        // 跳过标题行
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

              // 解析优先级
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

              // 解析创建时间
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
                } catch (e, stackTrace) {
                  // 解析失败使用当前时间
                }
              }

              // 获取CPU使用率和内存使用率（简化处理，实际项目中需要更精确的方法）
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
            } catch (e, stackTrace) {
              // 跳过解析失败的进程
              continue;
            }
          }
        }
      }
    } catch (e, stackTrace) {
      // 处理异常
      print('获取进程列表失败: $e');
    }

    return processList;
  }

  // 获取进程详细信息
  Future<ProcessDetail> getProcessDetail(int pid,
      {bool simulate = false}) async {
    if (simulate) {
      // 模拟返回进程详细信息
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
      // 首先获取进程基本信息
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

      // 获取进程模块信息
      final modulesResult = await CommandExecutor.run(
        'wmic',
        [
          'process',
          'where',
          'ProcessId=$pid',
          'get',
          'ExecutablePath',
          '/format:csv'
        ],
        runInShell: false,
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

      // 使用默认值创建网络连接（简化实现）
      final networkConnections = <NetworkConnection>[];

      // 使用默认值创建环境变量（简化实现）
      final environmentVariables = <String, String>{};

      // 使用默认值创建内存映射（简化实现）
      final memoryMap = MemoryMap(
        totalSize: 0,
        allocatedSize: 0,
        freeSize: 0,
        regions: [],
      );

      // 使用默认值创建线程列表（简化实现）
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
    } catch (e, stackTrace) {
      print('获取进程详细信息失败: $e');
      // 返回默认值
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

  // 终止进程
  Future<bool> terminateProcess(int pid, bool force) async {
    try {
      // 使用taskkill命令终止进程
      final args = <String>[];
      args.add('/pid');
      args.add(pid.toString());

      if (force) {
        args.add('/f');
      }

      final result = await CommandExecutor.run(
        'taskkill',
        args,
        runInShell: false,
      );

      // taskkill成功终止进程时返回码为0
      return result.exitCode == 0;
    } catch (e, stackTrace) {
      // 处理异常
      print('终止进程失败: $e');
      return false;
    }
  }

  // 调整进程优先级
  Future<bool> setProcessPriority(int pid, ProcessPriority priority) async {
    try {
      // 映射优先级枚举到wmic优先级值
      int priorityValue = 8; // 默认Normal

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

      // 使用wmic命令调整进程优先级
      final result = await CommandExecutor.run(
        'wmic',
        [
          'process',
          'where',
          'ProcessId=$pid',
          'CALL',
          'setpriority',
          priorityValue.toString(),
        ],
        runInShell: false,
      );

      // wmic成功执行时返回码为0
      return result.exitCode == 0;
    } catch (e, stackTrace) {
      // 处理异常
      print('调整进程优先级失败: $e');
      return false;
    }
  }

  // 暂停进程
  Future<bool> suspendProcess(int pid) async {
    try {
      // 使用PowerShell命令暂停进程
      final result = await CommandExecutor.run(
        'powershell.exe',
        [
          '-Command',
          'Stop-Process -Id $pid -Suspend -ErrorAction SilentlyContinue'
        ],
        runInShell: false,
      );

      return result.exitCode == 0;
    } catch (e, stackTrace) {
      print('暂停进程失败: $e');
      return false;
    }
  }

  // 恢复进程
  Future<bool> resumeProcess(int pid) async {
    try {
      // 使用PowerShell命令恢复进程
      final result = await CommandExecutor.run(
        'powershell.exe',
        ['-Command', 'Resume-Process -Id $pid -ErrorAction SilentlyContinue'],
        runInShell: false,
      );

      return result.exitCode == 0;
    } catch (e, stackTrace) {
      print('恢复进程失败: $e');
      return false;
    }
  }

  // 获取进程树
  Future<List<ProcessTreeItem>> getProcessTree() async {
    // 获取进程列表并构建父子关系
    final processList = await getProcessList();
    final Map<int, ProcessTreeItem> itemMap = {};
    final List<ProcessTreeItem> roots = [];
    // 创建所有节点
    for (final process in processList) {
      itemMap[process.pid] = ProcessTreeItem(
        process: process,
        children: [],
      );
    }
    // 建立父子关系
    for (final process in processList) {
      final item = itemMap[process.pid]!;
      if (process.parentPid == 0 || !itemMap.containsKey(process.parentPid)) {
        // 无父进程或父进程不在列表中，作为根节点
        roots.add(item);
      } else {
        // 添加到父节点的children中
        itemMap[process.parentPid]!.children.add(item);
      }
    }
    return roots;
  }
}

// 进程分析服务
class ProcessAnalyzerService {
  final ProcessManagerService _processManager = ProcessManagerService();

  // 评估进程风险
  Future<ProcessRiskAssessment> assessProcessRisk(int pid) async {
    final processDetail = await _processManager.getProcessDetail(pid);
    final riskFactors = <RiskFactor>[];
    final securityChecks = <SecurityCheck>[];
    final recommendations = <String>[];
    double totalRiskScore = 0.0;

    if (processDetail.path.isEmpty) {
      riskFactors.add(RiskFactor(
        type: 'UnknownPath',
        description: '进程路径未知，可能存在风险',
        severity: RiskLevel.high,
      ));
      totalRiskScore += 30.0;
    } else if (!processDetail.path.startsWith('C:\\Windows') &&
        !processDetail.path.startsWith('C:\\Program')) {
      riskFactors.add(RiskFactor(
        type: 'NonStandardPath',
        description: '进程不在标准系统目录中',
        severity: RiskLevel.medium,
      ));
      totalRiskScore += 20.0;
    }

    if (processDetail.memoryUsage > 500 * 1024 * 1024) {
      riskFactors.add(RiskFactor(
        type: 'HighMemoryUsage',
        description: '内存使用过高 (>500MB)',
        severity: RiskLevel.medium,
      ));
      totalRiskScore += 15.0;
    }

    if (processDetail.cpuUsage > 50.0) {
      riskFactors.add(RiskFactor(
        type: 'HighCpuUsage',
        description: 'CPU使用率过高 (>50%)',
        severity: RiskLevel.medium,
      ));
      totalRiskScore += 15.0;
    }

    if (processDetail.threads.length > 100) {
      riskFactors.add(RiskFactor(
        type: 'HighThreadCount',
        description: '线程数量异常 (>100)',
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
              details: '模块 $module 未签名或来源不明',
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
          recommendations.add('检测到外部网络连接，请确认该进程的网络行为是否正常');
          break;
        }
      }
      if (hasExternalConnection) {
        riskFactors.add(RiskFactor(
          type: 'ExternalNetworkConnection',
          description: '存在外部网络连接',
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
      details: isSystemProcess ? '进程是系统标准进程或已安装程序' : '进程不是系统标准进程',
    ));

    if (totalRiskScore > 70) {
      recommendations.add('建议立即终止该进程');
    } else if (totalRiskScore > 40) {
      recommendations.add('建议关注该进程的行为');
      recommendations.add('可以使用任务管理器查看更多详细信息');
    } else {
      recommendations.add('该进程风险较低，但仍建议定期检查');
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

  // 分析资源使用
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
      recommendations.add('内存使用较高，建议优化或终止该进程');
    }
    if (processDetail.cpuUsage > 30.0) {
      recommendations.add('CPU使用较高，可能影响系统性能');
    }
    if (processDetail.threadCount > 50) {
      recommendations.add('线程数量较多，可能存在资源浪费风险');
    }
    if (processDetail.threads.isNotEmpty && recommendations.isEmpty) {
      recommendations.add('资源使用状态正常');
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

  // 分析进程依赖
  Future<DependencyAnalysis> analyzeDependencies(int pid) async {
    final processDetail = await _processManager.getProcessDetail(pid);
    final modules = <DependencyModule>[];
    final missingDependencies = <String>[];
    String analysisResult = '分析完成';
    String recommendation = '';

    for (final module in processDetail.modules) {
      final isSystemModule = module.startsWith('C:\\Windows\\system32') ||
          module.startsWith('C:\\Windows\\SysWOW64');

      modules.add(DependencyModule(
        name: module,
        path: module,
        version: 'Unknown',
        company: isSystemModule ? 'Microsoft Corporation' : 'Unknown',
        description: isSystemModule ? '系统模块' : '第三方模块',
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

    if (!hasCriticalSystemModule) {
      missingDependencies.add('缺少关键系统模块');
      analysisResult = '分析完成，发现缺少关键依赖';
      recommendation = '该进程可能存在异常，建议终止';
    } else if (modules.length < 5) {
      recommendation = '进程依赖模块较少，可能为简单程序或异常程序';
    } else {
      recommendation = '进程依赖模块正常';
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

  // 生成进程报告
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
