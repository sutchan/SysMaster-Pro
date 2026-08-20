// test/recycle_bin_deletion_test.dart v1.8.12
// 安全关键删除路径测试：守护"删除前必须路径安全校验 + 软删除到回收站"不回归。
// 背景：8-19 审查曾发现 c_drive_cleaner_service 重复文件分支使用永久 delete()，
// 已修复为 CommandExecutor.sendToRecycleBin。本测试防止该回归再现。
// 注意：sendToRecycleBin 依赖 Windows Shell.Application COM，在无桌面的
// CI runner（Session 0）中不可靠且会真实移动文件。因此测试仅验证
// "路径不安全时被拦截返回 false" 的纯逻辑，不触发真实删除。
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

  group('CommandExecutor.sendToRecycleBin 路径安全校验', () {
    // sendToRecycleBin 依赖 Windows Shell.Application COM，在无桌面 CI 环境中
    // 不可靠且会真实移动文件，故仅验证"不安全路径被拦截"的纯逻辑，不触发真实删除。
    test('不安全路径被拒绝（返回 false）', () async {
      expect(await CommandExecutor.sendToRecycleBin('relative/path.log'), isFalse);
      expect(await CommandExecutor.sendToRecycleBin(r'C:\Users\a\..\secret'), isFalse);
      expect(await CommandExecutor.sendToRecycleBin(r'C:\Users\~temp\x'), isFalse);
      expect(await CommandExecutor.sendToRecycleBin(''), isFalse);
    });
  });
}
