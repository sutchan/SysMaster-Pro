// lib/models/navigation_item.dart v1.8.39
// 导航栏数据结构（从 settings.dart 抽离）。
/// 导航栏数据结构
class NavigationItem {
  final String id;
  final String title;
  final String icon;
  final String route;
  final bool visible;
  final int order;
  final String? group;

  NavigationItem({
    required this.id,
    required this.title,
    required this.icon,
    required this.route,
    required this.visible,
    required this.order,
    this.group,
  });

  factory NavigationItem.fromJson(Map<String, dynamic> json) {
    return NavigationItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      icon: json['icon'] as String? ?? '',
      route: json['route'] as String? ?? '',
      visible: json['visible'] as bool? ?? true,
      order: json['order'] as int? ?? 0,
      group: json['group'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'icon': icon,
      'route': route,
      'visible': visible,
      'order': order,
      if (group != null) 'group': group,
    };
  }

  NavigationItem copyWith({
    String? id,
    String? title,
    String? icon,
    String? route,
    bool? visible,
    int? order,
    String? group,
  }) {
    return NavigationItem(
      id: id ?? this.id,
      title: title ?? this.title,
      icon: icon ?? this.icon,
      route: route ?? this.route,
      visible: visible ?? this.visible,
      order: order ?? this.order,
      group: group ?? this.group,
    );
  }
}
