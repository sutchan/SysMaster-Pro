import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' if (dart.library.html) 'dart:html' as io;
import 'dart:io' if (dart.library.html) 'dart:html' as platform;
import 'package:process_run/process_run.dart' as pr;
import './log_manager.dart';

/// 进程优先级枚举
enum ProcessPriority {
  idle,
  belowNormal,
  normal,
  aboveNormal,
  high,
  realtime,
}

/// 进程节点类，用于构建进程树结构
class ProcessNode {
  final ProcessInfo process;
  final List<ProcessNode> children;

  ProcessNode({
    required this.process,
    required this.children,
  });

  /// 获取所有子进程节点
  List<ProcessNode> getAllChildren() {
    final allChildren = <ProcessNode>[];
    for (final child in children) {
      allChildren.add(child);
      allChildren.addAll(child.getAllChildren());
    }
    return allChildren;
  }

  /// 获取节点总数（包含当前节点和所有子节点）
  int getTotalNodeCount() {
    int count = 1; // 当前节点
    for (final child in children) {
      count += child.getTotalNodeCount();
    }
    return count;
  }

  /// 获取总内存使用量（包含当前进程和所有子进程）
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
    this.processState = 'running',
  });

  @override
  String toString() {
    return '''
进程ID: $processId
进程名称: $processName
可执行路径: $executablePath
内存使用: ${memoryUsageMB}MB
CPU使用率: ${cpuUsagePercent.toStringAsFixed(1)}%
用户名: $userName
启动时间: $startTime
描述: $description
父进程ID: $parentProcessId
进程状态: $processState
''';
  }
}

/// 进程状态常量
class ProcessState {
  static const String running = 'running';
  static const String notResponding = 'notResponding';
}

class ProcessManager {
  /// 初始化进程管理器
  ProcessManager() {
    LogManager.logInfo('初始化进程管理器', 'ProcessManager');
  }

  /// 获取当前运行的所有进程列表
  Future<List<ProcessInfo>> getRunningProcesses() async {
    LogManager.logInfo('开始获取运行中的进程列表', 'ProcessManager');
    final processes = <ProcessInfo>[];

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // Windows平台获取进程列表
        processes.addAll(await _getWindowsProcesses());
      } else if (!kIsWeb && (io.Platform.isLinux || io.Platform.isMacOS)) {
        // Linux/Mac平台获取进程列表
        processes.addAll(await _getUnixProcesses());
      }

      // 更新进程状态（响应/无响应）
      await _updateProcessStates(processes);

