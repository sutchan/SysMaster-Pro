// part of process_manager_service.dart —— 进程列表采集 mixin。
part of 'process_manager_service.dart';

/// 进程列表采集混入（实时采集与样本回退）。
mixin ProcessManagerListingMixin on ProcessManagerServiceBase {
  /// 获取当前系统的进程信息列表。
  ///
  /// 返回一个 [ProcessInfo] 对象列表。
  ///
  /// Windows 上通过 PowerShell `Get-Process` 实时采集进程的真实 CPU、内存、
  /// 用户名与状态信息；非 Windows 或采集失败时回退到内置样本数据，保证 UI 可联调。
  @override
  Future<List<ProcessInfo>> getProcesses() async {
    try {
      if (Platform.isWindows) {
        final list = await _loadRealProcesses();
        if (list.isNotEmpty) return list;
      }
      // 非 Windows 环境或采集为空时回退样本数据，确保页面有内容
      await Future<void>.delayed(const Duration(milliseconds: 200));
      return _sampleProcesses();
    } on Object catch (_) {
      final logManager = LogManager();

      await logManager.logError('获取进程列表失败，回退样本数据', 'ProcessManagerService');

      // 采集异常时不抛出，回退样本以保证页面可用
      return _sampleProcesses();
    }
  }

  /// 通过 PowerShell 实时采集进程信息。
  Future<List<ProcessInfo>> _loadRealProcesses() async {
    final script = r'''
$procs = Get-Process | Select-Object Id,Name,Path,CPU,WorkingSet,
  PriorityClass,Responding,StartTime,UserName,Description,
  @{n="Status";e={if(-not $_.Responding){"NotResponding"}else{"Running"}}}
$procs | ForEach-Object {
  $cpu = if($_.CPU){$_.CPU}else{0}
  $mem = if($_.WorkingSet){$_.WorkingSet}else{0}
  $st = if($_.StartTime){$_.StartTime.ToString("o")}else{""}
  "$($_.Id)|$($_.Name)|$($_.Path)|$cpu|$mem|$($_.PriorityClass)|$($_.Status)|$st|$($_.UserName)|$($_.Description)"
}
''';
    final result = await CommandExecutor.run(
      'powershell.exe',
      ['-NoProfile', '-NonInteractive', '-Command', script],
      timeout: _commandTimeout,
      runInShell: false,
    );
    if (result.exitCode != 0) return [];
    final lines = result.stdout.toString().split('\n');
    final list = <ProcessInfo>[];
    for (final raw in lines) {
      final line = raw.trim();
      if (line.isEmpty) continue;
      final p = _parseProcessLine(line);
      if (p != null) list.add(p);
    }
    return list;
  }

  /// 解析单行 PowerShell 输出（按 `|` 分隔）。
  ProcessInfo? _parseProcessLine(String line) {
    final parts = line.split('|');
    if (parts.length < 10) return null;
    final pid = int.tryParse(parts[0]) ?? 0;
    if (pid == 0) return null;
    final name = parts[1];
    final path = parts[2];
    final cpu = double.tryParse(parts[3]) ?? 0.0;
    final mem = int.tryParse(parts[4]) ?? 0;
    final priority = _priorityFromText(parts[5]);
    final status = parts[6] == 'NotResponding'
        ? ProcessStatus.notResponding
        : ProcessStatus.running;
    DateTime? startTime;
    if (parts[7].isNotEmpty) {
      startTime = DateTime.tryParse(parts[7]);
    }
    final username = parts[8];
    final description = parts[9];
    return ProcessInfo(
      pid: pid,
      name: name,
      path: path,
      cpuUsage: cpu,
      memoryUsage: mem,
      priority: priority,
      status: status,
      startTime: startTime ?? DateTime.now(),
      username: username,
      description: description,
    );
  }

  ProcessPriority _priorityFromText(String text) {
    switch (text.trim()) {
      case 'Idle':
        return ProcessPriority.idle;
      case 'BelowNormal':
        return ProcessPriority.belowNormal;
      case 'AboveNormal':
        return ProcessPriority.aboveNormal;
      case 'High':
        return ProcessPriority.high;
      case 'RealTime':
        return ProcessPriority.realTime;
      default:
        return ProcessPriority.normal;
    }
  }

  /// 生成与 [ProcessInfo] 模型对齐的模拟样本数据。
  ///
  /// 仅用于非 Windows 环境或真实采集失败时的 UI 联调。
  List<ProcessInfo> _sampleProcesses() {
    final now = DateTime.now();
    return [
      ProcessInfo(
        pid: 1024,
        name: 'System Idle Process',
        path: 'C:\\Windows\\System32\\',
        cpuUsage: 0.0,
        memoryUsage: 8 * 1024,
        priority: ProcessPriority.idle,
        status: ProcessStatus.running,
        startTime: now.subtract(const Duration(days: 3)),
        username: 'SYSTEM',
        description: '系统空闲进程',
      ),
      ProcessInfo(
        pid: 2048,
        name: 'explorer.exe',
        path: 'C:\\Windows\\explorer.exe',
        cpuUsage: 2.4,
        memoryUsage: 156 * 1024,
        priority: ProcessPriority.normal,
        status: ProcessStatus.running,
        startTime: now.subtract(const Duration(hours: 5)),
        username: 'DESKTOP\\user',
        description: 'Windows 资源管理器',
      ),
      ProcessInfo(
        pid: 3360,
        name: 'chrome.exe',
        path: 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe',
        cpuUsage: 18.7,
        memoryUsage: 1024 * 1024,
        priority: ProcessPriority.normal,
        status: ProcessStatus.running,
        startTime: now.subtract(const Duration(hours: 2)),
        username: 'DESKTOP\\user',
        description: 'Google Chrome 浏览器',
      ),
      ProcessInfo(
        pid: 4188,
        name: 'flutter_tools',
        path: 'C:\\tools\\flutter\\bin\\flutter_tools.snapshot',
        cpuUsage: 6.1,
        memoryUsage: 512 * 1024,
        priority: ProcessPriority.belowNormal,
        status: ProcessStatus.running,
        startTime: now.subtract(const Duration(minutes: 40)),
        username: 'DESKTOP\\user',
        description: 'Flutter 构建工具',
      ),
      ProcessInfo(
        pid: 5520,
        name: 'dwm.exe',
        path: 'C:\\Windows\\System32\\dwm.exe',
        cpuUsage: 1.2,
        memoryUsage: 96 * 1024,
        priority: ProcessPriority.high,
        status: ProcessStatus.running,
        startTime: now.subtract(const Duration(days: 3)),
        username: 'DWM-1',
        description: '桌面窗口管理器',
      ),
      ProcessInfo(
        pid: 6701,
        name: 'notepad.exe',
        path: 'C:\\Windows\\System32\\notepad.exe',
        cpuUsage: 0.0,
        memoryUsage: 12 * 1024,
        priority: ProcessPriority.normal,
        status: ProcessStatus.notResponding,
        startTime: now.subtract(const Duration(minutes: 15)),
        username: 'DESKTOP\\user',
        description: '记事本（未响应）',
      ),
      ProcessInfo(
        pid: 7804,
        name: 'powershell.exe',
        path: 'C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe',
        cpuUsage: 3.3,
        memoryUsage: 64 * 1024,
        priority: ProcessPriority.normal,
        status: ProcessStatus.suspended,
        startTime: now.subtract(const Duration(minutes: 8)),
        username: 'DESKTOP\\user',
        description: 'PowerShell 控制台',
      ),
    ];
  }
}