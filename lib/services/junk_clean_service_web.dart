// 垃圾清理 · Web 平台桩（无真实删除，返回 ok=false）
// path: lib/services/junk_clean_service_web.dart v1.8.164
import 'junk_clean_service.dart';

/// Web 平台无本地磁盘，返回「未执行」结论，绝不返回任何伪造释放量。
class JunkCleanService {
  static Future<JunkCleanResult> clean(List<String> categoryIds) async =>
      kJunkCleanUnavailable;

  static Future<JunkCleanResult> moveFiles(List<String> paths) async =>
      kJunkCleanUnavailable;

  /// Web 平台不存在本地磁盘，**没有任何分类具备目录映射**。
  ///
  /// 必须恒为 false：若返回 true，`AppControllerHandlers.handleClean` 会把
  /// 对应分类标记为「已清理」，而 Web 上根本不存在本地清理动作——那正是本项目
  /// 「如实说明本身是假话」家族的一个形态（参见 v1.8.166 对 c4/c5 的修复）。
  ///
  /// 与 `_io` 实现保持同名同签名，使条件导出（conditional export）两侧
  /// 对调用方呈现一致的类型契约。
  static bool isSupportedCategory(String id) => false;
}
