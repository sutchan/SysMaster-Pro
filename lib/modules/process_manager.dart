import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:process_run/process_run.dart';
import './log_manager.dart' as log;

/// 进程优先级枚举
enum ProcessPriority {
  idle,
  belowNormal,
  normal,
  aboveNormal,
  high,
  realtime,
}

/// 进程树节点类
class ProcessNode {
  final ProcessInfo process;
  final List<ProcessNode> children;

  ProcessNode({
    required this.process,
    required this.children,
  });

  /// 获取所有子节点（递归）
  List<ProcessNode> getAllChildren() {
    final allChildren = <ProcessNode>[];
    for (final child in children) {
      allChildren.add(child);
      allChildren.addAll(child.getAllChildren());
    }
    return allChildren;
  }

  /// 获取节点总数（包含自身）
  int getTotalNodeCount() {
    int count = 1; // 自身
    for (final child in children) {
      count += child.getTotalNodeCount();
    }
    return count;
  }

  /// 获取总内存使用量（包含所有子节点）
  int getTotalMemoryUsage() {
    int totalMemory = process.memoryUsageMB;
    for (final child in children) {
      totalMemory += child.getTotalMemoryUsage();
    }
    return totalMemory;
  }

  @override
  String toString() {
    return 'ProcessNode{process: ${process.processName} (${process.processId}), '
        'children: ${children.length}}';
  }
}

/// 进程信息类
class ProcessInfo {
  final int processId;
  final String processName;
  final String executablePath;
  final int memoryUsageMB;
  final double cpuUsagePercent;
  final String userName;
  final DateTime startTime;
  final String description;
  final int parentProcessId;
  final String processState; // 'running' 或 'notResponding'

  ProcessInfo({
    required this.processId,
    required this.processName,
    required this.executablePath,
    required this.memoryUsageMB,
    required this.cpuUsagePercent,
    required this.userName,
    required this.startTime,
    required this.description,
    this.parentProcessId = 0,
    this.processState = ProcessState.running,
  });

  @override
  String toString() {
    return '''
进程ID: $processId
进程名: $processName
可执行路径: $executablePath
内存使用: ${memoryUsageMB}MB
CPU使用率: ${cpuUsagePercent.toStringAsFixed(1)}%
用户名: $userName
启动时间: $startTime
描述: $description
父进程ID: $parentProcessId
''';
  }
}

/// 进程管理器类
class ProcessState {
  static const String running = 'running';
  static const String notResponding = 'notResponding';
}

class ProcessManager {
  /// 构造函数
  ProcessManager() {
    log.LogManager.logInfo('进程管理器初始化', 'ProcessManager');
  }

  /// 获取运行中的进程列表
  Future<List<ProcessInfo>> getRunningProcesses() async {
    log.LogManager.logInfo('获取运行中的进程列表', 'ProcessManager');
    final processes = <ProcessInfo>[];

    try {
      if (!kIsWeb && platform.Platform.isWindows) {
        // 在Windows上获取进程信息
        processes.addAll(await _getWindowsProcesses());
      } else if (!kIsWeb && (platform.Platform.isLinux || platform.Platform.isMacOS)) {
        // 在Linux/Mac上获取进程信息
        processes.addAll(await _getUnixProcesses());
      }

      // 检测进程响应状态
      await _updateProcessStates(processes);

      log.LogManager.logInfo('成功获取到 ${processes.length} 个进程信息', 'ProcessManager');
    } catch (e) {
      log.LogManager.logError('获取进程列表失败: $e', 'ProcessManager');
    }

    return processes;
  }

  /// 更新进程响应状态
  Future<void> _updateProcessStates(List<ProcessInfo> processes) async {
    log.LogManager.logInfo('更新进程响应状态', 'ProcessManager');
    
    // 使用并发方式检测多个进程的响应状态，提高效率
    final futures = <Future<void>>[];
    
    for (final process in processes) {
      futures.add(Future(() async {
        try {
          final isNotResponding = await isProcessNotResponding(process.processId);
          if (isNotResponding == true) {
            // 创建新的ProcessInfo实例以更新状态
            final index = processes.indexOf(process);
            if (index != -1) {
              processes[index] = ProcessInfo(
                processId: process.processId,
                processName: process.processName,
                executablePath: process.executablePath,
                memoryUsageMB: process.memoryUsageMB,
                cpuUsagePercent: process.cpuUsagePercent,
                userName: process.userName,
                startTime: process.startTime,
                description: process.description,
                parentProcessId: process.parentProcessId,
                processState: ProcessState.notResponding,
              );
            }
          }
        } catch (e) {
          log.LogManager.logDebug('更新进程 $process.processId 状态失败: $e', 'ProcessManager');
        }
      }));
    }
    
    // 等待所有状态检测完成
    await Future.wait(futures);
  }

