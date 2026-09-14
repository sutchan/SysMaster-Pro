import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/modules/startup_boot_time_parser.dart';

// 真实 wevtutil /f:text 输出样例（Microsoft-Windows-Diagnostics-Performance/
// Operational，EventID=100 “系统启动完成”）。
const _sampleColon = '''
Event[0]:
  Log Name: Microsoft-Windows-Diagnostics-Performance/Operational
  Source: Microsoft-Windows-Diagnostics-Performance
  Event ID: 100
  Task: 100
  ...
EventData
  BootTime: 12345
  MainPathBootTime: 6789
  BootPostTime: 2345
  Other = 0
''';

const _sampleEquals = '''
EventData
  BootTime = 9876
  MainPathBootTime = 5432
''';

void main() {
  group('parseBootDuration', () {
    test('解析冒号分隔的真实输出', () {
      final r = parseBootDuration(_sampleColon);
      expect(r, isNotNull);
      expect(r!.bootTime, const Duration(milliseconds: 12345));
      expect(r.mainPathBootTime, const Duration(milliseconds: 6789));
    });

    test('解析等号分隔的真实输出', () {
      final r = parseBootDuration(_sampleEquals);
      expect(r, isNotNull);
      expect(r!.bootTime, const Duration(milliseconds: 9876));
      expect(r.mainPathBootTime, const Duration(milliseconds: 5432));
    });

    test('仅含 BootTime 时关键路径回退到 BootTime', () {
      final r = parseBootDuration('BootTime: 5000');
      expect(r, isNotNull);
      expect(r!.bootTime, const Duration(milliseconds: 5000));
      expect(r.mainPathBootTime, const Duration(milliseconds: 5000));
    });

    test('无有效数值时返回 null', () {
      expect(parseBootDuration('无关文本 BootTime abc'), isNull);
      expect(parseBootDuration(''), isNull);
    });

    test('MainPathBootTime 不被误认为 BootTime', () {
      final r = parseBootDuration('MainPathBootTime: 111\nBootTime: 222');
      expect(r!.bootTime, const Duration(milliseconds: 222));
      expect(r.mainPathBootTime, const Duration(milliseconds: 111));
    });
  });
}
