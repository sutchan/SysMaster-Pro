/// 文件名: process_manager.dart

/// 版本: 1.0.8

/// 更新日期: 2025-12-03

/// 作者: Sut

/// 描述: 进程管理模块，用于获取和管理系统进程

import 'dart:async';

import 'dart:io';

import '../models/process_info.dart';

import '../modules/log_manager.dart';

import '../utils/custom_error.dart';

/// 进程管理模块，用于获取和管理系统进程

/// 实现了单例模式，提供进程列表获取、终止、优先级调整等功能

class ProcessManager {

  static final ProcessManager _instance = ProcessManager._internal();

  final LogManager _logManager = LogManager();

  // 工厂构造函数，返回单例实例

  factory ProcessManager() {

    return _instance;

  }

  // 私有构造函数

  ProcessManager._internal();

  // 监控定时器

  Timer? _monitorTimer;

  static const int _defaultMonitorInterval = 2000;

  int _monitorInterval = _defaultMonitorInterval;

  // 监控数据流

  final StreamController<List<ProcessInfo>> _processListStream =

      StreamController<List<ProcessInfo>>.broadcast();

  // 资源使用统计数据流

  final StreamController<ProcessResourceStats> _resourceStatsStream =

      StreamController<ProcessResourceStats>.broadcast();

  /// 初始化进程管理模块

  Future<void> initialize(

      {int monitorInterval = _defaultMonitorInterval}) async {

    await _logManager.logInfo(

        'Initializing process manager...', 'ProcessManager');

    _monitorInterval = monitorInterval;

    // 开始监控

    _startMonitoring();

    await _logManager.logInfo(

        'Process manager initialized successfully', 'ProcessManager');

  }

  /// 开始监控进程信息

  void _startMonitoring() {

    if (_monitorTimer != null) {

      _monitorTimer?.cancel();

    }

    _monitorTimer =

        Timer.periodic(Duration(milliseconds: _monitorInterval), (timer) {

      _updateProcessData();

    });

    // 初始更新

    _updateProcessData();

  }

  /// 更新进程数据

  Future<void> _updateProcessData() async {

    try {

      // 获取进程列表

      final processes = await getProcesses();

      // 发送进程列表到数据流

      _processListStream.add(processes);

      // 计算资源使用统计

      final stats = _calculateResourceStats(processes);

      // 发送资源使用统计到数据流

      _resourceStatsStream.add(stats);

    } catch (e) {

      await _logManager.logError(

          'Failed to update process data: $e', 'ProcessManager');

    }

  }

  /// 计算资源使用统计

  ProcessResourceStats _calculateResourceStats(List<ProcessInfo> processes) {

    int totalProcesses = processes.length;

    int runningProcesses =

        processes.where((p) => p.status == ProcessStatus.running).length;

    double totalCpuUsage = processes.fold(0.0, (sum, p) => sum + p.cpuUsage);

    int totalMemoryUsage = processes.fold(0, (sum, p) => sum + p.memoryUsage);

    // 这里获取系统总内存和可用内存

    // 由于这需要额外的系统调用，我们可以从系统信息监控模块获取

    // 暂时使用模拟数据

    int totalMemory = 16 * 1024 * 1024 * 1024; // 16GB

    int availableMemory = totalMemory - totalMemoryUsage;

    return ProcessResourceStats(

      totalProcesses: totalProcesses,

      runningProcesses: runningProcesses,

      totalCpuUsage: totalCpuUsage,

      totalMemoryUsage: totalMemoryUsage,

      availableMemory: availableMemory,

      totalMemory: totalMemory,

    );

  }

  /// 获取系统进程列表

  /// 返回当前系统所有进程的基本信息

  Future<List<ProcessInfo>> getProcesses() async {

    try {

      // 使用wmic获取进程列表

      final result = await Process.run(

          'wmic',

          [

            'process',

            'get',

            'ProcessId,Name,ExecutablePath,WorkingSetSize,PageFileUsage,ThreadCount,HandleCount,SessionId,Status',

            '/format:csv'

          ],

          runInShell: true);

      final output = result.stdout.toString();

      return _parseProcessList(output);

    } catch (e) {

      await _logManager.logError(

          'Failed to get processes: $e', 'ProcessManager');

      throw CustomError(

        type: ErrorType.systemApi,

        message: '获取进程列表失败',

        details: '无法获取系统进程信息',

        originalError: e,

        location: 'ProcessManager.getProcesses',

        solution: '请检查系统API调用权限',

      );

    }

  }

  /// 解析进程列表输出

