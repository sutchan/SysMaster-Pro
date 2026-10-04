// lib/models/startup_item.dart v1.8.149
// 开机自启项模型。StartupScreen 消费。
// 涵盖注册表启动项、Windows 服务与计划任务三类来源。

/// 开机自启项。
class StartupItem {
  final String id;
  final String name;
  final String publisher;
  final String path;

  /// 来源类型：注册表启动项 / Windows 服务 / 计划任务。
  final String type;

  /// 对开机耗时的影响等级：高 / 中 / 低。
  final String impact;
  final double bootDelaySeconds;
  bool isEnabled;

  StartupItem({
    required this.id,
    required this.name,
    required this.publisher,
    required this.path,
    required this.type,
    required this.impact,
    required this.bootDelaySeconds,
    this.isEnabled = true,
  });
}
