// test/providers/settings_provider_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/providers/settings_provider.dart';
import 'package:sysmaster_pro/services/service_ports.dart';
import 'package:sysmaster_pro/models/settings.dart';

class FakeSettingsService implements SettingsServicePort {
  FakeSettingsService({AppSettings? initial})
      : _settings = initial ?? AppSettings.defaultSettings();

  AppSettings _settings;
  int saveCallCount = 0;
  int loadCallCount = 0;

  @override
  Future<AppSettings> loadSettings() async {
    loadCallCount++;
    return _settings;
  }

  @override
  Future<bool> saveSettings(AppSettings settings) async {
    _settings = settings;
    saveCallCount++;
    return true;
  }

  @override
  Future<bool> resetSettings() async {
    _settings = AppSettings.defaultSettings();
    return true;
  }
}

void main() {
  group('SettingsProvider', () {
    test('构造即加载默认设置', () async {
      final fake = FakeSettingsService();
      final provider = SettingsProvider(service: fake);

      await provider.loadSettings();

      expect(provider.settings, isNotNull);
      expect(fake.loadCallCount, greaterThanOrEqualTo(1));
    });

    test('updateSettings 触发持久化', () async {
      final fake = FakeSettingsService();
      final provider = SettingsProvider(service: fake);
      await provider.loadSettings();

      await provider.updateSettings(provider.settings);

      expect(fake.saveCallCount, 1);
    });

    test('resetSettings 触发持久化且不抛异常', () async {
      final fake = FakeSettingsService();
      final provider = SettingsProvider(service: fake);
      await provider.loadSettings();

      await provider.resetSettings();

      expect(fake.saveCallCount, 1);
      expect(provider.settings, isNotNull);
    });
  });
}
