// CI 防复发：扫描 lib/ 下的顶层类型声明（class / enum / mixin / extension），
// 发现跨文件重名即报错退出。本脚本用于替代"靠评审拦重名"——评审已证明拦不住。
//
// 运行：
//   dart run scripts/check_duplicate_types.dart [rootPath]
//
// 退出码：
//   0 = 无未白名单的跨文件重名
//   1 = 发现新的跨文件重名（应阻断 CI）
//
// 检测核心见 lib/utils/duplicate_type_scanner.dart（已单列以便单测，Q8）。
// Q13 已消除网络域 6 个重名（SystemNetworkAdapter/SystemNetworkSpeed/OptimizationNetworkAdapter/
// MonitorNetworkAdapter/MonitorNetworkSpeed/OptimizationNetworkSpeed）。
// 仍有 Q11 审计补全后发现的 5 组历史 split-brain 重名（OptimizationSuggestion/LogLevel/
// LogEntry/MemoryUsage/MemoryCleanupResult）暂列默认白名单，待 Q16 专项收敛后移除。
import 'dart:io';

import 'package:sysmaster_pro/utils/duplicate_type_scanner.dart';

void main(List<String> args) {
  final root = args.isNotEmpty ? args.first : 'lib';
  final dupes = findCrossFileDuplicates(root);

  if (dupes.isEmpty) {
    print('OK: $root 无未白名单的跨文件重名类型。');
    return;
  }

  dupes.forEach((name, locs) {
    stderr.writeln('ERROR: $name 存在 ${locs.length} 处跨文件声明：');
    for (final loc in locs) stderr.writeln('    - $loc');
  });
  stderr.writeln('\n发现跨文件重名类型，请消除歧义后再合入。');
  exit(1);
}
