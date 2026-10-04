// lib/models/cleaner.dart v1.8.149
// 垃圾清理分类与大文件条目模型。CleanerScreen 消费。
//
// 注：CleanCategory.icon 为 IconData，是本目录唯一依赖 Flutter UI 库的地方；
// 若后续需要让模型层脱离 Flutter（如供纯 Dart 单测或 Node 侧契约生成复用），
// 应改为 String iconKey 并在 UI 层做映射。
import 'package:flutter/material.dart';

/// 可清理的垃圾分类（系统临时文件、浏览器缓存、回收站等）。
class CleanCategory {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final double sizeMB;
  final int fileCount;
  bool isSelected;
  bool isCleaned;

  CleanCategory({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.sizeMB,
    required this.fileCount,
    this.isSelected = true,
    this.isCleaned = false,
  });
}

/// 大文件（>1GB）条目。
class LargeFileItem {
  final String name;
  final String path;
  final double sizeGB;

  /// 分类标签：视频媒体 / 安装包 / 虚拟机/镜像 / 数据库缓存 等。
  final String category;
  final DateTime lastModified;
  bool isSelected;

  LargeFileItem({
    required this.name,
    required this.path,
    required this.sizeGB,
    required this.category,
    required this.lastModified,
    this.isSelected = false,
  });
}
