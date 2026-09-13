// part of system_optimizer.dart —— 电源与系统保护 mixin。
part of 'system_optimizer.dart';

/// 电源计划与系统保护设置混入。
mixin SystemOptimizerPowerMixin on SystemOptimizerBase {
  // Get power settings
  Future<PowerSettings> getPowerSettings() async {
    await _logManager.logInfo('Getting power settings...', 'SystemOptimizer');
    try {
      // Use Windows Management Instrumentation (WMI) to get power plans
      final result = await CommandExecutor.run('powercfg', [
        '/list',
      ], runInShell: false);
      if (result.exitCode == 0) {
        // Parse power plans from output
        final plans = parsePowerPlans(result.stdout.toString());
        return PowerSettings(
          currentPlan: plans.isNotEmpty ? plans[0].id : '',
          plans: plans,
        );
      }
    } on Object catch (e) {
      await _logManager.logError(
        'Failed to get power settings: $e',
        'SystemOptimizer',
      );
    }
    // Return default values on error
    return PowerSettings(currentPlan: '', plans: []);
  }

  // Set power plan
  Future<bool> setPowerPlan(String planId) async {
    await _logManager.logInfo(
      'Setting power plan: $planId',
      'SystemOptimizer',
    );
    try {
      // Use powercfg command to set power plan
      final result = await CommandExecutor.run('powercfg', [
        '/setactive',
        planId,
      ], runInShell: false);
      if (result.exitCode == 0) {
        await _logManager.logInfo(
          'Power plan set successfully',
          'SystemOptimizer',
        );
        return true;
      } else {
        await _logManager.logError(
          'Failed to set power plan: ${result.stderr}',
          'SystemOptimizer',
        );
        return false;
      }
    } on Object catch (e) {
      await _logManager.logError(
        'Failed to set power plan: $e',
        'SystemOptimizer',
      );
      return false;
    }
  }

  // Get system protection settings
  Future<SystemProtectionSettings> getSystemProtectionSettings() async {
    await _logManager.logInfo(
      'Getting system protection settings...',
      'SystemOptimizer',
    );
    try {
      // Use wmic to get system protection settings for the C: drive
      final result = await CommandExecutor.run(
        'powershell',
        [
          '-NoProfile',
          '-NonInteractive',
          '-Command',
          r'Get-CimInstance -ClassName Win32_ShadowCopyVolume | ForEach-Object { "VolumeName=$($_.VolumeName)"; "DeviceObject=$($_.DeviceObject)"; "" }',
        ],
        runInShell: false,
      );
      bool enabled =
          result.exitCode == 0 && result.stdout.toString().isNotEmpty;
      // Get disk space usage (simplified implementation)
      final diskSpaceResult = await CommandExecutor.run('vssadmin', [
        'list',
        'shadowstorage',
      ], runInShell: false);
      int diskSpaceUsage = 5; // Default value
      if (diskSpaceResult.exitCode == 0) {
        diskSpaceUsage = parseShadowStorageUsage(
          diskSpaceResult.stdout.toString(),
        );
      }
      return SystemProtectionSettings(
        enabled: enabled,
        diskSpaceUsage: diskSpaceUsage,
        restorePoints: [],
      );
    } on Object catch (e) {
      await _logManager.logError(
        'Failed to get system protection settings: $e',
        'SystemOptimizer',
      );
      // Return default values on error
      return SystemProtectionSettings(
        enabled: true,
        diskSpaceUsage: 5,
        restorePoints: [],
      );
    }
  }

  // Set system protection settings
  Future<bool> setSystemProtectionSettings(
    SystemProtectionSettings settings,
  ) async {
    await _logManager.logInfo(
      'Setting system protection settings...',
      'SystemOptimizer',
    );
    try {
      // Set system protection enabled state
      final enableResult = await CommandExecutor.run('vssadmin', [
        'enable',
        'shadowstorage',
        '/for=C:',
        '/on=C:',
        '/maxsize=${settings.diskSpaceUsage}%',
      ], runInShell: false);
      if (enableResult.exitCode == 0) {
        await _logManager.logInfo(
          'System protection settings updated successfully',
          'SystemOptimizer',
        );
        return true;
      }
      await _logManager.logError(
        'Failed to set system protection: ${enableResult.stderr}',
        'SystemOptimizer',
      );
      return false;
    } on Object catch (e) {
      await _logManager.logError(
        'Failed to set system protection settings: $e',
        'SystemOptimizer',
      );
      return false;
    }
  }
}