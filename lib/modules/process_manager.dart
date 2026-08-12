// lib/modules/process_manager.dart v1.6.1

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