  /// 获取运行中的进程数量
  /// 为了效率，这个方法直接调用getRunningProcesses并返回结果的长度
  Future<int> getRunningProcessesCount() async {
    log.LogManager.logInfo('获取运行中的进程数量', 'ProcessManager');
    try {
      final processes = await getRunningProcesses();
      return processes.length;
    } catch (e) {
      log.LogManager.logError('获取进程数量失败: $e', 'ProcessManager');
      return 0; // 出错时返回0
    }
  }

  /// 获取Windows系统进程信息
  Future<List<ProcessInfo>> _getWindowsProcesses() async {
    final processes = <ProcessInfo>[];

    try {
      // 使用PowerShell获取更全面的进程信息，减少多次调用外部命令，并包含父进程ID
      final result = await runExecutableArguments('powershell', [
        '-Command',
        "Get-Process | Select-Object Id, Name, Path, WorkingSet, CPU, StartTime, Description, @{Name='ParentId'; Expression={\$_.Parent.Id}} | ConvertTo-Json -Depth 2"
      ]);

      // 解析JSON结果
      try {
        final jsonData = result.stdout.toString().trim();
        if (jsonData.isNotEmpty && jsonData != 'null') {
          final dynamic processesJson = jsonDecode(jsonData);
          if (processesJson is List) {
            for (final processJson in processesJson) {
              if (processJson is Map<String, dynamic>) {
                try {
                  final processId = processJson['Id'] as int;
                  final processName = processJson['Name'] as String;
                  final executablePath = processJson['Path'] as String? ?? '';
                  final workingSet = processJson['WorkingSet'] as int? ?? 0;
                  final cpu = processJson['CPU'] as num? ?? 0;
                  final startTimeStr = processJson['StartTime'] as String?;
                  final description =
                      processJson['Description'] as String? ?? '';
                  final parentProcessId = processJson['ParentId'] as int? ?? 0;

                  // 计算内存使用量（转换为MB）
                  final memoryUsageMB = (workingSet / (1024 * 1024)).round();

                  // 确保CPU使用率不为负
                  final cpuUsagePercent = (cpu < 0 ? 0 : cpu).toDouble();

                  // 处理启动时间
                  DateTime startTime;
                  if (startTimeStr != null && startTimeStr.isNotEmpty) {
                    try {
                      startTime = DateTime.parse(startTimeStr);
                    } catch (e) {
                      // 如果解析失败，使用当前时间作为默认值
                      startTime = DateTime.now();
                    }
                  } else {
                    startTime = DateTime.now();
                  }

                  // 添加进程信息到列表
                  processes.add(ProcessInfo(
                    processId: processId,
                    processName: processName,
                    executablePath: executablePath,
                    memoryUsageMB: memoryUsageMB,
                    cpuUsagePercent: cpuUsagePercent,
                    userName: '未知用户', // 在Windows上获取用户名需要额外的命令
                    startTime: startTime,
                    description: description,
                    parentProcessId: parentProcessId,
                  ));
                } catch (e) {
                  log.LogManager.logDebug(
                      '解析进程JSON失败: $processJson, 错误: $e', 'ProcessManager');
                }
              }
            }
          }
        }
      } catch (e) {
        log.LogManager.logError('解析进程JSON数据失败: $e', 'ProcessManager');
      }

      // 获取进程用户名（需要额外的PowerShell命令）
      try {
        // 使用更安全的方式构建PowerShell命令，避免字符串转义问题
        final script = '''
        Get-Process | 
        ForEach-Object {
          \$processId = \$_.Id
          \$ownerInfo = Get-WmiObject -Class Win32_Process -Filter "ProcessId=\$processId" | 
                      Select-Object -ExpandProperty GetOwner
          \$_.UserName = if (\$ownerInfo) { \$ownerInfo.User } else { '未知用户' }
          \$_ | Select-Object Id, UserName
        } | ConvertTo-Json -Depth 2
        ''';

        final usernameResult =
            await runExecutableArguments('powershell', ['-Command', script]);

        final usernameJsonData = usernameResult.stdout.toString().trim();
        if (usernameJsonData.isNotEmpty && usernameJsonData != 'null') {
          final dynamic usernameJson = jsonDecode(usernameJsonData);
          if (usernameJson is List) {
            final Map<int, String> pidToUsername = {};

            for (final item in usernameJson) {
              if (item is Map<String, dynamic>) {
                try {
                  final pid = item['Id'] as int;
                  final username = item['UserName'] as String? ?? '未知用户';
                  pidToUsername[pid] = username;
                } catch (e) {
                  log.LogManager.logDebug(
                      '解析用户名JSON失败: $item, 错误: $e', 'ProcessManager');
                }
              }
            }

            // 更新进程的用户名
            for (var process in processes) {
              if (pidToUsername.containsKey(process.processId)) {
                // 创建新的ProcessInfo实例以更新用户名
                final index = processes.indexOf(process);
                processes[index] = ProcessInfo(
                  processId: process.processId,
                  processName: process.processName,
                  executablePath: process.executablePath,
                  memoryUsageMB: process.memoryUsageMB,
                  cpuUsagePercent: process.cpuUsagePercent,
                  userName: pidToUsername[process.processId]!,
                  startTime: process.startTime,
                  description: process.description,
                );
              }
            }
          }
        }
      } catch (e) {
        log.LogManager.logError('获取进程用户名失败: $e', 'ProcessManager');
      }
    } catch (e) {
      log.LogManager.logError('获取Windows进程信息失败: $e', 'ProcessManager');
    }

    return processes;
  }

