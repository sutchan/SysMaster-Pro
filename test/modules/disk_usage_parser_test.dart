// test/modules/disk_usage_parser_test.dart
//
// 磁盘使用率 CSV 解析回归测试。
// 重点保护：v1.8.121 从 wmic（4 列，含 Node 前缀）迁移到 PowerShell（3 列）后，
// 解析侧曾写死 `parts.length >= 4` 导致所有磁盘被静默跳过（使用率恒为空）。
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/modules/disk_usage_parser.dart';

void main() {
  group('parseDiskUsageCsv - 当前 PowerShell 输出（3 列）', () {
    test('带表头的 3 列输出可正确解析', () {
      const output =
          'DeviceID,Size,FreeSpace\n'
          'C:,500000000000,100000000000\n'
          'D:,1000000000000,1000000000000';
      final usage = parseDiskUsageCsv(output);
      expect(usage.keys, containsAll(<String>['C:', 'D:']));
      expect(usage['C:'], closeTo(80.0, 0.001));
      expect(usage['D:'], closeTo(0.0, 0.001));
    });

    test('无表头的 3 列输出同样可解析', () {
      final usage = parseDiskUsageCsv('C:,200,100\n');
      expect(usage['C:'], closeTo(50.0, 0.001));
    });

    test('容量为 0 的盘符（无介质光驱）被跳过', () {
      const output = 'DeviceID,Size,FreeSpace\nE:,,\nD:,100,50';
      final usage = parseDiskUsageCsv(output);
      expect(usage.containsKey('E:'), isFalse);
      expect(usage['D:'], closeTo(50.0, 0.001));
    });
  });

  group('parseDiskUsageCsv - wmic 历史输出（4 列，含 Node 前缀）', () {
    test('Node 前缀列不会导致错位', () {
      const output =
          'Node,DeviceID,Size,FreeSpace\n'
          'MACHINE,C:,1000,250';
      final usage = parseDiskUsageCsv(output);
      expect(usage['C:'], closeTo(75.0, 0.001));
    });
  });

  group('parseDiskUsageCsv - 边界', () {
    test('空输出返回空 Map', () {
      expect(parseDiskUsageCsv(''), isEmpty);
      expect(parseDiskUsageCsv('\n\n'), isEmpty);
    });

    test('非数字容量行被跳过，不抛异常', () {
      expect(parseDiskUsageCsv('DeviceID,Size,FreeSpace\nC:,N/A,N/A'), isEmpty);
    });

    test('可用容量大于总容量时使用率夹取到 0-100', () {
      final usage = parseDiskUsageCsv('DeviceID,Size,FreeSpace\nC:,100,200');
      expect(usage['C:'], 0.0);
    });

    test('CRLF 行尾与多余空白可被容忍', () {
      const output = 'DeviceID,Size,FreeSpace\r\nC:, 100 , 25 \r\n';
      final usage = parseDiskUsageCsv(output);
      expect(usage['C:'], closeTo(75.0, 0.001));
    });
  });

  group('resolveDiskUsageColumns', () {
    test('优先按表头定位列下标', () {
      expect(
        resolveDiskUsageColumns(['Node', 'DeviceID', 'Size', 'FreeSpace']),
        (1, 2, 3),
      );
      expect(
        resolveDiskUsageColumns(['DeviceID', 'Size', 'FreeSpace']),
        (0, 1, 2),
      );
    });

    test('表头缺少 FreeSpace 时返回 null', () {
      expect(resolveDiskUsageColumns(['DeviceID', 'Size']), isNull);
    });

    test('字段过少且无表头时返回 null', () {
      expect(resolveDiskUsageColumns(['C:', '100']), isNull);
    });
  });
}
