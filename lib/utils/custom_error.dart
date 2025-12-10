/// 文件名: custom_error.dart

/// 版本: 1.0.8

/// 更新日期: 2025-12-01

/// 作者: Sut

/// 描述: SysMaster-Pro 模块

/// 错误类型枚举

enum ErrorType {

  /// 文件操作错误

  fileOperation,

  /// 网络请求错误

  networkRequest,

  /// 系统API错误

  systemApi,

  /// 数据解析错误

  dataParsing,

  /// 权限错误

  permission,

  /// 资源未找到错误

  resourceNotFound,

  /// 未知错误

  unknown,

}

/// 自定义错误类，实现Exception接口

class CustomError implements Exception {

  /// 错误类型

  final ErrorType type;

  /// 错误消息

  final String message;

  /// 错误详情

  final String? details;

  /// 原始错误

  final dynamic originalError;

  /// 错误发生位置

  final String? location;

  /// 解决方案建议

  final String? solution;

  /// 构造函数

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

      buffer.writeln('详情: $details');

    }

    if (location != null) {

      buffer.writeln('位置: $location');

    }

    if (originalError != null) {

      buffer.writeln('原始错误: $originalError');

    }

    if (solution != null) {

      buffer.writeln('建议解决方案: $solution');

    }

    return buffer.toString();

  }

}