  /// 获取Unix/Linux/Mac系统进程信息
  Future<List<ProcessInfo>> _getUnixProcesses() async {
    final processes = <ProcessInfo>[];

    try {
      // 在Unix系统上，使用ps命令获取进程信息
      final result = await platform.runExecutableArguments('ps', [
        'aux',
      ]);

      // 获取父进程ID信息
      final ppidResult = await runExecutableArguments('ps', ['-eo', 'pid,ppid,comm']);
      final Map<int, int> processParentMap = {};
      
      if (ppidResult.exitCode == 0) {
        final ppidLines = ppidResult.stdout.toString().split('\n');
        for (final line in ppidLines) {
          if (line.trim().isEmpty) continue;
          final parts = line.trim().split(RegExp(r'\s+'));
          if (parts.length >= 2) {
            final pid = int.tryParse(parts[0]);
            final ppid = int.tryParse(parts[1]);
            if (pid != null && ppid != null) {
              processParentMap[pid] = ppid;
            }
          }
        }
      }

      final lines = result.stdout.toString().split('\n');
      for (var i = 1; i < lines.length; i++) {
        // 跳过标题行
        final line = lines[i].trim();
        if (line.isNotEmpty) {
          try {
            final parts = line.split(RegExp(r'\s+'));
            if (parts.length >= 11) {
              final userName = parts[0];
              final pid = int.parse(parts[1]);
              final cpuUsage = double.parse(parts[2]);
              final memoryUsageStr = parts[5];

              // 解析内存使用量
              int memoryUsageMB = 0;
              if (memoryUsageStr.endsWith('M')) {
                memoryUsageMB = int.parse(
                    memoryUsageStr.substring(0, memoryUsageStr.length - 1));
              } else if (memoryUsageStr.endsWith('G')) {
                memoryUsageMB = (double.parse(memoryUsageStr.substring(
                            0, memoryUsageStr.length - 1)) *
                        1024)
                    .round();
              } else {
                try {
                  memoryUsageMB = int.parse(memoryUsageStr);
                } catch (e) {
                  memoryUsageMB = 0;
                }
              }

              final processName = parts[10];
              final parentProcessId = processParentMap[pid] ?? 0;

              processes.add(ProcessInfo(
                processId: pid,
                processName: processName,
                executablePath: '', // ps aux不直接提供路径信息
                memoryUsageMB: memoryUsageMB,
                cpuUsagePercent: cpuUsage,
                userName: userName,
                startTime: DateTime.now(), // ps aux提供的时间格式需要额外解析
                description: '',
                parentProcessId: parentProcessId,
              ));
            }
          } catch (e) {
            log.LogManager.logDebug(
                '解析Unix进程信息失败: $line, 错误: $e', 'ProcessManager');
          }
        }
      }
    } catch (e) {
      log.LogManager.logError('获取Unix进程信息失败: $e', 'ProcessManager');
    }

    return processes;
  }

