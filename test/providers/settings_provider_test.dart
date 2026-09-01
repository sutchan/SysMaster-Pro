// test/providers/settings_provider_test.dart
//
// SettingsProvider 集成测试（依赖注入 SettingsServicePort，无需 mockito）。
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/models/settings.dart';
import 'package:sysmaster_pro/services/service_ports.dart';
import 'package:sysmaster_pro/providers/settings_provider.dart';

/// 内存版 SettingsServicePort 替身：可控 load/save/reset 行为。
class FakeSettingsService implements SettingsServicePort {
  AppSettings? stored;
  bool loadThrows = false;
  bool saveThrows = false;
  bool resetThrows = false;

  @override
  Future<AppSettings> loadSettings() async {
    if (loadThrows) throw Exception('load failed');
    return stored ?? AppSettings.defaultSettings();
  }

  @override
  Future<bool> saveSettings(AppSettings settings) async {
    if (saveThrows) throw Exception('save failed');
    stored = settings;
    return true;
  }

  @override
  Future<bool> resetSettings() async {
    if (resetThrows) throw Exception('reset failed');
    stored = AppSettings.defaultSettings();
    return true;
  }
}

void main() {
  group('SettingsProvider 加载/持久化', () {
    test('构造时即用默认设置，language 默认 zh', () {
      final p = SettingsProvider(service: FakeSettingsService());
      expect(p.settings, isA<AppSettings>());
      expect(p.settings.language, 'zh');
    });

    test('loadSettings 成功 → 设置来自服务', () async {
      final custom = AppSettings.defaultSettings().copyWith(
        language: 'en',
        themeMode: 'dark',
      );
      final fake = FakeSettingsService()..stored = custom;
      final p = SettingsProvider(service: fake);
      await p.loadSettings();
      expect(p.settings.language, 'en');
      expect(p.settings.themeMode, 'dark');
    });

    test('loadSettings 异常 → 静默回退默认（不抛出）', () async {
      final fake = FakeSettingsService()..loadThrows = true;
      final p = SettingsProvider(service: fake);
      await p.loadSettings(); // 内部 on Exception 已捕获并回退默认
      expect(p.settings.language, 'zh');
    });

    test('updateSettings 成功 → 内存更新且已持久化', () async {
      final fake = FakeSettingsService();
      final p = SettingsProvider(service: fake);
      await p.loadSettings();
      await p.updateSettings(p.settings.copyWith(language: 'fr'));
      expect(p.settings.language, 'fr');
      expect(fake.stored?.language, 'fr');
    });

    test('updateSettings 失败 → 回滚内存并抛出安全文案 (SEC-009)', () async {
      final fake = FakeSettingsService()..saveThrows = true;
      final p = SettingsProvider(service: fake);
      await p.loadSettings();
      final originalLang = p.settings.language; // 'zh'
      final newSettings = p.settings.copyWith(language: 'de');

      Object? thrown;
      try {
        await p.updateSettings(newSettings);
        fail('updateSettings 应在持久化失败时抛异常');
      } on Exception catch (e) {
        thrown = e;
      }
      expect(thrown, isA<Exception>());
      expect((thrown as Exception).toString(), contains('设置保存失败'));
      // 不向调用方泄露原始异常细节
      expect(p.settings.language, originalLang);
    });

    test('resetSettings 成功 → 回到默认设置', () async {
      final fake = FakeSettingsService();
      final p = SettingsProvider(service: fake);
      await p.loadSettings(); // 等待构造时的异步加载完成，避免与后续操作的竞争
      await p.updateSettings(p.settings.copyWith(language: 'en'));
      expect(p.settings.language, 'en');
      await p.resetSettings();
      expect(p.settings.language, 'zh');
      expect(fake.stored?.language, 'zh');
    });
  });
}
