/// 文件名: startup_app.dart
/// 版本号: 1.0.4
/// 更新日期: 2025-06-17
/// 描述: 启动项应用数据模型，定义系统启动项的数据结构和操作方法

/// 启动项应用数据模型
class StartupApp {
  /// 应用名称
  final String name;
  
  /// 可执行文件路径
  final String executable;
  
  /// 是否启用
  bool isEnabled;
  
  /// 应用图标路径
  final String? iconPath;
  
  /// 应用描述
  final String? description;
  
  /// 启动参数
  final String? arguments;
  
  /// 注册表路径
  final String? registryPath;
  
  /// 启动位置（注册表、启动文件夹等）
  final String? startupLocation;
  
  /// 发布者信息
  final String? publisher;
  
  /// 版本信息
  final String? version;
  
  /// 文件大小
  final int? fileSize;
  
  /// 最后修改时间
  final DateTime? lastModified;

  /// 构造函数
  StartupApp({
    required this.name,
    required this.executable,
    this.isEnabled = true,
    this.iconPath,
    this.description,
    this.arguments,
    this.registryPath,
    this.startupLocation,
    this.publisher,
    this.version,
    this.fileSize,
    this.lastModified,
  });

  /// 从JSON创建对象
  factory StartupApp.fromJson(Map<String, dynamic> json) {
    return StartupApp(
      name: json['name'] ?? '',
      executable: json['executable'] ?? '',
      isEnabled: json['isEnabled'] ?? true,
      iconPath: json['iconPath'],
      description: json['description'],
      arguments: json['arguments'],
      registryPath: json['registryPath'],
      startupLocation: json['startupLocation'],
      publisher: json['publisher'],
      version: json['version'],
      fileSize: json['fileSize'],
      lastModified: json['lastModified'] != null 
          ? DateTime.parse(json['lastModified']) 
          : null,
    );
  }

  /// 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'executable': executable,
      'isEnabled': isEnabled,
      'iconPath': iconPath,
      'description': description,
      'arguments': arguments,
      'registryPath': registryPath,
      'startupLocation': startupLocation,
      'publisher': publisher,
      'version': version,
      'fileSize': fileSize,
      'lastModified': lastModified?.toIso8601String(),
    };
  }

  /// 复制对象并修改部分属性
  StartupApp copyWith({
    String? name,
    String? executable,
    bool? isEnabled,
    String? iconPath,
    String? description,
    String? arguments,
    String? registryPath,
    String? startupLocation,
    String? publisher,
    String? version,
    int? fileSize,
    DateTime? lastModified,
  }) {
    return StartupApp(
      name: name ?? this.name,
      executable: executable ?? this.executable,
      isEnabled: isEnabled ?? this.isEnabled,
      iconPath: iconPath ?? this.iconPath,
      description: description ?? this.description,
      arguments: arguments ?? this.arguments,
      registryPath: registryPath ?? this.registryPath,
      startupLocation: startupLocation ?? this.startupLocation,
      publisher: publisher ?? this.publisher,
      version: version ?? this.version,
      fileSize: fileSize ?? this.fileSize,
      lastModified: lastModified ?? this.lastModified,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StartupApp &&
        other.name == name &&
        other.executable == executable;
  }

  @override
  int get hashCode => name.hashCode ^ executable.hashCode;

  @override
  String toString() {
    return 'StartupApp{name: $name, executable: $executable, isEnabled: $isEnabled}';
  }
}