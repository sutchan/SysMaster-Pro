// C盘清理服务（瘦壳）：按职责拆分为多个 part mixin 分片
// （part 共享同一 library，私有字段可见）。共享日志与扫描/分析/清理
// 子模块下沉到 CDriveCleanerServiceBase。
import 'dart:async';
import 'dart:io';
import 'package:sysmaster_pro/models/system_cleanup.dart';
import 'package:sysmaster_pro/services/file/c_drive_scanner.dart';
import 'package:sysmaster_pro/services/file/c_drive_analyzer.dart';
import 'package:sysmaster_pro/services/file/c_drive_cleaner.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';
import 'package:sysmaster_pro/utils/command_executor.dart';

part 'c_drive_cleaner_lifecycle_mixin.dart';
part 'c_drive_cleaner_scan_mixin.dart';
part 'c_drive_cleaner_clean_mixin.dart';

/// C盘清理共享基础：日志管理器与扫描/分析/清理子模块实例、
/// 允许清理目录白名单与清理进度回调。
/// mixin 分片通过 `on CDriveCleanerServiceBase` 访问这些私有成员。
class CDriveCleanerServiceBase {
  // 日志管理器实例
  final LogManager _logManager = LogManager();
  // 扫描器实例
  final CDriveScanner _scanner = CDriveScanner(LogManager());
  // 分析器实例
  final CDriveAnalyzer _analyzer = CDriveAnalyzer(LogManager());
  // 清理器实例
  final CDriveCleaner _cleaner = CDriveCleaner(LogManager());

  /// 允许清理的目录列表（SEC-006，已收紧范围：仅允许 Temp/回收站/浏览器缓存等临时目录）
  /// 实例常量：mixin 分片通过 `on` 约束访问
  final List<String> _allowedCleanDirs = const [
    r'C:\Windows\Temp',
    r'C:\Users\Default\AppData\Local\Temp',
    r'C:\$Recycle.Bin',
  ];

  /// 清理进度回调
  void Function(double)? _cleanupProgressCallback;
}

// C盘清理服务类（单例）
class CDriveCleanerService extends CDriveCleanerServiceBase
    with CDriveLifecycleMixin,
        CDriveScanMixin,
        CDriveCleanerCleanMixin {
  // 单例模式实现
  static final CDriveCleanerService _instance =
      CDriveCleanerService._internal();
  factory CDriveCleanerService() => _instance;
  CDriveCleanerService._internal();
}