  List<ProcessInfo> _parseProcessList(String output) {

    final processes = <ProcessInfo>[];

    final lines = output.split('\n');

    // 跳过标题行

    bool isFirstLine = true;

    for (final line in lines) {

      final trimmedLine = line.trim();

      if (trimmedLine.isEmpty) continue;

      if (isFirstLine) {

        isFirstLine = false;

        continue;

      }

      final parts = trimmedLine.split(',');

      if (parts.length < 8) continue;

      // 解析进程信息

      final pid = int.tryParse(parts[1]) ?? 0;

      if (pid == 0) continue;

      final name = parts[2];

      final path = parts[3];

      // 计算内存使用情况（使用WorkingSetSize，单位：字节）

      final memoryUsage = int.tryParse(parts[4]) ?? 0;

      // 解析进程状态

      final statusStr = parts[8].trim();

      ProcessStatus status;

      switch (statusStr.toLowerCase()) {

        case 'running':

          status = ProcessStatus.running;

          break;

        case 'suspended':

          status = ProcessStatus.suspended;

          break;

        case 'stopped':

          status = ProcessStatus.stopped;

          break;

        default:

          status = ProcessStatus.running;

      }

      // 暂时使用模拟的CPU使用率和优先级

      // 后续可以通过性能计数器获取更准确的数据

      final cpuUsage = (pid % 100) / 10.0;

      const priority = ProcessPriority.normal;

      processes.add(ProcessInfo(

        pid: pid,

        name: name,

        path: path,

        cpuUsage: cpuUsage,

        memoryUsage: memoryUsage,

        priority: priority,

        status: status,

        startTime: DateTime.now().subtract(Duration(minutes: pid % 60)),

        username: 'User',

        description: name,

      ));

    }

    return processes;

  }

  /// 终止进程

  /// [pid] 要终止的进程ID

  /// [force] 是否强制终止

  Future<bool> terminateProcess(int pid, bool force) async {

    try {

      String command;

      if (force) {

        // 强制终止进程

        command = 'taskkill /F /PID $pid';

      } else {

        // 正常终止进程

        command = 'taskkill /PID $pid';

      }

      final result =

          await Process.run('cmd', ['/c', command], runInShell: true);

      if (result.exitCode == 0) {

        await _logManager.logInfo(

            'Terminated process: $pid, force: $force', 'ProcessManager');

        return true;

      } else {

        await _logManager.logError(

            'Failed to terminate process: $pid, error: ${result.stderr}',

            'ProcessManager');

        return false;

      }

    } catch (e) {

      await _logManager.logError(

          'Error terminating process: $e', 'ProcessManager');

      throw CustomError(

        type: ErrorType.systemApi,

        message: '终止进程失败',

        details: '无法终止进程 $pid',

        originalError: e,

        location: 'ProcessManager.terminateProcess',

        solution: '请检查进程ID是否正确或是否有足够权限',

      );

    }

  }

  /// 设置进程优先级

  /// [pid] 要设置的进程ID

  /// [priority] 新的优先级

  Future<bool> setProcessPriority(int pid, ProcessPriority priority) async {

    try {

      // 将ProcessPriority转换为taskset命令的优先级值

      String priorityValue;

      switch (priority) {

        case ProcessPriority.realtime:

          priorityValue = 'realtime';

          break;

        case ProcessPriority.high:

          priorityValue = 'high';

          break;

        case ProcessPriority.aboveNormal:

          priorityValue = 'abovenormal';

          break;

        case ProcessPriority.normal:

          priorityValue = 'normal';

          break;

        case ProcessPriority.belowNormal:

          priorityValue = 'belownormal';

          break;

        case ProcessPriority.low:

          priorityValue = 'low';

          break;

        case ProcessPriority.idle:

          priorityValue = 'idle';

          break;

      }

      final command =

          'wmic process where ProcessId=$pid CALL setpriority "$priorityValue"';

      final result =

          await Process.run('cmd', ['/c', command], runInShell: true);

      if (result.exitCode == 0) {

        await _logManager.logInfo(

            'Set priority for process: $pid to $priority', 'ProcessManager');

        return true;

      } else {

        await _logManager.logError(

            'Failed to set priority for process: $pid, error: ${result.stderr}',

            'ProcessManager');

        return false;

      }

    } catch (e) {

      await _logManager.logError(

          'Error setting process priority: $e', 'ProcessManager');

      throw CustomError(

        type: ErrorType.systemApi,

        message: '设置进程优先级失败',

        details: '无法设置进程 $pid 的优先级',

        originalError: e,

        location: 'ProcessManager.setProcessPriority',

        solution: '请检查进程ID是否正确或是否有足够权限',

      );

    }

  }

  /// 暂停进程

  /// [pid] 要暂停的进程ID

  Future<bool> suspendProcess(int pid) async {

    try {

      // 使用powershell命令暂停进程

      final command = 'Stop-Process -Id $pid -PassThru -Verbose';

      final result = await Process.run('powershell', ['-Command', command],

          runInShell: true);

      if (result.exitCode == 0) {

        await _logManager.logInfo('Suspended process: $pid', 'ProcessManager');

        return true;

      } else {

        await _logManager.logError(

            'Failed to suspend process: $pid, error: ${result.stderr}',

            'ProcessManager');

        return false;

      }

    } catch (e) {

      await _logManager.logError(

          'Error suspending process: $e', 'ProcessManager');

      throw CustomError(

        type: ErrorType.systemApi,

        message: '暂停进程失败',

        details: '无法暂停进程 $pid',

        originalError: e,

        location: 'ProcessManager.suspendProcess',

        solution: '请检查进程ID是否正确或是否有足够权限',

      );

    }

  }

