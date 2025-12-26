// 文件名: startup_app.dart
// 版本: 1.0.8
// 更新日期: 2025-12-01
// 作者: Sut
// 描述: 启动应用相关数据模型，包括应用ID、名称、可执行文件路径等

class StartupApp {
  // 应用ID
  final String id;
  // 应用名称
  final String name;
  // 可执行文件路径
  final String executable;
  // 是否启用
  final bool isEnabled;
  // 启动参数
  final String arguments;
  // 注册表路径
  final String registryPath;
  // 启动位置
  final String startupLocation;

  StartupApp({
    required this.id,
    required this.name,
    required this.executable,
    required this.isEnabled,
    this.arguments = '',
    this.registryPath = '',
    this.startupLocation = '',
  });

  // 转换为JSON对象
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'executable': executable,
      'isEnabled': isEnabled,
      'arguments': arguments,
      'registryPath': registryPath,
      'startupLocation': startupLocation,
    };
  }

  // 从JSON对象创建StartupApp实例
  factory StartupApp.fromJson(Map<String, dynamic> json) {
    return StartupApp(
      id: json['id'] as String,
      name: json['name'] as String,
      executable: json['executable'] as String,
      isEnabled: json['isEnabled'] as bool,
      arguments: json['arguments'] as String,
      registryPath: json['registryPath'] as String,
      startupLocation: json['startupLocation'] as String,
    );
  }
}
