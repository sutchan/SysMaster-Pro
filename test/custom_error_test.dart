// test/custom_error_test.dart
// CustomError 单元测试（统一错误模型，纯 Dart）。
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/utils/custom_error.dart';

void main() {
  group('CustomError', () {
    test('仅必填字段时 toString 含类型与消息', () {
      final err = CustomError(type: ErrorType.fileOperation, message: '文件无法打开');
      final str = err.toString();
      expect(str, contains('fileOperation'));
      expect(str, contains('文件无法打开'));
    });

    test('可选字段均出现于 toString', () {
      final err = CustomError(
        type: ErrorType.permission,
        message: '权限不足',
        details: '需要管理员',
        location: 'c_drive_cleaner',
        originalError: 'AccessDenied',
        solution: '以管理员身份运行',
      );
      final str = err.toString();
      expect(str, contains('详细信息: 需要管理员'));
      expect(str, contains('发生位置: c_drive_cleaner'));
      expect(str, contains('原始错误: AccessDenied'));
      expect(str, contains('解决方案: 以管理员身份运行'));
    });

    test('是 Exception 的子类型', () {
      final err = CustomError(type: ErrorType.unknown, message: 'x');
      expect(err, isA<Exception>());
    });

    test('可携带原始错误对象', () {
      final cause = StateError('root');
      final err = CustomError(
        type: ErrorType.dataParsing,
        message: '解析失败',
        originalError: cause,
      );
      expect(err.originalError, same(cause));
      expect(err.type, equals(ErrorType.dataParsing));
    });
  });
}
