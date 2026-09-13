// test/modules/system_info_parts_parse_test.dart
//
// 系统信息解析器回归测试：parseWmiList / parseWmiBlocks。
// 覆盖「已安装程序」等功能的命令输出解析，保护注册表卸载项迁移后（替换 Win32_Product）
// 的 Key=Value 块格式不被误解析。
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/modules/system_info_parts.dart';

void main() {
  group('parseWmiList - 单对象键值对', () {
    test('按 key=value 解析并裁剪空白', () {
      const output = 'Caption=Windows 11 Pro\nVersion=10.0.22631\n\nBuildNumber=22631';
      final map = parseWmiList(output);
      expect(map['Caption'], 'Windows 11 Pro');
      expect(map['Version'], '10.0.22631');
      expect(map['BuildNumber'], '22631');
    });

    test('非 key=value 行被忽略', () {
      const output = 'SomeGarbageLine\nName=Test\nAnotherLineWithoutEquals';
      final map = parseWmiList(output);
      expect(map, {'Name': 'Test'});
    });
  });

  group('parseWmiBlocks - 多对象分块解析', () {
    test('空行分块，要求 hasKey 判定有效块', () {
      const output = '''
Name=A\nVersion=1.0\nVendor=X\n

Name=B\nVersion=2.0\n
''';
      final blocks = parseWmiBlocks(output, 'Name');
      // 第二个块缺 Version 但仍含 Name → 仍算有效块（5 个字段并非都必填）
      expect(blocks.length, 2);
      expect(blocks[0]['Name'], 'A');
      expect(blocks[0]['Version'], '1.0');
      expect(blocks[1]['Name'], 'B');
      expect(blocks[1]['Version'], '2.0');
    });

    test('不以 hasKey 开头的块被丢弃', () {
      const output = 'Foo=bar\n\nName=Real\nVersion=3.0\n';
      final blocks = parseWmiBlocks(output, 'Name');
      expect(blocks.length, 1);
      expect(blocks[0]['Name'], 'Real');
    });

    test('含等号的字段值被安全跳过（非 2 段）', () {
      // 形如 "Name=a=b" 会被 split('=') 拆成 3 段而被忽略，符合既有行为
      const output = 'Name=Weird=Name\nVersion=1.0\n';
      final blocks = parseWmiBlocks(output, 'Name');
      expect(blocks, isEmpty);
    });
  });

  group('已安装程序 - 注册表卸载项输出形态', () {
    test('注册表 Key=Value 块可被正确分块并取字段', () {
      const output = '''
Name=7-Zip 26.02 (x64)
Version=26.02
Vendor=Igor Pavlov
InstallDate=20240115
InstallLocation=C:\\Program Files\\7-Zip

Name=Sample App
Version=
Vendor=
InstallLocation=
''';
      final blocks = parseWmiBlocks(output, 'Name');
      expect(blocks.length, 2);
      expect(blocks[0]['Name'], '7-Zip 26.02 (x64)');
      expect(blocks[0]['InstallDate'], '20240115');
      // 空值字段仍产出空字符串（调用方以 ?? 'Unknown' 兜底）
      expect(blocks[1]['Version'], '');
      expect(blocks[1]['Vendor'], '');
    });
  });
}
