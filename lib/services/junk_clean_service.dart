// 垃圾清理 · 统一入口（条件导出，Web 平台回退到桩实现）
// path: lib/services/junk_clean_service.dart v1.8.164
//
// ## 为什么需要这个服务（T-16 收尾）
//
// 清理页此前「一键立即释放」只把内存态 `isCleaned` 置 true，**从不调用任何删除
// API**，却全程弹「正在清理 / 已释放空间」——把「界面上消失」谎报成「磁盘已腾出」。
//
// T-20 已决策删除策略＝**回收站软删除**（直删不可逆，风险高于收益）。本服务即
// 落实该决策：把选中的垃圾文件 / 大文件**移动进回收站**（可恢复），并如实上报
// 真实释放量；失败时**保留列表条目**并提示原因，绝不假装已释放。
//
// 注意：仅 `export` 平台实现，不再重复 `import`。`export` 已足以让消费方
// （如 AppController）拿到 `JunkCleanService`；本文件自身只声明
// [JunkCleanResult] 结果类型，无需引用平台实现符号。
export 'junk_clean_service_web.dart'
    if (dart.library.io) 'junk_clean_service_io.dart';

/// 一次垃圾清理 / 文件移动的结果报告。
class JunkCleanResult {
  /// 真实释放的字节数（已移入回收站的文件体积之和）。
  final double freedBytes;

  /// 成功移动的文件数。
  final int fileCount;

  /// 是否执行成功（只要至少成功移动一个文件即视为 ok；全部失败则 false）。
  final bool ok;

  /// 中文结论，用于写入审计日志与界面提示。
  final String message;

  const JunkCleanResult({
    required this.freedBytes,
    required this.fileCount,
    required this.ok,
    required this.message,
  });

  /// 折算为 GB，供 UI 展示。
  double get freedGB => freedBytes / (1024 * 1024 * 1024);
}

/// 未执行时的统一结果（绝不用空结果冒充「已释放」）。
const JunkCleanResult kJunkCleanUnavailable = JunkCleanResult(
  freedBytes: 0,
  fileCount: 0,
  ok: false,
  message: '垃圾清理未执行',
);
