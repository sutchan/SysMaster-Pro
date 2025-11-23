/// 文件名: webPathProvider.dart
/// 
/// 版本: 1.0.3
/// 更新日期: 2025-11-22
/// 描述: Web平台的路径提供器实现，兼容官方path_provider API

import 'dart:async';

/// Web平台目录类
/// 
/// 提供Web平台上的目录操作功能
class Directory {
  /// 目录路径
  final String path;
  
  /// 构造函数
  /// 
  /// 参数：
  /// - path: 目录路径
  Directory(this.path);
  
  /// 检查目录是否存在
  /// 
  /// 在Web平台上，总是返回true
  /// 
  /// 返回值：一个Future<bool>，表示目录是否存在
  Future<bool> exists() async => true; // On Web platform, always return true
  
  /// 创建目录
  /// 
  /// 在Web平台上，直接返回当前实例
  /// 
  /// 参数：
  /// - recursive: 是否递归创建，默认为true
  /// 
  /// 返回值：一个Future<Directory>，表示创建的目录
  Future<Directory> create({bool recursive = true}) async => this;
}

/// Web平台文件类
/// 
/// 提供Web平台上的文件操作功能
class File {
  /// 文件路径
  final String path;
  
  /// 构造函数
  /// 
  /// 参数：
  /// - path: 文件路径
  File(this.path);
  
  /// 检查文件是否存在
  /// 
  /// 在Web平台上，总是返回false
  /// 
  /// 返回值：一个Future<bool>，表示文件是否存在
  Future<bool> exists() async => false; // On Web platform, always return false
}

/// 获取应用支持目录
/// 
/// 在Web平台上，返回一个固定的路径
/// 
/// 返回值：一个Future<Directory>，表示应用支持目录
Future<Directory> getApplicationSupportDirectory() async {
  // On Web platform, return a fixed path
  return Directory('/web/config');
}

/// 获取应用文档目录
/// 
/// 在Web平台上，返回一个固定的路径
/// 
/// 返回值：一个Future<Directory>，表示应用文档目录
Future<Directory> getApplicationDocumentsDirectory() async {
  // On Web platform, return a fixed path
  return Directory('/web/documents');
}

/// 获取临时目录
/// 
/// 在Web平台上，返回一个固定的路径
/// 
/// 返回值：一个Future<Directory>，表示临时目录
Future<Directory> getTemporaryDirectory() async {
  // On Web platform, return a fixed path
  return Directory('/web/temp');
}

/// 获取应用支持路径
/// 
/// 在Web平台上，返回一个固定的路径字符串
/// 
/// 返回值：一个Future<String>，表示应用支持路径
Future<String> getApplicationSupportPath() async {
  return '/web/config';
}

/// 获取应用文档路径
/// 
/// 在Web平台上，返回一个固定的路径字符串
/// 
/// 返回值：一个Future<String>，表示应用文档路径
Future<String> getApplicationDocumentsPath() async {
  return '/web/documents';
}

/// 获取临时路径
/// 
/// 在Web平台上，返回一个固定的路径字符串
/// 
/// 返回值：一个Future<String>，表示临时路径
Future<String> getTemporaryPath() async {
  return '/web/temp';
}
