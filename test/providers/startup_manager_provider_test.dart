// test/providers/startup_manager_provider_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/providers/startup_manager_provider.dart';
import 'package:sysmaster_pro/services/service_ports.dart';
import 'package:sysmaster_pro/models/system_optimization.dart';

// 轻量伪实现：仅实现 StartupManagerPort 声明的方法子集。
class FakeStartupManager implements StartupManagerPort {
  FakeStartupManager({
    this.items = const [],
    this.toggleOk = true,
    this.getStartupItemsThrows = false,
  });

  final List<StartupApp> items;
  final bool toggleOk;
  final bool getStartupItemsThrows;

  int getStartupItemsCallCount = 0;
  String? lastToggledId;
  bool? lastToggledEnabled;

  @override
  Future<List<StartupApp>> getStartupItems() async {
    getStartupItemsCallCount++;
    if (getStartupItemsThrows) throw Exception('boom-detail');
    return items;
  }

  @override
  Future<bool> enableStartupItem(String itemId) async {
    lastToggledId = itemId;
    lastToggledEnabled = true;
    return toggleOk;
  }

  @override
  Future<bool> disableStartupItem(String itemId) async {
    lastToggledId = itemId;
    lastToggledEnabled = false;
    return toggleOk;
  }
}

void main() {
  group('StartupManagerProvider', () {
    test('loadStartupApps 成功：填充列表且 isLoading 归位', () async {
      final item = StartupApp(
        id: 'HKCU\\app',
        name: 'app',
        path: 'C:\\app.exe',
        enabled: true,
        delay: 0,
      );
      final fake = FakeStartupManager(items: [item]);
      final provider = StartupManagerProvider(manager: fake);

      await provider.loadStartupApps();

      expect(provider.isLoading, isFalse);
      expect(provider.startupApps, hasLength(1));
      expect(provider.errorMessage, isEmpty);
      expect(fake.getStartupItemsCallCount, 1);
    });

    test('loadStartupApps 异常：errorMessage 为集中文案，不暴露原始异常', () async {
      final fake = FakeStartupManager(getStartupItemsThrows: true);
      final provider = StartupManagerProvider(manager: fake);

      await provider.loadStartupApps();

      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNotEmpty);
      expect(provider.errorMessage, isNot(contains('boom-detail')));
    });

    test('toggleStartupItem 启用成功：调用 enable 并刷新列表', () async {
      final fake = FakeStartupManager(items: [
        StartupApp(
          id: 'HKCU\\app',
          name: 'app',
          path: 'C:\\app.exe',
          enabled: true,
          delay: 0,
        )
      ]);
      final provider = StartupManagerProvider(manager: fake);

      final ok = await provider.toggleStartupItem('HKCU\\app', true);

      expect(ok, isTrue);
      expect(fake.lastToggledEnabled, isTrue);
      // 成功后重新加载，getStartupItems 被调用 2 次（构造无调用，toggle 内 loadStartupApps 1 次）
      expect(fake.getStartupItemsCallCount, 1);
    });

    test('toggleStartupItem 失败：errorMessage 不暴露底层错误', () async {
      final fake = FakeStartupManager(toggleOk: false);
      final provider = StartupManagerProvider(manager: fake);

      final ok = await provider.toggleStartupItem('HKCU\\app', false);

      expect(ok, isFalse);
      expect(provider.errorMessage, isNotEmpty);
    });
  });
}
