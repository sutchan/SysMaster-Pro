// test/utils/disk_model_value_equality_test.dart
//
// 磁盘类模型的值相等语义测试（DiskUsage / LargeFile / DuplicateFileGroup）。
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/models/disk_analysis.dart';

void main() {
  group('项目模型值相等', () {
    test('DiskUsage 计算字段 usagePercentage 不参与相等性', () {
      final a = DiskUsage(
        driveLetter: 'C:',
        totalSize: 100,
        usedSize: 50,
        freeSize: 50,
      );
      final b = DiskUsage(
        driveLetter: 'C:',
        totalSize: 100,
        usedSize: 50,
        freeSize: 50,
      );
      expect(a, equals(b));
      expect(a.usagePercentage, b.usagePercentage);
      expect(a.hashCode, b.hashCode);
    });

    test('LargeFile 全字段值相等（既有手写相等保持可用）', () {
      final t = DateTime(2026, 1, 1);
      final a = LargeFile(
        path: 'C:/a.txt',
        name: 'a.txt',
        size: 10,
        modifiedTime: t,
        fileType: 'doc',
      );
      final b = LargeFile(
        path: 'C:/a.txt',
        name: 'a.txt',
        size: 10,
        modifiedTime: t,
        fileType: 'doc',
      );
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
    });

    test('DuplicateFileGroup 仅以 hash+size 为业务键（保留刻意设计）', () {
      final t = DateTime(2026, 1, 1);
      final f1 = LargeFile(
        path: 'C:/a.txt',
        name: 'a.txt',
        size: 10,
        modifiedTime: t,
        fileType: 'doc',
      );
      final f2 = LargeFile(
        path: 'D:/b.txt',
        name: 'b.txt',
        size: 10,
        modifiedTime: t,
        fileType: 'doc',
      );
      final g1 = DuplicateFileGroup(hash: 'h1', size: 10, files: [f1]);
      // files 内容不同，但 hash/size 相同：按业务键视为同一组，
      // 以保证 selectedDuplicateFiles 的 contains/remove 成员判定稳定。
      final g2 = DuplicateFileGroup(hash: 'h1', size: 10, files: [f2]);
      expect(g1, equals(g2));
      expect(g1.hashCode, g2.hashCode);
      expect(
        g1,
        isNot(
          equals(DuplicateFileGroup(hash: 'other', size: 10, files: [f1])),
        ),
      );
    });
  });
}
