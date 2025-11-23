/// 文件名: permissionUtils.dart
/// 版本号: 1.0.0
/// 更新日期: 2025-11-22
/// 描述: 权限工具类，用于检查和请求系统权限（如管理员权限或sudo权限）。
/// 主要用于Windows和Linux平台，Web平台和其他平台默认视为拥有权限。

import 'dart:io' as io;
import 'package:flutter/foundation.dart' show kIsWeb;
import '../modules/logManager.dart' as log; // 修正导入路径
import 'package:process_run/process_run.dart';

/// 权限工具类
/// 提供了检查和请求系统权限（如管理员权限或sudo权限）的功能。
/// 主要用于Windows和Linux平台，Web平台和其他平台默认视为拥有权限。
class PermissionUtils {
  /// 检查当前是否具有管理员权限 (Windows)
  ///
  /// 在Windows平台上，此方法通过尝试执行一个需要管理员权限的命令来检查。
  /// 如果命令成功执行，则认为具有管理员权限。
  ///
  /// 返回值：一个Future<bool>，表示是否具有管理员权限。
  static Future<bool> hasAdminRights() async {
    if (kIsWeb || !io.Platform.isWindows) {
      return true; // 非Windows或Web平台默认有权限
    }
    try {
      // 尝试执行一个需要管理员权限的命令，例如修改系统时间
      // 注意：这里使用一个相对安全的命令进行测试，实际应用中可能需要更精确的判断
      final results = await run(
        'net session',
        runInShell: true,
        stdout: null, // 不输出到控制台
        stderr: null, // 不输出到控制台
        workingDirectory: io.Directory.current.path
      );
      return results.isNotEmpty && results.first.exitCode == 0;
    } catch (e) {
      log.LogManager.logError('检查管理员权限失败: $e', 'PermissionUtils');
      return false;
    }
  }

  /// 请求管理员权限 (Windows)
  ///
  /// 在Windows平台上，此方法会尝试通过UAC提示请求管理员权限。
  ///
  /// 返回值：一个Future<bool>，表示权限请求是否成功。
  static Future<bool> requestAdminRights() async {
    if (kIsWeb || !io.Platform.isWindows) {
      return true; // 非Windows或Web平台默认有权限
    }
    try {
      // 尝试通过ShellExecute请求管理员权限
      // 这是一个复杂的跨进程操作，通常需要特定的FFI调用或外部工具
      // 鉴于Flutter的跨平台特性，这里提供一个简化的示例，实际可能需要更复杂的实现
      // 例如，使用'runas'命令（如果可用）或调用Win32 API
      log.LogManager.logInfo('尝试请求管理员权限...', 'PermissionUtils');
      // 实际的UAC提升通常需要重新启动应用程序或使用特定的COM接口
      // 这里仅作示意，不保证能直接弹出UAC提示并提升当前进程权限
      // 更好的做法是启动一个新进程并以管理员身份运行
      final results = await run(
        'powershell -Command "Start-Process \"'
        '${io.Platform.resolvedExecutable}\" -Verb RunAs"',
        runInShell: true,
        stdout: null,
        stderr: null,
        workingDirectory: io.Directory.current.path
      );
      return results.isNotEmpty && results.first.exitCode == 0;
    } catch (e) {
      log.LogManager.logError('请求管理员权限失败: $e', 'PermissionUtils');
      return false;
    }
  }

  /// 检查当前是否具有sudo权限 (Linux)
  ///
  /// 在Linux平台上，此方法通过检查当前用户是否在sudo组中或是否可以无密码执行sudo来判断。
  ///
  /// 返回值：一个Future<bool>，表示是否具有sudo权限。
  static Future<bool> hasSudoRights() async {
    if (kIsWeb || !io.Platform.isLinux) {
      return true; // 非Linux或Web平台默认有权限
    }
    try {
      // 尝试执行一个无密码的sudo命令，例如sudo -n true
      final results = await run(
        'sudo -n true',
        runInShell: true,
        stdout: null,
        stderr: null,
        workingDirectory: io.Directory.current.path
      );
      return results.isNotEmpty && results.first.exitCode == 0;
    } catch (e) {
      log.LogManager.logError('检查sudo权限失败: $e', 'PermissionUtils');
      return false;
    }
  }

  /// 请求sudo权限 (Linux)
  ///
  /// 在Linux平台上，此方法会尝试通过命令行提示请求sudo密码。
  ///
  /// 返回值：一个Future<bool>，表示权限请求是否成功。
  static Future<bool> requestSudoRights() async {
    if (kIsWeb || !io.Platform.isLinux) {
      return true; // 非Linux或Web平台默认有权限
    }
    try {
      log.LogManager.logInfo('尝试请求sudo权限...', 'PermissionUtils');
      // 实际的sudo密码提示需要用户交互，这里仅作示意
      // 更好的做法是启动一个新进程并以sudo身份运行
      final results = await run(
        'sudo -S true', // -S 从标准输入读取密码
        runInShell: true,
        stdout: null,
        stderr: null,
        workingDirectory: io.Directory.current.path
      );
      return results.isNotEmpty && results.first.exitCode == 0;
    } catch (e) {
      log.LogManager.logError('请求sudo权限失败: $e', 'PermissionUtils');
      return false;
    }
  }
}
