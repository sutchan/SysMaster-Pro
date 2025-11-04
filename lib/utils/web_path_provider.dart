import 'dart:async';
import 'dart:html' as html;

/// Web平台的路径提供者替代实现
/// 为path_provider提供兼容的API接口

class Directory {
  final String path;
  Directory(this.path);
  Future<bool> exists() async => true; // Web平台上总是返回true
  Future<Directory> create({bool recursive = true}) async => this;
}

class File {
  final String path;
  File(this.path);
  Future<bool> exists() async => false; // Web平台上总是返回false
}

// 模拟path_provider的API
Future<Directory> getApplicationSupportDirectory() async {
  // Web平台返回一个虚拟路径
  return Directory('/web/config');
}

Future<Directory> getApplicationDocumentsDirectory() async {
  // Web平台返回一个虚拟路径
  return Directory('/web/documents');
}

Future<Directory> getTemporaryDirectory() async {
  // Web平台返回一个虚拟路径
  return Directory('/web/temp');
}

Future<String> getApplicationSupportPath() async {
  return '/web/config';
}