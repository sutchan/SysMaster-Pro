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
// 鑷畾涔夊紓甯哥被锛岀敤浜庣粺涓€澶勭悊搴旂敤涓殑鍚勭閿欒鎯呭喌
class CustomError implements Exception {
  // 閿欒绫诲瀷
  final ErrorType type;
  // 閿欒娑堟伅
  final String message;
  // 璇︾粏淇℃伅
  final String? details;
  // 鍘熷閿欒瀵硅薄
  final dynamic originalError;
  // 閿欒鍙戠敓浣嶇疆
  final String? location;
  // 瑙ｅ喅鏂规寤鸿
  final String? solution;
  // 鏋勯€犲嚱鏁?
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
      buffer.writeln('璇︾粏淇℃伅: $details');
    }
    if (location != null) {
      buffer.writeln('鍙戠敓浣嶇疆: $location');
    }
    if (originalError != null) {
      buffer.writeln('鍘熷閿欒: $originalError');
    }
    if (solution != null) {
      buffer.writeln('瑙ｅ喅鏂规: $solution');
    }
    return buffer.toString();
  }
}

