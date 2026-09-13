import 'dart:async';
import 'dart:io';
import 'package:sysmaster_pro/models/system_cleanup.dart';
import 'package:sysmaster_pro/models/disk_info.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';

part 'c_drive_scanner_scan_mixin.dart';
part 'c_drive_scanner_cache_mixin.dart';

// C盘扫描器类
class CDriveScanner with CDriveScannerScanMixin, CDriveScannerCacheMixin {
  @override
  final LogManager _logManager;

  CDriveScanner(this._logManager);

  // 获取回收站信息
  Future<RecycleBinInfo> getRecycleBinInfo() async {
    try {
      // 使用PowerShell命令获取回收站大小
      final result = await CommandExecutor.run(
        'powershell.exe',
        [
          '-Command',
          '(New-Object -ComObject Shell.Application).NameSpace(0x000a).Self.InvokeVerb("Properties").GetFolder.Size',
        ],
        timeout: Duration(seconds: 10),
        runInShell: false,
      );

      if (result.exitCode == 0) {
        // 解析结果（预留：后续可解析 stdout 得到回收站大小）
        return RecycleBinInfo(size: 0);
      } else {
        return RecycleBinInfo(size: 0);
      }
    } on Object catch (e, st) {
      await _logManager.logError(
        'Failed to get recycle bin info: $e',
        'CDriveScanner',
        st,
      );
      return RecycleBinInfo(size: 0);
    }
  }
}
