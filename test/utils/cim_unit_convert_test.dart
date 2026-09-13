// test/utils/cim_unit_convert_test.dart
//
// CIM 单位换算纯函数回归测试。
// 保护点：曾出现 `int.tryParse(x) ?? 0 * 1024`（运算符优先级导致转换被丢弃）
// 与 MaxClockSpeed（MHz）按 GHz 直接展示两处单位错误。
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/utils/cim_unit_convert.dart';
import 'package:sysmaster_pro/utils/file_size_format.dart';

void main() {
  group('kbToBytes', () {
    test('KB 换算为字节（1 KB = 1024 B）', () {
      expect(kbToBytes('1'), 1024);
      expect(kbToBytes('1024'), 1024 * 1024);
    });

    test('16 GB 内存（16777216 KB）换算正确', () {
      expect(kbToBytes('16777216'), 17179869184);
      expect(formatFileSize(kbToBytes('16777216')), '16.00 GB');
    });

    test('缺失或非法输入回退为 0，不抛异常', () {
      expect(kbToBytes(null), 0);
      expect(kbToBytes(''), 0);
      expect(kbToBytes('abc'), 0);
      // Dart 的 int.tryParse 容忍首尾空白，故带空格的数字仍可解析
      expect(kbToBytes(' 8192 '), 8192 * 1024);
    });
  });

  group('mhzToGhz', () {
    test('MHz 换算为 GHz', () {
      expect(mhzToGhz('3600'), 3.6);
      expect(mhzToGhz('2400'), 2.4);
      expect(mhzToGhz('0'), 0.0);
    });

    test('缺失或非法输入回退为 0，不抛异常', () {
      expect(mhzToGhz(null), 0.0);
      expect(mhzToGhz(''), 0.0);
      expect(mhzToGhz('n/a'), 0.0);
    });
  });
}
