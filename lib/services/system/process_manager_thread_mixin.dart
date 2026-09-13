// part of process_manager_service.dart —— 进程线程挂起/恢复 mixin。
part of 'process_manager_service.dart';

// PowerShell 内联 P/Invoke 脚本模板。
//
// 占位符：`__API__`（SuspendThread / ResumeThread）、`__PID__`（目标进程 PID）。
//
// 两个历史坑（v1.8.123 修复）：
// 1. PowerShell here-string 头 `@"` 之后必须紧跟换行。原实现把
//    `@"using System;...` 写在同一行，PowerShell 抛
//    `UnexpectedCharactersAfterHereStringHeader` 解析错误，命令恒失败。
// 2. `$pid` 是 PowerShell 自身的自动变量，并非待操作进程；目标 PID 必须显式注入。
const String _threadApiTemplate = r'''
Add-Type -TypeDefinition @"
using System;using System.Runtime.InteropServices;
public class NtApi{
[DllImport("kernel32.dll")]public static extern uint __API__(IntPtr h);
[DllImport("kernel32.dll")]public static extern IntPtr OpenThread(uint a,int b,int t);}
"@
$p=Get-Process -Id __PID__
if(-not $p){exit 3}
$n=0;$ok=0
foreach($t in $p.Threads){
$h=[NtApi]::OpenThread(0x0002,0,$t.Id)
if($h -ne [IntPtr]::Zero){$n++; $r=[NtApi]::__API__($h); if($r -ne 4294967295){$ok++}}}
Write-Output "__API__:$ok/$n"
''';

/// 进程线程挂起/恢复混入。
///
/// Windows 上通过 kernel32.dll 的 OpenThread + Suspend/ResumeThread 逐线程操作
/// （等价于 ntdll 的 NtSuspendProcess / NtResumeProcess），经 PowerShell Add-Type
/// 内联 P/Invoke 执行，不引入额外原生依赖。
mixin ProcessManagerThreadMixin on ProcessManagerServiceBase {
  /// 对进程 [pid] 的全部线程执行 [apiName]。
  ///
  /// [apiName] 仅由本库内部传入常量 `SuspendThread` / `ResumeThread`，不接收外部输入。
  Future<bool> _applyThreadApi(int pid, String apiName) async {
    _validatePid(pid);
    if (!Platform.isWindows) return false;

    final script = _threadApiTemplate
        .replaceAll('__API__', apiName)
        .replaceAll('__PID__', pid.toString());
    final result = await CommandExecutor.run(
      'powershell.exe',
      ['-NoProfile', '-NonInteractive', '-Command', script],
      timeout: _commandTimeout,
      runInShell: false,
    );
    return result.exitCode == 0;
  }

  /// 暂停指定进程 [pid] 的执行。
  ///
  /// 返回操作是否成功。
  Future<bool> suspendProcess(int pid) async {
    try {
      final succeeded = await _applyThreadApi(pid, 'SuspendThread');
      await LogManager().logInfo('暂停进程操作完成', 'ProcessManagerService');
      return succeeded;
    } on Object catch (e) {
      await LogManager().logError('暂停进程失败', 'ProcessManagerService');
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
      final succeeded = await _applyThreadApi(pid, 'ResumeThread');
      await LogManager().logInfo('恢复进程操作完成', 'ProcessManagerService');
      return succeeded;
    } on Object catch (e) {
      await LogManager().logError('恢复进程失败', 'ProcessManagerService');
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
}
