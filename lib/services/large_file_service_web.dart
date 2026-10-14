// 大文件枚举 · Web 平台桩（无真实磁盘，返回 ok=false）
// path: lib/services/large_file_service_web.dart v1.8.164
import 'large_file_service.dart';

/// Web 平台无本地磁盘概念，返回「未枚举」结论，绝不返回任何伪造数据。
class LargeFileListService {
  static Future<LargeFileListResult> list() async => kLargeFileListUnavailable;
}
