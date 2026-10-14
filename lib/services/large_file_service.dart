// 大文件枚举 · 统一入口（条件导出，Web 平台回退到桩实现）
// path: lib/services/large_file_service.dart v1.8.164
//
// ## 为什么需要这个服务（T-21 收尾）
//
// 大文件透视页此前展示的是 `lib/mock/seed_data.dart` 的 5 条种子数据，
// 且渲染了**完整磁盘路径**与精确到 0.01 GB 的体积（如
// `C:\Users\User\Downloads\Ubuntu_22.04_x86_64.iso` = 4.65 GB）。用户会将其
// 读作「本机磁盘透视的真实结果」，据此判定「C 盘被这些文件占满」并做处置
// 决策，方向完全错误。
//
// 现接入真实磁盘枚举：遍历系统盘，筛出 >1GB 的文件（限量前 200 个）。
// 与进程列表同理：**Web 桩必须返回 ok=false，绝不可返回种子数据**。
import '../models/cleaner.dart';

export 'large_file_service_web.dart'
    if (dart.library.io) 'large_file_service_io.dart';

import 'large_file_service_web.dart'
    if (dart.library.io) 'large_file_service_io.dart';

/// 一次大文件枚举的结果报告。
class LargeFileListResult {
  /// 真实枚举到的大文件。采集失败时为空列表。
  final List<LargeFileItem> items;

  /// 是否采集成功。false 时 [message] 说明原因，UI 不得把空列表
  /// 渲染成「本机没有大文件」。
  final bool ok;

  /// 中文结论，用于写入审计日志与界面提示。
  final String message;

  const LargeFileListResult({
    required this.items,
    required this.ok,
    required this.message,
  });
}

/// 采集失败时的统一结果（绝不用空列表冒充「没有大文件」）。
const LargeFileListResult kLargeFileListUnavailable = LargeFileListResult(
  items: <LargeFileItem>[],
  ok: false,
  message: '大文件尚未枚举成功：当前展示的不是本机真实磁盘文件',
);
