// 文件名: startup_app.dart
// 版本: 1.0.7
// 更新日期: 2025-11-30
// 作者: Sut
// 描述: 启动应用模型定义

/// 启动应用模型
class StartupApp {
  final String id;
  final String name;
  final String executable;
  final bool isEnabled;
  final String? arguments;
  final String? registryPath;
  final String? startupLocation;

  StartupApp({
    required this.id,
    required this.name,
    required this.executable,
    required this.isEnabled,
    this.arguments,
    this.registryPath,
    this.startupLocation,
  });

  /// 转换为JSON格式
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

  /// 从JSON格式创建
  factory StartupApp.fromJson(Map<String, dynamic> json) {
    return StartupApp(
      id: json['id'] as String,
      name: json['name'] as String,
      executable: json['executable'] as String,
      isEnabled: json['isEnabled'] as bool,
      arguments: json['arguments'] as String?,
      registryPath: json['registryPath'] as String?,
      startupLocation: json['startupLocation'] as String?,
    );
  }
}
