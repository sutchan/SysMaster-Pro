// lib/modules/system_optimizer_impl.dart v1.6.3
// 系统优化器中可复用的纯函数与命令封装（从 system_optimizer.dart 抽离）。
import '../models/system_optimization.dart';
import '../utils/command_executor.dart';

// 解析注册表输出中的启动项
List<StartupApp> parseStartupItems(String output, String registryHive) {
  final List<StartupApp> items = [];
  final lines = output.split('\n');
  for (final line in lines) {
    if (line.contains('REG_SZ')) {
      final parts = line.split('REG_SZ');
      if (parts.length == 2) {
        final name = parts[0].trim();
        final path = parts[1].trim();
        // Skip empty names or paths
        if (name.isEmpty || path.isEmpty) continue;
        // Create startup item with registry hive info
        final item = StartupApp(
          id: '$registryHive\\$name',
          name: name,
          path: path,
          enabled: true,
          delay: 0,
        );
        items.add(item);
      }
    }
  }
  return items;
}

// 根据视觉效果级别计算 reg 的 VisualFXSetting 值
int visualFxSettingValue(VisualEffectsLevel level) {
  switch (level) {
    case VisualEffectsLevel.full:
      return 1; // Let Windows choose
    case VisualEffectsLevel.basic:
    case VisualEffectsLevel.minimal:
      return 2; // Adjust for best performance
    case VisualEffectsLevel.off:
      return 3; // Custom
  }
}

// 解析 powercfg /list 输出为电源计划列表
List<PowerPlan> parsePowerPlans(String output) {
  final plans = <PowerPlan>[];
  final lines = output.split('\n');
  for (final line in lines) {
    if (line.contains('GUID')) {
      final parts = line.split(':');
      if (parts.length >= 2) {
        final guidPart = parts[0].trim();
        final namePart = parts[1].trim();
        final guid = guidPart.split(' ').last;
        final name = namePart.split('(')[0].trim();
        plans.add(PowerPlan(
          id: guid,
          name: name,
          description: '',
        ));
      }
    }
  }
  return plans;
}

// 从 vssadmin 输出解析系统保护磁盘空间使用率（百分比）
int parseShadowStorageUsage(String output) {
  int diskSpaceUsage = 5; // Default value
  final regex = RegExp(r'Used Space:\s+([\d.]+)%');
  final match = regex.firstMatch(output);
  if (match != null) {
    diskSpaceUsage = int.tryParse(match.group(1) ?? '5') ?? 5;
  }
  return diskSpaceUsage;
}
