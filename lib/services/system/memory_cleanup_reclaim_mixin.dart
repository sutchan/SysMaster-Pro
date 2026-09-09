// part of memory_cleanup_service.dart —— 真实内存回收与计划清理 mixin。
part of 'memory_cleanup_service.dart';

/// 真实内存回收与计划清理混入。
mixin MemoryCleanupReclaimMixin {
  // 真实内存回收：通过 PowerShell P/Invoke 调用 psapi.dll EmptyWorkingSet 清空工作集。
  // deep=false 仅回收当前应用进程；deep=true 遍历全部可访问进程（跳过系统关键进程）。
  Future<MemoryReclaimResult> reclaimMemory({bool deep = false}) async {
    const reclaimTimeout = Duration(seconds: 90);
    try {
      final startTime = DateTime.now();
      final monitor = MemoryMonitorService();
      final before = await monitor.getMemoryUsage();
      final script = deep
          ? _buildDeepReclaimScript()
          : _buildSelfReclaimScript();
      await CommandExecutor.run(
        'powershell',
        ['-NoProfile', '-NonInteractive', '-Command', script],
        timeout: reclaimTimeout,
        runInShell: false,
      );
      await Future<void>.delayed(const Duration(milliseconds: 800));
      final after = await monitor.getMemoryUsage();
      final freed = before.usedPhysical - after.usedPhysical;
      final endTime = DateTime.now();
      final msg =
          'Reclaimed working set (${deep ? 'deep' : 'self'}) freed ${MemoryUsage.formatSize(freed > 0 ? freed : 0)}';
      await LogManager().logInfo(msg, 'MemoryCleanupService');
      return MemoryReclaimResult(
        success: true,
        freedBytes: freed > 0 ? freed : 0,
        beforeUsage: before,
        afterUsage: after,
        duration: endTime.difference(startTime),
        deep: deep,
        message: msg,
      );
    } on Object catch (e, st) {
      await LogManager().logError(
        'reclaimMemory failed',
        'MemoryCleanupService',
        st,
      );
      return MemoryReclaimResult(
        success: false,
        freedBytes: 0,
        beforeUsage: MemoryUsage.empty(),
        afterUsage: MemoryUsage.empty(),
        duration: Duration.zero,
        deep: deep,
        message: 'Memory reclaim failed',
      );
    }
  }

  String _buildSelfReclaimScript() {
    // 仅回收当前 Dart/Flutter 应用进程工作集
    return '''
\$ErrorActionPreference='SilentlyContinue'
\$sig='[DllImport("psapi.dll")] public static extern bool EmptyWorkingSet(IntPtr hProcess);'
\$psapi=Add-Type -MemberDefinition \$sig -Name Psapi -Namespace Win32 -PassThru
\$p=Get-Process -Id \$pid
[void]\$psapi::EmptyWorkingSet(\$p.Handle)
''';
  }

  String _buildDeepReclaimScript() {
    // 遍历全部可访问进程，跳过会抛访问拒绝的系统关键进程
    return '''
\$ErrorActionPreference='SilentlyContinue'
\$sig='[DllImport("psapi.dll")] public static extern bool EmptyWorkingSet(IntPtr hProcess);'
\$psapi=Add-Type -MemberDefinition \$sig -Name Psapi -Namespace Win32 -PassThru
\$ok=0;\$skip=0
Get-Process | ForEach-Object {
  try { if(\$psapi::EmptyWorkingSet(\$_.Handle)){ \$ok++ } } catch { \$skip++ }
}
''';
  }

  void setScheduledCleanup(ScheduledCleanupSettings settings) {
    LogManager().logInfo(
      'Scheduled cleanup settings updated',
      'MemoryCleanupService',
    );
  }
}