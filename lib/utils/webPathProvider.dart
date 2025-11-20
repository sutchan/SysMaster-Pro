import 'dart:async';

/// Web platform implementation for path_provider
/// Compatible with the official path_provider API
class Directory {
  final String path;
  Directory(this.path);
  
  Future<bool> exists() async => true; // On Web platform, always return true
  
  Future<Directory> create({bool recursive = true}) async => this;
}

class File {
  final String path;
  File(this.path);
  
  Future<bool> exists() async => false; // On Web platform, always return false
}

// Compatibility layer for path_provider API
Future<Directory> getApplicationSupportDirectory() async {
  // On Web platform, return a fixed path
  return Directory('/web/config');
}

Future<Directory> getApplicationDocumentsDirectory() async {
  // On Web platform, return a fixed path
  return Directory('/web/documents');
}

Future<Directory> getTemporaryDirectory() async {
  // On Web platform, return a fixed path
  return Directory('/web/temp');
}

Future<String> getApplicationSupportPath() async {
  return '/web/config';
}

Future<String> getApplicationDocumentsPath() async {
  return '/web/documents';
}

Future<String> getTemporaryPath() async {
  return '/web/temp';
}
