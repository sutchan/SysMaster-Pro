// 垃圾清理 · Web 平台桩（无真实删除，返回 ok=false）
// path: lib/services/junk_clean_service_web.dart v1.8.164
import 'junk_clean_service.dart';

/// Web 平台无本地磁盘，返回「未执行」结论，绝不返回任何伪造释放量。
class JunkCleanService {
  static Future<JunkCleanResult> clean(List<String> categoryIds) async =>
      kJunkCleanUnavailable;

  static Future<JunkCleanResult> moveFiles(List<String> paths) async =>
      kJunkCleanUnavailable;
}
