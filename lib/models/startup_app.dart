// 鏂囦欢鍚? startup_app.dart
// 鐗堟湰: 1.0.8
// 鏇存柊鏃ユ湡: 2025-12-01
// 浣滆€? Sut
// 鎻忚堪: 鍚姩搴旂敤鐩稿叧鏁版嵁妯″瀷锛屽寘鎷簲鐢↖D銆佸悕绉般€佸彲鎵ц鏂囦欢璺緞绛?

class StartupApp {
  // 搴旂敤ID
  final String id;
  // 搴旂敤鍚嶇О
  final String name;
  // 鍙墽琛屾枃浠惰矾寰?
  final String executable;
  // 鏄惁鍚敤
  final bool isEnabled;
  // 鍚姩鍙傛暟
  final String arguments;
  // 娉ㄥ唽琛ㄨ矾寰?
  final String registryPath;
  // 鍚姩浣嶇疆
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

  // 杞崲涓篔SON瀵硅薄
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

  // 浠嶫SON瀵硅薄鍒涘缓StartupApp瀹炰緥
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

