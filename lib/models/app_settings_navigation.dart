// 应用设置·导航过滤组：按界面模式过滤导航项（实例方法）。
part of 'app_settings.dart';

extension AppSettingsNavigation on AppSettings {
  List<NavigationItem> filteredNavigationItems() {
    final visibleItems = navigationItems.where((item) => item.visible).toList();
    if (uiMode == 'expert') {
      return visibleItems..sort((a, b) => a.order.compareTo(b.order));
    }
    return visibleItems
        .where((item) => kCoreRoutesInSimpleMode.contains(item.route))
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));
  }
}
