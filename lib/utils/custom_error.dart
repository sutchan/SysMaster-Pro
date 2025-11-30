// :? custom_error.dart
// : 1.0.7
// : 2025-11-30
// : Sut
// : ?
/// ?enum ErrorType {
  /// :
  fileOperation,
  /// 
  networkRequest,
  /// API
  systemApi,
  /// 
  dataParsing,
  /// 
  permission,
  /// ?  resourceNotFound,
  /// 
  unknown,
}

/// ?class CustomError implements Exception {
  /// 
  final ErrorType type;
  
  /// 
  final String message;
  
  /// 
  final String? details;
  
  /// 
  final dynamic originalError;
  
  /// ?  final String? location;
  
  /// ?  final String? solution;

  /// ?  const CustomError({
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
      buffer.writeln(': $details');
    }
    
    if (location != null) {
      buffer.writeln(': $location');
    }
    
    if (originalError != null) {
      buffer.writeln(': $originalError');
    }
    
    if (solution != null) {
      buffer.writeln('? $solution');
    }
    
    return buffer.toString();
  }
}

