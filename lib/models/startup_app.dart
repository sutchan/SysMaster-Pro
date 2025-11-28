/// 文件名: startup_app.dart
/// 版本号: 1.0.5
/// 更新日期: 2025-06-17
/// 作者: Sut
/// 描述: 启动项应用模型，用于表示系统启动项的详细信息

/// 启动项应用类
class StartupApp {
  /// 应用ID
  final String id;
  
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
  
  /// 启动位置（如启动文件夹路径等）
  final String? startupLocation;
  
  /// 发布者信息
  final String? publisher;
  
  /// 版本信息
  final String? version;
  
  /// 文件大小
  final int? fileSize;
  
  /// 最后修改时间
  final DateTime? lastModified;
  
  /// 影响分数（1-5分，5为最高影响）
  final int impactScore;

  /// 构造函数
  /// [id]: 应用ID
  /// [name]: 应用名称
  /// [executable]: 可执行文件路径
  /// [isEnabled]: 是否启用
  /// [iconPath]: 应用图标路径
  /// [description]: 应用描述
  /// [arguments]: 启动参数
  /// [registryPath]: 注册表路径
  /// [startupLocation]: 启动位置
  /// [publisher]: 发布者信息
  /// [version]: 版本信息
  /// [fileSize]: 文件大小
  /// [lastModified]: 最后修改时间
  /// [impactScore]: 影响分数（1-5分，5为最高影响）
  StartupApp({
    required this.id,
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
    this.impactScore = 3, // 默认中等影响
  });

  /// 从JSON创建应用实例
  factory StartupApp.fromJson(Map<String, dynamic> json) {
    return StartupApp(
      id: json['id'] ?? '',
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
      impactScore: json['impactScore'] ?? 3, // 默认中等影响
    );
  }

  /// 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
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
      'impactScore': impactScore,
    };
  }

  /// 创建应用副本
  StartupApp copyWith({
    String? id,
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
    int? impactScore,
  }) {
    return StartupApp(
      id: id ?? this.id,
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
      impactScore: impactScore ?? this.impactScore,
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
    return 'StartupApp{id: $id, name: $name, executable: $executable, isEnabled: $isEnabled}';
  }
}