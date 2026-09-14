// test/models/app_settings_test.dart
//
// 应用设置单元测试：默认导航项分组、fromJson 分组合并（旧分组归一化）、
// 补齐缺失路由、过滤空路由、可见性保留。
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/models/app_settings.dart';

void main() {
  group('AppSettings.createDefaultNavigationItems', () {
    final items = AppSettings.createDefaultNavigationItems();

    test('包含 17 个默认导航项', () {
      // 应用实际注册 17 个路由（见 lib/main_screen.dart），about 归属 other 分组。
      expect(items.length, 17);
    });

    test('分组覆盖 monitoring/tools/settings/other 四类', () {
      final groups = items.map((e) => e.group).whereType<String>().toSet();
      expect(groups, containsAll(['monitoring', 'tools', 'settings', 'other']));
    });

    test('路由唯一且非空', () {
      final routes = items.map((e) => e.route).toSet();
      expect(routes.length, items.length); // 无重复
      expect(items.every((e) => e.route.isNotEmpty), isTrue);
    });

    test('about 默认不可见', () {
      final about = items.firstWhere((e) => e.id == 'about');
      expect(about.visible, isFalse);
    });
  });

  group('AppSettings.fromJson 导航项归一化', () {
    test('旧分组被归一化为默认分组', () {
      // 持久化数据写入英文旧分组 "Monitoring"，应回退为默认 "monitoring"
      final json = {
        'navigationItems': [
          {
            'id': 'dashboard',
            'title': '仪表盘',
            'icon': 'dashboard',
            'route': '/dashboard',
            'visible': true,
            'order': 0,
            'group': 'Monitoring',
          },
        ],
      };
      final settings = AppSettings.fromJson(json);
      final dash = settings.navigationItems.firstWhere(
        (e) => e.id == 'dashboard',
      );
      expect(dash.group, 'monitoring');
    });

    test('缺失路由用默认条目补齐', () {
      // 仅持久化 1 项，应补齐其余 16 个默认项（默认共 17 项）
      final json = {
        'navigationItems': [
          {
            'id': 'dashboard',
            'title': '仪表盘',
            'icon': 'dashboard',
            'route': '/dashboard',
            'visible': true,
            'order': 0,
            'group': 'monitoring',
          },
        ],
      };
      final settings = AppSettings.fromJson(json);
      expect(settings.navigationItems.length, 17);
    });

    test('空路由条目被过滤', () {
      final json = {
        'navigationItems': [
          {
            'id': 'bad',
            'title': '坏项',
            'icon': 'x',
            'route': '',
            'visible': true,
            'order': 0,
          },
        ],
      };
      final settings = AppSettings.fromJson(json);
      expect(
        settings.navigationItems.any((e) => e.route.isEmpty),
        isFalse,
      );
    });
  });

  group('navigationGroupLabels', () {
    test('四类分组均有中文展示名', () {
      expect(AppSettings.navigationGroupLabels['monitoring'], '监控中心');
      expect(AppSettings.navigationGroupLabels['tools'], '系统工具');
      expect(AppSettings.navigationGroupLabels['settings'], '日志与设置');
      expect(AppSettings.navigationGroupLabels['other'], '其他');
    });
  });
}
