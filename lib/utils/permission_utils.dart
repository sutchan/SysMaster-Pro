import 'package:process_run/process_run.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../modules/log_manager.dart' as log;
// 根据平台条件导入文件系统库
import 'dart:io' if (dart.library.html) 'dart:html' as platform;

/// 权限工具类，用于检查和请求系统权限
class PermissionUtils {
  /// 检查是否有管理员权限（Windows系统）
  static Future<bool> hasAdminRights() async {
    if (kIsWeb || !platform.Platform.isWindows) {
      return false;
    }

    try {
      // 使用PowerShell命令检查是否有管理员权限
      final result = await runExecutableArguments('powershell', [
        '-Command',
        '([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")'
      ]);

      return result.stdout.toString().trim().toLowerCase() == 'true';
    } catch (e) {
      log.LogManager.logError('检查管理员权限失败: $e', 'PermissionUtils');
      return false;
    }
  }

  /// 请求管理员权限（Windows系统）
  static Future<bool> requestAdminRights() async {
    if (kIsWeb || !platform.Platform.isWindows) {
      return false;
    }

    // 检查是否已经有管理员权限
    final hasAdmin = await hasAdminRights();
    if (hasAdmin) {
      return true;
    }

    // 注意：在Windows上，通常需要重新启动应用程序以获取管理员权限
    // 这里可以返回false，并在UI层提示用户需要以管理员身份重启应用
    log.LogManager.logWarning('需要以管理员身份运行应用程序以执行系统操作', 'PermissionUtils');
    return false;
  }

  /// 检查是否有sudo权限（Linux系统）
  static Future<bool> hasSudoRights() async {
    if (kIsWeb || !platform.Platform.isLinux) {
      return false;
    }

    try {
      // 检查当前用户是否在sudo组中
      final result = await runExecutableArguments('groups', []);
      final groups = result.stdout.toString().trim();
      return groups.contains('sudo') || groups.contains('admin');
    } catch (e) {
      log.LogManager.logError('检查sudo权限失败: $e', 'PermissionUtils');
      return false;
    }
  }

  /// 请求sudo权限（Linux系统）
  static Future<bool> requestSudoRights() async {
    if (kIsWeb || !platform.Platform.isLinux) {
      return false;
    }

    // 在Linux上，可以通过命令行请求sudo权限
    try {
      // 尝试执行一个简单的sudo命令，这会提示用户输入密码
      final result = await runExecutableArguments('sudo', ['-n', 'echo', 'test']);
      return result.exitCode == 0;
    } catch (e) {
      log.LogManager.logWarning('需要sudo权限以执行系统操作', 'PermissionUtils');
      return false;
    }
  }

  /// 检查是否有权限执行指定命令
  static Future<bool> hasCommandPermission(String command) async {
    try {
      // 尝试执行命令，检查是否有权限
      final result = await runExecutableArguments(command, ['--help']);
      return result.exitCode == 0 || result.exitCode == 1; // 大多数命令返回0或1表示可用
    } catch (e) {
      log.LogManager.logError('检查命令权限失败 ($command): $e', 'PermissionUtils');
      return false;
    }
  }
}