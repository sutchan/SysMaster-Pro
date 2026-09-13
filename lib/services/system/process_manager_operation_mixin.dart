// part of process_manager_service.dart —— 进程变更操作 mixin。
part of 'process_manager_service.dart';

/// 进程变更操作混入（终止/优先级/暂停/恢复/依赖查询）。
mixin ProcessManagerOperationMixin on ProcessManagerServiceBase {
  /// 验证进程 ID 是否安全
  ///
  /// [pid] 进程ID
  /// 抛出 [ArgumentError] 如果 PID 无效或为系统进程
  void _validatePid(int pid) {
    CommandExecutor.validatePid(pid);
  }

  /// 根据指定的进程ID [pid] 终止进程。
  ///
  /// [pid] 进程的唯一标识符。
  /// [force] 如果为 true，则尝试强制终止进程。
  /// 返回终止是否成功。
  Future<bool> terminateProcess(int pid, bool force) async {
    try {
      // 验证 PID（SEC-005）
      _validatePid(pid);

      // 终止进程本质需要管理员权限：经提权代理转发（弹一次 UAC），
      // 避免主进程常驻管理员令牌（SEC-001, SEC-010）。白名单校验在代理侧二次执行。
      final result = await CommandExecutor.runElevated(
        'killProcess',
        pid.toString(),
      );

      await Future<void>.delayed(const Duration(milliseconds: 200));

      final logManager = LogManager();
      await logManager.logInfo('终止进程操作完成', 'ProcessManagerService');

      return result.exitCode == 0;
    } on Object catch (e) {
      final logManager = LogManager();
      await logManager.logError('终止进程失败', 'ProcessManagerService');

      throw CustomError(
        type: ErrorType.systemApi,
        message: '终止进程失败',
        details: ErrorMessageSanitizer.sanitize(
          '无法终止指定进程',
          includeDetails: false,
        ),
        originalError: e,
        location: 'ProcessManagerService.terminateProcess',
        solution: '请检查进程ID是否正确',
      );
    }
  }

  /// 设置指定进程 [pid] 的运行优先级 [priority]。
  ///
  /// [pid] 进程ID。
  /// [priority] 目标优先级枚举值。
  /// 返回设置是否成功。
  Future<bool> setProcessPriority(int pid, ProcessPriority priority) async {
    try {
      // 验证 PID（SEC-005）
      _validatePid(pid);

      final priorityMap = {
        ProcessPriority.idle: 'Idle',
        ProcessPriority.belowNormal: 'BelowNormal',
        ProcessPriority.normal: 'Normal',
        ProcessPriority.aboveNormal: 'AboveNormal',
        ProcessPriority.high: 'High',
        ProcessPriority.realTime: 'RealTime',
      };
      final priorityStr = priorityMap[priority] ?? 'Normal';

      // 使用 PowerShell 原生方式设置优先级（SEC-002）
      final args = [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        'Get-Process -Id ${pid.toString()} | '
            "ForEach-Object { \$_.PriorityClass = '$priorityStr' }",
      ];

      // 使用安全的命令执行方式（SEC-002, SEC-010）
      final result = await CommandExecutor.run(
        'powershell.exe',
        args,
        timeout: _commandTimeout,
        runInShell: false,
      );

      await Future<void>.delayed(const Duration(milliseconds: 100));

      final logManager = LogManager();
      await logManager.logInfo('设置进程优先级操作完成', 'ProcessManagerService');

      return result.exitCode == 0;
    } on Object catch (e) {
      final logManager = LogManager();

      await logManager.logError('设置进程优先级失败', 'ProcessManagerService');

      throw CustomError(
        type: ErrorType.systemApi,
        message: '设置进程优先级失败',
        details: ErrorMessageSanitizer.sanitize(
          '无法设置指定进程的优先级',
          includeDetails: false,
        ),
        originalError: e,
        location: 'ProcessManagerService.setProcessPriority',
        solution: '请检查进程ID是否正确',
      );
    }
  }

  /// 暂停指定进程 [pid] 的执行。
  ///
  /// 注意：该操作在 Windows 上通常通过调用 ntdll.dll 中的 NtSuspendProcess 实现。
  /// 返回操作是否成功。
  Future<bool> suspendProcess(int pid) async {
    try {
      // 验证 PID（SEC-005）
      _validatePid(pid);

      if (!Platform.isWindows) return false;

      // 挂起进程的全部线程（SEC-001, SEC-010）
      final args = [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        r'Add-Type -TypeDefinition @"'
            r'using System;using System.Runtime.InteropServices;'
            r'public class NtApi{'
            r'[DllImport("kernel32.dll")]public static extern uint SuspendThread(IntPtr h);'
            r'[DllImport("kernel32.dll")]public static extern IntPtr OpenThread(uint a,int b,int t);}'
            r'"@; '
            r'$p=Get-Process -Id $pid; '
            r'foreach($t in $p.Threads){'
            r'$h=[NtApi]::OpenThread(0x0002,0,$t.Id); '
            r'if($h -ne [IntPtr]::Zero){[NtApi]::SuspendThread($h);}}',
      ];
      final result = await CommandExecutor.run(
        'powershell.exe',
        args,
        timeout: _commandTimeout,
        runInShell: false,
      );
      final logManager = LogManager();
      await logManager.logInfo('暂停进程操作完成', 'ProcessManagerService');
      return result.exitCode == 0;
    } on Object catch (e) {
      final logManager = LogManager();
      await logManager.logError('暂停进程失败', 'ProcessManagerService');
      throw CustomError(
        type: ErrorType.systemApi,
        message: '暂停进程失败',
        details: ErrorMessageSanitizer.sanitize(
          '无法暂停指定进程',
          includeDetails: false,
        ),
        originalError: e,
        location: 'ProcessManagerService.suspendProcess',
        solution: '请检查进程ID是否正确',
      );
    }
  }

  /// 恢复之前被暂停执行的进程 [pid]。
  ///
  /// 返回恢复操作是否成功。
  Future<bool> resumeProcess(int pid) async {
    try {
      // 验证 PID（SEC-005）
      _validatePid(pid);

      if (!Platform.isWindows) return false;

      // 恢复进程的全部线程（SEC-001, SEC-010）
      final args = [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        r'Add-Type -TypeDefinition @"'
            r'using System;using System.Runtime.InteropServices;'
            r'public class NtApi{'
            r'[DllImport("kernel32.dll")]public static extern uint ResumeThread(IntPtr h);'
            r'[DllImport("kernel32.dll")]public static extern IntPtr OpenThread(uint a,int b,int t);}'
            r'"@; '
            r'$p=Get-Process -Id $pid; '
            r'foreach($t in $p.Threads){'
            r'$h=[NtApi]::OpenThread(0x0002,0,$t.Id); '
            r'if($h -ne [IntPtr]::Zero){[NtApi]::ResumeThread($h);}}',
      ];
      final result = await CommandExecutor.run(
        'powershell.exe',
        args,
        timeout: _commandTimeout,
        runInShell: false,
      );
      final logManager = LogManager();
      await logManager.logInfo('恢复进程操作完成', 'ProcessManagerService');
      return result.exitCode == 0;
    } on Object catch (e) {
      final logManager = LogManager();
      await logManager.logError('恢复进程失败', 'ProcessManagerService');

      throw CustomError(
        type: ErrorType.systemApi,
        message: '恢复进程失败',
        details: ErrorMessageSanitizer.sanitize(
          '无法恢复指定进程',
          includeDetails: false,
        ),
        originalError: e,
        location: 'ProcessManagerService.resumeProcess',
        solution: '请检查进程ID是否正确',
      );
    }
  }

  /// 查询进程加载的模块/依赖路径列表（供 ProcessAnalyzerService 风险分析使用）。
  ///
  /// 使用参数数组形式调用 wmic，避免命令字符串拼接（SEC-001）。
  /// 非 Windows 或采集失败时回退为该进程自身的可执行路径。
  Future<List<String>> queryDependencies(int pid) async {
    try {
      _validatePid(pid);
      if (!Platform.isWindows) {
        final list = await getProcesses();
        final target = list
            .where((p) => p.pid == pid)
            .cast<ProcessInfo?>()
            .firstOrNull;
        return target != null ? [target.path] : [];
      }
      final result = await CommandExecutor.run(
        'powershell',
        [
          '-NoProfile',
          '-NonInteractive',
          '-Command',
          'Get-CimInstance -ClassName Win32_Process -Filter "ProcessId = ${pid.toString()}" | ForEach-Object { "ExecutablePath=\$(\$_.ExecutablePath)" }',
        ],
        timeout: _commandTimeout,
        runInShell: false,
      );
      if (result.exitCode != 0) return [];
      return result.stdout
          .toString()
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.startsWith('ExecutablePath='))
          .map((l) => l.substring('ExecutablePath='.length).trim())
          .where((p) => p.isNotEmpty)
          .toList();
    } on Object catch (_) {
      final logManager = LogManager();
      await logManager.logError('查询进程依赖失败', 'ProcessManagerService');
      return [];
    }
  }
}