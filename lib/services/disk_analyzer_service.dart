// 文件名: disk_analyzer_service.dart
// 版本: 1.1.0
// 更新日期: 2026-01-07 18:37
// 作者: Sut
// 描述: 磁盘分析服务，用于目录分析、文件扫描、重复文件查找和文件类型分析

import '../models/disk_info.dart';
import '../services/disk_analyzer_core.dart';

// 磁盘分析操作的进度回调
typedef ProgressCallback = void Function(int current, int total, String status);

// 磁盘分析服务，用于分析磁盘使用情况
// 实现了单例模式，提供目录分析、文件扫描、重复文件查找和文件类型分析功能
class DiskAnalyzerService {
  static final DiskAnalyzerService _instance = DiskAnalyzerService._internal();
  // 核心分析器实例
  final DiskAnalyzerCore _core = DiskAnalyzerCore();
  
  // 工厂构造函数，返回单例实例
  factory DiskAnalyzerService() {
    return _instance;
  }
  
  // 私有构造函数
  DiskAnalyzerService._internal();
  
  // 分析目录大小和结果
  // [directoryPath] 要分析的目录路径
  // [progressCallback] 进度回调函数
  Future<DirectorySizeInfo> analyzeDirectory(
    String directoryPath, {
    ProgressCallback? progressCallback,
  }) async {
    return await _core.analyzeDirectory(directoryPath, progressCallback: progressCallback);
  }
  
  // 查找大文件
  // [directoryPath] 要扫描的目录路径
  // [minSize] 大文件的最小大小（字节）
  // [progressCallback] 进度回调函数
  Future<List<LargeFile>> findLargeFiles(
    String directoryPath,
    int minSize, {
    ProgressCallback? progressCallback,
  }) async {
    return await _core.findLargeFiles(directoryPath, minSize, progressCallback: progressCallback);
  }
  
  // 查找重复文件
  // [directoryPath] 要扫描的目录路径
  // [progressCallback] 进度回调函数
  Future<List<DuplicateFileGroup>> findDuplicateFiles(
    String directoryPath, {
    ProgressCallback? progressCallback,
  }) async {
    return await _core.findDuplicateFiles(directoryPath, progressCallback: progressCallback);
  }
  
  // 分析文件类型分布
  // [directoryPath] 要分析的目录路径
  // [progressCallback] 进度回调函数
  Future<FileCategoryStats> analyzeFileTypes(
    String directoryPath, {
    ProgressCallback? progressCallback,
  }) async {
    return await _core.analyzeFileTypes(directoryPath, progressCallback: progressCallback);
  }
}
