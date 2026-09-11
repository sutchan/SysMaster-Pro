// 优化结果·网络模型组：网卡与网络信息。
part of 'optimization_result.dart';

class OptimizationNetworkAdapter with ValueEquality {
  final String name;
  final String description;
  final bool isEnabled;
  final List<String> ipAddresses;
  final String macAddress;
  final int speed;

  OptimizationNetworkAdapter({
    required this.name,
    required this.description,
    required this.isEnabled,
    required this.ipAddresses,
    required this.macAddress,
    required this.speed,
  });

  @override
  List<Object?> get props => [
    name,
    description,
    isEnabled,
    ipAddresses,
    macAddress,
    speed,
  ];

  factory OptimizationNetworkAdapter.fromJson(Map<String, dynamic> json) {
    return OptimizationNetworkAdapter(
      name: json['name'] as String,
      description: json['description'] as String,
      isEnabled: json['isEnabled'] as bool,
      ipAddresses: List<String>.from(json['ipAddresses'] as List),
      macAddress: json['macAddress'] as String,
      speed: json['speed'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'isEnabled': isEnabled,
      'ipAddresses': ipAddresses,
      'macAddress': macAddress,
      'speed': speed,
    };
  }
}

// 网络信息模型
class NetworkInfo with ValueEquality {
  final bool isConnected;
  final String networkType;
  final double downloadSpeed;
  final double uploadSpeed;
  final int latency;
  final int score;
  final List<OptimizationNetworkAdapter> adapters;

  NetworkInfo({
    required this.isConnected,
    required this.networkType,
    required this.downloadSpeed,
    required this.uploadSpeed,
    required this.latency,
    required this.score,
    required this.adapters,
  });

  @override
  List<Object?> get props => [
    isConnected,
    networkType,
    downloadSpeed,
    uploadSpeed,
    latency,
    score,
    adapters,
  ];

  factory NetworkInfo.fromJson(Map<String, dynamic> json) {
    return NetworkInfo(
      isConnected: json['isConnected'] as bool,
      networkType: json['networkType'] as String,
      downloadSpeed: json['downloadSpeed'] as double,
      uploadSpeed: json['uploadSpeed'] as double,
      latency: json['latency'] as int,
      score: json['score'] as int,
      adapters: (json['adapters'] as List)
          .map(
            (adapter) =>
                OptimizationNetworkAdapter.fromJson(adapter as Map<String, dynamic>),
          )
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isConnected': isConnected,
      'networkType': networkType,
      'downloadSpeed': downloadSpeed,
      'uploadSpeed': uploadSpeed,
      'latency': latency,
      'score': score,
      'adapters': adapters.map((adapter) => adapter.toJson()).toList(),
    };
  }
}