      LogManager.logInfo('成功获取到 ${processes.length} 个运行中的进程', 'ProcessManager');
    } catch (e) {
      LogManager.logError('获取运行进程列表失败: $e', 'ProcessManager');
    }

    return processes;
  }

  /// 更新进程状态（响应/无响应）
  Future<void> _updateProcessStates(List<ProcessInfo> processes) async {
    LogManager.logInfo('开始更新进程状态', 'ProcessManager');
    
    // 使用异步并行处理提高性能
    final futures = <Future<void>>[];
    
    for (final process in processes) {
      futures.add(Future(() async {
        try {
          final isNotResponding = await isProcessNotResponding(process.processId);
          if (isNotResponding == true) {
            // 创建新的ProcessInfo对象更新状态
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
            LogManager.logDebug('更新进程 $process.processId 状态失败: $e', 'ProcessManager');
          }
      }));
    }
    
    // 等待所有异步任务完成
    await Future.wait(futures);
  }

  /// 获取运行中的进程数量
  /// 注意：此方法直接调用getRunningProcesses，会获取完整进程列表后再统计数量
  Future<int> getRunningProcessesCount() async {
    LogManager.logInfo('开始获取运行中的进程数量', 'ProcessManager');
    try {
      final processes = await getRunningProcesses();
      return processes.length;
    } catch (e) {
      LogManager.logError('获取运行进程数量失败: $e', 'ProcessManager');
      return 0; // 获取失败时返回0
    }
  }

  /// 获取Windows系统的进程列表
  Future<List<ProcessInfo>> _getWindowsProcesses() async {
    final processes = <ProcessInfo>[];

    try {
      // 使用PowerShell获取进程信息，包含基本信息和父进程ID
      final result = await pr.runExecutableArguments('powershell', [
        '-Command',
        "Get-Process | Select-Object Id, Name, Path, WorkingSet, CPU, StartTime, Description, @{Name='ParentId'; Expression={\$_.Parent.Id}} | ConvertTo-Json -Depth 2"
      ]);

      // 鐟欙絾鐎絁SON缂佹挻鐏?      try {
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

                  // 璁＄畻鍐呭瓨使用閲?杞崲涓篗B)
                  final memoryUsageMB = (workingSet / (1024 * 1024)).round();

                  // 纭繚CPU使用鐜囦笉涓鸿礋
                  final cpuUsagePercent = (cpu < 0 ? 0 : cpu).toDouble();

                  // 处理启动时间
                  DateTime startTime;
                  if (startTimeStr != null && startTimeStr.isNotEmpty) {
                    try {
                      startTime = DateTime.parse(startTimeStr);
                    } catch (e) {
                      // 解析时间失败时使用当前时间作为默认值
                      startTime = DateTime.now();
                    }
                  } else {
                    startTime = DateTime.now();
                  }

                  // 濞ｈ濮炴潻娑氣柤娣団剝浼呴崚鏉垮灙鐞?                  processes.add(ProcessInfo(
                    processId: processId,
                    processName: processName,
                    executablePath: executablePath,
                    memoryUsageMB: memoryUsageMB,
                    cpuUsagePercent: cpuUsagePercent,
                    userName: '未知用户', // Windows平台暂时使用默认值，后续会更新
                    startTime: startTime,
                    description: description,
                    parentProcessId: parentProcessId,
                  ));
                } catch (e) {
                  LogManager.logDebug(
                      '解析进程JSON数据失败: $processJson, 错误: $e', 'ProcessManager');
                }
              }
            }
          }
        }
      } catch (e) {
        LogManager.logError('解析进程JSON数据失败: $e', 'ProcessManager');
      }

      // 获取进程的用户名信息，需要额外的PowerShell命令
      try {
        // 使用另一个PowerShell命令获取进程的用户名信息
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
            await pr.runExecutableArguments('powershell', ['-Command', script]);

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
                  LogManager.logDebug(
                      '解析用户信息JSON数据失败: $item, 错误: $e', 'ProcessManager');
                }
              }
            }

            // 更新进程的用户名信息
            for (var process in processes) {
              if (pidToUsername.containsKey(process.processId)) {
                // 创建新的ProcessInfo对象更新用户名信息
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
        LogManager.logError('获取进程用户名信息失败: $e', 'ProcessManager');
      }
    } catch (e) {
      LogManager.logError('获取Windows进程列表失败: $e', 'ProcessManager');
    }

    return processes;
  }

  /// 获取Unix/Linux/Mac系统的进程列表
  Future<List<ProcessInfo>> _getUnixProcesses() async {
    final processes = <ProcessInfo>[];

    try {
      // Unix系统使用ps命令获取进程信息
      final result = await pr.runExecutableArguments('ps', [
        'aux',
      ]);

      // 获取进程父进程ID信息
      final ppidResult = await pr.runExecutableArguments('ps', ['-eo', 'pid,ppid,comm']);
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
              
              // 解析内存使用量（支持不同单位：M/G/K）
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
                      // ps aux命令输出的是KB单位
                  final memoryUsageKB = int.parse(memoryUsageStr);
                  memoryUsageMB = (memoryUsageKB / 1024).round();
                } catch (e) {
                  memoryUsageMB = 0;
                }
              }

              // 获取进程名称
              String processName = parts[10];
              
              // 对于非Web平台处理命令行参数
              String fullCommand = '';
              if (parts.length > 10) {
                fullCommand = parts.sublist(10).join(' ');
                // 从完整命令中提取进程名称
                if (fullCommand.contains('/')) {
                  final pathParts = fullCommand.split('/');
                  processName = pathParts.last;
                } else if (fullCommand.contains(' ')) {
                  processName = fullCommand.split(' ')[0];
                }
              }
              
              final parentProcessId = processParentMap[pid] ?? 0;
              
              // 获取更详细的进程信息：可执行文件路径、启动时间和描述
              String executablePath = '';
              DateTime startTime = DateTime.now();
              String description = '';
              
              try {
                // 获取进程的可执行文件路径 - MacOS使用ps -o comm=
                if (io.Platform.isMacOS) {
                  final pathResult = await pr.runExecutableArguments('ps', [
                    '-o', 'comm=',
                    '-p', pid.toString()
                  ]);
                  executablePath = pathResult.stdout.toString().trim();
                  
                  // 如果comm=输出不包含路径，尝试使用lsof获取完整路径
                  if (!executablePath.contains('/')) {
                    final lsofResult = await pr.runExecutableArguments('lsof', [
                      '-p', pid.toString(),
                      '-Fn'
                    ]);
                    final lsofOutput = lsofResult.stdout.toString();
                    // 查找与进程名称匹配的文件路径
                    final lines = lsofOutput.split('\n');
                    for (final lsofLine in lines) {
                      if (lsofLine.startsWith('n')) {
                        final path = lsofLine.substring(1);
                        if (path.endsWith(processName)) {
                          executablePath = path;
                          break;
                        }
                      }
                    }
                  }
                }
                
                // 获取进程启动时间 - 使用ps -o lstart
                final startResult = await pr.runExecutableArguments('ps', [
                  '-o', 'lstart=',
                  '-p', pid.toString()
                ]);
                final startStr = startResult.stdout.toString().trim();
                if (startStr.isNotEmpty) {
                  // 解析ps命令输出的启动时间字符串
                  // 格式示例: "Wed May 17 10:30:00 2023"
                  try {
                    final dateParts = startStr.split(' ');
                    if (dateParts.length >= 5) {
                      final month = _getMonthNumber(dateParts[1]);
                      final day = int.parse(dateParts[2]);
                      final timeParts = dateParts[3].split(':');
                      final year = int.parse(dateParts[4]);
                      
                      if (month != null && timeParts.length >= 2) {
                        startTime = DateTime(
                          year,
                          month,
                          day,
                          int.parse(timeParts[0]),
                          int.parse(timeParts[1]),
                          timeParts.length > 2 ? int.parse(timeParts[2]) : 0
                        );
                      }
                    }
                  } catch (e) {
                    LogManager.logDebug('解析进程启动时间错误: $e', 'ProcessManager');
                  }
                }
                
                // 根据可执行文件路径生成进程描述，MacOS应用程序使用更友好的名称
                if (executablePath.isNotEmpty) {
                  description = executablePath;
                  // MacOS应用程序尝试获取显示名称
                  if (io.Platform.isMacOS && executablePath.contains('.app/')) {
                    try {
                      final appPath = executablePath.split('.app/')[0] + '.app';
                      final mdlsResult = await pr.runExecutableArguments('mdls', [
                        '-name', 'kMDItemDisplayName',
                        '-raw', appPath
                      ]);
                      final displayName = mdlsResult.stdout.toString().trim();
                      if (displayName.isNotEmpty) {
                        description = displayName;
                      }
                    } catch (e) {
                      // 获取应用程序显示名称失败时，使用默认描述
                    }
                  }
                }
              } catch (e) {
                LogManager.logDebug('获取进程详细信息失败: $e', 'ProcessManager');
              }

              processes.add(ProcessInfo(
                processId: pid,
                processName: processName,
                executablePath: executablePath,
                memoryUsageMB: memoryUsageMB,
                cpuUsagePercent: cpuUsage,
                userName: userName,
                startTime: startTime,
                description: description,
                parentProcessId: parentProcessId,
              ));
            }
          } catch (e) {
            LogManager.logDebug(
                '解析Unix进程信息错误: $line, 错误: $e', 'ProcessManager');
          }
        }
      }
    } catch (e) {
      LogManager.logError('获取Unix进程信息错误: $e', 'ProcessManager');
    }

    return processes;
  }
  
  /// 将月份名称转换为月份数字
  int? _getMonthNumber(String monthName) {
    final monthMap = {
      'Jan': 1,
      'Feb': 2,
      'Mar': 3,
      'Apr': 4,
      'May': 5,
      'Jun': 6,
      'Jul': 7,
      'Aug': 8,
      'Sep': 9,
      'Oct': 10,
      'Nov': 11,
      'Dec': 12,
    };
    return monthMap[monthName];
  }

  /// 终止指定进程
  Future<bool> terminateProcess(int processId, {bool force = false}) async {
    LogManager.logInfo('终止进程ID: $processId, 强制模式: $force', 'ProcessManager');

    try {
      // 检查进程是否正在运行
      if (!await isProcessRunning(processId)) {
        LogManager.logWarning('进程ID: $processId 已不在运行状态', 'ProcessManager');
        return false;
      }

      // 检查是否为系统关键进程
      if (_isSystemCriticalProcess(processId)) {
        LogManager.logWarning('尝试终止系统关键进程: $processId', 'ProcessManager');
        return false;
      }

      if (!kIsWeb && io.Platform.isWindows) {
        // Windows平台终止进程
        return await _terminateWindowsProcess(processId, force);
      } else if (!kIsWeb && (io.Platform.isLinux || io.Platform.isMacOS)) {
        // Unix平台终止进程
        return await _terminateUnixProcess(processId, force);
      }
    } catch (e) {
      LogManager.logError('终止进程失败: $e', 'ProcessManager');
    }

    return false;
  }

  /// 强制终止无响应的僵尸进程
  Future<bool> forceTerminateUnresponsiveProcess(int processId) async {
    LogManager.logInfo('强制终止无响应进程ID: $processId', 'ProcessManager');

    try {
      // 妫€娴嬨儴绻樼粙瀣Ц閸氾缚璐熺化鑽ょ埠閸忔娊鏁潻娑氣柤
      if (_isSystemCriticalProcess(processId)) {
        LogManager.logWarning('鐏忔繆鐦鍝勫煑缂佸牊顒涚化鑽ょ埠閸忔娊鏁潻娑氣柤: $processId', 'ProcessManager');
        return false;
      }

      if (!kIsWeb && io.Platform.isWindows) {
        // Windows平台使用taskkill命令强制终止进程及其子进程
        await pr.runExecutableArguments('taskkill', [
          '/PID',
          processId.toString(),
          '/F',
          '/T'
        ]);
        LogManager.logInfo('Windows平台已成功强制终止进程', 'ProcessManager');
      } else if (!kIsWeb && io.Platform.isLinux) {
        // Linux平台使用kill -9强制终止进程
        io.Process.killPid(processId, io.ProcessSignal.sigkill);
        // 等待进程终止
        await Future.delayed(const Duration(milliseconds: 500));
        LogManager.logInfo('Linux平台已成功强制终止进程', 'ProcessManager');
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // macOS平台使用kill -9强制终止进程
        io.Process.killPid(processId, io.ProcessSignal.sigkill);
        LogManager.logInfo('macOS平台已成功强制终止进程', 'ProcessManager');
      }

      return true;
    } catch (e) {
      LogManager.logError('强制终止无响应进程失败: $e', 'ProcessManager');
      return false;
    }
  }

  /// 检测无响应进程
  Future<List<ProcessInfo>> detectUnresponsiveProcesses() async {
    LogManager.logInfo('检测无响应进程', 'ProcessManager');
    final unresponsiveProcesses = <ProcessInfo>[];

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // Windows平台使用PowerShell检测无响应进程        final result = await pr.runExecutableArguments('powershell', [
          '-Command',
          "Get-Process | Where-Object { !\$_.Responding } | Select-Object Id, ProcessName, Path, CPU, WorkingSet, StartTime, UserName | ConvertTo-Json"
        ]);

        final output = result.stdout.toString().trim();
        if (output.isNotEmpty) {
          final processesJson = json.decode(output);
          if (processesJson is List) {
            for (var process in processesJson) {
              // 解析JSON数据创建ProcessInfo对象              final processId = process['Id'] ?? 0;
              
              // 获取完整的进程信息              final fullProcessInfo = await getProcessById(processId);
              if (fullProcessInfo != null) {
                unresponsiveProcesses.add(fullProcessInfo);
              }
            }
          }
        }
      } else if (!kIsWeb && io.Platform.isLinux) {
        // Linux平台使用CPU和内存使用率判断进程是否无响应
        // 注：Linux没有直接检测无响应进程的API，使用高CPU和内存使用率作为判断依据        final processes = await getRunningProcesses();
        // 对于消耗大量资源的进程，检查CPU使用率是否超过阈值        for (var process in processes) {
          if (process.cpuUsagePercent > 90 && process.memoryUsageMB > 500) {
            unresponsiveProcesses.add(process);
          }
        }
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // macOS平台使用ps命令检测进程状态          final result = await pr.runExecutableArguments('ps', [
          '-eo',
          'pid,command,%cpu,rss,start,user,state'
        ]);

        final lines = result.stdout.toString().trim().split('\n');
        // 跳过标题行        for (var i = 1; i < lines.length; i++) {
          final parts = lines[i].split(RegExp(r'\s+'));
          if (parts.length >= 7) {
            final processId = int.tryParse(parts[0]) ?? 0;
            final state = parts[6];
            
            // 检查进程状态是否为停止(T)或僵尸(Z)状态            if (state.contains('T') || state.contains('Z')) {
              final fullProcessInfo = await getProcessById(processId);
              if (fullProcessInfo != null) {
                unresponsiveProcesses.add(fullProcessInfo);
              }
            }
          }
        }
      }
    } catch (e) {
      LogManager.logError('检测无响应进程失败: $e', 'ProcessManager');
    }

    LogManager.logInfo('发现 ${unresponsiveProcesses.length} 个无响应进程', 'ProcessManager');
    return unresponsiveProcesses;
  }

  /// Windows平台终止进程  Future<bool> _terminateWindowsProcess(int processId, bool force) async {
    try {
      await pr.runExecutableArguments('powershell', [
        '-Command',
        force
            ? "Stop-Process -Id $processId -Force"
            : "Stop-Process -Id $processId"
      ]);

      // 检查进程是否已终止      return !await isProcessRunning(processId);
    } catch (e) {
      LogManager.logError('Windows终止进程失败: $e', 'ProcessManager');
      return false;
    }
  }

  /// Unix平台终止进程  Future<bool> _terminateUnixProcess(int processId, bool force) async {
    try {
      final signal = force ? 'KILL' : 'TERM';
      await pr.runExecutableArguments('kill', [
        '-$signal',
        processId.toString(),
      ]);

      // 检查进程是否已终止      return !await isProcessRunning(processId);
    } catch (e) {
      LogManager.logError('Unix终止进程失败: $e', 'ProcessManager');
      return false;
    }
  }

  /// 检查进程是否无响应
  Future<bool> isProcessNotResponding(int processId) async {
    LogManager.logInfo('检查进程ID: $processId 是否无响应', 'ProcessManager');
    
    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // Windows平台使用PowerShell检查进程响应状态        final result = await pr.runExecutableArguments('powershell', [
          '-Command',
          "\$process = Get-Process -Id $processId -ErrorAction SilentlyContinue; if (\$process) { \$process.Responding -eq \$false } else { \$false }"
        ]);
        
        final output = result.stdout.toString().trim().toLowerCase();
        return output == 'true';
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // MacOS平台使用AppleScript检查应用程序响应状态
        // 仅对GUI应用程序有效，命令行进程无法检测响应状态        try {
          // 检查进程是否正在运行          if (!await isProcessRunning(processId)) {
            return false;
          }
          
          // 获取进程名称
          final nameResult = await pr.runExecutableArguments('ps', [
            '-o', 'comm=',
            '-p', processId.toString()
          ]);
          final processName = nameResult.stdout.toString().trim();
          
          // 使用AppleScript检查应用程序UI响应状态
          // 注：仅对具有UI界面的应用程序有效，后台进程无法通过此方式检测          final appleScript = '''
            tell application "System Events"
              set appList to name of every application process whose background only is false
              if "$processName" is in appList then
                set notRespondingApps to name of every application process whose background only is false and not responding is true
                return "$processName" is in notRespondingApps
              else
                return false
              end if
            end tell
          ''';
          
          final scriptResult = await pr.runExecutableArguments('osascript', [
            '-e', appleScript
          ]);
          
          return scriptResult.stdout.toString().trim().toLowerCase() == 'true';
        } catch (e) {
            // AppleScript检测失败时，使用ps命令检查进程状态          final stateResult = await pr.runExecutableArguments('ps', [
            '-o', 'state=',
            '-p', processId.toString()
          ]);
          
          final state = stateResult.stdout.toString().trim();
          // 检查进程状态是否为停止(T)或僵尸(Z)状态
          return state.contains('T') || state.contains('Z');
        }
      } else if (!kIsWeb && io.Platform.isLinux) {
          // Linux平台特殊处理
          // 对于非GUI进程使用ps命令
          // 工具使用ps命令
          final stateResult = await pr.runExecutableArguments('ps', [
          '-o', 'state=',
          '-p', processId.toString()
        ]);
        
        final state = stateResult.stdout.toString().trim();
          // 检查进程状态是否为停止(T)或僵尸(Z)状态
        return state.contains('T') || state.contains('Z');
      }
    } catch (e) {
      LogManager.logDebug('检查进程无响应状态失败: $e', 'ProcessManager');
    }
    
    return false;
  }

  /// 检查进程是否正在运行  Future<bool> isProcessRunning(int processId) async {
    try {
      if (!kIsWeb && io.Platform.isWindows) {
        final checkResult = await pr.runExecutableArguments('powershell', [
          '-Command',
          "Get-Process -Id $processId -ErrorAction SilentlyContinue | Measure-Object | Select-Object -ExpandProperty Count"
        ]);
        return int.tryParse(checkResult.stdout.toString().trim()) == 1;
      } else if (!kIsWeb && (io.Platform.isLinux || io.Platform.isMacOS)) {
        // Unix平台使用检查/proc/$pid目录是否存在        final processDir = Directory('/proc/$processId');
        return await processDir.exists();
      }
    } catch (e) {
      LogManager.logError('检查进程运行状态失败: $e', 'ProcessManager');
    }
    return false;
  }

  /// 获取进程优先级  Future<int?> getProcessPriority(int processId) async {
    LogManager.logInfo('获取进程ID: $processId 的优先级', 'ProcessManager');

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        final result = await pr.runExecutableArguments('powershell', [
          '-Command',
          "Get-CimInstance Win32_Process -Filter 'ProcessId = $processId' | Select-Object -ExpandProperty Priority"
        ]);
        return int.tryParse(result.stdout.toString().trim());
      } else if (!kIsWeb && (io.Platform.isLinux || io.Platform.isMacOS)) {
        final reniceResult = await pr.runExecutableArguments('renice', [
          '-n',
          '0',
          '-p',
          processId.toString(),
        ]);
        // 解析renice命令输出获取当前优先级        final output = reniceResult.stdout.toString().trim();
        final match = RegExp(r'priority changed to (-?\d+)').firstMatch(output);
        if (match != null && match.groupCount >= 1) {
          return int.tryParse(match.group(1)!);
        }
      }
    } catch (e) {
      LogManager.logError('获取进程优先级失败: $e', 'ProcessManager');
    }

    return null;
  }

  // 检查是否为系统关键进程

  /// 强制终止进程  Future<bool> forceTerminateProcess(int processId) async {
    LogManager.logInfo('强制终止进程ID: $processId', 'ProcessManager');

    try {
      // 检查是否为系统关键进程
      if (_isSystemCriticalProcess(processId)) {
        LogManager.logWarning('尝试强制终止系统关键进程: $processId', 'ProcessManager');
        return false;
      }

      if (!kIsWeb && io.Platform.isWindows) {
        // Windows平台使用PowerShell的Stop-Process -Force命令        final result = await pr.runExecutableArguments('powershell', [
          '-Command',
          'Stop-Process -Id $processId -Force -ErrorAction Stop'
        ]);
        
        LogManager.logInfo('Windows强制终止进程结果: 退出码 ${result.exitCode}', 'ProcessManager');
        return result.exitCode == 0;
      } else if (!kIsWeb && (io.Platform.isLinux || io.Platform.isMacOS)) {
        // Unix平台使用kill -9强制终止进程        final result = await pr.runExecutableArguments('kill', [
          '-9',
          processId.toString()
        ]);
        
        LogManager.logInfo('Unix强制终止进程结果: 退出码 ${result.exitCode}', 'ProcessManager');
        return result.exitCode == 0;
      }
    } catch (e) {
      LogManager.logError('强制终止进程失败: $e', 'ProcessManager');
    }

    return false;
  }

  /// 设置进程优先级  Future<bool> setProcessPriority(int processId, ProcessPriority priority) async {
    LogManager.logInfo('设置进程ID: $processId 的优先级为: $priority', 'ProcessManager');

    try {
      // 检查进程是否正在运行      if (!await isProcessRunning(processId)) {
        LogManager.logWarning('进程ID: $processId 已不在运行状态', 'ProcessManager');
        return false;
      }

      // 检查是否为系统关键进程      if (_isSystemCriticalProcess(processId)) {
        LogManager.logWarning('尝试修改系统关键进程的优先级: $processId', 'ProcessManager');
        return false;
      }

      if (!kIsWeb && io.Platform.isWindows) {
        return await _setWindowsProcessPriority(processId, priority);
      } else if (!kIsWeb && (io.Platform.isLinux || io.Platform.isMacOS)) {
        return await _setUnixProcessPriority(processId, priority);
      }
    } catch (e) {
      LogManager.logError('设置进程优先级失败: $e', 'ProcessManager');
    }

    return false;
  }

  /// Windows平台设置进程优先级
  Future<bool> _setWindowsProcessPriority(int processId, ProcessPriority priority) async {
    try {
      // Windows娴兼ê鍘涚痪褍鐖堕柌?      final Map<ProcessPriority, int> priorityValues = {
        ProcessPriority.idle: 64,
        ProcessPriority.belowNormal: 16384,
        ProcessPriority.normal: 32,
        ProcessPriority.aboveNormal: 32768,
        ProcessPriority.high: 128,
        ProcessPriority.realtime: 256,
      };

      final priorityValue = priorityValues[priority]!;

      // 使用PowerShell设置鏉╂稓鈻兼导妯哄帥缁?      await pr.runExecutableArguments('powershell', [
        '-Command',
        "\$process = Get-Process -Id $processId; \$process.PriorityClass = [System.Diagnostics.ProcessPriorityClass]$priorityValue; \$process.PriorityClass"
      ]);

      LogManager.logInfo('成功设置Windows鏉╂稓鈻兼导妯哄帥缁?, 'ProcessManager');
      return true;
    } catch (e) {
      LogManager.logError('Windows设置鏉╂稓鈻兼导妯哄帥缁狙冦亼鐠? $e', 'ProcessManager');
      return false;
    }
  }

  /// 閸︹晳nix缁崵绮烘稉濠咁啎缂冾喛绻樼粙瀣╃喘閸忓牏楠?  Future<bool> _setUnixProcessPriority(int processId, ProcessPriority priority) async {
    try {
      // Unix娴兼ê鍘涚痪褍鈧?(nice閸?
      final Map<ProcessPriority, int> priorityValues = {
        ProcessPriority.idle: 19,      // 閺堚偓娴ｅ簼绱崗鍫㈤獓
        ProcessPriority.belowNormal: 10,
        ProcessPriority.normal: 0,
        ProcessPriority.aboveNormal: -5,
        ProcessPriority.high: -10,
        ProcessPriority.realtime: -20,  // 閺堚偓妤傛ü绱崗鍫㈤獓
      };

      final priorityValue = priorityValues[priority]!;

      // 使用renice閸涙垝鎶よ缃导妯哄帥缁?      await pr.runExecutableArguments('renice', [
        '-n',
        priorityValue.toString(),
        '-p',
        processId.toString(),
      ]);

      LogManager.logInfo('成功设置Unix鏉╂稓鈻兼导妯哄帥缁?, 'ProcessManager');
      return true;
    } catch (e) {
      LogManager.logError('Unix设置鏉╂稓鈻兼导妯哄帥缁狙冦亼鐠? $e', 'ProcessManager');
      return false;
    }
  }

  /// 閺嶈宓佹潻娑氣柤ID閼惧嘲褰囨潻娑氣柤娣団剝浼?  Future<ProcessInfo?> getProcessById(int processId) async {
    LogManager.logInfo('閼惧嘲褰囨潻娑氣柤ID: $processId 閻ㄥ嫯顕涚紒鍡曚繆閹?, 'ProcessManager');

    try {
      final processes = await getRunningProcesses();
      return processes.firstWhere(
        (process) => process.processId == processId,
        orElse: () => throw StateError('鏉╂稓鈻兼稉宥呯摠閸?),
      );
    } catch (e) {
      LogManager.logError('閼惧嘲褰囨潻娑氣柤娣団剝浼呴敊璇? $e', 'ProcessManager');
      return null;
    }
  }

  /// 閺嶈宓佹潻娑氣柤閸氬秶袨閼惧嘲褰囨潻娑氣柤閸掓銆?  Future<List<ProcessInfo>> getProcessesByName(String processName) async {
    LogManager.logInfo('閼惧嘲褰囨潻娑氣柤閸氬秶袨娑? $processName 閻ㄥ嫯绻樼粙瀣灙鐞?, 'ProcessManager');

    try {
      final processes = await getRunningProcesses();
      return processes
          .where((process) => process.processName
              .toLowerCase()
              .contains(processName.toLowerCase()))
          .toList();
    } catch (e) {
      LogManager.logError('閺嶈宓侀崥宥囆為懢宄板絿鏉╂稓鈻奸崚妤勩€冮敊璇? $e', 'ProcessManager');
      return [];
    }
  }

  /// 缂佸牊顒涢幐鍥х暰閸氬秶袨閻ㄥ嫭澧嶉張澶庣箻缁?  Future<int> terminateProcessesByName(String processName,
      {bool force = false}) async {
    LogManager.logInfo(
        '缂佸牊顒涙潻娑氣柤閸氬秶袨娑? $processName 閻ㄥ嫭澧嶉張澶庣箻缁? 瀵搫鍩? $force', 'ProcessManager');

    try {
      // 妫€娴嬨儲妲搁崥锔胯礋缁崵绮洪崗鎶芥暛鏉╂稓鈻?      if (_isSystemCriticalProcessName(processName)) {
        LogManager.logWarning('鐏忔繆鐦紒鍫燁剾缁崵绮洪崗鎶芥暛鏉╂稓鈻? $processName', 'ProcessManager');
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

      LogManager.logInfo(
          '成功终止 $terminatedCount 个名称为 $processName 的进程', 'ProcessManager');
      return terminatedCount;
    } catch (e) {
      LogManager.logError('终止名称为 $processName 的进程失败: $e', 'ProcessManager');
      return 0;
    }
  }

  /// 获取内存占用最高的进程列表
  Future<List<ProcessInfo>> getTopProcessesByMemoryUsage(
      {int count = 10}) async {
    LogManager.logInfo('获取内存占用最高的 $count 个进程', 'ProcessManager');

    try {
      final processes = await getRunningProcesses();
      processes.sort((a, b) => b.memoryUsageMB.compareTo(a.memoryUsageMB));

      return processes.take(count).toList();
    } catch (e) {
      LogManager.logError('获取内存占用最高的进程失败: $e', 'ProcessManager');
      return [];
    }
  }

  /// 获取CPU占用最高的进程列表
  Future<List<ProcessInfo>> getTopProcessesByCpuUsage({int count = 10}) async {
    LogManager.logInfo('获取CPU占用最高的 $count 个进程', 'ProcessManager');

    try {
      final processes = await getRunningProcesses();
      processes.sort((a, b) => b.cpuUsagePercent.compareTo(a.cpuUsagePercent));

      return processes.take(count).toList();
    } catch (e) {
      LogManager.logError('获取CPU占用最高的进程失败: $e', 'ProcessManager');
      return [];
    }
  }

  /// 检查是否为系统关键进程
  bool _isSystemCriticalProcess(int processId) {
    // 系统关键进程的PID通常较小
    if (processId < 1000) {
      return true;
    }
    return false;
  }

  /// 根据名称检查是否为系统关键进程
  bool _isSystemCriticalProcessName(String processName) {
    final lowerName = processName.toLowerCase();
    
    // 系统关键进程名称列表 - 涵盖Windows、macOS和Linux平台
    final criticalProcessNames = [
      // Windows系统关键进程      'System',
      'smss.exe',
      'csrss.exe',
      'wininit.exe',
      'services.exe',
      'lsass.exe',
      'svchost.exe',
      'explorer.exe',
      'taskmgr.exe',
      // MacOS系统关键进程      'launchd',
      'kernel_task',
      'launchservicesd',
      'WindowServer',
      'coreaudiod',
      'systemstats',
      'securityd',
      'discoveryd',
      'mds_stores',
      'loginwindow',
      // Linux系统关键进程      'init',
      'systemd',
      'udevd',
      'kernel',
      'kthreadd',
      'rcu_gp',
      'rcu_par_gp'
    ];

    return criticalProcessNames.any((name) =>
        lowerName == name.toLowerCase() ||
        lowerName.contains(name.toLowerCase().replaceAll('.exe', '')));
  }

  /// 閺嬪嫬缂撴潻娑氣柤閺嶆垹绮ㄩ弸?  Future<List<ProcessNode>> buildProcessTree() async {
    LogManager.logInfo('瀵偓婵鐎楦跨箻缁嬪鐖?, 'ProcessManager');
    
    try {
      final processes = await getRunningProcesses();
      final processMap = <int, ProcessInfo>{};
      final nodes = <int, ProcessNode>{};
      final rootNodes = <ProcessNode>[];

      // 先将所有进程ID映射到进程对象
      for (final process in processes) {
        processMap[process.processId] = process;
      }

      // 为每个进程创建节点      for (final process in processes) {
        nodes[process.processId] = ProcessNode(
          process: process,
          children: [],
        );
      }

      // 构建进程树结构      for (final process in processes) {
        final node = nodes[process.processId]!;
        
        // 查找父进程        final parentProcess = processMap[process.parentProcessId];
        if (parentProcess != null) {
          final parentNode = nodes[process.parentProcessId];
          if (parentNode != null) {
            parentNode.children.add(node);
          } else {
            // 父进程不存在，将此节点作为根节点            rootNodes.add(node);
          }
        } else {
          // 没有父进程，将此节点作为根节点
          rootNodes.add(node);
        }
      }

      // 根节点按进程ID排序      rootNodes.sort((a, b) => a.process.processId.compareTo(b.process.processId));
      
      LogManager.logInfo('成功构建进程树，包含 ${rootNodes.length} 个根进程', 'ProcessManager');
      return rootNodes;
    } catch (e) {
      LogManager.logError('构建进程树失败: $e', 'ProcessManager');
      return [];
    }
  }

  /// 获取指定父进程ID的所有子进程  Future<List<ProcessInfo>> getChildProcesses(int parentProcessId) async {
    LogManager.logInfo('获取父进程ID: $parentProcessId 的子进程', 'ProcessManager');
    
    try {
      final processes = await getRunningProcesses();
      final childProcesses = processes
          .where((process) => process.parentProcessId == parentProcessId)
          .toList();
      
      LogManager.logInfo('找到 ${childProcesses.length} 个子进程', 'ProcessManager');
      return childProcesses;
    } catch (e) {
      LogManager.logError('获取子进程失败: $e', 'ProcessManager');
      return [];
    }
  }

  /// 终止整个进程树，包括所有子进程和父进程
  Future<int> terminateProcessTree(int processId, {bool force = false}) async {
    LogManager.logInfo('终止进程树，进程ID: $processId, 强制终止: $force', 'ProcessManager');
    
    int terminatedCount = 0;
    
    try {
      // 获取所有子进程
      final childProcesses = await getChildProcesses(processId);
      
      // 递归终止所有子进程      for (final childProcess in childProcesses) {
        terminatedCount += await terminateProcessTree(childProcess.processId, force: force);
      }
      
      // 最后终止父进程      final success = await terminateProcess(processId, force: force);
      if (success) {
        terminatedCount++;
      }
      
      LogManager.logInfo('成功终止进程树中的 $terminatedCount 个进程', 'ProcessManager');
      return terminatedCount;
    } catch (e) {
      LogManager.logError('终止进程树失败: $e', 'ProcessManager');
      return terminatedCount;
    }
  }
}
\n\n

