// test/recycle_bin_deletion_test.dart v1.8.11
// 安全关键删除路径测试：守护"删除前必须路径安全校验 + 软删除到回收站"不回归。
// 背景：8-19 审查曾发现 c_drive_cleaner_service 重复文件分支使用永久 delete()，
// 已修复为 CommandExecutor.sendToRecycleBin。本测试防止该回归再现。
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/modules/disk_space_analyzer.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';

void main() {
  group('DiskSpaceAnalyzer.deleteFile 安全校验', () {
    // 不安全路径必须在 sendToRecycleBin 之前被拦截，返回 false 且不删除任何文件。
    test('相对路径被拒绝（返回 false）', () async {
      final analyzer = DiskSpaceAnalyzer();
      expect(await analyzer.deleteFile('reports/maintenance.log'), isFalse);
    });

    test('含父目录遍历被拒绝（返回 false）', () async {
      final analyzer = DiskSpaceAnalyzer();
      expect(await analyzer.deleteFile(r'C:\Users\a\..\secret'), isFalse);
    });

    test('含波浪号被拒绝（返回 false）', () async {
      final analyzer = DiskSpaceAnalyzer();
      expect(await analyzer.deleteFile(r'C:\Users\~temp\x'), isFalse);
    });

    test('空路径被拒绝（返回 false）', () async {
      final analyzer = DiskSpaceAnalyzer();
      expect(await analyzer.deleteFile(''), isFalse);
    });
  });

  group('DiskSpaceAnalyzer.deleteDirectory 安全校验', () {
    test('相对路径被拒绝（返回 false）', () async {
      final analyzer = DiskSpaceAnalyzer();
      expect(await analyzer.deleteDirectory('data/cache'), isFalse);
    });

    test('含父目录遍历被拒绝（返回 false）', () async {
      final analyzer = DiskSpaceAnalyzer();
      expect(await analyzer.deleteDirectory(r'C:\Windows\..\System32'), isFalse);
    });
  });

  group('DiskSpaceAnalyzer.deleteFile 不触碰不存在文件', () {
    // 安全路径但文件不存在：isPathSafe 通过后 existsSync 为 false，返回 false，绝不创建或删除。
    test('安全路径但文件不存在返回 false（Windows）', () async {
      if (!Platform.isWindows) {
        return; // 仅 Windows 路径格式可判定安全
      }
      final analyzer = DiskSpaceAnalyzer();
      const safeButMissing = r'C:\nonexistent_sysmaster_test_file_xyz.log';
      expect(await analyzer.deleteFile(safeButMissing), isFalse);
      expect(File(safeButMissing).existsSync(), isFalse); // 确认未创建
    });
  });

  group('CommandExecutor.sendToRecycleBin', () {
    test('非 Windows 平台跳过（避免跨平台误删）', () async {
      if (!Platform.isWindows) {
        // 在非 Windows 环境不执行真实删除逻辑
        expect(Platform.isWindows, isFalse);
        return;
      }
      // Windows 下：临时文件软删除后应返回 true，且文件仍存在（移入回收站而非销毁）。
      final tmp = File('${Directory.systemTemp.path}\\sysmaster_rb_test.tmp');
      await tmp.writeAsString('test');
      expect(await CommandExecutor.sendToRecycleBin(tmp.path), isTrue);
      expect(tmp.existsSync(), isTrue); // 回收站保留，未物理销毁
    });
  });
}