  /// 终止进程
  Future<bool> terminateProcess(int processId, {bool force = false}) async {
    log.LogManager.logInfo('终止进程ID: $processId, 强制: $force', 'ProcessManager');

    try {
      // 检查进程是否存在
      if (!await isProcessRunning(processId)) {
        log.LogManager.logWarning('进程ID: $processId 不存在或已终止', 'ProcessManager');
        return false;
      }

      // 检查是否为系统关键进程
      if (_isSystemCriticalProcess(processId)) {
        log.LogManager.logWarning('尝试终止系统关键进程: $processId', 'ProcessManager');
        return false;
      }

      if (!kIsWeb && platform.Platform.isWindows) {
        // 在Windows上终止进程
        return await _terminateWindowsProcess(processId, force);
      } else if (!kIsWeb && (platform.Platform.isLinux || platform.Platform.isMacOS)) {
        // 在Unix系统上终止进程
        return await _terminateUnixProcess(processId, force);
      }
    } catch (e) {
      log.LogManager.logError('终止进程失败: $e', 'ProcessManager');
    }

    return false;
  }

  /// 强制结束无响应进程
  Future<bool> forceTerminateUnresponsiveProcess(int processId) async {
    log.LogManager.logInfo('强制结束无响应进程ID: $processId', 'ProcessManager');

    try {
      // 检查进程是否为系统关键进程
      if (_isSystemCriticalProcess(processId)) {
        log.LogManager.logWarning('尝试强制终止系统关键进程: $processId', 'ProcessManager');
        return false;
      }

      if (!kIsWeb && platform.Platform.isWindows) {
        // 在Windows上使用taskkill命令强制结束无响应进程
        await runExecutableArguments('taskkill', [
          '/PID',
          processId.toString(),
          '/F',
          '/T'
        ]);
        log.LogManager.logInfo('Windows上强制结束无响应进程成功', 'ProcessManager');
      } else if (!kIsWeb && platform.Platform.isLinux) {
        // 在Linux上使用kill -9强制终止进程
        platform.Process.killPid(processId, platform.ProcessSignal.sigkill);
        // 等待进程终止
        await Future.delayed(const Duration(milliseconds: 500));
        log.LogManager.logInfo('Linux上强制结束无响应进程成功', 'ProcessManager');
      } else if (!kIsWeb && platform.Platform.isMacOS) {
        // 在macOS上使用kill -9强制终止进程
        platform.Process.killPid(processId, platform.ProcessSignal.sigkill);
        log.LogManager.logInfo('macOS上强制结束无响应进程成功', 'ProcessManager');
      }

      return true;
    } catch (e) {
      log.LogManager.logError('强制结束无响应进程失败: $e', 'ProcessManager');
      return false;
    }
  }

  /// 检测无响应进程
  Future<List<ProcessInfo>> detectUnresponsiveProcesses() async {
    log.LogManager.logInfo('检测无响应进程', 'ProcessManager');
    final unresponsiveProcesses = <ProcessInfo>[];

    try {
      if (!kIsWeb && platform.Platform.isWindows) {
        // 在Windows上使用PowerShell检测无响应进程
        final result = await runExecutableArguments('powershell', [
          '-Command',
          "Get-Process | Where-Object { !\$_.Responding } | Select-Object Id, ProcessName, Path, CPU, WorkingSet, StartTime, UserName | ConvertTo-Json"
        ]);

        final output = result.stdout.toString().trim();
        if (output.isNotEmpty) {
          final processesJson = json.decode(output);
          if (processesJson is List) {
            for (var process in processesJson) {
              // 将JSON数据转换为ProcessInfo对象
              final processId = process['Id'] ?? 0;
              
              // 获取完整进程信息
              final fullProcessInfo = await getProcessById(processId);
              if (fullProcessInfo != null) {
                unresponsiveProcesses.add(fullProcessInfo);
              }
            }
          }
        }
      } else if (!kIsWeb && platform.Platform.isLinux) {
        // Linux上的简单检测逻辑
        // 这里使用基本方法，实际实现可能需要更复杂的检测机制
        final processes = await getRunningProcesses();
        // 简化示例：检查CPU使用率异常高的进程
        for (var process in processes) {
          if (process.cpuUsagePercent > 90 && process.memoryUsageMB > 500) {
            unresponsiveProcesses.add(process);
          }
        }
      } else if (!kIsWeb && platform.Platform.isMacOS) {
        // macOS上使用ps命令获取进程状态
          final result = await platform.runExecutableArguments('ps', [
          '-eo',
          'pid,command,%cpu,rss,start,user,state'
        ]);

        final lines = result.stdout.toString().trim().split('\n');
        // 跳过标题行
        for (var i = 1; i < lines.length; i++) {
          final parts = lines[i].split(RegExp(r'\s+'));
          if (parts.length >= 7) {
            final processId = int.tryParse(parts[0]) ?? 0;
            final state = parts[6];
            
            // 检查进程状态是否可能表示无响应
            if (state.contains('T') || state.contains('Z')) {
              final fullProcessInfo = await getProcessById(processId);
              if (fullProcessInfo != null) {
                unresponsiveProcesses.add(fullProcessInfo);
              }
            }
          }
        }
      }
    } catch (e) {
      log.LogManager.logError('检测无响应进程失败: $e', 'ProcessManager');
    }

    log.LogManager.logInfo('发现 ${unresponsiveProcesses.length} 个无响应进程', 'ProcessManager');
    return unresponsiveProcesses;
  }

