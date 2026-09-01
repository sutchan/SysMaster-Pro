// test/modules/disk_space_analyzer_test.dart
//
// 磁盘空间分析器单元测试：单例一致性、initialize 不抛错、simulate 分支返回正确 DiskInfo。
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/modules/disk_space_analyzer.dart';
import 'package:sysmaster_pro/models/disk_info.dart';

void main() {
  group('DiskSpaceAnalyzer 单例与生命周期', () {
    test('factory 返回同一实例', () {
      expect(DiskSpaceAnalyzer(), same(DiskSpaceAnalyzer()));
    });

    test('initialize 不抛异常', () async {
      final a = DiskSpaceAnalyzer();
      expect(() async => a.initialize(), returnsNormally);
      await a.initialize();
    });
  });

  group('DiskSpaceAnalyzer.getDiskInfo', () {
    test('simulate=true 返回两条预设磁盘且字段正确', () async {
      final disks = await DiskSpaceAnalyzer().getDiskInfo(simulate: true);
      expect(disks, hasLength(2));
      expect(disks.first, isA<DiskInfo>());
      expect(disks[0].driveLetter, 'C:');
      expect(disks[0].fileSystem, 'NTFS');
      expect(disks[0].totalSize, 1000000000000);
      expect(disks[1].driveLetter, 'D:');
    });

    test('simulate=true 字段自洽（used+free==total）', () async {
      final disks = await DiskSpaceAnalyzer().getDiskInfo(simulate: true);
      for (final d in disks) {
        expect(d.usedSize + d.freeSize, d.totalSize);
      }
    });
  });
}
