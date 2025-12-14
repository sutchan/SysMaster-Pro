// æä»¶å? custom_error.dart
//  1.0.10
// æ´æ°æ¥æ: 2025-12-14
// ä½è? Sut
// æè¿°: èªå®ä¹éè¯¯ç±»ï¼ç¨äºç»ä¸å¤çç³»ç»éè¯¯

// éè¯¯ç±»åæä¸¾
enum ErrorType {
  // æä»¶æä½éè¯¯
  fileOperation,
  // ç½ç»è¯·æ±éè¯¯
  networkRequest,
  // ç³»ç»APIéè¯¯
  systemApi,
  // æ°æ®è§£æéè¯¯
  dataParsing,
  // æééè¯¯
  permission,
  // èµæºæªæ¾å°éè¯?  resourceNotFound,
  // æªç¥éè¯¯
  unknown,
}

// èªå®ä¹éè¯¯ç±»ï¼å®ç°Exceptionæ¥å£
class CustomError implements Exception {
  // éè¯¯ç±»å
  final ErrorType type;
  // éè¯¯æ¶æ¯
  final String message;
  // éè¯¯è¯¦æ
  final String? details;
  // åå§éè¯¯
  final dynamic originalError;
  // éè¯¯åçä½ç½®
  final String? location;
  // è§£å³æ¹æ¡å»ºè®®
  final String? solution;

  // æé å½æ?  const CustomError({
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
      buffer.writeln('è¯¦æ: $details');
    }
    if (location != null) {
      buffer.writeln('ä½ç½®: $location');
    }
    if (originalError != null) {
      buffer.writeln('åå§éè¯¯: $originalError');
    }
    if (solution != null) {
      buffer.writeln('å»ºè®®è§£å³æ¹æ¡: $solution');
    }
    return buffer.toString();
  }
}