  /// 在Windows上终止进程
  Future<bool> _terminateWindowsProcess(int processId, bool force) async {
    try {
      await runExecutableArguments('powershell', [
        '-Command',
        force
            ? "Stop-Process -Id $processId -Force"
            : "Stop-Process -Id $processId"
      ]);

      // 检查进程是否还在运行
      return !await isProcessRunning(processId);
    } catch (e) {
      log.LogManager.logError('Windows终止进程失败: $e', 'ProcessManager');
      return false;
    }
  }

  /// 在Unix系统上终止进程
  Future<bool> _terminateUnixProcess(int processId, bool force) async {
    try {
      final signal = force ? 'KILL' : 'TERM';
      await runExecutableArguments('kill', [
        '-$signal',
        processId.toString(),
      ]);

      // 检查进程是否还在运行
      return !await isProcessRunning(processId);
    } catch (e) {
      log.LogManager.logError('Unix终止进程失败: $e', 'ProcessManager');
      return false;
    }
  }

  /// 检查进程是否正在运行
  Future<bool> isProcessRunning(int processId) async {
    try {
      if (!kIsWeb && platform.Platform.isWindows) {
        final checkResult = await runExecutableArguments('powershell', [
          '-Command',
          "Get-Process -Id $processId -ErrorAction SilentlyContinue | Measure-Object | Select-Object -ExpandProperty Count"
        ]);
        return int.tryParse(checkResult.stdout.toString().trim()) == 1;
      } else if (!kIsWeb && (platform.Platform.isLinux || platform.Platform.isMacOS)) {
        // 在Unix系统上，检查/proc/$pid目录是否存在
        final processDir = Directory('/proc/$processId');
        return await processDir.exists();
      }
    } catch (e) {
      log.LogManager.logError('检查进程是否运行失败: $e', 'ProcessManager');
    }
    return false;
  }

  /// 获取进程优先级
  Future<int?> getProcessPriority(int processId) async {
    log.LogManager.logInfo('获取进程ID: $processId 的优先级', 'ProcessManager');

    try {
      if (!kIsWeb && platform.Platform.isWindows) {
        final result = await runExecutableArguments('powershell', [
          '-Command',
          "Get-CimInstance Win32_Process -Filter 'ProcessId = $processId' | Select-Object -ExpandProperty Priority"
        ]);
        return int.tryParse(result.stdout.toString().trim());
      } else if (!kIsWeb && (platform.Platform.isLinux || platform.Platform.isMacOS)) {
        final reniceResult = await runExecutableArguments('renice', [
          '-n',
          '0',
          '-p',
          processId.toString(),
        ]);
        // 解析renice输出获取优先级
        final output = reniceResult.stdout.toString().trim();
        final match = RegExp(r'priority changed to (-?\d+)').firstMatch(output);
        if (match != null && match.groupCount >= 1) {
          return int.tryParse(match.group(1)!);
        }
      }
    } catch (e) {
      log.LogManager.logError('获取进程优先级失败: $e', 'ProcessManager');
    }

    return null;
  }

