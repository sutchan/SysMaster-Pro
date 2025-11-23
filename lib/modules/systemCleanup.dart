/// 文件名: systemCleanup.dart
/// 版本号: 1.0.4
/// 更新日期: 2025-06-17
/// 描述: 系统清理模块，负责清理系统垃圾文件、浏览器缓存和优化存储空间

// 系统清理功能主入口文件，使用条件导入处理平台差异
import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart'; // 用于TimeOfDay类
import './logManager.dart';

// 导入平台实现
import 'systemCleanupImpl.dart' as impl;
import 'systemCleanupWeb.dart' as web;

// 定义所有平台无关的枚举和类

/// 清理计划频率枚举
enum ScheduleFrequency { daily, weekly, monthly, onSystemStartup }

/// 浏览器类型枚举
enum BrowserType { chrome, edge, firefox, safari, internetExplorer }

/// 浏览器数据类型枚举
enum BrowserDataType { cache, cookies, history, downloads, formData, passwords }

/// 清理选项类
class CleanupOptions {
  final List<String> directories; // 要清理的目录列表
  final List<String> fileExtensions; // 要清理的文件扩展名列表
  final bool includeSubdirectories; // 是否包含子目录
  final int fileAgeDays; // 文件年龄阈值(天)
  final bool useSecureDelete; // 是否使用安全删除
  final int secureDeletePasses; // 安全删除覆写次数
  final List<String> protectedPaths; // 受保护的路径列表
  final bool followSymlinks; // 是否跟随符号链接
  final int maxFileSizeMB; // 最大文件大小(MB)

  /// 构造函数，提供默认配置
  CleanupOptions({
    this.directories = const [], // 要清理的目录列表
    this.fileExtensions = const [], // 要清理的文件扩展名列表
    this.includeSubdirectories = true, // 是否包含子目录
    this.fileAgeDays = 30, // 文件年龄阈值(天)
    this.useSecureDelete = false, // 是否使用安全删除
    this.secureDeletePasses = 3, // 安全删除覆写次数
    this.protectedPaths = const [], // 受保护的路径列表
    this.followSymlinks = false, // 是否跟随符号链接
    this.maxFileSizeMB = 1024, // 最大文件大小(MB)
  });
}

/// 清理计划类
class CleanupSchedule {
  final String id; // 计划ID
  final String name; // 计划名称
  final CleanupOptions options; // 清理选项
  final ScheduleFrequency frequency; // 执行频率
  final TimeOfDay time; // 执行时间
  final bool isEnabled; // 是否启用

  /// 构造函数
  CleanupSchedule({
    this.id = '',
    required this.name,
    required this.options,
    required this.frequency,
    required this.time,
    required this.isEnabled,
  });
}

/// 扫描结果类
class ScanResult {
  final bool success; // 扫描是否成功
  final int fileCount; // 发现的文件数量
  final int totalSizeBytes; // 总文件大小(字节)
  final List<String> foundFiles; // 发现的文件列表
  final String? errorMessage; // 错误信息(如果有)

  /// 构造函数
  ScanResult({
    required this.success,
    required this.fileCount,
    required this.totalSizeBytes,
    this.foundFiles = const [],
    this.errorMessage,
  });
}

/// 清理结果类
class CleanupResult {
  final bool success; // 清理是否成功
  final int filesDeleted; // 删除的文件数量
  final int spaceFreedBytes; // 释放的空间大小(字节)
  final String? errorMessage; // 错误信息(如果有)

  /// 构造函数
  CleanupResult({
    required this.success,
    this.filesDeleted = 0,
    this.spaceFreedBytes = 0,
    this.errorMessage,
  });
}

/// 优化建议类
class OptimizationSuggestion {
  final String id; // 建议ID
  final String title; // 建议标题
  final String description; // 建议描述
  final int estimatedSpaceSavingBytes; // 预计节省空间(字节)
  final bool isCritical; // 是否为关键优化
  final String category; // 优化类别

  /// 构造函数
  OptimizationSuggestion({
    this.id = '',
    required this.title,
    required this.description,
    this.estimatedSpaceSavingBytes = 0,
    this.isCritical = false,
    this.category = '',
  });
}

