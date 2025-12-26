//  custom_error.dart
//  1.0.10
// : 2025-12-14
//  Sut
// :

//
enum ErrorType {
  //
  fileOperation,
  //
  networkRequest,
  // API
  systemApi,
  //
  dataParsing,
  //
  permission,
  //   resourceNotFound,
  //
  unknown,
}

// 自定义异常类，用于统一处理应用中的各种错误情况
class CustomError implements Exception {
  // 错误类型
  final ErrorType type;
  // 错误消息
  final String message;
  // 详细信息
  final String? details;
  // 原始错误对象
  final dynamic originalError;
  // 错误发生位置
  final String? location;
  // 解决方案建议
  final String? solution;

  // 构造函数
  const CustomError({
    required this.type,
    required this.message,
    this.details,
    this.originalError,
    this.location,
    this.solution,
  });

  @override
  String toString() {
    final buffer = StringBuffer();
    buffer.writeln('$type: $message');
    if (details != null) {
      buffer.writeln('详细信息: $details');
    }
    if (location != null) {
      buffer.writeln('发生位置: $location');
    }
    if (originalError != null) {
      buffer.writeln('原始错误: $originalError');
    }
    if (solution != null) {
      buffer.writeln('解决方案: $solution');
    }
    return buffer.toString();
  }
}
