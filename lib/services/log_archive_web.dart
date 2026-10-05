// 日志归档 · Web 桩实现
// path: lib/services/log_archive_web.dart v1.8.155
import 'log_archive.dart';

class LogArchiveService {
  static Future<LogArchiveResult> scan({int retentionDays = 30}) async {
    return const LogArchiveResult(
      ok: false,
      expiredFileCount: 0,
      expiredSizeMB: 0,
      message: '当前平台不支持扫描本地日志文件，归档巡检已跳过',
    );
  }
}
