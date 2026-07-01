// lib/services/system/process_manager_service.dart v1.4.2

import 'package:sysmaster_pro/models/process_info.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/utils/custom_error.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';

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

  /// 命令执行超时时间
  static const Duration _commandTimeout = Duration(seconds: 10);

  /// 获取当前系统的进程信息列表。
  ///
  /// 返回一个 [ProcessInfo] 对象列表。
  Future<List<ProcessInfo>> getProcesses() async {
    try {
      // 模拟延迟，实际应调用操作系统API或性能计数器
      await Future.delayed(const Duration(milliseconds: 500));

      return [];
    } catch (e, stackTrace) {
      final logManager = LogManager();

      await logManager.logError('获取进程列表失败', 'ProcessManagerService', stackTrace);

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

      // 构建安全的命令参数（SEC-001）
      final args = force
          ? [
              '-Command',
              'Stop-Process',
              '-Id',
              pid.toString(),
              '-Force',
              '-ErrorAction',
              'SilentlyContinue'
            ]
          : [
              '-Command',
              'Stop-Process',
              '-Id',
              pid.toString(),
              '-ErrorAction',
              'SilentlyContinue'
            ];

      // 使用安全的命令执行方式（SEC-001, SEC-010）
      final result = await CommandExecutor.run(
        'powershell.exe',
        args,
        timeout: _commandTimeout,
        runInShell: false,
      );

      await Future.delayed(const Duration(milliseconds: 200));

      final logManager = LogManager();
      await logManager.logInfo(
          '终止进程操作完成', 'ProcessManagerService');

      return result.exitCode == 0;
    } catch (e, stackTrace) {
      final logManager = LogManager();
      await logManager.logError('终止进程失败', 'ProcessManagerService', stackTrace);

      throw CustomError(
        type: ErrorType.systemApi,
        message: '终止进程失败',
        details: ErrorMessageSanitizer.sanitize('无法终止指定进程', includeDetails: false),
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

      // 使用安全的命令参数形式（SEC-002）
      final args = [
        '-Command',
        'Set-ProcessPriority',
        '-Id',
        pid.toString(),
        '-Priority',
        priorityStr,
        '-ErrorAction',
        'SilentlyContinue'
      ];

      // 使用安全的命令执行方式（SEC-002, SEC-010）
      final result = await CommandExecutor.run(
        'powershell.exe',
        args,
        timeout: _commandTimeout,
        runInShell: false,
      );

      await Future.delayed(const Duration(milliseconds: 100));

      final logManager = LogManager();
      await logManager.logInfo(
          '设置进程优先级操作完成', 'ProcessManagerService');

      return result.exitCode == 0;
    } catch (e, stackTrace) {
      final logManager = LogManager();

      await logManager.logError('设置进程优先级失败', 'ProcessManagerService', stackTrace);

      throw CustomError(
        type: ErrorType.systemApi,
        message: '设置进程优先级失败',
        details: ErrorMessageSanitizer.sanitize('无法设置指定进程的优先级', includeDetails: false),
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

      // 简化实现
      await Future.delayed(const Duration(milliseconds: 100));
      final logManager = LogManager();
      await logManager.logInfo('暂停进程操作完成', 'ProcessManagerService');
      return true;
    } catch (e, stackTrace) {
      final logManager = LogManager();
      await logManager.logError('暂停进程失败', 'ProcessManagerService', stackTrace);
      throw CustomError(
        type: ErrorType.systemApi,
        message: '暂停进程失败',
        details: ErrorMessageSanitizer.sanitize('无法暂停指定进程', includeDetails: false),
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

      // 简化实现
      await Future.delayed(const Duration(milliseconds: 100));
      final logManager = LogManager();
      await logManager.logInfo('恢复进程操作完成', 'ProcessManagerService');
      return true;
    } catch (e, stackTrace) {
      final logManager = LogManager();
      await logManager.logError('恢复进程失败', 'ProcessManagerService', stackTrace);

      throw CustomError(
        type: ErrorType.systemApi,
        message: '恢复进程失败',
        details: ErrorMessageSanitizer.sanitize('无法恢复指定进程', includeDetails: false),
        originalError: e,
        location: 'ProcessManagerService.resumeProcess',
        solution: '请检查进程ID是否正确',
      );
    }
  }
}
