// test/modules/system_optimizer_impl_test.dart
//
// 系统优化纯函数单元测试：powercfg 电源计划解析、注册表启动项解析（无 Windows 命令依赖）。
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/modules/system_optimizer_impl.dart';

void main() {
  group('parsePowerPlans', () {
    test('解析 powercfg /list 输出为多组 GUID+名称', () {
      const output = '''
电源方案 GUID: 381b4222-f694-41f0-9685-ff5bb260df2e  (平衡)
电源方案 GUID: 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c  (高性能)
电源方案 GUID: a1841308-3541-4fab-bc81-f71556f20b4a  (节能)
''';
      final plans = parsePowerPlans(output);
      expect(plans, hasLength(3));
      expect(
        plans[0].id,
        '381b4222-f694-41f0-9685-ff5bb260df2e',
      );
      expect(plans[0].name, '平衡');
      expect(plans[1].name, '高性能');
    });

    test('无 GUID 行时返回空列表', () {
      expect(parsePowerPlans('无内容'), isEmpty);
    });
  });

  group('parseStartupItems', () {
    test('解析 REG_SZ 注册表启动项为 StartupApp', () {
      const output = '''
SomeKey    REG_SZ    C:\\Program Files\\App\\launch.exe
Another    REG_SZ    C:\\Tools\\tool.cmd
''';
      final items = parseStartupItems(output, 'HKLM\\Run');
      expect(items, hasLength(2));
      expect(items[0].name, 'SomeKey');
      expect(items[0].path, r'C:\Program Files\App\launch.exe');
      expect(items[0].id, r'HKLM\Run\SomeKey');
      expect(items[0].enabled, isTrue);
    });

    test('跳过空名/空路径的 REG_SZ 行', () {
      const output = '''
    REG_SZ    
Key    REG_SZ    C:\\x.exe
''';
      final items = parseStartupItems(output, 'HKCU\\Run');
      expect(items, hasLength(1));
      expect(items[0].name, 'Key');
    });
  });
}