  /// 检测进程是否无响应
  Future<bool?> isProcessNotResponding(int processId) async {
    log.LogManager.logInfo('检测进程ID: $processId 是否无响应', 'ProcessManager');

    try {
      if (!kIsWeb && platform.Platform.isWindows) {
        // 在Windows上使用PowerShell检查进程是否响应
        final script = '''
          try {
            \$process = Get-Process -Id $processId -ErrorAction Stop
            return !(\$process.Responding)
          } catch {
            return \$false
          }
        ''';
        
        final result = await runExecutableArguments('powershell', [
          '-Command',
          script
        ]);
        
        log.LogManager.logDebug('Windows进程响应状态检查结果: ${result.stdout}', 'ProcessManager');
        return result.stdout.toString().trim().toLowerCase() == 'true';
      } else if (!kIsWeb && (platform.Platform.isLinux || platform.Platform.isMacOS)) {
        // Unix/Linux没有直接的无响应检测API
        // 这里使用一个启发式方法：检查进程状态
        final result = await runExecutableArguments('ps', [
          '-o', 'stat=',
          '-p', processId.toString()
        ]);
        
        final status = result.stdout.toString().trim();
        log.LogManager.logDebug('Unix进程状态: $status', 'ProcessManager');
        
        // 检查进程状态中是否包含'D'标记(D代表不可中断睡眠，通常表示进程阻塞)
        return status.contains('D');
      }
    } catch (e) {
      log.LogManager.logError('检测进程响应状态失败: $e', 'ProcessManager');
    }

    return null;
  }

  /// 强制终止进程
  Future<bool> forceTerminateProcess(int processId) async {
    log.LogManager.logInfo('强制终止进程ID: $processId', 'ProcessManager');

    try {
      // 检查是否为系统关键进程
      if (_isSystemCriticalProcess(processId)) {
        log.LogManager.logWarning('尝试强制终止系统关键进程: $processId', 'ProcessManager');
        return false;
      }

      if (!kIsWeb && platform.Platform.isWindows) {
        // 在Windows上使用PowerShell的Stop-Process -Force命令
        final result = await runExecutableArguments('powershell', [
          '-Command',
          'Stop-Process -Id $processId -Force -ErrorAction Stop'
        ]);
        
        log.LogManager.logInfo('Windows强制终止进程结果: 退出码 ${result.exitCode}', 'ProcessManager');
        return result.exitCode == 0;
      } else if (!kIsWeb && (platform.Platform.isLinux || platform.Platform.isMacOS)) {
        // 在Unix系统上使用kill -9强制终止进程
        final result = await runExecutableArguments('kill', [
          '-9',
          processId.toString()
        ]);
        
        log.LogManager.logInfo('Unix强制终止进程结果: 退出码 ${result.exitCode}', 'ProcessManager');
        return result.exitCode == 0;
      }
    } catch (e) {
      log.LogManager.logError('强制终止进程失败: $e', 'ProcessManager');
    }

    return false;
  }

  /// 设置进程优先级
  Future<bool> setProcessPriority(int processId, ProcessPriority priority) async {
    log.LogManager.logInfo('设置进程ID: $processId 的优先级为: $priority', 'ProcessManager');

    try {
      // 检查进程是否存在
      if (!await isProcessRunning(processId)) {
        log.LogManager.logWarning('进程ID: $processId 不存在或已终止', 'ProcessManager');
        return false;
      }

      // 检查是否为系统关键进程
      if (_isSystemCriticalProcess(processId)) {
        log.LogManager.logWarning('尝试修改系统关键进程优先级: $processId', 'ProcessManager');
        return false;
      }

      if (!kIsWeb && platform.Platform.isWindows) {
        return await _setWindowsProcessPriority(processId, priority);
      } else if (!kIsWeb && (platform.Platform.isLinux || platform.Platform.isMacOS)) {
        return await _setUnixProcessPriority(processId, priority);
      }
    } catch (e) {
      log.LogManager.logError('设置进程优先级失败: $e', 'ProcessManager');
    }

    return false;
  }

  /// 在Windows上设置进程优先级
  Future<bool> _setWindowsProcessPriority(int processId, ProcessPriority priority) async {
    try {
      // Windows优先级常量
      final Map<ProcessPriority, int> priorityValues = {
        ProcessPriority.idle: 64,
        ProcessPriority.belowNormal: 16384,
        ProcessPriority.normal: 32,
        ProcessPriority.aboveNormal: 32768,
        ProcessPriority.high: 128,
        ProcessPriority.realtime: 256,
      };

      final priorityValue = priorityValues[priority]!;

      // 使用PowerShell设置进程优先级
      await runExecutableArguments('powershell', [
        '-Command',
        "\$process = Get-Process -Id $processId; \$process.PriorityClass = [System.Diagnostics.ProcessPriorityClass]$priorityValue; \$process.PriorityClass"
      ]);

      log.LogManager.logInfo('成功设置Windows进程优先级', 'ProcessManager');
      return true;
    } catch (e) {
      log.LogManager.logError('Windows设置进程优先级失败: $e', 'ProcessManager');
      return false;
    }
  }