  /// 恢复进程

  /// [pid] 要恢复的进程ID

  Future<bool> resumeProcess(int pid) async {

    try {

      // 使用powershell命令恢复进程

      final command = 'Start-Process -Id $pid -PassThru -Verbose';

      final result = await Process.run('powershell', ['-Command', command],

          runInShell: true);

      if (result.exitCode == 0) {

        await _logManager.logInfo('Resumed process: $pid', 'ProcessManager');

        return true;

      } else {

        await _logManager.logError(

            'Failed to resume process: $pid, error: ${result.stderr}',

            'ProcessManager');

        return false;

      }

    } catch (e) {

      await _logManager.logError(

          'Error resuming process: $e', 'ProcessManager');

      throw CustomError(

        type: ErrorType.systemApi,

        message: '恢复进程失败',

        details: '无法恢复进程 $pid',

        originalError: e,

        location: 'ProcessManager.resumeProcess',

        solution: '请检查进程ID是否正确或是否有足够权限',

      );

    }

  }

  /// 获取进程详细信息

  /// [pid] 要获取详细信息的进程ID

  Future<ProcessDetail> getProcessDetail(int pid) async {

    try {

      // 首先获取基本进程信息

      final processes = await getProcesses();

      final processInfo = processes.firstWhere((p) => p.pid == pid,

          orElse: () => ProcessInfo(

              pid: pid,

              name: 'Unknown',

              path: '',

              cpuUsage: 0.0,

              memoryUsage: 0,

              priority: ProcessPriority.normal,

              status: ProcessStatus.running,

              startTime: DateTime.now(),

              username: 'Unknown',

              description: 'Unknown'));

      // 使用wmic获取更多详细信息

      final result = await Process.run(

          'wmic',

          [

            'process',

            'where',

            'ProcessId=$pid',

            'get',

            'ThreadCount,HandleCount,PageFileUsage,WorkingSetSize,CommandLine',

            '/format:list'

          ],

          runInShell: true);

      final output = result.stdout.toString();

      final detailedInfo = <String, dynamic>{};

      for (final line in output.split('\n')) {

        final parts = line.split('=');

        if (parts.length == 2) {

          final key = parts[0].trim();

          final value = parts[1].trim();

          switch (key) {

            case 'ThreadCount':

              detailedInfo['threadCount'] = int.tryParse(value) ?? 0;

              break;

            case 'HandleCount':

              detailedInfo['handleCount'] = int.tryParse(value) ?? 0;

              break;

            case 'PageFileUsage':

              detailedInfo['pageFileUsage'] = int.tryParse(value) ?? 0;

              break;

            case 'WorkingSetSize':

              detailedInfo['workingSetSize'] = int.tryParse(value) ?? 0;

              break;

            case 'CommandLine':

              detailedInfo['commandLine'] = value;

              break;

          }

        }

      }

      return ProcessDetail(

        basicInfo: processInfo,

        detailedInfo: detailedInfo,

      );

    } catch (e) {

      await _logManager.logError(

          'Error getting process detail: $e', 'ProcessManager');

      throw CustomError(

        type: ErrorType.systemApi,

        message: '获取进程详细信息失败',

        details: '无法获取进程 $pid 的详细信息',

        originalError: e,

        location: 'ProcessManager.getProcessDetail',

        solution: '请检查进程ID是否正确或是否有足够权限',

      );

    }

  }

  /// 获取进程数据监控流

  Stream<List<ProcessInfo>> get processListStream => _processListStream.stream;

  /// 获取资源使用统计监控流

  Stream<ProcessResourceStats> get resourceStatsStream =>

      _resourceStatsStream.stream;

  /// 设置监控间隔

  Future<void> setMonitorInterval(int milliseconds) async {

    _monitorInterval = milliseconds;

    _startMonitoring();

    await _logManager.logInfo(

        'Process monitor interval set to $milliseconds ms', 'ProcessManager');

  }

  /// 停止监控

  Future<void> stopMonitoring() async {

    _monitorTimer?.cancel();

    _monitorTimer = null;

    await _logManager.logInfo('Process monitoring stopped', 'ProcessManager');

  }

  /// 关闭进程管理模块

  Future<void> close() async {

    await _logManager.logInfo('Closing process manager...', 'ProcessManager');

    // 停止监控

    _monitorTimer?.cancel();

    // 关闭数据流

    await _processListStream.close();

    await _resourceStatsStream.close();

    await _logManager.logInfo(

        'Process manager closed successfully', 'ProcessManager');

  }

}
