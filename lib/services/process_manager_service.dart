// 鏂囦欢鍚? process_manager_service.dart
// 鐗堟湰: 1.1.0
// 鏇存柊鏃ユ湡: 2026-01-07 18:37
// 浣滆€? Sut
// 鎻忚堪: 杩涚▼绠＄悊鏈嶅姟锛屾彁渚涜繘绋嬬殑鑾峰彇銆佺粓姝€佷紭鍏堢骇璋冩暣绛夊姛鑳?

import 'dart:io';
import 'package:sysmaster_pro/models/process_info.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/utils/custom_error.dart';

/// 杩涚▼绠＄悊鏈嶅姟绫伙紝浣跨敤鍗曚緥妯″紡銆?
///
/// 璇ョ被鎻愪緵瀵圭郴缁熻繘绋嬬殑鍩烘湰鎿嶄綔锛屽寘鎷幏鍙栧垪琛ㄣ€佺粓姝€佷紭鍏堢骇璋冩暣浠ュ強鏆傚仠/鎭㈠鍔熻兘銆?
class ProcessManagerService {
  static final ProcessManagerService _instance =
      ProcessManagerService._internal();

  /// 宸ュ巶鏋勯€犲嚱鏁帮紝杩斿洖鍗曚緥瀹炰緥銆?
  factory ProcessManagerService() {
    return _instance;
  }

  /// 绉佹湁鏋勯€犲嚱鏁般€?
  ProcessManagerService._internal();

  /// 鑾峰彇褰撳墠绯荤粺鐨勮繘绋嬩俊鎭垪琛ㄣ€?
  ///
  /// 杩斿洖涓€涓?[ProcessInfo] 瀵硅薄鍒楄〃銆?
  Future<List<ProcessInfo>> getProcesses() async {
    try {
      // 妯℃嫙寤惰繜锛屽疄闄呭簲璋冪敤鎿嶄綔绯荤粺API鎴栨€ц兘璁℃暟鍣?
      await Future.delayed(const Duration(milliseconds: 500));

      return [];
    } catch (e) {
      final logManager = LogManager();

      await logManager.logError('鑾峰彇杩涚▼鍒楄〃澶辫触: $e', 'ProcessManagerService');

      throw CustomError(
        type: ErrorType.systemApi,
        message: '鑾峰彇杩涚▼鍒楄〃澶辫触',
        details: '鏃犳硶鑾峰彇绯荤粺杩涚▼鍒楄〃',
        originalError: e,
        location: 'ProcessManagerService.getProcesses',
        solution: '璇锋鏌ョ郴缁烝PI鏉冮檺',
      );
    }
  }

  /// 鏍规嵁鎸囧畾鐨勮繘绋婭D [pid] 缁堟杩涚▼銆?
  ///
  /// [pid] 杩涚▼鐨勫敮涓€鏍囪瘑绗︺€?
  /// [force] 濡傛灉涓?true锛屽垯灏濊瘯寮哄埗缁堟杩涚▼銆?
  /// 杩斿洖缁堟鏄惁鎴愬姛銆?
  Future<bool> terminateProcess(int pid, bool force) async {
    try {
      // 浣跨敤 PowerShell 鍛戒护缁堟杩涚▼
      final forceArg = force ? '-Force' : '';
      final result = await Process.run(
        'powershell.exe',
        [
          '-Command',
          'Stop-Process -Id $pid $forceArg -ErrorAction SilentlyContinue'
        ],
        runInShell: true,
      );

      await Future.delayed(const Duration(milliseconds: 200));

      final logManager = LogManager();
      await logManager.logInfo(
          '缁堟杩涚▼: $pid, 寮哄埗: $force', 'ProcessManagerService');

      return result.exitCode == 0;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('缁堟杩涚▼澶辫触: $e', 'ProcessManagerService');

      throw CustomError(
        type: ErrorType.systemApi,
        message: '缁堟杩涚▼澶辫触',
        details: '鏃犳硶缁堟杩涚▼ $pid',
        originalError: e,
        location: 'ProcessManagerService.terminateProcess',
        solution: '璇锋鏌ヨ繘绋婭D鏄惁姝ｇ‘',
      );
    }
  }

