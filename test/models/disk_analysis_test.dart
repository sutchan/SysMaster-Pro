// test/models/disk_analysis_test.dart
//
// LargeFile / DuplicateFileGroup 值相等语义测试。
// 回归背景：CDriveCleanerProvider 的 _selectedLargeFiles / _selectedDuplicateFiles
// 依赖 List.contains / remove 做成员判定；这两个模型此前只有引用相等，
// 重新扫描产生等值新对象后会导致重复添加、取消选择删不掉、勾选态错乱。
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/models/disk_analysis.dart';

LargeFile _file({
  String path = r'C:\Temp\a.log',
  String name = 'a.log',
  int size = 1024,
  String fileType = 'log',
  DateTime? modifiedTime,
}) => LargeFile(
  path: path,
  name: name,
  size: size,
  modifiedTime: modifiedTime ?? DateTime(2026, 9, 10),
  fileType: fileType,
);

void main() {
  group('LargeFile 值相等', () {
    test('全部字段相同时两个独立实例相等', () {
      expect(_file(), equals(_file()));
      expect(_file().hashCode, equals(_file().hashCode));
    });

    test('同一实例恒等（identical 短路）', () {
      final f = _file();
      expect(f == f, isTrue);
    });

    test('任一字段不同则不相等', () {
      final base = _file();
      expect(base == _file(path: r'C:\Temp\b.log'), isFalse);
      expect(base == _file(name: 'b.log'), isFalse);
      expect(base == _file(size: 2048), isFalse);
      expect(base == _file(fileType: 'tmp'), isFalse);
      expect(base == _file(modifiedTime: DateTime(2026, 9, 11)), isFalse);
    });

    test('与其它类型比较返回 false 而非抛异常', () {
      expect(_file() == Object(), isFalse);
      final Object other = 'a.log';
      expect(_file() == other, isFalse);
    });

    test('可作为 Set 去重（等值对象合并）', () {
      final set = {_file(), _file(), _file(size: 2048)};
      expect(set, hasLength(2));
    });
  });

  group('LargeFile 在选中列表中的成员判定（真实缺陷场景）', () {
    test('等值新对象能被 contains 命中', () {
      final selected = <LargeFile>[_file()];
      // 模拟重新扫描后重建的同值对象
      final rescanned = _file();
      expect(selected.contains(rescanned), isTrue);
    });

    test('取消选择时等值新对象能被 remove 移除', () {
      final selected = <LargeFile>[_file()];
      selected.remove(_file());
      expect(selected, isEmpty);
    });

    test('不同文件不会被误判为同一项', () {
      final selected = <LargeFile>[_file()];
      expect(selected.contains(_file(path: r'C:\Temp\b.log')), isFalse);
    });
  });

  group('DuplicateFileGroup 值相等（业务键 hash + size）', () {
    test('hash 与 size 相同即相等，即使 files 列表不同', () {
      final a = DuplicateFileGroup(
        hash: 'abc123',
        size: 4096,
        files: [_file()],
      );
      final b = DuplicateFileGroup(
        hash: 'abc123',
        size: 4096,
        files: [_file(path: r'C:\Other\x.log')],
      );
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });

    test('hash 不同则不相等', () {
      final a = DuplicateFileGroup(hash: 'abc', size: 4096, files: const []);
      final b = DuplicateFileGroup(hash: 'def', size: 4096, files: const []);
      expect(a == b, isFalse);
    });

    test('size 不同则不相等', () {
      final a = DuplicateFileGroup(hash: 'abc', size: 4096, files: const []);
      final b = DuplicateFileGroup(hash: 'abc', size: 8192, files: const []);
      expect(a == b, isFalse);
    });

    test('files 列表顺序变化不影响相等（避免破坏成员判定）', () {
      final a = DuplicateFileGroup(
        hash: 'abc',
        size: 4096,
        files: [_file(), _file(path: r'C:\Temp\b.log')],
      );
      final b = DuplicateFileGroup(
        hash: 'abc',
        size: 4096,
        files: [_file(path: r'C:\Temp\b.log'), _file()],
      );
      expect(a, equals(b));
    });

    test('与其它类型比较返回 false', () {
      final group = DuplicateFileGroup(hash: 'abc', size: 1, files: const []);
      expect(group == Object(), isFalse);
    });
  });

  group('DuplicateFileGroup 在选中列表中的成员判定', () {
    test('等值新对象能被 contains 命中', () {
      final selected = <DuplicateFileGroup>[
        DuplicateFileGroup(hash: 'abc', size: 4096, files: [_file()]),
      ];
      final rescanned = DuplicateFileGroup(
        hash: 'abc',
        size: 4096,
        files: [_file(path: r'C:\Temp\b.log')],
      );
      expect(selected.contains(rescanned), isTrue);
    });

    test('取消选择时等值新对象能被 remove 移除', () {
      final selected = <DuplicateFileGroup>[
        DuplicateFileGroup(hash: 'abc', size: 4096, files: [_file()]),
      ];
      selected.remove(
        DuplicateFileGroup(hash: 'abc', size: 4096, files: const []),
      );
      expect(selected, isEmpty);
    });

    test('重复添加同一业务键不会产生两项', () {
      final selected = <DuplicateFileGroup>[];
      const key = 'abc';
      for (var i = 0; i < 3; i++) {
        final group = DuplicateFileGroup(
          hash: key,
          size: 4096,
          files: [_file(size: 4096)],
        );
        if (!selected.contains(group)) selected.add(group);
      }
      expect(selected, hasLength(1));
    });
  });
}