/// 优化结果类
class OptimizationResult {
  final bool success; // 优化是否成功
  final List<OptimizationSuggestion> appliedSuggestions; // 已应用的建议列表
  final int totalSpaceFreedBytes; // 总释放空间(字节)
  final String? errorMessage; // 错误信息(如果有)

  /// 构造函数
  OptimizationResult({
    required this.success,
    this.appliedSuggestions = const [],
    this.totalSpaceFreedBytes = 0,
    this.errorMessage,
  });
}

/// 系统清理功能的统一接口实现
/// 
/// 根据当前平台自动选择相应的实现，提供清理浏览器数据、清理目录、
/// 管理清理任务等功能。支持进度跟踪和取消操作。
class SystemCleanup {
  final dynamic _implementation;

  /// 单例实例
  static final SystemCleanup _instance = SystemCleanup._internal();

  /// 工厂构造函数，返回单例实例
  factory SystemCleanup() {
    return _instance;
  }

  /// 内部构造函数，初始化平台实现
  SystemCleanup._internal()
      : _implementation = kIsWeb ? web.SystemCleanup() : impl.SystemCleanup();

  /// 清理浏览器数据
  Future<CleanupResult> cleanBrowserData({
    required BrowserType browser,
    required List<BrowserDataType> dataTypes,
    required String userHomeDir,
    void Function(double progress)? onProgress,
    Completer<void>? cancelCompleter,
  }) async {
    try {
      return await _implementation.cleanBrowserData(
        browser: browser,
        dataTypes: dataTypes,
        userHomeDir: userHomeDir,
        onProgress: onProgress,
        cancelCompleter: cancelCompleter,
      );
    } catch (e) {
      LogManager.logError('清理浏览器数据失败: $e', 'SystemCleanup');
      return CleanupResult(
        success: false,
        errorMessage: '清理浏览器数据失败: $e',
      );
    }
  }

  /// 清理目录
  Future<CleanupResult> cleanDirectory({
    required List<String> directories,
    required List<String> fileExtensions,
    required bool includeSubdirectories,
    required int fileAgeDays,
    required bool useSecureDelete,
    required int secureDeletePasses,
    required List<String> protectedPaths,
    required bool followSymlinks,
    required int maxFileSizeMB,
    void Function(double progress)? onProgress,
    Completer<void>? cancelCompleter,
  }) async {
    try {
      return await _implementation.cleanDirectory(
        directories: directories,
        fileExtensions: fileExtensions,
        includeSubdirectories: includeSubdirectories,
        fileAgeDays: fileAgeDays,
        useSecureDelete: useSecureDelete,
        secureDeletePasses: secureDeletePasses,
        protectedPaths: protectedPaths,
        followSymlinks: followSymlinks,
        maxFileSizeMB: maxFileSizeMB,
        onProgress: onProgress,
        cancelCompleter: cancelCompleter,
      );
    } catch (e) {
      LogManager.logError('清理目录失败: $e', 'SystemCleanup');
      return CleanupResult(
        success: false,
        errorMessage: '清理目录失败: $e',
      );
    }
  }

  /// 加载清理任务
  Future<List<CleanupSchedule>> loadTasks() async {
    try {
      if (kIsWeb) {
        // Web平台返回空列表，因为Web版本不支持任务管理
        return [];
      } else {
        return await _implementation.loadTasks();
      }
    } catch (e) {
      LogManager.logError('加载清理任务失败: $e', 'SystemCleanup');
      return [];
    }
  }

  /// 保存清理任务
  Future<bool> saveTask(CleanupSchedule task) async {
    try {
      if (kIsWeb) {
        // Web平台不支持任务管理
        LogManager.logWarning('Web平台不支持保存清理任务', 'SystemCleanup');
        return false;
      } else {
        return await _implementation.saveTask(task);
      }
    } catch (e) {
      LogManager.logError('保存清理任务失败: $e', 'SystemCleanup');
      return false;
    }
  }

  /// 删除清理任务
  Future<bool> deleteTask(String taskId) async {
    try {
      if (kIsWeb) {
        // Web平台不支持任务管理
        LogManager.logWarning('Web平台不支持删除清理任务', 'SystemCleanup');
        return false;
      } else {
        return await _implementation.deleteTask(taskId);
      }
    } catch (e) {
      LogManager.logError('删除清理任务失败: $e', 'SystemCleanup');
      return false;
    }
  }
}
