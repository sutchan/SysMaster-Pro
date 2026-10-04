// 系统负载采样 · 原生平台实现（PowerShell CIM）
// path: lib/services/system_load_io.dart v1.8.146
import 'dart:io';

class SystemLoadService {
  /// 采样 CPU 总占用率（0~100）。任何异常均回退 0，保证调用方不崩溃。
  static Future<double> cpuUsagePercent() async {
    if (!Platform.isWindows) return 0;
    try {
      final result = await Process.run(
        'powershell',
        const [
          '-NoProfile',
          '-NonInteractive',
          '-ExecutionPolicy',
          'Bypass',
          '-Command',
          r'''(Get-CimInstance Win32_Processor | Measure-Object -Property LoadPercentage -Average).Average''',
        ],
        runInShell: false,
      ).timeout(const Duration(seconds: 5));
      if (result.exitCode != 0) return 0;
      final out = (result.stdout as String? ?? '').trim();
      return double.tryParse(out) ?? 0;
    } catch (_) {
      return 0;
    }
  }
}
