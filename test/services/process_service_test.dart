// 系统核心进程白名单 · 安全边界测试（T-21）
//
// 覆盖 [isSystemCoreProcessName] / [riskOfProcessName] 与 ProcessListResult 的
// 失败语义。**本文件是安全回归防护**：一旦白名单被改成依赖采集数据或参数，
// 结束进程保护即可被绕过，故对其判定做穷举式断言。
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/services/process_service.dart';

void main() {
  group('系统核心进程白名单（安全边界）', () {
    test('会话/内核关键进程全部受保护', () {
      // 这些进程一旦结束会导致桌面崩溃、蓝盘或会话无法登录。
      for (final String name in <String>[
        'System', 'Registry', 'Idle', 'smss', 'csrss', 'wininit',
        'winlogon', 'services', 'lsass', 'svchost', 'dwm', 'fontdrvhost',
        'explorer', 'sihost', 'ctfmon', 'RuntimeBroker', 'taskhostw',
      ]) {
        expect(
          isSystemCoreProcessName(name),
          isTrue,
          reason: '$name 必须受保护，否则「结束进程」可导致系统不可用',
        );
      }
    });

    test('安全软件与反恶意软件进程受保护', () {
      // 结束杀毒软件会触发系统告警甚至自动重启，属高破坏性操作。
      for (final String name in <String>[
        'MsMpEng', 'NisSrv', 'MBAMService', 'avp', 'avgui', 'bdagent',
      ]) {
        expect(isSystemCoreProcessName(name), isTrue, reason: '$name 应受保护');
      }
    });

    test('扩展名与大小写不影响判定（防绕过）', () {
      // 攻击者（或采集侧）若能控制名称字符串，就必须无法通过改名绕过保护。
      expect(isSystemCoreProcessName('lsass.exe'), isTrue);
      expect(isSystemCoreProcessName('LSASS.EXE'), isTrue);
      expect(isSystemCoreProcessName('LsAsS'), isTrue);
      expect(isSystemCoreProcessName('  lsass  '), isTrue,
          reason: '前后空白不应影响判定');
    });

    test('普通应用进程不被误判为受保护', () {
      // 反向断言：白名单若过宽，会让用户无法结束任何正常程序。
      for (final String name in <String>[
        'chrome', 'Code', 'Teams', 'notepad', 'DoubaoWork', 'WorkBuddy',
        'myapp', 'sqlservr',
      ]) {
        expect(
          isSystemCoreProcessName(name),
          isFalse,
          reason: '$name 是普通应用，不应被白名单拦下',
        );
      }
    });

    test('空名与仅空白不抛异常且判为非核心', () {
      expect(isSystemCoreProcessName(''), isFalse);
      expect(isSystemCoreProcessName('   '), isFalse);
    });

    test('仅凭名称相似不得触发保护（如 lsass2 / csrssX）', () {
      // 白名单用集合精确匹配，不做前缀/子串匹配——否则攻击者可用
      // 「lsass2.exe」这类名字伪装成受保护进程以逃避审计。
      expect(isSystemCoreProcessName('lsass2'), isFalse);
      expect(isSystemCoreProcessName('csrssX'), isFalse);
      expect(isSystemCoreProcessName('explorer2'), isFalse);
    });

    test('riskOfProcessName：核心 -> systemCore，其余 -> unknown（非 safe）', () {
      expect(riskOfProcessName('lsass').name, 'systemCore');
      // v1.8.160：本工具无病毒库/签名校验/行为分析，无任何安全评估能力。
      // 非核心进程**不得**被判为 safe——那会让界面给包括恶意程序在内的
      // 所有第三方进程盖上绿色「安全受信」章。详见 riskOfProcessName 注释。
      expect(riskOfProcessName('chrome').name, 'unknown');
    });

    test('任何非核心进程都不会被判定为 safe / warning / high', () {
      // 回归防护：确保不引入「凭进程名猜风险」这类无依据断言。
      for (final String n in <String>[
        'chrome', 'svchost_helper', 'totally-unknown-app',
        'update.exe', 'a', '   ',
      ]) {
        final String level = riskOfProcessName(n).name;
        expect(
          level,
          isNot(anyOf('safe', 'warning', 'high')),
          reason: '「$n」不应被给出无依据的风险结论，实际为 $level',
        );
      }
    });
  });

  group('ProcessListResult 失败语义', () {
    test('kProcessListUnavailable 为失败态且不携带任何可杀进程', () {
      // 关键：采集失败时**绝不能**携带 PID 供「结束进程」使用，
      // 否则会重演「种子 PID 杀掉无关进程」的事故。
      expect(kProcessListUnavailable.ok, isFalse);
      expect(kProcessListUnavailable.processes, isEmpty);
      expect(kProcessListUnavailable.message, isNotEmpty);
    });

    test('失败结果的 message 明确否认「无进程」这一结论', () {
      // 文案必须让用户知道「空列表」不等于「本机没有进程」。
      expect(kProcessListUnavailable.message, contains('不是本机真实进程'));
    });
  });
}
