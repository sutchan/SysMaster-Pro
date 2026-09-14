// test/providers/process_manager_provider_loading_test.dart
//
// ProcessManagerProvider 加载态（AsyncState 转换）与过滤/排序（纯逻辑）测试。
// 共用替身与样例数据见 process_manager_fakes.dart。
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/models/process_info.dart';
import 'package:sysmaster_pro/providers/process_manager_provider.dart';
import 'package:sysmaster_pro/utils/process_messages.dart';

import 'process_manager_fakes.dart';

void main() {
  group('ProcessManagerProvider 加载态（AsyncState 转换）', () {
    test('loadProcesses 调用瞬间进入 loading 态', () {
      final p = ProcessManagerProvider(
        service: FakeProcessManager()..processesToReturn = sampleProcesses(),
        analyzer: FakeProcessAnalyzer(),
      );
      final future = p.loadProcesses();
      expect(p.isLoading, isTrue); // 首个 await 前同步置为 loading
      return future;
    });

    test('loadProcesses 成功 → data 态且列表填充', () async {
      final p = ProcessManagerProvider(
        service: FakeProcessManager()..processesToReturn = sampleProcesses(),
        analyzer: FakeProcessAnalyzer(),
      );
      await p.loadProcesses();
      expect(p.isLoading, isFalse);
      expect(p.errorMessage, isEmpty);
      expect(p.processes, hasLength(sampleProcesses().length));
    });

    test('loadProcesses 失败 → error 态 + 安全文案 + 清空列表 (SEC)', () async {
      final p = ProcessManagerProvider(
        service: FakeProcessManager()..getProcessesThrows = true,
        analyzer: FakeProcessAnalyzer(),
      );
      await p.loadProcesses();
      expect(p.isLoading, isFalse);
      expect(p.errorMessage, ProcessMessages.loadProcessFailed);
      expect(p.processes, isEmpty);
    });
  });

  group('ProcessManagerProvider 过滤与排序（纯逻辑）', () {
    Future<ProcessManagerProvider> loaded() async {
      final p = ProcessManagerProvider(
        service: FakeProcessManager()..processesToReturn = sampleProcesses(),
        analyzer: FakeProcessAnalyzer(),
      );
      await p.loadProcesses();
      return p;
    }

    test('setSearchKeyword 按名称过滤', () async {
      final p = await loaded();
      p.setSearchKeyword('chrome');
      expect(p.processes, hasLength(1));
      expect(p.processes.first.name, 'chrome.exe');
    });

    test('setSortType 产生稳定有序序列（升序或降序）', () async {
      final p = await loaded();
      p.setSortType(ProcessSortType.name);
      final names = p.processes.map((e) => e.name).toList();
      final asc = [...names]..sort();
      final desc = [...names]..sort((String a, String b) => b.compareTo(a));
      expect(names, anyOf(equals(asc), equals(desc)));
    });
  });
}
