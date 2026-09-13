// 磁盘使用率 CSV 解析（纯函数，可单测）。
//
// 兼容两种命令输出形态：
//  1. wmic `logicaldisk get DeviceID,Size,FreeSpace /format:csv`
//     → 含 `Node` 前缀列：`Node,DeviceID,Size,FreeSpace`（4 列，DeviceID 在第 1 列）；
//  2. PowerShell `Write-Output "DeviceID,Size,FreeSpace"` + CIM 数据行
//     → `DeviceID,Size,FreeSpace`（3 列，DeviceID 在第 0 列）。
//
// 实现要点：优先用**表头行**定位列下标，无表头时按列数推断。
// 历史坑：v1.8.121 迁移到 PowerShell 后输出由 4 列变 3 列，而解析侧仍写死
// `parts.length >= 4` + `parts[1..3]`，导致所有磁盘被静默跳过、使用率恒为空。

/// 由一行字段推断 (DeviceID, Size, FreeSpace) 三列下标；无法推断时返回 null。
(int, int, int)? resolveDiskUsageColumns(List<String> parts) {
  final lower = parts.map((p) => p.toLowerCase()).toList();
  final idIndex = lower.indexOf('deviceid');
  if (idIndex >= 0) {
    final sizeIndex = lower.indexOf('size');
    final freeIndex = lower.indexOf('freespace');
    if (sizeIndex < 0 || freeIndex < 0) return null;
    return (idIndex, sizeIndex, freeIndex);
  }
  // 无表头：按列数推断（4 列含 Node 前缀 / 3 列无前缀）
  if (parts.length >= 4) return (1, 2, 3);
  if (parts.length == 3) return (0, 1, 2);
  return null;
}

/// 解析磁盘使用率 CSV，返回「设备名 → 使用率百分比（0-100）」。
///
/// - 表头行、空行、容量为 0（如无介质的光驱）与非数字行会被跳过；
/// - 使用率按 `(总容量 - 可用容量) / 总容量 * 100` 计算并夹取到 0-100。
Map<String, double> parseDiskUsageCsv(String output) {
  final result = <String, double>{};
  (int, int, int)? columns;

  for (final rawLine in output.split('\n')) {
    final line = rawLine.trim();
    if (line.isEmpty) continue;
    final parts = line.split(',').map((p) => p.trim()).toList();

    columns ??= resolveDiskUsageColumns(parts);
    final resolved = columns;
    if (resolved == null) continue;
    if (parts.length <= resolved.$3) continue;

    final deviceId = parts[resolved.$1];
    if (deviceId.isEmpty || deviceId.toLowerCase() == 'deviceid') continue;

    final totalSize = int.tryParse(parts[resolved.$2]) ?? 0;
    if (totalSize <= 0) continue;
    final freeSize = int.tryParse(parts[resolved.$3]) ?? 0;

    final usage = ((totalSize - freeSize) / totalSize) * 100;
    result[deviceId] = usage.clamp(0, 100).toDouble();
  }

  return result;
}
