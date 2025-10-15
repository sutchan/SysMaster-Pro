import 'dart:async';
import 'dart:io';
import 'package:process_run/process_run.dart';
import '../modules/log_manager.dart';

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

  ProcessInfo({
    required this.processId,
    required this.processName,
    required this.executablePath,
    required this.memoryUsageMB,
    required this.cpuUsagePercent,
    required this.userName,
    required this.startTime,
    required this.description,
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
''';
  }
}

/// 进程管理器类
class ProcessManager {
  /// 构造函数
  ProcessManager() {
    LogManager.logInfo('进程管理器初始化', 'ProcessManager');
  }
  
  /// 获取运行中的进程列表
  Future<List<ProcessInfo>> getRunningProcesses() async {
    LogManager.logInfo('获取运行中的进程列表', 'ProcessManager');
    final processes = <ProcessInfo>[];
    
    try {
      if (Platform.isWindows) {
        // 在Windows上获取进程信息
        processes.addAll(await _getWindowsProcesses());
      } else if (Platform.isLinux || Platform.isMacOS) {
        // 在Linux/Mac上获取进程信息
        processes.addAll(await _getUnixProcesses());
      }
      
      LogManager.logInfo('成功获取到 ${processes.length} 个进程信息', 'ProcessManager');
    } catch (e) {
      LogManager.logError('获取进程列表失败: $e', 'ProcessManager');
    }
    
    return processes;
  }
  
  /// 获取运行中的进程数量
  /// 为了效率，这个方法直接调用getRunningProcesses并返回结果的长度
  Future<int> getRunningProcessesCount() async {
    LogManager.logInfo('获取运行中的进程数量', 'ProcessManager');
    try {
      final processes = await getRunningProcesses();
      return processes.length;
    } catch (e) {
      LogManager.logError('获取进程数量失败: $e', 'ProcessManager');
      return 0; // 出错时返回0
    }
  }
  
  /// 获取Windows系统进程信息
  Future<List<ProcessInfo>> _getWindowsProcesses() async {
    final processes = <ProcessInfo>[];
    
    try {
      // 使用PowerShell获取详细进程信息
      // 使用简化的PowerShell命令获取进程信息
      final result = await runExecutableArguments('powershell', [
        '-Command',
        "Get-CimInstance Win32_Process | Select-Object ProcessId, Name, ExecutablePath, WorkingSetSize | ConvertTo-Json -Depth 2"
      ]);

      // 解析JSON结果
      try {
        final jsonData = result.stdout.toString().trim();
        if (jsonData.isNotEmpty && jsonData != 'null') {
          // 使用更安全的方法解析JSON数据
          // 在实际应用中应该使用dart:convert包进行JSON解析
          // 这里简化了实现，实际应该更复杂地处理PowerShell的输出
          
          // 使用tasklist命令作为备选方案获取更多进程
          final tasklistResult = await runExecutableArguments('tasklist', ['/FO', 'CSV', '/NH']);
          final lines = tasklistResult.stdout.toString().split('\n');
          
          for (final line in lines) {
            if (line.trim().isEmpty) continue;
            
            final parts = line.split(',').map((part) => part.replaceAll('"', '')).toList();
            if (parts.length >= 5) {
              final processName = parts[0].trim();
              final processIdStr = parts[1].trim();
              final memoryUsageStr = parts[4].trim().replaceAll(',', '');
              
              try {
                final processId = int.parse(processIdStr);
                final memoryUsage = int.parse(memoryUsageStr) ~/ 1024; // 转换为KB
                
                // 使用更详细的wmic命令获取额外信息
                final wmicResult = await runExecutableArguments('wmic', [
                  'process', 'where', "ProcessId=$processId", 
                  'get', 'ExecutablePath,Description,Name,ProcessId,WorkingSetSize', 
                  '/format:list'
                ]);
                
                String executablePath = '';
                String description = '';
                final wmicLines = wmicResult.stdout.toString().split('\n');
                for (final wmicLine in wmicLines) {
                  if (wmicLine.startsWith('ExecutablePath=')) {
                    executablePath = wmicLine.substring('ExecutablePath='.length).trim();
                  } else if (wmicLine.startsWith('Description=')) {
                    description = wmicLine.substring('Description='.length).trim();
                  }
                }
                
                // 尝试获取进程启动时间（使用PowerShell）
                DateTime startTime = DateTime.now();
                try {
                  final startTimeResult = await runExecutableArguments('powershell', [
                    '-Command',
                    "(Get-Process -Id $processId).StartTime.ToString('yyyy-MM-ddTHH:mm:ss')"
                  ]);
                  final startTimeStr = startTimeResult.stdout.toString().trim();
                  if (startTimeStr.isNotEmpty && !startTimeStr.contains('Cannot find a process')) {
                    startTime = DateTime.parse(startTimeStr);
                  }
                } catch (_) {
                  // 忽略解析错误
                }
                
                // 尝试获取用户名
                String userName = 'Unknown';
                try {
                  final userResult = await runExecutableArguments('powershell', [
                    '-Command',
                    "(Get-CimInstance -Class Win32_Process -Filter \"ProcessId=$processId\") | Invoke-CimMethod -MethodName GetOwner | Select-Object -ExpandProperty User"
                  ]);
                  final userStr = userResult.stdout.toString().trim();
                  if (userStr.isNotEmpty) {
                    userName = userStr;
                  }
                } catch (_) {
                  // 忽略解析错误
                }
                
                // 尝试获取CPU使用率（简单估算）
                double cpuUsage = 0.0;
                try {
                  final cpuResult = await runExecutableArguments('powershell', [
                    '-Command',
                    "\$process = Get-Process -Id $processId; \$cpuTime = \$process.TotalProcessorTime.TotalSeconds; Start-Sleep -Milliseconds 100; \$process = Get-Process -Id $processId; \$newCpuTime = \$process.TotalProcessorTime.TotalSeconds; \$cpuUsage = ((\$newCpuTime - \$cpuTime) / 0.1) / \$env:NUMBER_OF_PROCESSORS * 100; \$cpuUsage.ToString('0.0')"
                  ]);
                  final cpuStr = cpuResult.stdout.toString().trim();
                  if (cpuStr.isNotEmpty && double.tryParse(cpuStr) != null) {
                    cpuUsage = double.parse(cpuStr);
                  }
                } catch (_) {
                  // 忽略解析错误
                }
                
                processes.add(ProcessInfo(
                  processId: processId,
                  processName: processName,
                  executablePath: executablePath,
                  memoryUsageMB: memoryUsage ~/ 1024, // 转换为MB
                  cpuUsagePercent: cpuUsage,
                  userName: userName,
                  startTime: startTime,
                  description: description.isEmpty ? processName : description,
                ));
              } catch (e) {
                LogManager.logDebug('解析进程信息失败: $line, 错误: $e', 'ProcessManager');
                // 忽略解析错误的行
              }
            }
          }
        }
      } catch (e) {
        LogManager.logError('解析PowerShell返回的JSON数据失败: $e', 'ProcessManager');
        // 继续使用tasklist命令作为备选方案
        rethrow;
      }
      
    } catch (e) {
      LogManager.logError('获取Windows进程信息失败: $e', 'ProcessManager');
      // 回退方案：使用更简单的tasklist命令
      try {
        final result = await runExecutableArguments('tasklist', ['/FO', 'CSV', '/NH']);
        final lines = result.stdout.toString().split('\n');
        
        for (final line in lines) {
          if (line.trim().isEmpty) continue;
          
          final parts = line.split(',');
          if (parts.length >= 5) {
            final processName = parts[0].replaceAll('"', '').trim();
            final processIdStr = parts[1].replaceAll('"', '').trim();
            final memoryUsageStr = parts[4].replaceAll('"', '').trim().replaceAll(',', '');
            
            try {
              final processId = int.parse(processIdStr);
              final memoryUsage = int.parse(memoryUsageStr) ~/ 1024; // 转换为KB
              
              processes.add(ProcessInfo(
                processId: processId,
                processName: processName,
                executablePath: '',
                memoryUsageMB: memoryUsage ~/ 1024, // 转换为MB
                cpuUsagePercent: 0.0,
                userName: '',
                startTime: DateTime.now(),
                description: '',
              ));
            } catch (_) {
              // 忽略解析错误的行
            }
          }
        }
      } catch (innerError) {
        LogManager.logError('使用tasklist命令获取进程信息也失败: $innerError', 'ProcessManager');
      }
    }
    
    return processes;
  }
  
  /// 获取Unix/Linux系统进程信息
  Future<List<ProcessInfo>> _getUnixProcesses() async {
    final processes = <ProcessInfo>[];
    
    try {
      // 使用ps命令获取进程信息
      final result = await runExecutableArguments('ps', ['-eo', 'pid,comm,rss,%cpu,user,start_time,args', '--no-headers']);
      final lines = result.stdout.toString().split('\n');
      
      for (final line in lines) {
        if (line.trim().isEmpty) continue;
        
        final parts = line.trim().split(RegExp(r'\s+'));
        if (parts.length >= 7) {
          try {
            final processId = int.parse(parts[0]);
            final processName = parts[1];
            final memoryUsage = int.parse(parts[2]) ~/ 1024; // RSS in KB, convert to MB
            final cpuUsage = double.parse(parts[3]);
            final userName = parts[4];
            final startTime = _parseUnixProcessStartTime(parts[5]);
            
            processes.add(ProcessInfo(
              processId: processId,
              processName: processName,
              executablePath: parts[6],
              memoryUsageMB: memoryUsage,
              cpuUsagePercent: cpuUsage,
              userName: userName,
              startTime: startTime,
              description: '',
            ));
          } catch (_) {
            // 忽略解析错误的行
          }
        }
      }
    } catch (e) {
      LogManager.logError('获取Unix进程信息失败: $e', 'ProcessManager');
    }
    
    return processes;
  }
  
  /// 解析Unix进程的启动时间
  DateTime _parseUnixProcessStartTime(String startTimeStr) {
    // 简化实现，实际应该更复杂地解析ps命令返回的时间格式
    final now = DateTime.now();
    
    if (startTimeStr.contains(':')) {
      // 今天的时间格式 HH:MM
      final parts = startTimeStr.split(':');
      if (parts.length == 2) {
        try {
          final hour = int.parse(parts[0]);
          final minute = int.parse(parts[1]);
          return DateTime(now.year, now.month, now.day, hour, minute);
        } catch (_) {
          // 忽略解析错误
        }
      }
    } else if (startTimeStr.length == 5 && RegExp(r'^\d{2}-\d{2}$').hasMatch(startTimeStr)) {
      // 今年的日期格式 MM-DD
      final parts = startTimeStr.split('-');
      if (parts.length == 2) {
        try {
          final month = int.parse(parts[0]);
          final day = int.parse(parts[1]);
          return DateTime(now.year, month, day);
        } catch (_) {
          // 忽略解析错误
        }
      }
    }
    
    // 默认返回当前时间
    return now;
  }
  
  /// 根据进程ID获取进程信息
  Future<ProcessInfo?> getProcessById(int processId) async {
    LogManager.logDebug('获取进程ID为 $processId 的进程信息', 'ProcessManager');
    
    try {
      final processes = await getRunningProcesses();
      return processes.firstWhere((process) => process.processId == processId);
    } catch (e) {
      LogManager.logError('获取进程ID为 $processId 的进程信息失败: $e', 'ProcessManager');
      return null;
    }
  }
  
  /// 根据进程名获取进程列表
  Future<List<ProcessInfo>> getProcessesByName(String processName) async {
    LogManager.logDebug('获取进程名为 $processName 的进程列表', 'ProcessManager');
    
    try {
      final processes = await getRunningProcesses();
      return processes
          .where((process) => process.processName.toLowerCase().contains(processName.toLowerCase()))
          .toList();
    } catch (e) {
      LogManager.logError('获取进程名为 $processName 的进程列表失败: $e', 'ProcessManager');
      return [];
    }
  }
  
  /// 终止进程
  Future<bool> terminateProcess(int processId, {bool force = false}) async {
    LogManager.logInfo('终止进程ID: $processId, 强制: $force', 'ProcessManager');

    try {
      // 安全检查：防止终止系统关键进程
      if (await _isSystemCriticalProcess(processId)) {
        LogManager.logWarning('尝试终止系统关键进程ID: $processId，操作被拒绝', 'ProcessManager');
        return false;
      }

      if (Platform.isWindows) {
        final result = await runExecutableArguments('taskkill', ['/PID', processId.toString(), force ? '/F' : '']);
        return result.exitCode == 0;
      } else if (Platform.isLinux || Platform.isMacOS) {
        final signal = force ? 'SIGKILL' : 'SIGTERM';
        final result = await runExecutableArguments('kill', ['-$signal', processId.toString()]);
        return result.exitCode == 0;
      }
    } catch (e) {
      LogManager.logError('终止进程ID: $processId 失败: $e', 'ProcessManager');
    }

    return false;
  }
  
  /// 检查进程是否为系统关键进程（私有辅助方法）
  Future<bool> _isSystemCriticalProcess(int processId) async {
    try {
      final process = await getProcessById(processId);
      if (process == null) return false;
      
      // 系统关键进程名称列表
      final criticalProcessNames = [
        'System', 'smss.exe', 'csrss.exe', 'wininit.exe', 
        'services.exe', 'lsass.exe', 'svchost.exe', 
        'explorer.exe', 'taskmgr.exe'
      ];
      
      return criticalProcessNames.contains(process.processName);
    } catch (e) {
      LogManager.logError('检查进程是否为系统关键进程时出错: $e', 'ProcessManager');
      return false;
    }
  }
  
  /// 根据进程名终止所有匹配的进程
  Future<int> terminateProcessesByName(String processName, {bool force = false}) async {
    LogManager.logInfo('终止进程名为: $processName 的所有进程, 强制: $force', 'ProcessManager');
    
    try {
      // 安全检查：防止批量终止系统关键进程
      final criticalProcessNames = [
        'System', 'smss.exe', 'csrss.exe', 'wininit.exe', 
        'services.exe', 'lsass.exe', 'svchost.exe', 
        'explorer.exe', 'taskmgr.exe'
      ];
      
      if (criticalProcessNames.any((name) => name.toLowerCase().contains(processName.toLowerCase()))) {
        LogManager.logWarning('尝试终止包含系统关键进程的进程组: $processName，操作被拒绝', 'ProcessManager');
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
      
      LogManager.logInfo('成功终止了 $terminatedCount 个名为 $processName 的进程', 'ProcessManager');
      return terminatedCount;
    } catch (e) {
      LogManager.logError('终止进程名为 $processName 的进程失败: $e', 'ProcessManager');
      return 0;
    }
  }
  
  /// 获取系统资源占用最高的N个进程
  Future<List<ProcessInfo>> getTopProcessesByMemoryUsage({int count = 10}) async {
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
  
  /// 获取系统资源占用最高的N个进程（按CPU）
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
}