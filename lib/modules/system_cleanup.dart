// 系统清理模块抽象类
// 文件版本: 1.0.14
// 更新日期: 2026-01-10 00:00
// 作者: Sut
// 功能: 定义系统清理模块的抽象接口，用于不同平台的实现
import 'dart:async';
import '../models/system_cleanup.dart';

/// 系统清理模块抽象类，定义了系统清理的核心接口
abstract class SystemCleanup {
  /// 扫描垃圾文件
  /// [junkTypes] - 要扫描的垃圾文件类型列表
  /// 返回值: 扫描到的垃圾文件列表
  Future<List<JunkFile>> scanJunkFiles(List<JunkType> junkTypes);
  
  /// 清理垃圾文件
  /// [junkFiles] - 要清理的垃圾文件列表
  /// 返回值: 清理结果
  Future<CleanupResult> cleanupJunkFiles(List<JunkFile> junkFiles);
  
  /// 获取清理历史记录
  /// 返回值: 清理历史记录列表
  Future<List<CleanupHistory>> getCleanupHistory();
  
  /// 保存清理历史记录
  /// [history] - 要保存的清理历史记录
  Future<void> saveCleanupHistory(CleanupHistory history);
  
  /// 设置清理进度回调
  /// [callback] - 进度回调函数，参数为进度值（0.0-1.0）
  void setProgressCallback(void Function(double) callback);
  
  /// 释放资源
  void dispose();
}