  /// 璁剧疆鎸囧畾杩涚▼ [pid] 鐨勮繍琛屼紭鍏堢骇 [priority]銆?
  ///
  /// [pid] 杩涚▼ID銆?
  /// [priority] 鐩爣浼樺厛绾ф灇涓惧€笺€?
  /// 杩斿洖璁剧疆鏄惁鎴愬姛銆?
  Future<bool> setProcessPriority(int pid, ProcessPriority priority) async {
    try {
      final priorityMap = {
        ProcessPriority.idle: 'Idle',
        ProcessPriority.belowNormal: 'BelowNormal',
        ProcessPriority.normal: 'Normal',
        ProcessPriority.aboveNormal: 'AboveNormal',
        ProcessPriority.high: 'High',
        ProcessPriority.realTime: 'RealTime',
      };
      final priorityStr = priorityMap[priority] ?? 'Normal';
      final result = await Process.run(
        'powershell.exe',
        [
          '-Command',
          'Set-ProcessPriority -Id $pid -Priority $priorityStr -ErrorAction SilentlyContinue'
        ],
        runInShell: true,
      );

      await Future.delayed(const Duration(milliseconds: 100));

      final logManager = LogManager();
      await logManager.logInfo(
          '璁剧疆杩涚▼浼樺厛绾? $pid, 浼樺厛绾? $priority', 'ProcessManagerService');

      return result.exitCode == 0;
    } catch (e) {
      final logManager = LogManager();

      await logManager.logError('璁剧疆杩涚▼浼樺厛绾уけ璐? $e', 'ProcessManagerService');

      throw CustomError(
        type: ErrorType.systemApi,
        message: '璁剧疆杩涚▼浼樺厛绾уけ璐?,',
        details: '鏃犳硶璁剧疆杩涚▼ $pid 鐨勪紭鍏堢骇',
        originalError: e,
        location: 'ProcessManagerService.setProcessPriority',
        solution: '璇锋鏌ヨ繘绋婭D鏄惁姝ｇ‘',
      );
    }
  }

  /// 鏆傚仠鎸囧畾杩涚▼ [pid] 鐨勬墽琛屻€?
  ///
  /// 娉ㄦ剰锛氳鎿嶄綔鍦?Windows 涓婇€氬父閫氳繃璋冪敤 ntdll.dll 涓殑 NtSuspendProcess 瀹炵幇銆?
  /// 杩斿洖鎿嶄綔鏄惁鎴愬姛銆?
  Future<bool> suspendProcess(int pid) async {
    try {
      final result = await Process.run(
        'powershell.exe',
        [
          '-Command',
          '''
          \$process = Get-Process -Id $pid -ErrorAction SilentlyContinue
          if (\$process) {
            Add-Type -TypeDefinition @"
            using System;
            using System.Runtime.InteropServices;
            public class ProcessSuspender {
                [DllImport("ntdll.dll")]
                public static extern int NtSuspendProcess(IntPtr handle);
                [DllImport("ntdll.dll")]
                public static extern int NtResumeProcess(IntPtr handle);
            }
"@ -Namespace ProcessSuspender -UsingName System
            [ProcessSuspender.ProcessSuspender]::NtSuspendProcess(\$process.Handle)
            exit 0
          } else {
            exit 1
          }
          '''
        ],
        runInShell: true,
      );

      await Future.delayed(const Duration(milliseconds: 100));

      final logManager = LogManager();

      await logManager.logInfo('鏆傚仠杩涚▼: $pid', 'ProcessManagerService');

      return result.exitCode == 0;
    } catch (e) {
      final logManager = LogManager();

      await logManager.logError('鏆傚仠杩涚▼澶辫触: $e', 'ProcessManagerService');

      throw CustomError(
        type: ErrorType.systemApi,
        message: '鏆傚仠杩涚▼澶辫触',
        details: '鏃犳硶鏆傚仠杩涚▼ $pid',
        originalError: e,
        location: 'ProcessManagerService.suspendProcess',
        solution: '璇锋鏌ヨ繘绋婭D鏄惁姝ｇ‘',
      );
    }
  }

  /// 鎭㈠涔嬪墠琚殏鍋滄墽琛岀殑杩涚▼ [pid]銆?
  ///
  /// 杩斿洖鎭㈠鎿嶄綔鏄惁鎴愬姛銆?
  Future<bool> resumeProcess(int pid) async {
    try {
      final result = await Process.run(
        'powershell.exe',
        [
          '-Command',
          '''
          \$process = Get-Process -Id $pid -ErrorAction SilentlyContinue
          if (\$process) {
            Add-Type -TypeDefinition @"
            using System;
            using System.Runtime.InteropServices;
            public class ProcessSuspender {
                [DllImport("ntdll.dll")]
                public static extern int NtSuspendProcess(IntPtr handle);
                [DllImport("ntdll.dll")]
                public static extern int NtResumeProcess(IntPtr handle);
            }
"@ -Namespace ProcessSuspender -UsingName System
            [ProcessSuspender.ProcessSuspender]::NtResumeProcess(\$process.Handle)
            exit 0
          } else {
            exit 1
          }
          '''
        ],
        runInShell: true,
      );

      await Future.delayed(const Duration(milliseconds: 100));

      final logManager = LogManager();

      await logManager.logInfo('鎭㈠杩涚▼: $pid', 'ProcessManagerService');

      return result.exitCode == 0;
    } catch (e) {
      final logManager = LogManager();

      await logManager.logError('鎭㈠杩涚▼澶辫触: $e', 'ProcessManagerService');

      throw CustomError(
        type: ErrorType.systemApi,
        message: '鎭㈠杩涚▼澶辫触',
        details: '鏃犳硶鎭㈠杩涚▼ $pid',
        originalError: e,
        location: 'ProcessManagerService.resumeProcess',
        solution: '璇锋鏌ヨ繘绋婭D鏄惁姝ｇ‘',
      );
    }
  }
}

