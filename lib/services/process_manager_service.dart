// 文件名: process_manager_service.dart
// 版本: 1.1.0
// 更新日期: 2026-01-07 18:37
// 作者: Sut
// 描述: 进程管理服务，提供进程的获取、终止、优先级调整等功能

import 'dart:io';
import 'package:sysmaster_pro/models/process_info.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/utils/custom_error.dart';

/// 进程管理服务类，使用单例模式。
///
/// 该类提供对系统进程的基本操作，包括获取列表、终止、优先级调整以及暂停/恢复功能。
class ProcessManagerService {
  static final ProcessManagerService _instance =
      ProcessManagerService._internal();

  /// 工厂构造函数，返回单例实例。
  factory ProcessManagerService() {
    return _instance;
  }

  /// 私有构造函数。
  ProcessManagerService._internal();

  /// 获取当前系统的进程信息列表。
  ///
  /// 返回一个 [ProcessInfo] 对象列表。
  Future<List<ProcessInfo>> getProcesses() async {
    try {
      // 模拟延迟，实际应调用操作系统API或性能计数器
      await Future.delayed(const Duration(milliseconds: 500));

      return [];
    } catch (e) {
      final logManager = LogManager();

      await logManager.logError('获取进程列表失败: $e', 'ProcessManagerService');

      throw CustomError(
        type: ErrorType.systemApi,
        message: '获取进程列表失败',
        details: '无法获取系统进程列表',
        originalError: e,
        location: 'ProcessManagerService.getProcesses',
        solution: '请检查系统API权限',
      );
    }
  }

  /// 根据指定的进程ID [pid] 终止进程。
  ///
  /// [pid] 进程的唯一标识符。
  /// [force] 如果为 true，则尝试强制终止进程。
  /// 返回终止是否成功。
  Future<bool> terminateProcess(int pid, bool force) async {
    try {
      // 使用 PowerShell 命令终止进程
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
          '终止进程: $pid, 强制: $force', 'ProcessManagerService');

      return result.exitCode == 0;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('终止进程失败: $e', 'ProcessManagerService');

      throw CustomError(
        type: ErrorType.systemApi,
        message: '终止进程失败',
        details: '无法终止进程 $pid',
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
          '设置进程优先级: $pid, 优先级: $priority', 'ProcessManagerService');

      return result.exitCode == 0;
    } catch (e) {
      final logManager = LogManager();

      await logManager.logError('设置进程优先级失败: $e', 'ProcessManagerService');

      throw CustomError(
        type: ErrorType.systemApi,
        message: '设置进程优先级失败',
        details: '无法设置进程 $pid 的优先级',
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

      await logManager.logInfo('暂停进程: $pid', 'ProcessManagerService');

      return result.exitCode == 0;
    } catch (e) {
      final logManager = LogManager();

      await logManager.logError('暂停进程失败: $e', 'ProcessManagerService');

      throw CustomError(
        type: ErrorType.systemApi,
        message: '暂停进程失败',
        details: '无法暂停进程 $pid',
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

      await logManager.logInfo('恢复进程: $pid', 'ProcessManagerService');

      return result.exitCode == 0;
    } catch (e) {
      final logManager = LogManager();

      await logManager.logError('恢复进程失败: $e', 'ProcessManagerService');

      throw CustomError(
        type: ErrorType.systemApi,
        message: '恢复进程失败',
        details: '无法恢复进程 $pid',
        originalError: e,
        location: 'ProcessManagerService.resumeProcess',
        solution: '请检查进程ID是否正确',
      );
    }
  }
}
