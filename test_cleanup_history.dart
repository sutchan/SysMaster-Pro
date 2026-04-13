// 测试清理历史功能
import 'dart:async';
import 'package:sysmaster_pro/modules/system_cleaner.dart';
import 'package:sysmaster_pro/services/cleanup_history_service.dart';
import 'package:sysmaster_pro/models/cleanup_history.dart' as cleanup_history;

void main() async {
  print('测试清理历史功能...');
  
  // 初始化系统清理器
  final systemCleaner = SystemCleaner();
  await systemCleaner.initialize();
  
  // 执行一次清理操作
  print('执行清理操作...');
  final result = await systemCleaner.cleanupCDrive(
    includeTemporaryFiles: true,
    includeCacheFiles: true,
    includeLogFiles: true,
    includeBrowserCache: true,
    includeWindowsUpdateTemp: true,
    includeAppTempFiles: true,
    includeDiagnosticLogs: true,
    includeDownloadCache: true,
    includeRecycleBin: true,
  );
  
  print('清理完成，释放空间: ${(result.freedSpace / 1024 / 1024).toStringAsFixed(2)} MB');
  
  // 读取清理历史
  print('读取清理历史...');
  final historyService = CleanupHistoryService();
  final historyList = await historyService.getAllHistory();
  
  print('清理历史记录数量: ${historyList.length}');
  
  if (historyList.isNotEmpty) {
    final latestHistory = historyList.first;
    print('最新清理记录:');
    print('ID: ${latestHistory.id}');
    print('时间: ${latestHistory.timestamp}');
    print('类型: ${latestHistory.type}');
    print('级别: ${latestHistory.level}');
    print('成功: ${latestHistory.success}');
    print('释放空间: ${(latestHistory.freedSpace / 1024 / 1024).toStringAsFixed(2)} MB');
    print('耗时: ${latestHistory.duration.inSeconds}秒');
    print('详情: ${latestHistory.details}');
  }
  
  // 关闭服务
  await systemCleaner.close();
  print('测试完成');
}