  /// 在Unix系统上设置进程优先级
  Future<bool> _setUnixProcessPriority(int processId, ProcessPriority priority) async {
    try {
      // Unix优先级值 (nice值)
      final Map<ProcessPriority, int> priorityValues = {
        ProcessPriority.idle: 19,      // 最低优先级
        ProcessPriority.belowNormal: 10,
        ProcessPriority.normal: 0,
        ProcessPriority.aboveNormal: -5,
        ProcessPriority.high: -10,
        ProcessPriority.realtime: -20,  // 最高优先级
      };

      final priorityValue = priorityValues[priority]!;

      // 使用renice命令设置优先级
      await runExecutableArguments('renice', [
        '-n',
        priorityValue.toString(),
        '-p',
        processId.toString(),
      ]);

      log.LogManager.logInfo('成功设置Unix进程优先级', 'ProcessManager');
      return true;
    } catch (e) {
      log.LogManager.logError('Unix设置进程优先级失败: $e', 'ProcessManager');
      return false;
    }
  }

  /// 根据进程ID获取进程信息
  Future<ProcessInfo?> getProcessById(int processId) async {
    log.LogManager.logInfo('获取进程ID: $processId 的详细信息', 'ProcessManager');

    try {
      final processes = await getRunningProcesses();
      return processes.firstWhere(
        (process) => process.processId == processId,
        orElse: () => throw StateError('进程不存在'),
      );
    } catch (e) {
      log.LogManager.logError('获取进程信息失败: $e', 'ProcessManager');
      return null;
    }
  }

  /// 根据进程名称获取进程列表
  Future<List<ProcessInfo>> getProcessesByName(String processName) async {
    log.LogManager.logInfo('获取进程名称为: $processName 的进程列表', 'ProcessManager');

    try {
      final processes = await getRunningProcesses();
      return processes
          .where((process) => process.processName
              .toLowerCase()
              .contains(processName.toLowerCase()))
          .toList();
    } catch (e) {
      log.LogManager.logError('根据名称获取进程列表失败: $e', 'ProcessManager');
      return [];
    }
  }

  /// 终止指定名称的所有进程
  Future<int> terminateProcessesByName(String processName,
      {bool force = false}) async {
    log.LogManager.logInfo(
        '终止进程名称为: $processName 的所有进程, 强制: $force', 'ProcessManager');

    try {
      // 检查是否为系统关键进程
      if (_isSystemCriticalProcessName(processName)) {
        log.LogManager.logWarning('尝试终止系统关键进程: $processName', 'ProcessManager');
        return 0;
      }

      final processes = await getProcessesByName(processName);
      int terminatedCount = 0;

      for (final process in processes) {
        final success = await terminateProcess(process.processId, force: force);
        if (success) {
          terminatedCount++;
        }
      }

      log.LogManager.logInfo(
          '成功终止了 $terminatedCount 个名为 $processName 的进程', 'ProcessManager');
      return terminatedCount;
    } catch (e) {
      log.LogManager.logError('终止进程名为 $processName 的进程失败: $e', 'ProcessManager');
      return 0;
    }
  }

  /// 获取系统资源占用最高的N个进程
  Future<List<ProcessInfo>> getTopProcessesByMemoryUsage(
      {int count = 10}) async {
    log.LogManager.logInfo('获取内存占用最高的 $count 个进程', 'ProcessManager');

    try {
      final processes = await getRunningProcesses();
      processes.sort((a, b) => b.memoryUsageMB.compareTo(a.memoryUsageMB));

      return processes.take(count).toList();
    } catch (e) {
      log.LogManager.logError('获取内存占用最高的进程失败: $e', 'ProcessManager');
      return [];
    }
  }

