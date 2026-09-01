// test/modules/log_manager_test.dart
//
// 日志管理器单元测试：级别过滤、脱敏、按级别/标签查询、清空、导出路径校验、
// LogEntry JSON 往返、超量截断（SEC-009 / 安全约束）。
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';

void main() {
  late LogManager mgr;

  setUp(() async {
    mgr = LogManager();
    // 重置单例状态，保证测试间隔离
    mgr.dispose();
    mgr.clearLogs();
    await mgr.initialize(enabled: true, minLevel: LogLevel.debug, writeToFile: false);
  });

  group('LogManager 基本记录与级别过滤', () {
    test('debug 级别在 minLevel=debug 时被记录', () async {
      await mgr.logDebug('dbg', 'T');
      expect(mgr.logEntries, hasLength(1));
    });

    test('minLevel=error 时 info/warning 被过滤', () async {
      mgr.setLogLevel(LogLevel.error);
      await mgr.logInfo('info', 'T');
      await mgr.logWarning('warn', 'T');
      await mgr.logError('err', 'T');
      final entries = mgr.logEntries;
      expect(entries, hasLength(1));
      expect(entries.first.level, LogLevel.error);
    });

    test('enabled=false 时不记录', () async {
      mgr.setEnabled(false);
      await mgr.logInfo('x', 'T');
      expect(mgr.logEntries, isEmpty);
    });
  });

  group('LogManager 敏感信息脱敏（SEC-009）', () {
    test('logError 含 token 时替换为通用串', () async {
      await mgr.logError('auth token leaked', 'T');
      expect(mgr.logEntries.first.message, 'An error occurred');
    });

    test('message 中路径被脱敏为"系统路径"', () async {
      await mgr.logInfo('读取 C:\\Users\\alice\\a.log 失败', 'T');
      final msg = mgr.logEntries.first.message;
      expect(msg, contains('系统路径'));
      expect(msg, isNot(contains('C:\\Users')));
    });
  });

  group('LogManager 查询与清空', () {
    test('getLogsByLevel / getLogsByTag', () async {
      await mgr.logInfo('a', 'TagA');
      await mgr.logError('b', 'TagB');
      await mgr.logInfo('c', 'TagA');
      expect(mgr.getLogsByLevel(LogLevel.info), hasLength(2));
      expect(mgr.getLogsByTag('TagA'), hasLength(2));
      expect(mgr.getLogsByTag('TagB'), hasLength(1));
    });

    test('clearLogs 清空内存日志', () async {
      await mgr.logInfo('x', 'T');
      mgr.clearLogs();
      expect(mgr.logEntries, isEmpty);
    });
  });

  group('LogManager 导出路径校验（SEC-007）', () {
    test('非法路径（含遍历）导出返回 null', () async {
      await mgr.logInfo('x', 'T');
      final file = await mgr.exportLogs('C:\\Users\\..\\evil.json');
      expect(file, isNull);
    });

    test('非法扩展名导出返回 null', () async {
      await mgr.logInfo('x', 'T');
      final file = await mgr.exportLogs('C:\\Temp\\out.exe');
      expect(file, isNull);
    });
  });

  group('LogEntry JSON 往返', () {
    test('toJson -> fromJson 保留字段', () {
      final e = LogEntry(
        timestamp: DateTime(2026, 9, 1, 12, 0, 0),
        level: LogLevel.warning,
        tag: 'Net',
        message: 'slow',
        stackTrace: 'trace',
      );
      final back = LogEntry.fromJson(e.toJson());
      expect(back.level, LogLevel.warning);
      expect(back.tag, 'Net');
      expect(back.message, 'slow');
      expect(back.stackTrace, 'trace');
    });

    test('fromJson 未知级别回退为 info', () {
      final back = LogEntry.fromJson({
        'timestamp': '2026-09-01T12:00:00.000',
        'level': 'unknown',
        'tag': 'T',
        'message': 'm',
      });
      expect(back.level, LogLevel.info);
    });
  });

  group('LogManager 超量截断', () {
    test('超过 1000 条后移除最旧条目', () async {
      for (var i = 0; i < 1005; i++) {
        await mgr.logDebug('m$i', 'T');
      }
      expect(mgr.logEntries.length, 1000);
      expect(mgr.logEntries.first.message, isNot('m0'));
    });
  });
}
