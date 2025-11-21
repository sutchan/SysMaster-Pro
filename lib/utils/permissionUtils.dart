/// 文件名: permissionUtils.dart
import 'package:process_run/process_run.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../modules/logManager.dart' as log;


/// Permission utility class for checking and requesting permissions
class PermissionUtils {
  /// Check if the application has administrator rights on Windows
  static Future<bool> hasAdminRights() async {
    if (kIsWeb) {
      return false;
    }

    try {
      // Use PowerShell to check if the application has administrator rights
      final result = await runExecutableArguments('powershell', [
        '-Command',
        '([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")'
      ]);

      return result.stdout.toString().trim().toLowerCase() == 'true';
    } catch (e) {
      log.LogManager.logError('Error checking administrator privileges: $e', 'PermissionUtils');
      return false;
    }
  }

  /// Request administrator rights on Windows
  static Future<bool> requestAdminRights() async {
    if (kIsWeb) {
      return false;
    }

    // Check if the application already has administrator rights
    final hasAdmin = await hasAdminRights();
    if (hasAdmin) {
      return true;
    }

    // On Windows, we cannot programmatically request administrator rights
    // We return false to indicate that the operation is not supported
    log.LogManager.logWarning('Cannot programmatically request administrator rights on Windows, please run the application as administrator', 'PermissionUtils');
    return false;
  }

  /// Check if the application has sudo rights on Linux
  static Future<bool> hasSudoRights() async {
    if (kIsWeb) {
      return false;
    }

    try {
      // Check if the current user belongs to sudo or admin groups
      final result = await runExecutableArguments('groups', []);
      final groups = result.stdout.toString().trim();
      return groups.contains('sudo') || groups.contains('admin');
    } catch (e) {
      log.LogManager.logError('Error checking sudo privileges: $e', 'PermissionUtils');
      return false;
    }
  }

  /// Request sudo rights on Linux
  static Future<bool> requestSudoRights() async {
    if (kIsWeb) {
      return false;
    }

    // On Linux, we cannot programmatically request sudo rights
    try {
      // Try to run a simple sudo command to check if we already have sudo rights
      final result = await runExecutableArguments('sudo', ['-n', 'echo', 'test']);
      return result.exitCode == 0;
    } catch (e) {
      log.LogManager.logWarning('Cannot programmatically request sudo rights on Linux', 'PermissionUtils');
      return false;
    }
  }

  /// Check if the application has permission to execute a command
  static Future<bool> hasCommandPermission(String command) async {
    try {
      // Try to run the command with --help to check if we have permission to execute it
      final result = await runExecutableArguments(command, ['--help']);
      return result.exitCode == 0 || result.exitCode == 1; // Many commands return 1 for --help
    } catch (e) {
      log.LogManager.logError('Error checking command permission ($command): $e', 'PermissionUtils');
      return false;
    }
  }
}