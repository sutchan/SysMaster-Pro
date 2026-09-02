// 系统优化器中可复用的纯函数与命令封装（从 system_optimizer.dart 抽离）。
import 'package:sysmaster_pro/models/system_optimization.dart';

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

// 解析 powercfg /list 输出为电源计划列表
List<PowerPlan> parsePowerPlans(String output) {
  final plans = <PowerPlan>[];
  final lines = output.split('\n');
  for (final line in lines) {
    if (!line.contains('GUID')) continue;
    // 形如「电源方案 GUID: 381b4222-....  (平衡)」：
    // 冒号左侧是标签（含 "GUID" 字样），右侧才是 GUID 与括号内的名称，
    // 因此必须从冒号右侧取值，否则会误把标签词 "GUID" 当成 ID。
    final colon = line.indexOf(':');
    if (colon < 0) continue;
    final value = line.substring(colon + 1).trim();
    if (value.isEmpty) continue;
    final guid = value.split(RegExp(r'\s+')).first;
    if (guid.isEmpty) continue;
    final nameMatch = RegExp(r'\(([^)]*)\)').firstMatch(value);
    final name = nameMatch?.group(1)?.trim() ?? '';
    plans.add(PowerPlan(id: guid, name: name, description: ''));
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