  /// 获取系统资源占用最高的N个进程（按CPU）
  Future<List<ProcessInfo>> getTopProcessesByCpuUsage({int count = 10}) async {
    log.LogManager.logInfo('获取CPU占用最高的 $count 个进程', 'ProcessManager');

    try {
      final processes = await getRunningProcesses();
      processes.sort((a, b) => b.cpuUsagePercent.compareTo(a.cpuUsagePercent));

      return processes.take(count).toList();
    } catch (e) {
      log.LogManager.logError('获取CPU占用最高的进程失败: $e', 'ProcessManager');
      return [];
    }
  }

  /// 检查是否为系统关键进程
  bool _isSystemCriticalProcess(int processId) {
    // 系统关键进程通常PID较小
    if (processId < 1000) {
      return true;
    }
    return false;
  }

  /// 检查是否为系统关键进程名称
  bool _isSystemCriticalProcessName(String processName) {
    final lowerName = processName.toLowerCase();
    // 系统关键进程名称列表
    final criticalProcessNames = [
      'System',
      'smss.exe',
      'csrss.exe',
      'wininit.exe',
      'services.exe',
      'lsass.exe',
      'svchost.exe',
      'explorer.exe',
      'taskmgr.exe'
    ];

    return criticalProcessNames.any((name) =>
        lowerName == name.toLowerCase() ||
        lowerName.contains(name.toLowerCase().replaceAll('.exe', '')));
  }

  /// 构建进程树结构
  Future<List<ProcessNode>> buildProcessTree() async {
    log.LogManager.logInfo('开始构建进程树', 'ProcessManager');
    
    try {
      final processes = await getRunningProcesses();
      final processMap = <int, ProcessInfo>{};
      final nodes = <int, ProcessNode>{};
      final rootNodes = <ProcessNode>[];

      // 创建进程ID到进程信息的映射
      for (final process in processes) {
        processMap[process.processId] = process;
      }

      // 创建所有进程节点
      for (final process in processes) {
        nodes[process.processId] = ProcessNode(
          process: process,
          children: [],
        );
      }

      // 构建父子关系
      for (final process in processes) {
        final node = nodes[process.processId]!;
        
        // 查找父进程
        final parentProcess = processMap[process.parentProcessId];
        if (parentProcess != null) {
          final parentNode = nodes[process.parentProcessId];
          if (parentNode != null) {
            parentNode.children.add(node);
          } else {
            // 如果找不到父节点，作为根节点
            rootNodes.add(node);
          }
        } else {
          // 没有父进程或父进程不存在，作为根节点
          rootNodes.add(node);
        }
      }

      // 按进程ID排序
      rootNodes.sort((a, b) => a.process.processId.compareTo(b.process.processId));
      
      log.LogManager.logInfo('进程树构建完成，共${rootNodes.length}个根进程', 'ProcessManager');
      return rootNodes;
    } catch (e) {
      log.LogManager.logError('构建进程树失败: $e', 'ProcessManager');
      return [];
    }
  }

  /// 获取指定进程的子进程
  Future<List<ProcessInfo>> getChildProcesses(int parentProcessId) async {
    log.LogManager.logInfo('获取父进程ID: $parentProcessId 的子进程', 'ProcessManager');
    
    try {
      final processes = await getRunningProcesses();
      final childProcesses = processes
          .where((process) => process.parentProcessId == parentProcessId)
          .toList();
      
      log.LogManager.logInfo('找到${childProcesses.length}个子进程', 'ProcessManager');
      return childProcesses;
    } catch (e) {
      log.LogManager.logError('获取子进程失败: $e', 'ProcessManager');
      return [];
    }
  }

  /// 递归终止进程及其所有子进程
  Future<int> terminateProcessTree(int processId, {bool force = false}) async {
    log.LogManager.logInfo('递归终止进程树，根进程ID: $processId, 强制: $force', 'ProcessManager');
    
    int terminatedCount = 0;
    
    try {
      // 首先获取所有子进程
      final childProcesses = await getChildProcesses(processId);
      
      // 递归终止子进程
      for (final childProcess in childProcesses) {
        terminatedCount += await terminateProcessTree(childProcess.processId, force: force);
      }
      
      // 最后终止父进程
      final success = await terminateProcess(processId, force: force);
      if (success) {
        terminatedCount++;
      }
      
      log.LogManager.logInfo('进程树终止完成，共终止$terminatedCount个进程', 'ProcessManager');
      return terminatedCount;
    } catch (e) {
      log.LogManager.logError('终止进程树失败: $e', 'ProcessManager');
      return terminatedCount;
    }
  }
}
