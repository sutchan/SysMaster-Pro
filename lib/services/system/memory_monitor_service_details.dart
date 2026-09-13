// 内存监控·详情查询组：内存详情/进程内存/CSV解析。
part of 'memory_monitor_service.dart';

extension MemoryMonitorDetails on MemoryMonitorService {
  Future<MemoryDetails> getMemoryDetails() async {
    try {
      final result = await CommandExecutor.run(
        'powershell',
        [
          '-NoProfile',
          '-NonInteractive',
          '-Command',
          r'Get-CimInstance -ClassName Win32_PhysicalMemory | ForEach-Object { "Capacity=$($_.Capacity)"; "Manufacturer=$($_.Manufacturer)"; "PartNumber=$($_.PartNumber)"; "Speed=$($_.Speed)"; "" }',
        ],
        timeout: MemoryMonitorService._commandTimeout,
        runInShell: false,
      );
      final memoryInfoOutput = result.stdout;
      final memoryModules = <MemoryModule>[];
      final memoryBlocks = memoryInfoOutput.split('\n\n');

      for (final block in memoryBlocks) {
        if (block.trim().isEmpty) continue;
        final capacityMatch = RegExp(r'Capacity=(\d+)').firstMatch(block);
        final manufacturerMatch = RegExp(
          r'Manufacturer=(.*)',
        ).firstMatch(block);
        final partNumberMatch = RegExp(r'PartNumber=(.*)').firstMatch(block);
        final speedMatch = RegExp(r'Speed=(\d+)').firstMatch(block);
        if (capacityMatch != null) {
          final capacity = int.parse(capacityMatch.group(1)!);
          final manufacturer = manufacturerMatch?.group(1)?.trim() ?? '';
          final partNumber = partNumberMatch?.group(1)?.trim() ?? '';
          final speed = speedMatch != null
              ? int.parse(speedMatch.group(1)!)
              : 0;
          memoryModules.add(
            MemoryModule(
              capacity: capacity,
              manufacturer: manufacturer,
              partNumber: partNumber,
              speed: speed,
            ),
          );
        }
      }
      return MemoryDetails(memoryModules: memoryModules);
    } on Object catch (e, st) {
      await LogManager().logError(
        'getMemoryDetails failed',
        'MemoryMonitorService',
        st,
      );
      return MemoryDetails(memoryModules: []);
    }
  }

  Future<List<ProcessMemoryUsage>> getProcessMemoryUsage() async {
    try {
      final result = await CommandExecutor.run(
        'tasklist',
        ['/fo', 'csv', '/nh', '/fi', 'STATUS eq RUNNING'],
        timeout: MemoryMonitorService._commandTimeout,
        runInShell: false,
      );
      final output = result.stdout;
      final lines = output.split('\n');
      final processMemoryList = <ProcessMemoryUsage>[];
      for (final line in lines) {
        if (line.trim().isEmpty) continue;
        final parts = _parseCsvLine(line);
        if (parts.length >= 5) {
          final name = parts[0].trim();
          final pidStr = parts[1].trim();
          final memUsageStr = parts[4].trim().replaceAll(',', '');
          final pid = int.tryParse(pidStr);
          final memUsage = int.tryParse(memUsageStr);
          if (pid != null && memUsage != null) {
            processMemoryList.add(
              ProcessMemoryUsage(
                name: name,
                pid: pid,
                memoryUsage: memUsage * 1024,
              ),
            );
          }
        }
      }
      processMemoryList.sort((a, b) => b.memoryUsage.compareTo(a.memoryUsage));
      return processMemoryList;
    } on Object catch (e, st) {
      await LogManager().logError(
        'getProcessMemoryUsage failed',
        'MemoryMonitorService',
        st,
      );
      return [];
    }
  }

  List<String> _parseCsvLine(String line) {
    final parts = <String>[];
    final buffer = StringBuffer();
    bool inQuotes = false;
    for (int i = 0; i < line.length; i++) {
      final char = line[i];
      if (char == '"') {
        inQuotes = !inQuotes;
      } else if (char == ',' && !inQuotes) {
        parts.add(buffer.toString());
        buffer.clear();
      } else {
        buffer.write(char);
      }
    }
    parts.add(buffer.toString());
    return parts;
  }
}
