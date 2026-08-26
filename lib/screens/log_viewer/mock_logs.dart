// lib/screens/log_viewer/mock_logs.dart v1.7.1
// 日志查看器的演示日志数据生成（从 log_viewer_screen.dart 抽离，纯函数）。
// 说明：当前为演示数据，接入真实日志模块后可替换。
import 'package:sysmaster_pro/screens/log_viewer/log_models.dart';

/// 生成一组演示日志条目。
List<LogEntry> generateMockLogs() {
  final now = DateTime.now();
  return [
    LogEntry(
      id: '1',
      timestamp: now.subtract(const Duration(minutes: 5)),
      level: LogLevel.info,
      source: 'MainApp',
      message: 'SysMaster-Pro 应用程序启动',
    ),
    LogEntry(
      id: '2',
      timestamp: now.subtract(const Duration(minutes: 4)),
      level: LogLevel.info,
      source: 'PerformanceMonitor',
      message: '性能监控服务已初始化',
    ),
    LogEntry(
      id: '3',
      timestamp: now.subtract(const Duration(minutes: 3)),
      level: LogLevel.info,
      source: 'MemoryCleaner',
      message: '内存清理服务已启动',
    ),
    LogEntry(
      id: '4',
      timestamp: now.subtract(const Duration(minutes: 2)),
      level: LogLevel.warning,
      source: 'NetworkMonitor',
      message: '网络速度测试超时，使用默认值',
    ),
    LogEntry(
      id: '5',
      timestamp: now.subtract(const Duration(minutes: 1)),
      level: LogLevel.info,
      source: 'SystemOptimizer',
      message: '系统优化检查完成，发现 3 个可优化项',
    ),
    LogEntry(
      id: '6',
      timestamp: now.subtract(const Duration(seconds: 30)),
      level: LogLevel.error,
      source: 'DiskAnalyzer',
      message: '无法访问磁盘 D: 的某些目录，权限被拒绝',
    ),
    LogEntry(
      id: '7',
      timestamp: now.subtract(const Duration(seconds: 20)),
      level: LogLevel.info,
      source: 'MaintenanceManager',
      message: '计划任务执行完成',
    ),
    LogEntry(
      id: '8',
      timestamp: now.subtract(const Duration(seconds: 10)),
      level: LogLevel.info,
      source: 'StartupManager',
      message: '启动项分析完成，发现 12 个启动项',
    ),
  ];
}
